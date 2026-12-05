#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FLUTTER_VERSION="3.22.2"
EXPECTED_SNAPSHOT_HASH="d20a1be77c3d3c41b2a5accaee1ce549"
EXPECTED_SNAPSHOT_FEATURES="product no-code_comments no-dwarf_stack_traces_mode \
no-lazy_dispatchers dedup_instructions no-tsan no-asserts arm linux \
no-compressed-pointers null-safety"

info() { printf '==> %s\n' "$*"; }
fail() { printf 'error: %s\n' "$*" >&2; exit 1; }

TOOLCHAIN_ROOT="${TESSERA_TOOLCHAIN_ROOT:-}"
if [ -z "$TOOLCHAIN_ROOT" ]; then
    if [ -x "$ROOT/sdk/bin/flutter" ] && [ -x "$ROOT/tools/gen_snapshot" ]; then
        TOOLCHAIN_ROOT="$ROOT"
    elif [ -x "$ROOT/../TesseraHome/sdk/bin/flutter" ] && [ -x "$ROOT/../TesseraHome/tools/gen_snapshot" ]; then
        TOOLCHAIN_ROOT="$ROOT/../TesseraHome"
    else
        fail "Flutter $FLUTTER_VERSION toolchain not found. Run ./scripts/setup.sh or set TESSERA_TOOLCHAIN_ROOT"
    fi
fi

FLUTTER="$TOOLCHAIN_ROOT/sdk/bin/flutter"
GEN_SNAPSHOT="$TOOLCHAIN_ROOT/tools/gen_snapshot"

DIST="$ROOT/dist"
ASSEMBLE_OUT="$ROOT/build/webos"
SNAPSHOT="$ROOT/build/webos-snapshot/libapp.so"

[ -x "$FLUTTER" ] || fail "Flutter SDK missing at $FLUTTER"
[ -x "$GEN_SNAPSHOT" ] || fail "gen_snapshot missing at $GEN_SNAPSHOT"

info "compiling kernel and assets"
(cd "$ROOT" && "$FLUTTER" assemble \
    -dTargetPlatform=android-arm \
    -dBuildMode=release \
    -dTreeShakeIcons=true \
    --output="$ASSEMBLE_OUT" \
    copy_assets)

BUILD_DIR="$(dirname "$(ls -t "$ROOT"/.dart_tool/flutter_build/*/.filecache 2>/dev/null | head -1)")"
DILL="$BUILD_DIR/app.dill"
ASSETS="$BUILD_DIR/flutter_assets"
[ -f "$DILL" ] || fail "no kernel at $DILL"
[ -d "$ASSETS" ] || fail "no assets at $ASSETS"

info "compiling armv7 snapshot"
mkdir -p "$(dirname "$SNAPSHOT")"
"$GEN_SNAPSHOT" \
    --deterministic \
    --snapshot_kind=app-aot-elf \
    --elf="$SNAPSHOT" \
    --strip \
    --no-sim-use-hardfp \
    --no-use-integer-division \
    "$DILL"

grep -aFq "$EXPECTED_SNAPSHOT_HASH$EXPECTED_SNAPSHOT_FEATURES" "$SNAPSHOT" || \
    fail "snapshot header mismatch"
info "    snapshot verified ($EXPECTED_SNAPSHOT_HASH)"

info "packaging dist/"
rm -rf "$DIST"
mkdir -p "$DIST/app/lib" "$DIST/app/data"
cp "$SNAPSHOT" "$DIST/app/lib/libapp.so"
cp -R "$ASSETS" "$DIST/app/data/flutter_assets"
cp "$ROOT/webos/appinfo.json" "$DIST/app/appinfo.json"

python3 - "$DIST/app/data/flutter_assets" <<'PY'
import json, os, sys
assets_dir = sys.argv[1]
unused_files = ('Phosphor-Thin.ttf', 'Phosphor-Light.ttf', 'Phosphor-Bold.ttf')
font_dir = os.path.join(assets_dir, 'packages', 'phosphor_flutter', 'lib', 'fonts')
for name in unused_files:
    p = os.path.join(font_dir, name)
    if os.path.exists(p):
        os.remove(p)
manifest_path = os.path.join(assets_dir, 'FontManifest.json')
if os.path.exists(manifest_path):
    entries = json.load(open(manifest_path))
    filtered = [
        e for e in entries
        if not any(f.get('asset', '').endswith(unused_files) for f in e.get('fonts', []))
    ]
    json.dump(filtered, open(manifest_path, 'w'))
PY

cat > "$DIST/app/local-conf.json" <<JSON
{
  "runtime_mode": "release",
  "flutter_framework_version": "latest"
}
JSON

cat > "$DIST/app/data/flutter_assets/version.json" <<JSON
{
  "app_name": "com.palm.app.settings",
  "version": "4.0.1",
  "package_name": "com.palm.app.settings",
  "build_number": "1.0.0-1.tesserasettings.1-r1",
  "flutter_framework_version": "$FLUTTER_VERSION",
  "runtime_mode": "release"
}
JSON

cp "$ROOT/webos/apply.sh" "$DIST/apply.sh"
cp "$ROOT/webos/QuickSettingsRedirect.qml" "$DIST/QuickSettingsRedirect.qml"
chmod +x "$DIST/apply.sh"

info "done: dist/ ($(du -sh "$DIST" | cut -f1))"
