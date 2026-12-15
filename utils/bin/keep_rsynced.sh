#!/bin/bash

# robust bash scripting
set -o errexit
set -o nounset

# get absolute path of this script
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

SOURCE_PATH="$1"
TARGET_PATH="$2"

# sync once; a failed rsync only prints a warning, so the next change triggers a retry
sync_paths() {
    if ! rsync --progress -avz "$SOURCE_PATH" "$TARGET_PATH"; then
        echo "WARNING: rsync failed, retrying on next change" >&2
    fi
}

# watch the source continuously (also during rsync, so no change is missed); only
# events that change files, so rsync reading the source does not trigger a sync;
# exec, so that WATCHER_PID is inotifywait itself and not a wrapping subshell
coproc WATCHER {
    exec inotifywait \
        --monitor \
        --recursive \
        --quiet \
        --event modify,attrib,close_write,create,delete,move \
        "$SOURCE_PATH"
}

# keep own copies of pid and output fd, as bash unsets/closes them when the watcher ends
WATCH_PID="$WATCHER_PID"
exec {WATCH_FD}<&"${WATCHER[0]}"

# stop the watcher on exit; bash skips the exit trap on signals, so turn them into an exit
trap 'kill "$WATCH_PID" 2> /dev/null || true' EXIT
trap 'exit 1' INT TERM HUP

# initial sync, then sync after every batch of changes
sync_paths
while true; do
    # wait for the next change
    if ! read -r -u "$WATCH_FD" EVENT; then
        echo "ERROR: inotifywait stopped watching '$SOURCE_PATH'" >&2
        exit 1
    fi

    # collect further changes until there is a quiet second
    while read -r -t 1 -u "$WATCH_FD" EVENT; do
        :
    done

    sync_paths
done
