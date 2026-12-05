#!/bin/sh
set -e

SRC="/media/developer/tessera_settings"
SRC_APP="$SRC/app"
SRC_QS_QML="$SRC/QuickSettingsRedirect.qml"
TGT_APP="/usr/palm/applications/com.palm.app.settings"
HOME_LIB="/usr/palm/applications/com.webos.app.home/lib"

STOCK_QS_URL="file:///usr/lib/qt5/qml/QuickSettings/QuickSettings.qml"
CUSTOM_QS_URL="file://$SRC_QS_QML"

fail() { echo "error: $*" >&2; exit 1; }

if [ -z "${APPLY_IN_INIT_NS:-}" ] &&
   [ "$(readlink /proc/self/ns/mnt)" != "$(readlink /proc/1/ns/mnt)" ]; then
    command -v nsenter >/dev/null 2>&1 ||
        fail "private mount namespace and nsenter missing"
    APPLY_IN_INIT_NS=1 export APPLY_IN_INIT_NS
    exec nsenter --mount=/proc/1/ns/mnt "$0" "$@"
fi

is_mounted() { grep -q " $1 " /proc/mounts; }

unmount_settings() {
    n=0
    while is_mounted "$TGT_APP"; do
        n=$((n + 1))
        [ $n -gt 8 ] && fail "$TGT_APP still mounted after $n attempts"
        umount "$TGT_APP" 2>/dev/null && continue
        umount -l "$TGT_APP" || fail "cannot unmount $TGT_APP"
    done
}

set_keep_alive() {
    mode="$1"
    cur=$(luna-send -n 1 luna://com.webos.service.config/getConfigs \
        '{"configNames":["com.webos.applicationManager.keepAliveApps"]}' </dev/null 2>/dev/null || true)
    [ -n "$cur" ] || return 0
    clean=$(printf '%s' "$cur" | sed \
        -e 's/,"com.palm.app.settings"//g' \
        -e 's/"com.palm.app.settings",//g' \
        -e 's/"com.palm.app.settings"//g')
    if [ "$mode" = "add" ]; then
        updated=$(printf '%s' "$clean" | sed \
            -e 's/\[\]/["com.palm.app.settings"]/' \
            -e 's/\([^[]\)\]/\1,"com.palm.app.settings"]/')
    else
        updated="$clean"
    fi
    payload=$(printf '%s' "$updated" | sed \
        -e 's/.*"com.webos.applicationManager.keepAliveApps":/{"configs":{"com.webos.applicationManager.keepAliveApps":/' \
        -e 's/},"returnValue":true}/}}/')
    luna-send -n 1 luna://com.webos.service.config/setConfigs "$payload" </dev/null >/dev/null 2>&1 || true
}

set_quicksettings_url() {
    new_url="$1"
    luna-send -n 1 luna://com.webos.service.systemUIManager/closeByAppId \
        '{"appId":"com.webos.app.quicksettings","reason":"powerSuspend"}' </dev/null >/dev/null 2>&1 || true

    cur=$(luna-send -n 1 luna://com.webos.service.config/getConfigs \
        '{"configNames":["com.webos.surfacemanager.systemUIManager"]}' </dev/null 2>/dev/null || true)
    if [ -n "$cur" ]; then
        payload=$(printf '%s' "$cur" | sed \
            -e "s|$STOCK_QS_URL|$new_url|g" \
            -e "s|$CUSTOM_QS_URL|$new_url|g" \
            -e 's/.*"com.webos.surfacemanager.systemUIManager":/{"configs":{"com.webos.surfacemanager.systemUIManager":/' \
            -e 's/},"returnValue":true}/}}/')
        luna-send -n 1 luna://com.webos.service.config/setConfigs "$payload" </dev/null >/dev/null 2>&1 || true
    fi
}

reload_sam() {
    luna-send -n 1 luna://com.webos.applicationManager/closeByAppId \
        '{"id":"com.palm.app.settings"}' </dev/null >/dev/null 2>&1 || true
    pkill -f "com.palm.app.settings" 2>/dev/null || true

    systemctl restart sam

    i=0
    while [ $i -lt 40 ]; do
        if luna-send -n 1 luna://com.webos.applicationManager/getAppInfo \
            '{"id":"com.palm.app.settings"}' </dev/null 2>/dev/null | grep -q '"returnValue":true'; then
            break
        fi
        sleep 0.25
        i=$((i + 1))
    done

    luna-send -n 1 luna://com.webos.applicationManager/launch \
        '{"id":"com.webos.app.home"}' </dev/null >/dev/null 2>&1 || true
}

case "${1:-}" in
--status)
    if is_mounted "$TGT_APP"; then echo "custom  $TGT_APP"; else echo "stock   $TGT_APP"; fi
    luna-send -n 1 luna://com.webos.applicationManager/getAppInfo \
        '{"id":"com.palm.app.settings"}' </dev/null 2>/dev/null | grep -oE '"type":"[^"]+"|"defaultWindowType":"[^"]+"|"main":"[^"]+"' || true
    echo "--- QuickSettings configd main ---"
    luna-send -n 1 luna://com.webos.service.config/getConfigs \
        '{"configNames":["com.webos.surfacemanager.systemUIManager"]}' </dev/null 2>/dev/null | grep -oE '"id":"com.webos.app.quicksettings","main":"[^"]+"' || true
    echo "--- keepAliveApps ---"
    luna-send -n 1 luna://com.webos.service.config/getConfigs \
        '{"configNames":["com.webos.applicationManager.keepAliveApps"]}' </dev/null 2>/dev/null | grep -oE 'com\.palm\.app\.settings' || echo "(not in keepAliveApps)"
    exit 0
    ;;
--revert)
    set_quicksettings_url "$STOCK_QS_URL"
    set_keep_alive remove
    unmount_settings
    reload_sam
    echo "reverted to stock com.palm.app.settings & stock QuickSettings"
    exit 0
    ;;
"") ;;
*) fail "unknown option: $1" ;;
esac

[ -d "$SRC_APP" ] || fail "missing $SRC_APP"
[ -f "$SRC_APP/lib/libapp.so" ] || fail "missing $SRC_APP/lib/libapp.so"
[ -f "$SRC_QS_QML" ] || fail "missing $SRC_QS_QML"

for so in libwebos_plugin_interface.so libwebos_logger.so libplover_platform_webos_plugin.so; do
    if [ -f "$HOME_LIB/$so" ] && [ ! -f "$SRC_APP/lib/$so" ]; then
        cp "$HOME_LIB/$so" "$SRC_APP/lib/$so"
    fi
done
if [ -f "$TGT_APP/icon.png" ] && [ ! -f "$SRC_APP/icon.png" ]; then
    cp "$TGT_APP/icon.png" "$SRC_APP/icon.png"
fi

unmount_settings
mount --bind "$SRC_APP" "$TGT_APP"
set_keep_alive add
reload_sam
set_quicksettings_url "$CUSTOM_QS_URL"

luna-send -n 1 luna://com.webos.applicationManager/launch \
    '{"id":"com.palm.app.settings","params":{"preload":true}}' </dev/null >/dev/null 2>&1 || true
sleep 1
luna-send -n 1 luna://com.webos.applicationManager/closeByAppId \
    '{"id":"com.palm.app.settings"}' </dev/null >/dev/null 2>&1 || true

echo "TesseraSettings (Flutter keepAlive) + QuickSettings redirect applied (revert with: sh $SRC/apply.sh --revert)"
