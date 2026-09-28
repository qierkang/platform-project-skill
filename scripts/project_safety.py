#!/usr/bin/env python3
"""Project-local, optimistic, recoverable file transactions (no runtime dependencies)."""
from __future__ import annotations

import contextlib
import fcntl
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import stat
import subprocess
import uuid
from datetime import datetime, timezone


class SafetyError(RuntimeError):
    pass


def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def encoded(data: object) -> bytes:
    return (json.dumps(data, ensure_ascii=False, sort_keys=True, indent=2) + "\n").encode()


def stamp() -> str:
    return datetime.now(timezone.utc).isoformat()


class Project:
    def __init__(self, root: Path):
        self.root = root.resolve(strict=True)
        if not self.root.is_dir() or self.root == Path(self.root.anchor):
            raise SafetyError("target must be a project directory, not a filesystem root")
        self.identity = digest(os.fsencode(self.root))
        self.fd = os.open(self.root, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
        self.created_dirs: list[str] = []
        self.has_git = (self.root / ".git").exists()

    def close(self):
        os.close(self.fd)

    @staticmethod
    def relative(name: str) -> tuple[str, ...]:
        path = PurePosixPath(name)
        if not path.parts or path.is_absolute() or ".." in path.parts or "\x00" in name or "\\" in name:
            raise SafetyError(f"unsafe relative path: {name!r}")
        if any(part == ".git" for part in path.parts):
            raise SafetyError("Git internals cannot be managed by an upgrade")
        return path.parts

    def ignored(self, name: str) -> bool:
        self.relative(name)
        if not self.has_git:
            if (self.root / ".gitignore").exists():
                raise SafetyError("project has .gitignore but no local Git metadata; initialize Git or review manually")
            return False
        result = subprocess.run(
            ["git", "-C", str(self.root), "check-ignore", "--no-index", "--quiet", "--", name],
            stdout=subprocess.DEVNULL, stderr=subprocess.PIPE,
        )
        if result.returncode not in (0, 1):
            raise SafetyError("unable to evaluate project ignore rules")
        return result.returncode == 0

    @contextlib.contextmanager
    def parent(self, name: str, create: bool = False):
        if not os.path.samestat(os.stat(self.root), os.fstat(self.fd)):
            raise SafetyError("project root changed during operation")
        parts = self.relative(name)
        current = os.dup(self.fd)
        prefix: list[str] = []
        try:
            for part in parts[:-1]:
                prefix.append(part)
                try:
                    nxt = os.open(part, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=current)
                except FileNotFoundError:
                    if not create:
                        raise
                    os.mkdir(part, mode=0o755, dir_fd=current)
                    self.created_dirs.append("/".join(prefix))
                    nxt = os.open(part, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=current)
                os.close(current)
                current = nxt
            yield current, parts[-1]
        except OSError as exc:
            if isinstance(exc, FileNotFoundError):
                raise
            raise SafetyError(f"unsafe path or filesystem conflict: {name}") from exc
        finally:
            os.close(current)

    def read(self, name: str) -> tuple[dict, bytes | None]:
        try:
            with self.parent(name) as (parent, leaf):
                fd = os.open(leaf, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK, dir_fd=parent)
                with os.fdopen(fd, "rb") as stream:
                    info = os.fstat(stream.fileno())
                    if not stat.S_ISREG(info.st_mode):
                        raise SafetyError(f"expected a regular file: {name}")
                    data = stream.read()
                    return {"kind": "file", "sha256": digest(data), "mode": stat.S_IMODE(info.st_mode)}, data
        except FileNotFoundError:
            return {"kind": "missing"}, None

    def directory(self, name: str) -> dict:
        try:
            with self.parent(name) as (parent, leaf):
                fd = os.open(leaf, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=parent)
                os.close(fd)
                return {"kind": "directory"}
        except FileNotFoundError:
            return {"kind": "missing"}

    def mkdir(self, name: str):
        with self.parent(name + "/.probe", create=True):
            pass

    def replace(self, name: str, data: bytes, mode: int, expected: dict):
        if self.read(name)[0] != expected:
            raise SafetyError(f"concurrent change: {name}")
        with self.parent(name, create=True) as (parent, leaf):
            temporary = ".platform-write-" + uuid.uuid4().hex
            fd = os.open(temporary, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW, 0o600, dir_fd=parent)
            try:
                with os.fdopen(fd, "wb") as stream:
                    stream.write(data)
                    os.fchmod(stream.fileno(), mode)
                    stream.flush()
                    os.fsync(stream.fileno())
                if self.read(name)[0] != expected:
                    raise SafetyError(f"concurrent change: {name}")
                os.replace(temporary, leaf, src_dir_fd=parent, dst_dir_fd=parent)
                os.fsync(parent)
            finally:
                try:
                    os.unlink(temporary, dir_fd=parent)
                except FileNotFoundError:
                    pass

    def delete(self, name: str, expected: dict):
        if self.read(name)[0] != expected:
            raise SafetyError(f"refusing to overwrite a later change: {name}")
        with self.parent(name) as (parent, leaf):
            os.unlink(leaf, dir_fd=parent)

    @contextlib.contextmanager
    def locked(self):
        name = ".platform-project-upgrade.lock"
        if self.ignored(name):
            raise SafetyError("upgrade lock is ignored; choose a writable project before applying")
        self.read(name)
        fd = os.open(name, os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW, 0o600, dir_fd=self.fd)
        try:
            try:
                fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError as exc:
                raise SafetyError("another upgrade is active in this project") from exc
            yield
        finally:
            os.close(fd)


class Plan:
    def __init__(self, project: Project, operation: str, version: str):
        self.project = project
        self.operation = operation
        self.version = version
        self.entries: dict[str, dict] = {}
        self.payloads: dict[str, bytes] = {}

    def file(self, name: str, data: bytes | str, mode: int = 0o644, *, overwrite: bool = False):
        if isinstance(data, str):
            data = data.encode()
        if self.project.ignored(name):
            self.entries[name] = {"path": name, "action": "skip", "reason": "gitignored"}
            return
        before, old = self.project.read(name)
        if before["kind"] == "file" and not overwrite:
            data, mode = old, before["mode"]
        after = {"kind": "file", "sha256": digest(data), "mode": mode}
        action = "keep" if before == after else "add" if old is None else "update"
        self.entries[name] = {"path": name, "action": action, "before": before, "after": after}
        self.payloads[name] = data

    def directory(self, name: str):
        if self.project.ignored(name) or self.project.ignored(name + "/"):
            self.entries[name] = {"path": name, "action": "skip", "reason": "gitignored"}
            return
        before = self.project.directory(name)
        self.entries[name] = {"path": name, "action": "mkdir" if before["kind"] == "missing" else "keep-dir", "before": before}

    def remove(self, name: str):
        if self.project.ignored(name):
            raise SafetyError(f"refusing to delete ignored file: {name}")
        before, _ = self.project.read(name)
        if before["kind"] != "missing":
            self.entries[name] = {"path": name, "action": "delete", "before": before, "after": {"kind": "missing"}}

    def document(self) -> dict:
        body = {"schema_version": 1, "operation": self.operation, "skill_version": self.version,
                "project_id": self.project.identity, "entries": sorted(self.entries.values(), key=lambda x: x["path"])}
        return {**body, "plan_id": digest(encoded(body))}

    def verify(self):
        for item in self.entries.values():
            if item["action"] == "skip":
                continue
            name = item["path"]
            is_dir = item["action"] in ("mkdir", "keep-dir")
            if self.project.ignored(name) or (is_dir and self.project.ignored(name + "/")):
                raise SafetyError(f"ignore rules changed: {name}")
            if item["action"] in ("mkdir", "keep-dir"):
                if self.project.directory(name)["kind"] != "directory":
                    raise SafetyError(f"missing planned directory: {name}")
            elif self.project.read(name)[0] != item["after"]:
                raise SafetyError(f"upgrade verification failed: {name}")

    def apply(self, audit_dir: str, *, expected_id: str | None = None, validator=None) -> str:
        document = self.document()
        if expected_id and expected_id != document["plan_id"]:
            raise SafetyError("approved plan is stale; regenerate and review it")
        if self.project.ignored(audit_dir) or self.project.ignored(audit_dir + "/"):
            raise SafetyError("transaction audit directory is ignored; refusing unaudited writes")
        self.project.directory(audit_dir)
        transaction = audit_dir + "/" + datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S") + "-" + uuid.uuid4().hex[:10]
        receipt_path = transaction + "/receipt.json"
        receipt = {**document, "created_at": stamp(), "state": "applying", "applied": [], "backups": {}}

        def save():
            before = self.project.read(receipt_path)[0]
            self.project.replace(receipt_path, encoded(receipt), 0o600, before)

        with self.project.locked():
            # Validate the entire set before the first managed-file mutation.
            for item in self.entries.values():
                if item["action"] == "skip":
                    continue
                getter = self.project.directory if item["action"] in ("mkdir", "keep-dir") else lambda p: self.project.read(p)[0]
                is_dir = item["action"] in ("mkdir", "keep-dir")
                if self.project.ignored(item["path"]) or (is_dir and self.project.ignored(item["path"] + "/")) or getter(item["path"]) != item["before"]:
                    raise SafetyError(f"project changed since planning: {item['path']}")
            self.project.mkdir(transaction)
            for index, item in enumerate(document["entries"]):
                if item["action"] in ("update", "delete"):
                    backup = transaction + f"/before-{index}.bin"
                    self.project.replace(backup, self.project.read(item["path"])[1], 0o600, {"kind": "missing"})
                    receipt["backups"][item["path"]] = backup
            save()
            try:
                for item in document["entries"]:
                    name, action = item["path"], item["action"]
                    if action == "mkdir":
                        self.project.mkdir(name)
                    elif action in ("add", "update", "delete"):
                        # Persist intent before the atomic write to support interruption recovery.
                        receipt["applied"].append(name)
                        save()
                        if action == "delete":
                            self.project.delete(name, item["before"])
                        else:
                            self.project.replace(name, self.payloads[name], item["after"]["mode"], item["before"])
                        if os.environ.get("PLATFORM_UPGRADE_TESTING") == "1" and len(receipt["applied"]) == int(os.environ.get("PLATFORM_TEST_FAIL_AFTER", "-1")):
                            raise SafetyError("test-only injected failure")
                        if os.environ.get("PLATFORM_UPGRADE_TESTING") == "1" and len(receipt["applied"]) == int(os.environ.get("PLATFORM_TEST_CRASH_AFTER", "-1")):
                            os._exit(99)  # Test-only hard interruption; recovery must use the durable receipt.
                self.verify()
                if validator:
                    validator()
                receipt["state"] = "verified"
                receipt["verified_at"] = stamp()
                receipt["created_dirs"] = self.project.created_dirs
                save()
            except BaseException:
                conflicts = restore(self.project, receipt)
                receipt["state"] = "rollback_conflict" if conflicts else "rolled_back"
                receipt["conflicts"] = conflicts
                save()
                raise
        return receipt_path


def restore(project: Project, receipt: dict) -> list[str]:
    if receipt.get("project_id") != project.identity:
        raise SafetyError("receipt belongs to a different project")
    keys = ("schema_version", "operation", "skill_version", "project_id", "entries")
    if any(key not in receipt for key in keys) or digest(encoded({key: receipt[key] for key in keys})) != receipt.get("plan_id"):
        raise SafetyError("receipt plan integrity check failed")
    entries = {item["path"]: item for item in receipt["entries"]}
    conflicts = []
    for name in reversed(receipt.get("applied", [])):
        item = entries[name]
        try:
            current, _ = project.read(name)
            if current == item["before"]:
                continue
            if project.ignored(name):
                raise SafetyError("path became ignored after the upgrade")
            if current != item["after"]:
                raise SafetyError("later modification")
            if item["before"]["kind"] == "missing":
                project.delete(name, current)
            else:
                backup = receipt["backups"][name]
                _, data = project.read(backup)
                if data is None or digest(data) != item["before"]["sha256"]:
                    raise SafetyError("invalid backup")
                project.replace(name, data, item["before"]["mode"], current)
        except (SafetyError, OSError):
            conflicts.append(name)
    return conflicts


def rollback(project: Project, relative_receipt: str):
    state, data = project.read(relative_receipt)
    receipt = json.loads(data or b"{}")
    with project.locked():
        conflicts = restore(project, receipt)
        receipt["state"] = "rollback_conflict" if conflicts else "rolled_back"
        receipt["conflicts"] = conflicts
        receipt["rolled_back_at"] = stamp()
        project.replace(relative_receipt, encoded(receipt), 0o600, state)
    if conflicts:
        raise SafetyError("rollback preserved later edits: " + ", ".join(conflicts))
