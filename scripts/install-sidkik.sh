#!/bin/bash
#
# Installs the sidkik build of Tilt to ~/.local/bin/tilt.
#
# Usage: install-sidkik.sh [tag]   (default: the latest release)

set -euo pipefail

RELEASES="https://github.com/cchatfield/tilt/releases"
DEST="$HOME/.local/bin"

TAG="${1:-$(basename "$(curl -fsSL -o /dev/null -w '%{url_effective}' "$RELEASES/latest")")}"

case "$(uname -s)" in
    Darwin) OS=mac;;
    Linux)  OS=linux;;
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
grep " $ARCHIVE\$" checksums.txt | shasum -a 256 -c -

tar -xzf "$ARCHIVE" tilt
mkdir -p "$DEST"
mv tilt "$DEST/tilt"
"$DEST/tilt" version

if [[ "$(command -v tilt)" != "$DEST/tilt" ]]; then
    echo "Warning: another tilt comes first on your PATH: $(command -v tilt)"
fi
