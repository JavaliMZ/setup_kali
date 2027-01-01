#!/bin/bash

set -u

desktop_success() { success "xfce-i3-session"; }
desktop_failed() {
  fail "xfce-i3-session"
  NONCRITICAL_FAILED=1
}

if [[ -z "${SUDO_USER:-}" || "${SUDO_USER}" == "root" ]]; then
  DESKTOP_USER="${USER:-kali}"
  DESKTOP_HOME="${HOME:-/home/$DESKTOP_USER}"
else
  DESKTOP_USER="$SUDO_USER"
  DESKTOP_HOME="$(getent passwd "$DESKTOP_USER" | cut -d: -f6)"
fi

if command -v xfconf-query >/dev/null 2>&1; then
  sudo -u "$DESKTOP_USER" xfconf-query -c xfce4-session -p /sessions/Failsafe/Client0_Command --create -a -t string -s i3 2>/dev/null ||
    sudo -u "$DESKTOP_USER" xfconf-query -c xfce4-session -p /sessions/Failsafe/Client0_Command -t string -s i3 2>/dev/null || true
  sudo -u "$DESKTOP_USER" xfconf-query -c xfce4-session -p /sessions/Failsafe/Client0_PerScreen -n -t bool -s true 2>/dev/null || true

  sudo -u "$DESKTOP_USER" xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s false 2>/dev/null || true
  sudo -u "$DESKTOP_USER" xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-home -n -t bool -s false 2>/dev/null || true
  desktop_success
else
  desktop_failed
fi

sudo install -d /usr/share/xsessions
sudo tee /usr/share/xsessions/xfce-i3.desktop >/dev/null <<'EOF'
[Desktop Entry]
Name=XFCE-i3
Comment=XFCE desktop with i3 window manager
Exec=/usr/bin/startxfce4
Type=Application
DesktopNames=XFCE
EOF
