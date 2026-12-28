#!/usr/bin/env bash
#
# Starts the Paperclip control plane (https://docs.paperclip.ing/) using the
# Node.js/pnpm toolchain pinned in the global mise config
# (~/.config/mise/config.toml). Meant to be run by systemd via
# paperclip.service as user `codex`, from /home/codex/.paperclip.
#
# Assumptions:
#   - The mise tools are already installed (`mise install`).
#   - Paperclip has been installed with `paperclipai install --version <v>`,
#     which links the CLI at ~/.local/bin/paperclipai.
#   - Paperclip has been onboarded, so the instance config exists under
#     $PAPERCLIP_HOME/instances/<id>/.

set -euo pipefail

log() { printf 'start.sh: %s\n' "$*" >&2; }

# Load the environment interactive shells use, so the agents Paperclip starts
# find Claude Code, OpenCode, gh and the mise tools on PATH.
if [[ ! -f "$HOME/.codexenv" ]]; then
  log "$HOME/.codexenv not found; run install.sh."
  exit 1
fi
. "$HOME/.codexenv"

# The managed install's command; `paperclipai install` decides the version.
PAPERCLIP_BIN="${PAPERCLIP_BIN:-$HOME/.local/bin/paperclipai}"
PAPERCLIP_HOME="${PAPERCLIP_HOME:-$HOME/.paperclip}"
PAPERCLIP_INSTANCE_ID="${PAPERCLIP_INSTANCE_ID:-default}"

# Run from the script's directory, which is Paperclip's working directory.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# .codexenv puts ~/.local/bin on PATH; the other locations are fallbacks.
find_mise() {
  local candidate
  for candidate in \
    "${MISE_BIN:-}" \
    "$(command -v mise 2>/dev/null || true)" \
    "$HOME/.local/bin/mise" \
    "$HOME/.local/share/mise/bin/mise"; do
    if [[ -n "$candidate" && -x "$candidate" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

if ! MISE="$(find_mise)"; then
  log "mise not found (checked \$MISE_BIN, PATH, ~/.local/bin, ~/.local/share/mise/bin)."
  exit 1
fi

if [[ ! -x "$PAPERCLIP_BIN" ]]; then
  log "Paperclip CLI not found at $PAPERCLIP_BIN."
  log "Install it first, as user $(id -un) from ~/.paperclip: npx paperclipai@<version> install --version <version>"
  exit 1
fi

CONFIG_FILE="$PAPERCLIP_HOME/instances/$PAPERCLIP_INSTANCE_ID/config.json"
if [[ ! -f "$CONFIG_FILE" ]]; then
  log "Paperclip instance config not found at $CONFIG_FILE."
  log "Run onboarding first, as user $(id -un): paperclipai onboard"
  exit 1
fi

log "Starting $PAPERCLIP_BIN (instance '$PAPERCLIP_INSTANCE_ID', home $PAPERCLIP_HOME) with $MISE"

# exec makes node the unit's main process, so it receives systemd's signals.
exec "$MISE" exec -- "$PAPERCLIP_BIN" run "$@"
