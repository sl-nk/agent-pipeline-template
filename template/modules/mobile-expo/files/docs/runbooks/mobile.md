# Mobile builds

## First time (a WP of the foundation phase)
1. Create the app: `npx create-expo-app@latest apps/mobile`. Move the configuration to `app.config.ts`, with name and
   application id depending on `APP_ENV` (`….staging` for staging).
2. Add a config plugin that sets the Android signing configuration from `KEYSTORE_PATH`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`,
   `KEY_PASSWORD` and `versionCode` from `ANDROID_VERSION_CODE`.
3. Create the release key outside the repository:

```bash
mkdir -p ~/__PROJECT_SLUG__-secrets/android && keytool -genkeypair -v -keystore ~/__PROJECT_SLUG__-secrets/android/release.jks -alias release -keyalg RSA -keysize 4096 -validity 10000
```

4. Write `keystore.properties` next to it with the four variables. Back up the folder.

## Android
`bash scripts/mobile/build-android.sh` builds, checks that APK and AAB carry the release certificate and publishes a
prerelease. `bash scripts/mobile/install-android.sh <apk> <package>` installs it over USB or wireless debugging.

## iPhone without a paid Apple account
Sign in to Xcode with a free Apple ID, connect and unlock the phone, then `bash scripts/mobile/install-ios.sh`. Valid 7 days.
No push, Sign in with Apple, TestFlight or App Store: those need the paid programme.
