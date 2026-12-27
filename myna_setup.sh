#!/bin/bash

# make Caps Lock send Super+J (Myna dictation) using keyd
# usage: myna_setup.sh (run as normal user, not with sudo)

# robust bash scripting
set -o errexit
set -o nounset
set -o pipefail

# get absolute path of this script
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

CONFIG_PATH="/etc/keyd/default.conf"

# check that the script is not run as root
if [ "$EUID" -eq 0 ]; then
    echo "ERROR: run this script as normal user, it asks for sudo when needed" >&2
    exit 1
fi

# install keyd
sudo apt install --yes keyd
sudo mkdir --parents "$(dirname "$CONFIG_PATH")"

# back up existing config
if [ -e "$CONFIG_PATH" ]; then
    BACKUP_PATH="$CONFIG_PATH.bak.$(date +%Y%m%d-%H%M%S)"
    sudo cp "$CONFIG_PATH" "$BACKUP_PATH"
fi

# write config
sudo tee "$CONFIG_PATH" > /dev/null <<'EOF'
[ids]
*

[main]
capslock = M-j
EOF

# start keyd at boot and load the new config
sudo systemctl enable keyd
sudo systemctl restart keyd

# check if keyd is running
systemctl is-active --quiet keyd
echo "Done. Caps Lock now sends Super+J."
