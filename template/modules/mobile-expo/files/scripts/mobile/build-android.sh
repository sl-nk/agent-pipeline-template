#!/usr/bin/env bash
# Local, reproducible Android release build: APK + AAB, signature verified, optional GitHub prerelease.
#   scripts/mobile/build-android.sh [staging|production] [--no-release]
# Environment: KEYSTORE_PROPS (default ~/__PROJECT_SLUG__-secrets/android/keystore.properties), JAVA_HOME, ANDROID_HOME.
# keystore.properties defines KEYSTORE_PATH, KEYSTORE_PASSWORD, KEY_ALIAS, KEY_PASSWORD; the app's signing config plugin
# reads the same variables (docs/runbooks/mobile.md).
set -euo pipefail
die() { echo "build-android: $*" >&2; exit 1; }
APP_ENV=staging; publish=1
for arg in "$@"; do
  case "$arg" in
    staging|production) APP_ENV="$arg" ;;
    --no-release) publish=0 ;;
    *) die "unknown argument: $arg" ;;
  esac
done
export APP_ENV
cd "$(dirname "${BASH_SOURCE[0]}")/../../apps/mobile" 2>/dev/null || die "apps/mobile does not exist yet"
props="${KEYSTORE_PROPS:-$HOME/__PROJECT_SLUG__-secrets/android/keystore.properties}"
export JAVA_HOME="${JAVA_HOME:-/Applications/Android Studio.app/Contents/jbr/Contents/Home}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
[ -f "$props" ] || die "missing $props (docs/runbooks/mobile.md)"
set -a
# shellcheck disable=SC1090
. "$props"
set +a
for v in KEYSTORE_PATH KEYSTORE_PASSWORD KEY_ALIAS KEY_PASSWORD; do [ -n "${!v:-}" ] || die "$v is not set in $props"; done
[ -x "$JAVA_HOME/bin/java" ] || die "no JDK at $JAVA_HOME"
apksigner=$(find "$ANDROID_HOME/build-tools" -name apksigner -type f 2>/dev/null | sort | tail -1)
[ -n "$apksigner" ] || die "apksigner not found under $ANDROID_HOME/build-tools"

sha=$(git rev-parse --short HEAD)
if [ "$publish" = 1 ]; then
  [ -z "$(git status --porcelain)" ] || die "uncommitted changes: commit first or use --no-release"
  git fetch -q origin
  [ -n "$(git branch -r --contains HEAD)" ] || die "$sha is not pushed: the release would point at missing code"
fi
ANDROID_VERSION_CODE=$(git rev-list --count HEAD)
export ANDROID_VERSION_CODE
version=$(npx expo config --type public --json | jq -r .version)

npx expo prebuild -p android --clean
(cd android && ./gradlew assembleRelease bundleRelease --no-daemon)
apk=android/app/build/outputs/apk/release/app-release.apk
aab=android/app/build/outputs/bundle/release/app-release.aab
[ -f "$apk" ] && [ -f "$aab" ] || die "the build produced no APK or AAB"

fingerprint() { awk -F': ' '/SHA256:|SHA-256 digest/{gsub(":", "", $NF); print tolower($NF); exit}'; }
expected=$("$JAVA_HOME/bin/keytool" -list -v -keystore "$KEYSTORE_PATH" -storepass:env KEYSTORE_PASSWORD -alias "$KEY_ALIAS" | fingerprint)
[ -n "$expected" ] || die "cannot read the certificate from the keystore"
[ "$("$apksigner" verify --print-certs "$apk" | fingerprint)" = "$expected" ] || die "the APK is not signed with the release key"
[ "$("$JAVA_HOME/bin/keytool" -printcert -jarfile "$aab" | fingerprint)" = "$expected" ] || die "the AAB is not signed with the release key"

mkdir -p dist
base="dist/__PROJECT_SLUG__-$APP_ENV-$version-$ANDROID_VERSION_CODE-$sha"
cp "$apk" "$base.apk"; cp "$aab" "$base.aab"
(cd dist && shasum -a 256 "$(basename "$base").apk" "$(basename "$base").aab") >"$base.SHA256SUMS"
echo "built: $PWD/$base.apk"
[ "$publish" = 1 ] || exit 0
tag="mobile-v$version-$sha"
gh release create "$tag" "$base.apk" "$base.aab" "$base.SHA256SUMS" --prerelease --target "$(git rev-parse HEAD)" \
  --title "$tag" --generate-notes
