#!/bin/sh
set -eu

REPO="${TESSERA_SETTINGS_REPO:-TesseraShell/TesseraSettings}"
SYSROOT="${TESSERA_SYSROOT:-}"

INSTALL_DIR="$SYSROOT/media/developer/tessera_settings"
STAGING_DIR=""

HOME_APP="$SYSROOT/usr/palm/applications/com.webos.app.home"
HOME_TGT_LIB="$HOME_APP/lib/libapp.so"
SETTINGS_TGT_APP="$SYSROOT/usr/palm/applications/com.palm.app.settings"
STOCK_QS_QML="$SYSROOT/usr/lib/qt5/qml/QuickSettings/QuickSettings.qml"
LUNA_SEND_BIN="$SYSROOT/usr/bin/luna-send"
LUNA_HUB_SOCK="$SYSROOT/var/run/luna-service2/com.palm.hub"

EXPECTED_FLUTTER_VERSION="3.22.2"
EXPECTED_SNAPSHOT_HASH="d20a1be77c3d3c41b2a5accaee1ce549"
EXPECTED_SNAPSHOT_FEATURES="product no-code_comments no-dwarf_stack_traces_mode \
no-lazy_dispatchers dedup_instructions no-tsan no-asserts arm linux \
no-compressed-pointers null-safety"
MIN_FREE_KB=32768

ACTION="install"
VERSION="latest"
LOCAL_BUNDLE=""
LOCAL_CHECKSUM=""

info() { printf '[tessera-settings] %s\n' "$*"; }
warn() { printf '[tessera-settings] warning: %s\n' "$*" >&2; }
refuse() {
    code="$1"
    shift
    printf '[tessera-settings] REFUSED (%s): %s\n' "$code" "$*" >&2
    printf '[tessera-settings] No system changes were made.\n' >&2
    exit 1
}

cleanup() {
    if [ -n "$STAGING_DIR" ] && [ -d "$STAGING_DIR" ]; then
        rm -rf "$STAGING_DIR"
    fi
}
trap cleanup EXIT INT TERM

usage() {
    cat <<'EOF'
Usage: install.sh [options]

Options:
  --check             Verify compatibility and exit without modifying the TV
  --version <tag>     Install a specific release tag (default: latest)
  --bundle <path>     Install from a local tessera-settings-webos25-*.tar.gz archive
  --checksum <path>   SHA256SUMS file matching --bundle
  --revert            Revert bind mounts and QuickSettings redirect back to stock
  --uninstall         Revert and delete /media/developer/tessera_settings
  --status            Show active mounts
  --help              Print this help text
EOF
}

parse_args() {
    while [ "$#" -gt 0 ]; do
        case "$1" in
        --check|--dry-run) ACTION="check" ;;
        --revert) ACTION="revert" ;;
        --uninstall) ACTION="uninstall" ;;
        --status) ACTION="status" ;;
        --version)
            [ "$#" -ge 2 ] || refuse E_ARGS "--version requires a value"
            VERSION="$2"
            shift
            ;;
        --bundle)
            [ "$#" -ge 2 ] || refuse E_ARGS "--bundle requires a file path"
            LOCAL_BUNDLE="$2"
            shift
            ;;
        --checksum)
            [ "$#" -ge 2 ] || refuse E_ARGS "--checksum requires a file path"
            LOCAL_CHECKSUM="$2"
            shift
            ;;
        --help|-h)
            usage
            exit 0
            ;;
        *)
            refuse E_ARGS "unknown option: $1"
            ;;
        esac
        shift
    done
}

verify_arm32_elf() {
    file="$1"
    require_softfp="${2:-}"
    [ -f "$file" ] || return 1
    set -- $(dd if="$file" bs=1 count=40 2>/dev/null | od -An -tu1)
    [ "$#" -ge 40 ] || return 1
    [ "$1" = "127" ] && [ "$2" = "69" ] && [ "$3" = "76" ] && [ "$4" = "70" ] || return 1
    [ "$5" = "1" ] && [ "$6" = "1" ] || return 1
    shift 18
    [ "$1" = "40" ] && [ "$2" = "0" ] || return 1
    if [ "$require_softfp" = "softfp" ]; then
        shift 18
        b37="$2"
        [ $(( (b37 / 2) % 2 )) -eq 1 ] || return 1
    fi
    return 0
}

verify_snapshot_header() {
    file="$1"
    LC_ALL=C grep -qF "$EXPECTED_SNAPSHOT_HASH$EXPECTED_SNAPSHOT_FEATURES" "$file"
}

compute_sha256() {
    file="$1"
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$file" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$file" | awk '{print $1}'
    elif command -v openssl >/dev/null 2>&1; then
        openssl dgst -sha256 "$file" | sed 's/^.*= //'
    else
        return 1
    fi
}

