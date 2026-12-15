#!/bin/bash

# usage: install.sh [-u] [package1] [package2] [...]
#
# This script will INSTALL the packages with the names <package1>, <package2>,
# etc. If "-u" is passed as argument, the packages will be UNINSTALLED instead.
# If no package names are given, all packages ("agents", "core", "utils") are used.
# Only files tracked by git are considered, so this must run in a git checkout.
#
# Every file is symlinked separately. A directory that contains a (git-tracked)
# file named ".dh-skel.link_dir" is symlinked as a whole instead, so files added,
# renamed or removed in it show up without reinstalling.

# robust bash scripting
set -o errexit
set -o nounset

# get absolute path of this script
DIR_SCRIPT=$(cd "$(dirname "$0")" && pwd)
DIR_TARGET="$HOME"
DIR_BACKUP="$DIR_TARGET"/.dh-skel.install.bak.$(date '+%Y%m%d-%H%M%S')

# make sure that we are in a git checkout
if ! git -C "$DIR_SCRIPT" rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    echo "ERROR: '$DIR_SCRIPT' is not a git checkout (or git is not installed)"
    exit 1
fi

# check for packages, and if installation (default) or uninstallation (-u) 
MODE="INSTALL"
PACKAGES=""
for ARGV in "$@"; do
    if [ "$ARGV" == "-u" ]; then
        MODE="UNINSTALL"
    else
        PACKAGES="$PACKAGES $ARGV"
    fi
done

# if no packages were specified, use all packages
if [ "$PACKAGES" == "" ]; then
    PACKAGES=" agents core utils"
fi

# show actions and ask for user confirmation
read -r -p "Continue to $MODE the following package(s):$PACKAGES? [Y/n] " response
response=${response,,}
if [ "$response" != "" ] && [ "$response" != "y" ] && [ "$response" != "ye" ] && [ "$response" != "yes" ]; then
    exit 1
fi

# a directory containing a file with this name is linked as a whole
LINK_DIR_MARKER=".dh-skel.link_dir"

# install or uninstall (depending on MODE) the symlink TARGET -> SOURCE; on
# install, whatever is in the way (file, directory or other symlink) is moved to BACKUP
handle_link() {
    local SOURCE="$1" TARGET="$2" BACKUP="$3"

    if [ "$MODE" == "INSTALL" ]; then
        mkdir -p "$(dirname "$TARGET")"

        # if target already is installed, there is nothing to do
        if [ -h "$TARGET" ] && [ "$(readlink "$TARGET")" == "$SOURCE" ]; then
            echo "[UNCHANGED] -- $TARGET"
            return
        fi

        # a parent dir of the target still links into the source (e.g. a stale link dir),
        # so the target is the source file itself: never move it
        if [ ! -h "$TARGET" ] && [ "$TARGET" -ef "$SOURCE" ]; then
            echo "[ CONFLICT] -- $TARGET (a parent directory links into the repo, move it away and rerun)"
            return
        fi

        # if the target exists or if it is a symlink, we need to back it up
        if [ -e "$TARGET" ] || [ -h "$TARGET" ]; then
            mkdir -p "$(dirname "$BACKUP")"
            mv --backup "$TARGET" "$BACKUP"
        fi

        # now we can create our symlink
        ln -s "$SOURCE" "$TARGET"
        echo "[INSTALLED] -- $TARGET"
    else
        # only remove target if it is a correctly installed symlink, otherwise do nothing
        if [ -h "$TARGET" ] && [ "$(readlink "$TARGET")" == "$SOURCE" ]; then
            rm "$TARGET"
            echo "[ REMOVED ] -- $TARGET"
        else
            echo "[UNCHANGED] -- $TARGET"
        fi
    fi
}

# check whether the (package-relative) path $1 lies strictly inside one of LINK_DIRS
in_link_dir() {
    local DIR
    for DIR in "${LINK_DIRS[@]}"; do
        if [[ "$1" == "$DIR"/* ]]; then
            return 0
        fi
    done
    return 1
}

# loop over all source packages
for PACKAGE in $PACKAGES; do
    if [ ! -d "$DIR_SCRIPT"/"$PACKAGE" ]; then
        echo "ERROR: package dir '$DIR_SCRIPT/$PACKAGE' does not exist"
        exit 1
    fi

    # normalize the path (e.g. "core/" or "./core" -> "core"), so symlink targets are
    # always written the same way and later runs recognize them
    DIR_SOURCE=$(cd "$DIR_SCRIPT"/"$PACKAGE" && pwd)

    # read all git-tracked files (NUL-separated to support spaces in filenames;
    # fed via process substitution, not a pipe, so the loop doesn't run in a subshell)
    FILES=()
    while IFS= read -r -d '' FILE; do
        FILES+=("$FILE")
    done < <(git -C "$DIR_SOURCE" ls-files -z)

    # collect the directories that are linked as a whole
    LINK_DIRS=()
    for FILE in "${FILES[@]}"; do
        if [ "$(basename "$FILE")" == "$LINK_DIR_MARKER" ]; then
            DIR=$(dirname "$FILE")
            if [ "$DIR" == "." ]; then
                echo "WARNING: ignoring '$LINK_DIR_MARKER' at top level of package '$PACKAGE'"
                continue
            fi
            LINK_DIRS+=("$DIR")
        fi
    done

    # link the directories
    for DIR in "${LINK_DIRS[@]}"; do
        # a marker inside an already linked directory is covered by the outer link
        # (linking it again would go through the outer link and hit the source itself)
        if in_link_dir "$DIR"; then
            continue
        fi

        # skip symlinks and directories that were deleted locally
        if [ ! -d "$DIR_SOURCE"/"$DIR" ] || [ -h "$DIR_SOURCE"/"$DIR" ]; then
            continue
        fi

        handle_link "$DIR_SOURCE"/"$DIR" "$DIR_TARGET"/"$DIR" "$DIR_BACKUP"/"$DIR"
    done

    # link all other files
    for FILE in "${FILES[@]}"; do
        # files inside directories linked as a whole are already covered
        if in_link_dir "$FILE"; then
            continue
        fi

        # skip symlinks and tracked files that were deleted locally
        if [ ! -f "$DIR_SOURCE"/"$FILE" ] || [ -h "$DIR_SOURCE"/"$FILE" ]; then
            continue
        fi

        handle_link "$DIR_SOURCE"/"$FILE" "$DIR_TARGET"/"$FILE" "$DIR_BACKUP"/"$FILE"
    done
done
