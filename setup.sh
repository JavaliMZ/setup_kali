#!/bin/bash

set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TOOLS_FILE="$SCRIPT_DIR/tools.conf"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/setup_kali"
LOG_FILE="$LOG_DIR/setup.log"
BACKUP_DIR="$HOME/.setup_kali-backups"
mkdir -p "$LOG_DIR"

CRITICAL_FAILED=0
NONCRITICAL_FAILED=0
declare -a SUCCESS_COMPONENTS=()
declare -a FAILED_COMPONENTS=()
declare -a SKIPPED_COMPONENTS=()

log() {
  printf '[%s] %s\n' "$(date '+%F %T')" "$*" | tee -a "$LOG_FILE"
}
success() { SUCCESS_COMPONENTS+=("$1"); log "SUCCESS: $1"; }
fail() { FAILED_COMPONENTS+=("$1"); log "FAILED: $1"; }
skip() { SKIPPED_COMPONENTS+=("$1"); log "SKIPPED: $1"; }

usage() {
  cat <<'EOF'
Usage: bash setup.sh [--tools-file PATH]

Optional tools are selected in tools.conf. Prefix a tool with # to skip it.
Use --tools-file to select a different declarative tool file.
EOF
}

while (($#)); do
  case "$1" in
    --tools-file)
      (($# >= 2)) || { echo "Missing path after --tools-file" >&2; exit 2; }
      TOOLS_FILE="$2"
      shift 2
      ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ ! -r "$TOOLS_FILE" ]]; then
  log "FAILED: tool selection file $TOOLS_FILE is not readable"
  exit 1
fi

source /etc/os-release
if [[ "${ID:-}" != "kali" ]]; then
  log "FAILED: Kali Linux is required (detected ID=${ID:-unknown})"
  exit 1
fi

VIRT="$(systemd-detect-virt 2>/dev/null || true)"
if [[ "$VIRT" == "none" || -z "$VIRT" ]]; then
  log "FAILED: a virtual machine is required"
  exit 1
fi

if [[ -z "${SUDO_ASKPASS:-}" ]] && ! command -v sudo >/dev/null 2>&1; then
  log "FAILED: sudo is required"
  exit 1
fi

baseline_packages=(git nala libpcap-dev pipx i3 alacritty picom rofi python3-i3ipc podman feh seclists golang fzf moreutils jq xclip massdns netexec nmap html2text htop bat python3-impacket goshs isc-dhcp-client xfce4 xfce4-goodies lightdm lightdm-gtk-greeter firefox-esr zsh tmux nano)

export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

log "Installing baseline APT packages"
if sudo -E apt-get update && sudo -E apt-get install -y "${baseline_packages[@]}"; then
  success "baseline-packages"
else
  fail "baseline-packages"
  CRITICAL_FAILED=1
fi

if [[ "$CRITICAL_FAILED" -ne 0 ]]; then
  log "Critical baseline package failure. Stopping installation."
  exit 1
fi

# Preserve the existing Go and pipx tools.
if command -v go >/dev/null 2>&1; then
  go install -v github.com/projectdiscovery/pdtm/cmd/pdtm@latest &&
    go install -v github.com/heartbeatsjp/check-tls-cert@latest &&
    go install -v github.com/s0md3v/smap/cmd/smap@latest &&
    "$HOME/go/bin/pdtm" -ia &&
    success "baseline-go-tools" || { fail "baseline-go-tools"; NONCRITICAL_FAILED=1; }
fi

if command -v pipx >/dev/null 2>&1; then
  if pipx list --short 2>/dev/null | grep -Fqx 'javali-tools' &&
     pipx list --short 2>/dev/null | grep -Fqx 'pylog'; then
    success "baseline-pipx-tools"
  else
    pipx install --force git+https://github.com/JavaliMZ/javali_tools.git &&
      pipx install --force git+https://github.com/JavaliMZ/pylog.git &&
      success "baseline-pipx-tools" || { fail "baseline-pipx-tools"; NONCRITICAL_FAILED=1; }
  fi
fi

personal_templates="$HOME/Documents/nuclei-templates-javali"
if [[ -d "$personal_templates/.git" ]]; then
  git -C "$personal_templates" pull --ff-only >/dev/null 2>&1 &&
    success "personal-nuclei-templates" || { fail "personal-nuclei-templates"; NONCRITICAL_FAILED=1; }
elif git clone --depth 1 https://github.com/JavaliMZ/nuclei-templates.git "$personal_templates" >/dev/null 2>&1 &&
     [[ -d "$personal_templates/Templates" ]]; then
  mkdir -p "$personal_templates"
  success "personal-nuclei-templates"
else
  fail "personal-nuclei-templates"
  NONCRITICAL_FAILED=1
fi

source "$SCRIPT_DIR/scripts/tools.sh"

install_optional_tools "$TOOLS_FILE"

mkdir -p "$HOME/.config/setup_kali"
cp "$TOOLS_FILE" "$HOME/.config/setup_kali/tools.conf"

mkdir -p "$HOME/.config/i3" "$HOME/.config/alacritty" "$HOME/.config/containers" "$HOME/Documents"
backup_file() {
  local target="$1"
  [[ -e "$target" ]] || return 0
  local stamp
  stamp="$(date '+%Y%m%d-%H%M%S')"
  mkdir -p "$BACKUP_DIR"
  cp -a -- "$target" "$BACKUP_DIR/$(basename "$target").$stamp"
}

copy_config() {
  local source="$1"
  local target="$2"
  if [[ -f "$source" ]]; then
    mkdir -p "$(dirname "$target")"
    backup_file "$target"
    install -m 0644 "$source" "$target"
  else
    log "FAILED: configuration source missing: $source"
    return 1
  fi
}

if copy_config "$SCRIPT_DIR/config" "$HOME/.config/i3/config" &&
   copy_config "$SCRIPT_DIR/alternating_layouts.py" "$HOME/.config/i3/alternating_layouts.py" &&
   copy_config "$SCRIPT_DIR/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml" &&
   copy_config "$SCRIPT_DIR/.zshrc_javali" "$HOME/.zshrc_javali" &&
   copy_config "$SCRIPT_DIR/.tmux.conf" "$HOME/.tmux.conf" &&
   copy_config "$SCRIPT_DIR/.nanorc" "$HOME/.nanorc"; then
  success "personal-configurations"
else
  fail "personal-configurations"
  NONCRITICAL_FAILED=1
fi

chmod 0755 "$HOME/.config/i3/alternating_layouts.py"
ZSHRC="$HOME/.zshrc"
touch "$ZSHRC"
if ! grep -Fqx 'source "$HOME/.zshrc_javali"' "$ZSHRC"; then
  printf '\nsource "$HOME/.zshrc_javali"\n' >> "$ZSHRC"
fi

registry_conf="/etc/containers/registries.conf"
if [[ -f "$registry_conf" ]] && ! grep -q 'unqualified-search-registries[[:space:]]*=[[:space:]]*\["docker.io"\]' "$registry_conf"; then
  backup_file "$registry_conf"
  sudo sed -i '1i unqualified-search-registries = ["docker.io"]' "$registry_conf"
  success "podman-registry"
elif [[ -f "$registry_conf" ]]; then
  success "podman-registry"
else
  sudo install -d "$(dirname "$registry_conf")"
  printf 'unqualified-search-registries = ["docker.io"]\n' | sudo tee "$registry_conf" >/dev/null
  success "podman-registry"
fi

sudo install -d /etc/lightdm/lightdm.conf.d
lightdm_conf='/etc/lightdm/lightdm.conf.d/50-autologin.conf'
sudo tee "$lightdm_conf" >/dev/null <<EOF
[Seat:*]
autologin-user=${SUDO_USER:-kali}
autologin-user-timeout=0
EOF

if command -v xfconf-query >/dev/null 2>&1; then
  xfconf-query -c xfce4-screensaver -p /saver/enabled --create -t bool -s false 2>/dev/null || true
  xfconf-query -c xfce4-screensaver -p /lock/enabled --create -t bool -s false 2>/dev/null || true
  xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/inactivity-on-ac --create -t int -s 0 2>/dev/null || true
  xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/inactivity-sleep-mode-on-ac --create -t int -s 0 2>/dev/null || true
  xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/dpms-enabled --create -t bool -s false 2>/dev/null || true
  xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/blank-on-ac --create -t int -s 0 2>/dev/null || true
  success "xfce-power-settings"
else
  fail "xfce-power-settings"
  NONCRITICAL_FAILED=1
fi

# Configure the XFCE+i3 session.
if [[ -f "$SCRIPT_DIR/scripts/desktop.sh" ]]; then
  bash "$SCRIPT_DIR/scripts/desktop.sh" || { fail "xfce-i3-session"; NONCRITICAL_FAILED=1; }
fi

if [[ -x "$SCRIPT_DIR/dashboard/setup.sh" ]]; then
  if bash "$SCRIPT_DIR/dashboard/setup.sh"; then
    success "firefox-dashboard"
  else
    fail "firefox-dashboard"
    NONCRITICAL_FAILED=1
  fi
fi

log "Installation summary"
for item in "${SUCCESS_COMPONENTS[@]}"; do log "  SUCCESS: $item"; done
for item in "${FAILED_COMPONENTS[@]}"; do log "  FAILED: $item"; done
for item in "${SKIPPED_COMPONENTS[@]}"; do log "  SKIPPED: $item"; done

if ((NONCRITICAL_FAILED)); then
  log "Setup completed with non-critical failures"
  exit 2
fi

log "Setup completed successfully"
exit 0
