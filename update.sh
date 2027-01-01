#!/bin/bash

set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TOOLS_FILE="${HOME}/.config/setup_kali/tools.conf"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/setup_kali"
LOG_FILE="$LOG_DIR/update.log"
mkdir -p "$LOG_DIR"

log() { printf '[%s] %s\n' "$(date '+%F %T')" "$*" | tee -a "$LOG_FILE"; }

export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

log "Updating APT packages"
sudo -E apt-get update &&
  sudo -E apt-get upgrade -y ||
  log "FAILED: APT package update"

if command -v go >/dev/null 2>&1; then
  log "Updating Go tools"
  while IFS= read -r module; do
    [[ -z "$module" ]] && continue
    go install -v "${module}@latest" >/dev/null 2>&1 || log "FAILED: Go tool $module"
  done < <(go env GOBIN 2>/dev/null >/dev/null; go version >/dev/null 2>&1; printf '%s\n' \
    github.com/projectdiscovery/pdtm/cmd/pdtm \
    github.com/heartbeatsjp/check-tls-cert \
    github.com/s0md3v/smap/cmd/smap)
fi

if command -v pipx >/dev/null 2>&1; then
  log "Updating pipx applications"
  pipx upgrade-all --include-injected || log "FAILED: pipx upgrade-all"
fi

if command -v nuclei >/dev/null 2>&1; then
  log "Updating Nuclei templates"
  nuclei -update-templates || log "FAILED: nuclei templates"
fi

personal_templates="$HOME/Documents/nuclei-templates-javali"
if [[ -d "$personal_templates/.git" ]]; then
  git -C "$personal_templates" pull --ff-only || log "FAILED: personal Nuclei templates"
fi

log "Update finished"
