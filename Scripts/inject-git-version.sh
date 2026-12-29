#!/bin/sh
set -e

# Fleet conditional version stamper (only writes when changed so incremental
# CodeSign seals remain valid). See fleet-docs/docs/app-versioning.md.
PLIST="${BUILT_PRODUCTS_DIR}/${INFOPLIST_PATH}"
if [ -z "${PLIST}" ] || [ ! -f "${PLIST}" ]; then
    echo "inject-git-version: Info.plist not found at '${PLIST}'" >&2
    exit 0
fi

REPO_ROOT="${SRCROOT}/.."
if ! git -C "${REPO_ROOT}" rev-parse --git-dir >/dev/null 2>&1; then
    REPO_ROOT="${SRCROOT}"
fi

DATE=$(git -C "${REPO_ROOT}" log -1 --format=%cs 2>/dev/null || true)
if [ -n "$DATE" ]; then
    DAY=$(echo "$DATE" | tr -d '-')
    NN=$(git -C "${REPO_ROOT}" log --format=%cs HEAD | grep -c "^${DATE}$" || true)
    if [ -z "$NN" ] || [ "$NN" -lt 1 ]; then NN=1; fi
    COMMIT=$(git -C "${REPO_ROOT}" rev-parse --short HEAD)
else
    DATE=$(date -u +%Y-%m-%d)
    DAY=$(date -u +%Y%m%d)
    NN=1
    COMMIT="unknown"
fi

VERSION=$(echo "$DATE" | awk -F- '{printf "%d.%d.%d", $1, $2, $3}')
BUILD=$(printf "%s%02d" "$DAY" "$NN")

setkey() {
    CUR=$(/usr/libexec/PlistBuddy -c "Print :$1" "$PLIST" 2>/dev/null || echo "")
    [ "$CUR" = "$3" ] && return 0
    /usr/libexec/PlistBuddy -c "Set :$1 $3" "$PLIST" 2>/dev/null \
        || /usr/libexec/PlistBuddy -c "Add :$1 $2 $3" "$PLIST"
    echo "inject-git-version: updated $1 -> $3"
}

setkey CFBundleShortVersionString string "$VERSION"
setkey CFBundleVersion string "$BUILD"
setkey GitCommit string "$COMMIT"
