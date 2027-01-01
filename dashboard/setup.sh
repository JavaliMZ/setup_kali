#!/bin/bash

set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DASHBOARD_DIR="$HOME/.local/share/setup_kali-dashboard"
mkdir -p "$DASHBOARD_DIR"
install -m 0644 "$SCRIPT_DIR/index.html" "$DASHBOARD_DIR/index.html"
install -m 0644 "$SCRIPT_DIR/styles.css" "$DASHBOARD_DIR/styles.css"

POLICIES_DIR="/etc/firefox/policies"
if sudo install -d "$POLICIES_DIR"; then
  sudo tee "$POLICIES_DIR/policies.json" >/dev/null <<EOF
{
  "policies": {
    "Homepage": {
      "URL": "file://$DASHBOARD_DIR/index.html",
      "Locked": false,
      "StartPage": "homepage"
    }
  }
}
EOF
else
  exit 1
fi
