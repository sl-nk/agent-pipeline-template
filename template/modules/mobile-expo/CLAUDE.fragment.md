
## Module: mobile app (Expo)
- The app lives in `apps/mobile`. `ios/` and `android/` are generated: configure through `app.config.ts` and config plugins.
- Add dependencies only with `npx expo install`; read the Expo docs for the SDK version in `package.json`.
- Before a PR: typecheck, tests and `npx expo-doctor`.
- After the last mobile WP of a step: `bash scripts/mobile/build-android.sh` (GitHub prerelease with APK and AAB), then
  `bash scripts/mobile/install-android.sh <apk>` and `bash scripts/mobile/install-ios.sh` if the owner's phone is connected.
  No phone: note it in `progress.md` and continue.
- One build per step, not per WP.
- Staging has its own application id, so it installs next to the store version. Capabilities that need a paid Apple account
  (push, Sign in with Apple) are switched off by configuration in the staging iOS build, not removed from the code.
- The signing key lives in `~/__PROJECT_SLUG__-secrets/android/`, never in the repository. Losing it after the first store
  release means losing the ability to update: back it up.
