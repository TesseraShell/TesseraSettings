# TesseraSettings

Native Flutter replacement for LG webOS 25 Settings (`com.palm.app.settings`) and Quick Settings (`com.webos.app.quicksettings`), built with [TesseraUI](https://github.com/TesseraShell/TesseraUI).

For the complete custom shell (TesseraHome + TesseraSettings together with boot persistence), see [TesseraShell](https://github.com/TesseraShell/TesseraShell).

## Install standalone on webOS 25

Connect to the TV over SSH as `root`, then run the installer (downloads prebuilt GitHub Release binaries):

```sh
ssh root@<tv-ip>
curl -fsSL https://raw.githubusercontent.com/TesseraShell/TesseraSettings/main/install.sh | bash
```

Options inside the TV SSH session:

```sh
# Check TV compatibility without modifying any files
curl -fsSL https://raw.githubusercontent.com/TesseraShell/TesseraSettings/main/install.sh | bash -s -- --check

# Revert to stock LG Settings and Quick Settings
sh /media/developer/tessera_settings/apply.sh --revert

# Uninstall completely
curl -fsSL https://raw.githubusercontent.com/TesseraShell/TesseraSettings/main/install.sh | bash -s -- --uninstall
```

## Features

- Overlay window (`keepAlive`): opens over live HDMI and video playback without a splash screen. Short-pressing the Gear button is redirected via `webos/QuickSettingsRedirect.qml`.
- Direct Luna LS2 control: Picture (per-input context subtitle, OLED Brightness, HDR Tone Mapping, Color Temperature, TruMotion), Gaming (live FPS, VRR/G-SYNC, resolution, HDR, and audio codec telemetry plus Game Optimizer settings), Sound, OLED Care (Display Off, Pixel Shift, Pixel Cleaning), HDMI Inputs, Network, System, and Accessibility/Promotions.
- Languages: English, Russian, and Simplified Chinese (bundles the [Inter](https://rsms.me/inter/) typeface under SIL OFL 1.1 in `assets/fonts/OFL.txt`, and loads `/usr/share/fonts/LG_Smart_UI_SC.ttf` on webOS 25 at runtime).

## Build from source

Supported build hosts: macOS (`x86_64` or Apple Silicon with Rosetta) and Linux (`x86_64`).

```bash
# 1. One-time toolchain setup (Flutter 3.22.2 + armv7/linux gen_snapshot).
#    Automatically skipped by build.sh if ../TesseraHome already has sdk/ and tools/.
./scripts/setup.sh

# 2. Build armv7 soft-float AOT snapshot and package dist/
./scripts/build.sh
```

Deploy a local `dist/` build to a rooted TV over SSH:

```bash
tar -C dist -czf - . | ssh root@<tv-ip> '
  [ -f /media/developer/tessera_settings/apply.sh ] && sh /media/developer/tessera_settings/apply.sh --revert
  rm -rf /media/developer/tessera_settings && mkdir -p /media/developer/tessera_settings
  tar -xzf - -C /media/developer/tessera_settings
  sh /media/developer/tessera_settings/apply.sh && sh /media/developer/tessera_settings/apply.sh --status
'
```

## Development

```bash
flutter pub get
flutter analyze
flutter test
```

## License

MIT. Copyright (c) 2026 Alex Grad ([grad.dev](https://grad.dev)). See [LICENSE](LICENSE).