download_file() {
    url="$1"
    dest="$2"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL -o "$dest" "$url"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$dest" "$url"
    else
        return 1
    fi
}

check_webos25_release() {
    starfish="$SYSROOT/etc/starfish-release"
    osrel="$SYSROOT/etc/os-release"
    release_text=""

    [ -f "$starfish" ] && release_text=$(cat "$starfish" 2>/dev/null || true)
    [ -f "$osrel" ] && release_text="$release_text
$(cat "$osrel" 2>/dev/null || true)"

    [ -n "$release_text" ] ||
        refuse E_UNSUPPORTED_WEBOS "neither /etc/starfish-release nor /etc/os-release exists"

    if ! printf '%s\n' "$release_text" | grep -qiE '(starfish|webos)'; then
        refuse E_UNSUPPORTED_WEBOS "this host does not appear to be LG webOS"
    fi

    if ! printf '%s\n' "$release_text" | grep -qE '(webOS TV 10\.|VERSION_ID="?10\.|release 10\.)'; then
        detected=$(printf '%s\n' "$release_text" | grep -E '^(PRETTY_NAME=|VERSION_ID=|webOS|Starfish)' | tr '\n' ' ')
        refuse E_UNSUPPORTED_WEBOS "only LG webOS 25 (webOS TV 10.x) is supported; detected: ${detected:-unknown}"
    fi
}

check_required_tools() {
    for tool in luna-send mount umount systemctl pkill pgrep tar gzip dd od sed grep awk readlink df; do
        command -v "$tool" >/dev/null 2>&1 ||
            refuse E_MISSING_TOOL "required command '$tool' is not installed"
    done

    if [ -z "$LOCAL_BUNDLE" ]; then
        if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
            refuse E_MISSING_TOOL "neither curl nor wget is available to download release files"
        fi
    fi

    if ! command -v sha256sum >/dev/null 2>&1 && ! command -v openssl >/dev/null 2>&1; then
        refuse E_MISSING_TOOL "neither sha256sum nor openssl is available to verify release checksums"
    fi
}

preflight_checks() {
    info "Running webOS 25 safety preflight checks"

    uid=$(id -u)
    [ "$uid" = "0" ] || refuse E_NOT_ROOT "installer must run as root (current uid=$uid)"

    os=$(uname -s)
    [ "$os" = "Linux" ] || refuse E_UNSUPPORTED_OS "expected Linux, got '$os'"

    check_webos25_release
    check_required_tools

    [ -f "$LUNA_SEND_BIN" ] || refuse E_UNSUPPORTED_ARCH "missing $LUNA_SEND_BIN"
    verify_arm32_elf "$LUNA_SEND_BIN" ||
        refuse E_UNSUPPORTED_ARCH "$LUNA_SEND_BIN is not a 32-bit ARM little-endian ELF binary"

    if [ -z "$SYSROOT" ] && [ -e /proc/self/ns/mnt ] && [ -e /proc/1/ns/mnt ]; then
        if [ "$(readlink /proc/self/ns/mnt)" != "$(readlink /proc/1/ns/mnt)" ]; then
            command -v nsenter >/dev/null 2>&1 ||
                refuse E_MOUNT_NS "private mount namespace detected and nsenter is unavailable"
        fi
    fi

    dev_dir="$SYSROOT/media/developer"
    [ -d "$dev_dir" ] || refuse E_STORAGE_NOT_WRITABLE "missing writable storage directory $dev_dir"
    [ -w "$dev_dir" ] || refuse E_STORAGE_NOT_WRITABLE "$dev_dir is not writable"

    avail_kb=$(df -k "$dev_dir" 2>/dev/null | awk 'END {print $(NF-2)}')
    case "$avail_kb" in
    ''|*[!0-9]*) refuse E_LOW_DISK_SPACE "unable to determine free space on $dev_dir" ;;
    esac
    [ "$avail_kb" -ge "$MIN_FREE_KB" ] ||
        refuse E_LOW_DISK_SPACE "need at least ${MIN_FREE_KB}KB free on $dev_dir (available: ${avail_kb}KB)"

    flutter_rt="$SYSROOT/usr/lib/flutter/$EXPECTED_FLUTTER_VERSION/release"
    [ -d "$flutter_rt" ] ||
        refuse E_FLUTTER_VERSION "missing Flutter $EXPECTED_FLUTTER_VERSION runtime at $flutter_rt"

    [ -d "$SETTINGS_TGT_APP" ] || refuse E_MISSING_STOCK_TARGET "missing stock $SETTINGS_TGT_APP"
    [ -f "$STOCK_QS_QML" ] || refuse E_MISSING_STOCK_TARGET "missing stock $STOCK_QS_QML"
    for so in libwebos_plugin_interface.so libwebos_logger.so libplover_platform_webos_plugin.so; do
        [ -f "$HOME_APP/lib/$so" ] ||
            refuse E_MISSING_STOCK_TARGET "missing required Flutter webOS plugin $HOME_APP/lib/$so"
    done

    [ -f "$HOME_TGT_LIB" ] || refuse E_MISSING_STOCK_TARGET "missing $HOME_TGT_LIB for ABI verification"
    verify_arm32_elf "$HOME_TGT_LIB" softfp ||
        refuse E_SNAPSHOT_ABI_MISMATCH "TV $HOME_TGT_LIB is not a 32-bit ARM soft-float ELF"
    verify_snapshot_header "$HOME_TGT_LIB" ||
        refuse E_SNAPSHOT_ABI_MISMATCH "TV Dart VM snapshot header does not match supported webOS 25 Flutter $EXPECTED_FLUTTER_VERSION ABI"

    [ -e "$LUNA_HUB_SOCK" ] ||
        refuse E_LUNA_UNAVAILABLE "Luna hub socket missing at $LUNA_HUB_SOCK"
    if ! luna-send -n 1 luna://com.webos.applicationManager/getAppInfo \
        '{"id":"com.palm.app.settings"}' </dev/null 2>/dev/null | grep -q '"returnValue":true'; then
        refuse E_LUNA_UNAVAILABLE "applicationManager did not respond cleanly on Luna bus"
    fi

    info "All preflight safety checks passed"
}

