#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Sky Junkers - Android build helper
#
#   ./tools/build_android.sh apk        # debug-signed APK for testing on device
#   ./tools/build_android.sh aab        # Play Store bundle (needs a keystore)
#   ./tools/build_android.sh windows    # desktop build for quick QA
#
# Requirements (one-time, see docs/BUILD_ANDROID.md):
#   * Godot 4.7 editor binary            (GODOT env var, or on PATH)
#   * Export templates for 4.7           (Editor > Manage Export Templates)
#   * JDK 17                             (Editor Settings > Export > Android)
#   * Android SDK + build-tools          (Editor Settings > Export > Android)
#   * release.keystore                   (only for `aab`)
# ---------------------------------------------------------------------------
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

GODOT_BIN="${GODOT:-godot}"
TARGET="${1:-apk}"

if ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
  echo "ERROR: Godot not found. Set GODOT=/path/to/Godot_v4.7-stable_win64.exe" >&2
  exit 1
fi

mkdir -p build/android build/windows

case "$TARGET" in
  apk)
    echo ">> exporting debug APK"
    "$GODOT_BIN" --headless --path "$ROOT" \
      --export-debug "Android APK (test)" "build/android/SkyJunkers-1.0.0.apk"
    echo "OK  build/android/SkyJunkers-1.0.0.apk"
    ;;
  aab)
    echo ">> exporting Play Store bundle"
    "$GODOT_BIN" --headless --path "$ROOT" \
      --export-release "Android AAB (Play Store)" "build/android/SkyJunkers-1.0.0.aab"
    echo "OK  build/android/SkyJunkers-1.0.0.aab"
    ;;
  windows)
    echo ">> exporting Windows build"
    "$GODOT_BIN" --headless --path "$ROOT" \
      --export-release "Windows Desktop" "build/windows/SkyJunkers.exe"
    echo "OK  build/windows/SkyJunkers.exe"
    ;;
  *)
    echo "usage: $0 [apk|aab|windows]" >&2
    exit 2
    ;;
esac
