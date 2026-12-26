#!/bin/bash
#
# Installs the sidkik build of Tilt to ~/.local/bin/tilt.
#
# Usage: install-sidkik.sh [tag]   (default: the latest release)

set -euo pipefail

RELEASES="https://github.com/cchatfield/tilt/releases"
DEST="$HOME/.local/bin"

TAG="${1:-}"
if [[ -z "$TAG" ]]; then
    LATEST=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$RELEASES/latest")
    TAG=$(basename "$LATEST")
fi

case "$(uname -s)" in
    Darwin) OS=mac;   SHA256=(shasum -a 256);;
    Linux)  OS=linux; SHA256=(sha256sum);;
    *)      echo "Unsupported platform: $(uname -s)"; exit 1;;
esac
ARCH=$(uname -m)
if [[ "$ARCH" == "aarch64" ]]; then
    ARCH=arm64
fi

ARCHIVE="tilt.${TAG#v}.$OS.$ARCH.tar.gz"
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
cd "$DIR"

curl -fsSLO "$RELEASES/download/$TAG/$ARCHIVE"
curl -fsSLO "$RELEASES/download/$TAG/checksums.txt"
grep " $ARCHIVE\$" checksums.txt | "${SHA256[@]}" -c -

tar -xzf "$ARCHIVE" tilt
mkdir -p "$DEST"
mv tilt "$DEST/tilt"
"$DEST/tilt" version

FOUND=$(command -v tilt || true)
if [[ -z "$FOUND" ]]; then
    echo "Warning: add $DEST to your PATH"
elif [[ "$FOUND" != "$DEST/tilt" ]]; then
    echo "Warning: another tilt comes first on your PATH: $FOUND"
fi
