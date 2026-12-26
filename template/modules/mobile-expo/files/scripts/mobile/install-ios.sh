#!/usr/bin/env bash
# Builds the staging app and installs it on the owner's iPhone with a free Apple account (Personal Team).
#   scripts/mobile/install-ios.sh [UDID]
# The destination must be the phone itself: signing fails with `generic/platform=iOS` ("Your team has no devices").
# The phone must be unlocked and trusted; the free profile expires after 7 days, then run this again.
set -euo pipefail
die() { echo "install-ios: $*" >&2; exit 1; }
command -v xcodebuild >/dev/null || die "Xcode is not installed"
cd "$(dirname "${BASH_SOURCE[0]}")/../../apps/mobile" 2>/dev/null || die "apps/mobile does not exist yet"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
udid="${1:-}"
if [ -z "$udid" ]; then
  xcrun devicectl list devices --json-output "$work/devices.json" >/dev/null
  udid=$(jq -r '[.result.devices[] | select(.hardwareProperties.platform == "iOS" and .hardwareProperties.reality == "physical")][0].hardwareProperties.udid // empty' "$work/devices.json")
fi
[ -n "$udid" ] || { echo "no iPhone connected: nothing installed"; exit 0; }
# The team id is the OU of the "Apple Development" certificate; it is detected, never written in the repository.
team=$(security find-certificate -c "Apple Development" -p | openssl x509 -noout -subject -nameopt multiline | awk -F' = ' '/organizationalUnitName/{print $2; exit}')
[ -n "$team" ] || die "no Apple Development certificate: add an Apple ID in Xcode > Settings > Accounts"
export APP_ENV=staging
npx expo prebuild --clean -p ios
workspace=$(find ios -maxdepth 1 -name '*.xcworkspace' | head -1)
xcodebuild -workspace "$workspace" -scheme "$(basename "$workspace" .xcworkspace)" -configuration Release \
  -destination "platform=iOS,id=$udid" -derivedDataPath "$work/build" -allowProvisioningUpdates \
  -allowProvisioningDeviceRegistration DEVELOPMENT_TEAM="$team" CODE_SIGN_STYLE=Automatic build
app=$(find "$work/build/Build/Products/Release-iphoneos" -maxdepth 1 -name '*.app' | head -1)
[ -n "$app" ] || die "the build produced no app"
xcrun devicectl device install app --device "$udid" "$app"
xcrun devicectl device process launch --device "$udid" "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Info.plist")"
