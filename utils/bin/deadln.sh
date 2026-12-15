#!/bin/bash

# Usage: $0 [path1] [path2] [...]
# Prints dead symlinks in the specified paths. If no path is given, "." is used.

# robust bash scripting
set -o errexit
set -o nounset
set -o pipefail

# get absolute path of this script
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

# use current directory if no path is given
if [ $# -eq 0 ]; then
    SEARCH_PATHS=(".")
else
    SEARCH_PATHS=("$@")
fi

find "${SEARCH_PATHS[@]}" -type l ! -exec test -e {} \; -print | while IFS= read -r line ; do
    echo "$line  ->  $(readlink "$line")"
done