resolve_release_urls() {
    if [ "$VERSION" = "latest" ]; then
        api_url="https://api.github.com/repos/$REPO/releases/latest"
        meta_file="$STAGING_DIR/release.json"
        download_file "$api_url" "$meta_file" ||
            refuse E_DOWNLOAD_FAILED "failed to query latest release from $api_url"
        tag=$(sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$meta_file" | head -n 1)
        [ -n "$tag" ] || refuse E_DOWNLOAD_FAILED "could not determine latest release tag from $api_url"
        VERSION="$tag"
    fi
    BUNDLE_NAME="tessera-settings-webos25-${VERSION}.tar.gz"
    BASE_URL="https://github.com/$REPO/releases/download/$VERSION"
    BUNDLE_URL="$BASE_URL/$BUNDLE_NAME"
    CHECKSUM_URL="$BASE_URL/SHA256SUMS"
}

fetch_and_verify_bundle() {
    STAGING_DIR="$SYSROOT/tmp/tessera-settings-install.$$"
    mkdir -p "$STAGING_DIR"

    if [ -n "$LOCAL_BUNDLE" ]; then
        [ -f "$LOCAL_BUNDLE" ] || refuse E_BUNDLE_INVALID "bundle not found: $LOCAL_BUNDLE"
        BUNDLE_FILE="$LOCAL_BUNDLE"
        BUNDLE_NAME=$(basename "$LOCAL_BUNDLE")
        if [ -n "$LOCAL_CHECKSUM" ]; then
            [ -f "$LOCAL_CHECKSUM" ] || refuse E_CHECKSUM_MISMATCH "checksum file not found: $LOCAL_CHECKSUM"
            CHECKSUM_FILE="$LOCAL_CHECKSUM"
        elif [ -f "$(dirname "$LOCAL_BUNDLE")/SHA256SUMS" ]; then
            CHECKSUM_FILE="$(dirname "$LOCAL_BUNDLE")/SHA256SUMS"
        else
            CHECKSUM_FILE=""
        fi
    else
        resolve_release_urls
        BUNDLE_FILE="$STAGING_DIR/$BUNDLE_NAME"
        CHECKSUM_FILE="$STAGING_DIR/SHA256SUMS"
        info "Downloading $BUNDLE_NAME ($VERSION)"
        download_file "$BUNDLE_URL" "$BUNDLE_FILE" ||
            refuse E_DOWNLOAD_FAILED "failed to download $BUNDLE_URL"
        download_file "$CHECKSUM_URL" "$CHECKSUM_FILE" ||
            refuse E_DOWNLOAD_FAILED "failed to download $CHECKSUM_URL"
    fi

    if [ -n "$CHECKSUM_FILE" ]; then
        expected_sum=$(awk -v f="$BUNDLE_NAME" '$2 == f || $2 == ("*" f) {print $1; exit}' "$CHECKSUM_FILE")
        [ -n "$expected_sum" ] ||
            refuse E_CHECKSUM_MISMATCH "no SHA256 entry for $BUNDLE_NAME in $CHECKSUM_FILE"
        actual_sum=$(compute_sha256 "$BUNDLE_FILE") ||
            refuse E_MISSING_TOOL "failed to compute SHA256 for $BUNDLE_FILE"
        [ "$actual_sum" = "$expected_sum" ] ||
            refuse E_CHECKSUM_MISMATCH "SHA256 mismatch for $BUNDLE_NAME (expected $expected_sum, got $actual_sum)"
        info "SHA256 verified ($actual_sum)"
    elif [ -z "$LOCAL_BUNDLE" ]; then
        refuse E_CHECKSUM_MISMATCH "checksum verification is mandatory for remote downloads"
    else
        warn "No SHA256SUMS provided for local bundle; skipping archive checksum"
    fi

    EXTRACT_DIR="$STAGING_DIR/extracted"
    mkdir -p "$EXTRACT_DIR"
    tar -xzf "$BUNDLE_FILE" -C "$EXTRACT_DIR" ||
        refuse E_BUNDLE_INVALID "failed to extract $BUNDLE_FILE"

    [ -f "$EXTRACT_DIR/apply.sh" ] ||
        refuse E_BUNDLE_INVALID "bundle is missing apply.sh"
    [ -f "$EXTRACT_DIR/app/lib/libapp.so" ] ||
        refuse E_BUNDLE_INVALID "bundle is missing app/lib/libapp.so"
    [ -f "$EXTRACT_DIR/app/data/flutter_assets/version.json" ] ||
        refuse E_BUNDLE_INVALID "bundle is missing app/data/flutter_assets/version.json"
    [ -f "$EXTRACT_DIR/QuickSettingsRedirect.qml" ] ||
        refuse E_BUNDLE_INVALID "bundle is missing QuickSettingsRedirect.qml"
    verify_arm32_elf "$EXTRACT_DIR/app/lib/libapp.so" softfp ||
        refuse E_BUNDLE_INVALID "bundle app/lib/libapp.so is not a 32-bit ARM soft-float ELF"
    verify_snapshot_header "$EXTRACT_DIR/app/lib/libapp.so" ||
        refuse E_BUNDLE_INVALID "bundle app/lib/libapp.so snapshot header mismatch"

    info "Bundle binary and snapshot verification passed"
}

install_payload() {
    new_dir="$SYSROOT/media/developer/tessera_settings.new.$$"
    prev_dir="$SYSROOT/media/developer/tessera_settings.prev.$$"

    if [ -f "$INSTALL_DIR/apply.sh" ]; then
        info "Reverting existing TesseraSettings mounts before upgrade"
        sh "$INSTALL_DIR/apply.sh" --revert
    fi

    rm -rf "$new_dir" "$prev_dir"
    mkdir -p "$new_dir"
    cp -R "$EXTRACT_DIR/." "$new_dir/"
    chmod 755 "$new_dir/apply.sh"

    [ -d "$INSTALL_DIR" ] && mv "$INSTALL_DIR" "$prev_dir"
    mv "$new_dir" "$INSTALL_DIR"

    if ! sh "$INSTALL_DIR/apply.sh"; then
        warn "Activation failed; restoring previous state"
        sh "$INSTALL_DIR/apply.sh" --revert || true
        rm -rf "$INSTALL_DIR"
        [ -d "$prev_dir" ] && mv "$prev_dir" "$INSTALL_DIR"
        exit 1
    fi

    rm -rf "$prev_dir"
    sh "$INSTALL_DIR/apply.sh" --status
    info "Done. Revert anytime with: sh /media/developer/tessera_settings/apply.sh --revert"
}

main() {
    parse_args "$@"

    case "$ACTION" in
    status)
        if [ -f "$INSTALL_DIR/apply.sh" ]; then
            sh "$INSTALL_DIR/apply.sh" --status
        else
            info "TesseraSettings is not installed ($INSTALL_DIR missing)"
        fi
        exit 0
        ;;
    revert)
        [ -f "$INSTALL_DIR/apply.sh" ] || refuse E_NOT_INSTALLED "TesseraSettings is not installed at $INSTALL_DIR"
        sh "$INSTALL_DIR/apply.sh" --revert
        exit 0
        ;;
    uninstall)
        [ -f "$INSTALL_DIR/apply.sh" ] && sh "$INSTALL_DIR/apply.sh" --revert
        rm -rf "$INSTALL_DIR"
        info "TesseraSettings uninstalled"
        exit 0
        ;;
    check)
        preflight_checks
        [ -n "$LOCAL_BUNDLE" ] && fetch_and_verify_bundle
        info "Check complete. This TV is compatible with TesseraSettings for webOS 25."
        exit 0
        ;;
    install)
        preflight_checks
        fetch_and_verify_bundle
        install_payload
        ;;
    esac
}

main "$@"
