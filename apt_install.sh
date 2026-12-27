#!/bin/bash

# robust bash scripting
set -o errexit
set -o nounset

# get absolute path of this script
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

sudo apt update && sudo apt install \
    duf \
    fzf \
    git \
    htop \
    mc \
    renameutils \
    rhash \
    ripgrep \
    tmux \
    vim \
    zoxide
