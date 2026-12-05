#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FLUTTER_VERSION="3.22.2"
FLUTTER="$ROOT/sdk/bin/flutter"
TIZEN_ENGINE_REV="0d9ed7b"
case "$(uname -s)" in
    Darwin) GEN_SNAPSHOT_ZIP="tizen-arm-release_darwin-x64.zip" ;;
    Linux)  GEN_SNAPSHOT_ZIP="tizen-arm-release_linux-x64.zip" ;;
    *)
        printf 'error: unsupported host OS: %s (expected Darwin or Linux)\n' "$(uname -s)" >&2
        exit 1
        ;;
esac
GEN_SNAPSHOT_URL="https://github.com/flutter-tizen/engine/releases/download/$TIZEN_ENGINE_REV/$GEN_SNAPSHOT_ZIP"
GEN_SNAPSHOT="$ROOT/tools/gen_snapshot"

info() { printf '==> %s\n' "$*"; }

if [ ! -x "$FLUTTER" ]; then
    info "cloning Flutter $FLUTTER_VERSION into sdk/"
    git clone --depth 1 --branch "$FLUTTER_VERSION" \
        https://github.com/flutter/flutter.git "$ROOT/sdk"
fi

"$FLUTTER" config --no-analytics >/dev/null
"$FLUTTER" precache --android --no-ios --no-web \
    --no-macos --no-linux --no-windows --no-fuchsia

if [ ! -x "$GEN_SNAPSHOT" ]; then
    info "downloading gen_snapshot for armv7/linux"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL -o "$tmp/engine.zip" "$GEN_SNAPSHOT_URL"
    unzip -q -o "$tmp/engine.zip" gen_snapshot -d "$tmp"
    mkdir -p "$(dirname "$GEN_SNAPSHOT")"
    mv "$tmp/gen_snapshot" "$GEN_SNAPSHOT"
    chmod +x "$GEN_SNAPSHOT"
fi

info "pub get"
(cd "$ROOT" && "$FLUTTER" pub get)
info "done. Next: ./scripts/build.sh"
