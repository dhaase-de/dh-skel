#!/bin/bash

# robust bash scripting
set -o errexit
set -o nounset
set -o pipefail

# get absolute path of this script
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

KEY_URL="https://downloads.claude.ai/keys/claude-code.asc"
KEY_PATH="/etc/apt/keyrings/claude-code.asc"
LIST_PATH="/etc/apt/sources.list.d/claude-code.list"
EXPECTED_FINGERPRINT="31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE"

# never overwrite existing files
for TARGET_PATH in "$KEY_PATH" "$LIST_PATH"; do
    if [ -e "$TARGET_PATH" ]; then
        echo "ERROR: '$TARGET_PATH' already exists" >&2
        exit 1
    fi
done

# ask for confirmation before changing the system
read -r -p "Add the Claude Code apt repository and install 'claude-code'? [Y/n] " ANSWER
if [ "$ANSWER" != "" ] && [ "$ANSWER" != "y" ] && [ "$ANSWER" != "Y" ]; then
    echo "Aborted"
    exit 1
fi

# install prerequisites
sudo apt update
sudo apt install curl gnupg

# download the signing key to a temporary file
TEMP_KEY_PATH=$(mktemp)
trap 'rm "$TEMP_KEY_PATH"' EXIT
curl \
    --fail \
    --silent \
    --show-error \
    --location \
    --output "$TEMP_KEY_PATH" \
    "$KEY_URL"

# verify the fingerprint before trusting the key
FINGERPRINT=$(gpg --show-keys --with-colons "$TEMP_KEY_PATH" \
    | awk -F: '$1 == "fpr" { print $10 }')
if [ "$FINGERPRINT" != "$EXPECTED_FINGERPRINT" ]; then
    echo "ERROR: unexpected key fingerprint '$FINGERPRINT'" >&2
    exit 1
fi

# install the key, readable for apt regardless of the umask
sudo install --directory --mode=0755 "$(dirname "$KEY_PATH")"
sudo install --mode=0644 "$TEMP_KEY_PATH" "$KEY_PATH"

# add the repo and install
echo "deb [signed-by=$KEY_PATH] https://downloads.claude.ai/claude-code/apt/stable stable main" \
    | sudo tee "$LIST_PATH"
sudo chmod 0644 "$LIST_PATH"
sudo apt update
sudo apt install claude-code
