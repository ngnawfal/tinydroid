#!/bin/bash
# privapp.sh <image-dir> <apk-or-split-dir> [...]
# Install privileged system APKs (e.g., GmsCore / microG, GoogleServicesFramework, Phonesky)
# into <image-dir>/system/priv-app/<Name>/<Name>.apk (or split folder with base.apk).
set -e
if [ "$#" -lt 2 ]; then
    echo "Usage: $0 <image-dir> <apk-or-dir> [...]"
    echo "Example: $0 ~/tny-image GmsCore.apk GoogleServicesFramework.apk Phonesky.apk"
    exit 1
fi
IMG="$1"; shift
[ -d "$IMG/system" ] || { echo "error: $IMG/system does not exist"; exit 1; }
DEST="$IMG/system/priv-app"
mkdir -p "$DEST"

for SRC in "$@"; do
    [ -e "$SRC" ] || { echo "error: missing $SRC"; exit 1; }
    BASE=$(basename "$SRC")
    NAME="${BASE%.apk}"
    TARGET="$DEST/$NAME"
    rm -rf "$TARGET"
    mkdir -p "$TARGET"
    if [ -d "$SRC" ]; then
        cp -a "$SRC"/. "$TARGET"/
        chmod -R a+rX "$TARGET"
        echo "installed split priv-app -> $TARGET"
    else
        cp "$SRC" "$TARGET/$NAME.apk"
        chmod 0644 "$TARGET/$NAME.apk"
        echo "installed priv-app -> $TARGET/$NAME.apk"
    fi
done
echo "Done. Contents of $DEST:"
find "$DEST" -maxdepth 2 -name "*.apk" | sort
