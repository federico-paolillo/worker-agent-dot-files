#!/usr/bin/env bash
#
# Starts the Paperclip control plane (https://docs.paperclip.ing/) using the
# Node.js/pnpm toolchain pinned in the global mise config
# (~/.config/mise/config.toml). Meant to be run by systemd via
# paperclip.service as user `codex`, from /home/codex/.paperclip.
#
# Assumptions:
#   - The mise tools are already installed (`mise install`).
#   - Paperclip has already been installed and onboarded, so the instance
#     config exists under $PAPERCLIP_HOME/instances/<id>/.

set -euo pipefail

# Paperclip release to run. Override by setting PAPERCLIP_VERSION in paperclip.env.
PAPERCLIP_VERSION="${PAPERCLIP_VERSION:-2026.1221.0}"

PAPERCLIP_HOME="${PAPERCLIP_HOME:-$HOME/.paperclip}"
PAPERCLIP_INSTANCE_ID="${PAPERCLIP_INSTANCE_ID:-default}"

log() { printf 'start.sh: %s\n' "$*" >&2; }

# Run from the script's directory, which is Paperclip's working directory.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# systemd starts us without a login shell, so mise is usually not on PATH.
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

CONFIG_FILE="$PAPERCLIP_HOME/instances/$PAPERCLIP_INSTANCE_ID/config.json"
if [[ ! -f "$CONFIG_FILE" ]]; then
  log "Paperclip instance config not found at $CONFIG_FILE."
  log "Run onboarding first, as user $(id -un): npx paperclipai onboard"
  exit 1
fi

log "Starting paperclipai@$PAPERCLIP_VERSION (instance '$PAPERCLIP_INSTANCE_ID', home $PAPERCLIP_HOME) with $MISE"

# exec makes node the unit's main process, so it receives systemd's signals.
exec "$MISE" exec -- npx --yes "paperclipai@${PAPERCLIP_VERSION}" run "$@"
