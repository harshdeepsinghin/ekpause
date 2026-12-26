#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NO_LAUNCH=0

for arg in "$@"; do
    case "$arg" in
        --no-launch)
            NO_LAUNCH=1
            ;;
        --help|-h)
            cat <<'USAGE'
Usage: ./scripts/install.sh [--no-launch]

Builds EkPause from source and installs EkPause.app. By default it installs
to /Applications, or to ~/Applications when /Applications is not writable and
no existing copy is found.

Environment:
  INSTALL_DIR   Install into this directory instead of auto-selecting.

Options:
  --no-launch   Install without opening the app.
  --help        Show this help.
USAGE
            exit 0
            ;;
        *)
            echo "Unknown option: $arg (try --help)" >&2
            exit 2
            ;;
    esac
done

MACOS_MAJOR="$(sw_vers -productVersion | cut -d. -f1)"
if [[ "$MACOS_MAJOR" -lt 13 ]]; then
    echo "EkPause requires macOS 13 Ventura or later (found $(sw_vers -productVersion))." >&2
    exit 1
fi

if ! xcode-select -p >/dev/null 2>&1; then
    echo "Xcode Command Line Tools are required. Run: xcode-select --install" >&2
    echo "Then run this install command again." >&2
    exit 1
fi

EXPLICIT_DIR="${INSTALL_DIR:-}"
DEST_DIR=""
STALE_COPY=""

if [[ -n "$EXPLICIT_DIR" ]]; then
    DEST_DIR="$EXPLICIT_DIR"
else
    APP_SYSTEM="/Applications"
    APP_HOME="$HOME/Applications"
    if [[ -d "$APP_SYSTEM/EkPause.app" && -d "$APP_HOME/EkPause.app" ]]; then
        DEST_DIR="$APP_SYSTEM"
        STALE_COPY="$APP_HOME/EkPause.app"
    elif [[ -d "$APP_SYSTEM/EkPause.app" ]]; then
        DEST_DIR="$APP_SYSTEM"
    elif [[ -d "$APP_HOME/EkPause.app" ]]; then
        DEST_DIR="$APP_HOME"
    elif [[ -w "$APP_SYSTEM" ]]; then
        DEST_DIR="$APP_SYSTEM"
    else
        DEST_DIR="$APP_HOME"
    fi
fi

mkdir -p "$DEST_DIR"
DEST="$DEST_DIR/EkPause.app"

"$ROOT/scripts/build-app.sh"

if pgrep -x EkPause >/dev/null 2>&1; then
    echo "Quitting running EkPause…"
    pkill -TERM -x EkPause || true
    for _ in {1..20}; do
        pgrep -x EkPause >/dev/null 2>&1 || break
        sleep 0.1
    done
    if pgrep -x EkPause >/dev/null 2>&1; then
        pkill -9 -x EkPause || true
    fi
fi

ditto "$ROOT/dist/EkPause.app" "$DEST"

if [[ -n "$STALE_COPY" && "$STALE_COPY" == "$HOME/Applications/EkPause.app" && -d "$STALE_COPY" ]]; then
    rm -rf -- "$STALE_COPY"
    echo "Removed old copy at $STALE_COPY"
fi

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$DEST/Contents/Info.plist")"
echo "Installed EkPause ${VERSION} to $DEST"

if [[ "$NO_LAUNCH" -eq 0 ]]; then
    open "$DEST"
fi

echo "You can delete the cloned ekpause folder after installing."
