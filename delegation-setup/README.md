# Codex + agy Token & Context Delegation Setup

A lightweight token and context management workflow built on top of [`varadfromeast/codex-agy-bridge`](https://github.com/varadfromeast/codex-agy-bridge).

## Why?

Long test runs, build logs, stack traces, and broad codebase searches burn through Codex's context window quickly. This setup splits the work:

- **Codex** handles planning, design, and writing/editing code.
- **`agy` (Antigravity)** handles token-heavy execution (test suites, builds, linters, log summarization, multi-file exploration) and writes:
  - Full raw output to `.agent/out/<task>.log`
  - A concise summary (≤ 15 lines) to `.agent/out/<task>.md`
- Codex reads only the short `.md` summary (and greps specific lines from `.log` only if needed), keeping its context window small and focused.

## Contents

- [`AGENTS.md`](AGENTS.md) — Global Codex delegation rules (what to delegate, what to keep local, output format, wait/retry protocol, and failure handling).
- [`install.sh`](install.sh) — Registers `codex-agy-bridge` as a Codex MCP server and installs `AGENTS.md` into `~/.codex/AGENTS.md`.
- [`config.toml.example`](config.toml.example) — Reference `[mcp_servers.codex-agy-bridge]` configuration snippet for `~/.codex/config.toml`.

## Quick Setup

```bash
git clone -b delegation-setup https://github.com/birukdtegene1-hub/codex-agy-bridge.git
cd codex-agy-bridge/delegation-setup
./install.sh
```

> **Tip:** Add `.agent/` to your project `.gitignore` (or global gitignore) so delegated logs and summaries aren't committed.
