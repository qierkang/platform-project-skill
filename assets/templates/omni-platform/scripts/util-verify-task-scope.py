#!/usr/bin/env python3
"""Snapshot a reviewed task scope and reject new changes outside its file boundary."""
from __future__ import annotations

import argparse
import fnmatch
import hashlib
import json
import os
from pathlib import Path
import stat
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent


def sha(data):
    return hashlib.sha256(data).hexdigest()


def local_file(name):
    path = ROOT / name
    if Path(name).is_absolute() or ".." in Path(name).parts or not Path(name).parts:
        raise ValueError("path must be project-relative")
    for parent in (path, *path.parents):
        if parent == ROOT:
            break
        if parent.is_symlink():
            raise ValueError("scope artifacts cannot use symlinks")
    return path


def contract(path):
    raw = path.read_bytes()
    data = json.loads(raw)
    for field in ("goal", "non_goals", "allow_paths", "forbid_paths", "acceptance"):
        if field not in data:
            raise ValueError("missing contract field: " + field)
    if not isinstance(data["goal"], str) or not data["goal"].strip():
        raise ValueError("goal must be explicit")
    for key in ("non_goals", "allow_paths", "forbid_paths", "acceptance"):
        if not isinstance(data[key], list) or any(not isinstance(item, str) or not item for item in data[key]):
            raise ValueError(key + " must be a list of strings")
    if not data["allow_paths"] or not data["acceptance"]:
        raise ValueError("allowed paths and acceptance evidence must not be empty")
    for pattern in data["allow_paths"] + data["forbid_paths"]:
        if pattern.startswith("/") or ".." in pattern.split("/") or "\\" in pattern:
            raise ValueError("unsafe path pattern")
    if any(pattern in ("*", "**", "**/*") for pattern in data["allow_paths"]):
        raise ValueError("a repository-wide allow rule defeats task scope review")
    return data, sha(raw)


def snapshot(exclude):
    top = subprocess.check_output(["git", "rev-parse", "--show-toplevel"], cwd=ROOT, text=True).strip()
    if Path(top).resolve() != ROOT:
        raise ValueError("scope snapshots require this project's own Git worktree")
    names = subprocess.check_output(["git", "ls-files", "-c", "-o", "--exclude-standard", "-z"], cwd=ROOT).split(b"\0")
    result = {}
    for name in set(os.fsdecode(value) for value in names if value):
        if name in exclude:
            continue
        path = ROOT / name
        try:
            mode = path.lstat().st_mode
        except FileNotFoundError:
            continue
        if stat.S_ISLNK(mode):
            payload = os.fsencode(os.readlink(path))
        elif stat.S_ISREG(mode):
            # A symlink ancestor would read outside the scope; never follow one.
            local_file(name)
            payload = path.read_bytes()
        else:
            raise ValueError("unsupported tracked object (including submodules): " + name)
        result[name] = {"sha256": sha(payload), "mode": stat.S_IMODE(mode), "symlink": stat.S_ISLNK(mode)}
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("init", "check"))
    parser.add_argument("--contract", required=True)
    parser.add_argument("--snapshot", required=True)
    args = parser.parse_args()
    contract_path, snapshot_path = local_file(args.contract), local_file(args.snapshot)
    if contract_path == snapshot_path:
        raise ValueError("contract and snapshot must differ")
    definition, contract_hash = contract(contract_path)
    current = snapshot({args.snapshot})
    if args.command == "init":
        snapshot_path.parent.mkdir(parents=True, exist_ok=True)
        with snapshot_path.open("x") as stream:
            json.dump({"schema_version": 1, "project_id": sha(os.fsencode(ROOT)), "contract_sha256": contract_hash, "files": current}, stream, indent=2, ensure_ascii=False)
            stream.write("\n")
        print("STATE=scope_recorded (not task completion)")
        return
    before = json.loads(snapshot_path.read_bytes())
    if before.get("project_id") != sha(os.fsencode(ROOT)) or before.get("contract_sha256") != contract_hash:
        raise ValueError("project or reviewed task contract changed; stop and obtain scope approval")
    changed = sorted(name for name in current.keys() | before["files"].keys() if current.get(name) != before["files"].get(name))
    violations = [name for name in changed if not any(fnmatch.fnmatchcase(name, rule) for rule in definition["allow_paths"]) or any(fnmatch.fnmatchcase(name, rule) for rule in definition["forbid_paths"])]
    print(json.dumps({"changed": changed, "out_of_scope": violations, "acceptance_still_required": definition["acceptance"]}, ensure_ascii=False, indent=2))
    if violations:
        raise ValueError("out-of-scope changes detected; stop, do not auto-expand the contract")
    print("STATE=scope_verified (functional acceptance still required)")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, subprocess.SubprocessError) as exc:
        print("error: " + str(exc), file=sys.stderr)
        sys.exit(1)
