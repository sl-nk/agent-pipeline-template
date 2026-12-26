#!/usr/bin/env bash
# Installs an APK on the connected phone and starts it.
#   scripts/mobile/install-android.sh <apk> <package>
set -euo pipefail
apk="${1:?path to the APK}"; package="${2:?package name, for example com.example.app.staging}"
adb="$(command -v adb || echo "${ANDROID_HOME:-$HOME/Library/Android/sdk}/platform-tools/adb")"
[ -x "$adb" ] || { echo "adb not found" >&2; exit 1; }
"$adb" devices | awk 'NR > 1 && $2 == "device"' | grep -q . || { echo "no phone connected: nothing installed"; exit 0; }
if ! out=$("$adb" install -r "$apk" 2>&1); then
  echo "$out" >&2
  # Another signing key. Uninstalling deletes the app's local data, so it is the caller's decision.
  grep -q INSTALL_FAILED_UPDATE_INCOMPATIBLE <<<"$out" && echo "To replace it: $adb uninstall $package" >&2
  exit 1
fi
"$adb" shell monkey -p "$package" -c android.intent.category.LAUNCHER 1 >/dev/null
echo "installed and started: $package"
