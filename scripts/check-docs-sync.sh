#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Support/Info.plist)"
CMD="git clone --depth 1 --branch v${VERSION} https://github.com/harshdeepsinghin/ekpause.git && cd ekpause && ./scripts/install.sh"

grep -Fq "$CMD" README.md || {
    echo "README install command is missing or not pinned to v${VERSION}" >&2
    exit 1
}

ESCAPED="${${CMD//&/&amp;}//</&lt;}"
grep -Fq "$ESCAPED" site/index.html || {
    echo "site/index.html install command is missing or not pinned to v${VERSION}" >&2
    exit 1
}

echo "Docs install command matches EkPause v${VERSION}."
