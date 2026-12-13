#!/bin/bash

# robust bash scripting
set -o errexit
set -o nounset

# get absolute path of this script
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

function print_usage() {
    echo "Usage: zipdir <dirname>"
    echo "Moves <dirname> into <dirname>.zip (the original folder is deleted)."
    exit 1
}

if [[ $# -ne 1 ]]; then
    print_usage
fi
if [[ ! -d "$1" ]]; then
    print_usage
fi

FULL_PATH="$(cd "$1" && pwd)"

cd "$FULL_PATH" && cd ..

BASENAME="$(basename "$FULL_PATH")"
BASENAME="$(echo $BASENAME | sed 's,/$,,')"

if [[ -e "$BASENAME.zip" ]]; then
    echo "ERROR: $(pwd)/$BASENAME.zip already exists" >&2
    exit 1
fi

cd "$FULL_PATH" && cd .. && zip --recurse-paths --move "$BASENAME.zip" "$BASENAME/"
