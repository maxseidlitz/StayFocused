#!/bin/bash
# Lädt das festgelegte SwiftLint-Release nach .build/tools und gibt den Pfad aus.
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="0.65.1"

case "$(uname -s)-$(uname -m)" in
    Darwin-*)
        asset=portable_swiftlint.zip binary=swiftlint
        sha=c1e429b0599cf1b516f369a2d9ec04eaf0e436f3c12b637df8851fa52ff694d0 ;;
    Linux-x86_64)
        asset=swiftlint_linux_amd64.zip binary=swiftlint-static
        sha=caeed6f4a679c35539ffaf124f6c4ab4a8416917f7d8796279dc52b74026059d ;;
    *)
        echo "no pinned SwiftLint for this platform, set SWIFTLINT=/path/to/swiftlint" >&2
        exit 1 ;;
esac

dir=".build/tools/swiftlint-$VERSION-$(uname -s)"
if [ ! -x "$dir/$binary" ]; then
    mkdir -p "$dir"
    curl -sSfL -o "$dir/$asset" "https://github.com/realm/SwiftLint/releases/download/$VERSION/$asset"
    if command -v sha256sum >/dev/null; then sum=$(sha256sum "$dir/$asset"); else sum=$(shasum -a 256 "$dir/$asset"); fi
    if [ "${sum%% *}" != "$sha" ]; then
        echo "checksum mismatch for $asset" >&2
        exit 1
    fi
    unzip -q -o "$dir/$asset" "$binary" -d "$dir"
    rm "$dir/$asset"
fi
echo "$dir/$binary"
