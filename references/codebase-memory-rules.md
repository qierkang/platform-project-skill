# Codebase Memory MCP Rules

## Purpose

Use `codebase-memory-mcp` as the queryable code graph for AI agents. It complements
`graphify-out/GRAPH_REPORT.md`: Graphify is the human-readable structure report;
Codebase Memory provides live symbol, call-path, architecture, and impact queries.

## Safe Default

New projects include `.cbmignore` and `docs/scripts/util-codebase-memory.sh`, but
initialization MUST NOT download a binary, modify user-level Codex configuration,
start a watcher, or index code automatically.

Project-level enablement is optional and requires explicit user approval because it
downloads executable code and creates local indexes. Install only a verified official
binary under `.local-tools/codebase-memory-mcp/bin/`, then use the project wrapper.

The wrapper enforces:

- `auto_index=false` and `auto_watch=false` operationally by never starting either path;
- one worker, single-thread indexing, 2 GiB memory budget, and 120-second worker timeout;
- project-local cache under `.codebase-memory/cache`;
- an allowed-root boundary and explicit subproject target;
- no global MCP registration and no persistent process.

Do not commit `.local-tools/`, `.codebase-memory/`, or generated local index data.

## Agent Discovery Rule

When a safe project-local graph exists, agents may use the wrapper for `search_graph`
and related CLI tools before broad text scans. Absence of the optional graph must not
block project initialization or `agent_ready_done`.

## Safety Boundary

Forbidden defaults:

- global binary installation or `codex mcp add`;
- `auto_index=true` or `auto_watch=true`;
- indexing a workspace root or an unspecified multi-project root;
- silently continuing after a runaway process, memory-limit breach, or timeout.
