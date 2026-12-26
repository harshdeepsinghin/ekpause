#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="/Applications/EkPause.app"

"$ROOT/scripts/build-app.sh"

if pgrep -x EkPause >/dev/null 2>&1; then
    pkill -x EkPause || true
    sleep 1
fi

ditto "$ROOT/dist/EkPause.app" "$DEST"
open "$DEST"
echo "Installed and launched $DEST"
