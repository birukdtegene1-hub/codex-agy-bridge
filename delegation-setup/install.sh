#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for bin in codex agy uvx tmux; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "Error: '$bin' not found on PATH. Install it first." >&2
    exit 1
  fi
done

AGY_BIN="$(command -v agy)"
UVX_BIN="$(command -v uvx)"

echo "Registering codex-agy-bridge MCP server with Codex..."
codex mcp remove codex-agy-bridge >/dev/null 2>&1 || true

ENV_ARGS=(
  --env "AGY_CMD=${AGY_BIN}"
  --env "AGY_BRIDGE_COMPLETION_STABILITY_SECONDS=20"
)

for var in WAYLAND_DISPLAY XDG_RUNTIME_DIR DISPLAY DBUS_SESSION_BUS_ADDRESS; do
  if [[ -n "${!var:-}" ]]; then
    ENV_ARGS+=(--env "${var}=${!var}")
  fi
done

codex mcp add codex-agy-bridge "${ENV_ARGS[@]}" -- "${UVX_BIN}" codex-agy-bridge@latest

mkdir -p "${HOME}/.codex"
TARGET_AGENTS="${HOME}/.codex/AGENTS.md"
if [[ -f "${TARGET_AGENTS}" ]]; then
  BACKUP="${TARGET_AGENTS}.bak.$(date +%Y%m%d%H%M%S)"
  cp "${TARGET_AGENTS}" "${BACKUP}"
  echo "Backed up existing ${TARGET_AGENTS} to ${BACKUP}"
fi

cp "${SCRIPT_DIR}/AGENTS.md" "${TARGET_AGENTS}"
echo "Installed ${TARGET_AGENTS}"
echo "Done. Run 'codex mcp get codex-agy-bridge' to verify."
