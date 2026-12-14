# Flora auto-build + OTA updates — setup

## What already works with zero setup

Every push to `main` now triggers **Build APK**
(`.github/workflows/build-apk.yml`):

- Builds `flutter build apk --release`
- Uploads the APK as a workflow artifact (kept 30 days)
- Publishes it to a rolling **latest** release:
  https://github.com/SiddhantKoli/flora/releases/tag/latest

So the newest APK is always one tap away. Installing it is manual
until Shorebird (below) is set up.

Note on signing: the release build is signed with the **debug key**
(`android/app/build.gradle.kts` → `signingConfig = debug`). That
installs fine on your own phone. Only set up a real keystore if you
ever publish to the Play Store — never commit a keystore to the repo.

## One-time Shorebird setup (for true auto-update on your phone)

Shorebird patches only apply to an app that was installed from a
**Shorebird release build**. So the flow is: do this once, install
that APK, and from then on every push to `main` patches the app
over-the-air — open Flora, it updates itself, you see the change.

1. Create a free account at https://console.shorebird.dev
   (free tier is plenty for personal use).
2. Install the Shorebird CLI on your PC:
   - macOS/Linux: `curl --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/shorebirdtech/install/main/install.sh -sSf | bash`
   - Windows: see https://docs.shorebird.dev/getting-started/
3. In the flora repo folder, run:
   ```
   shorebird login
   shorebird init
   ```
   `shorebird init` writes the real `app_id` into `shorebird.yaml`
   (replacing the placeholder) and adds `shorebird.yaml` to the
   flutter assets in `pubspec.yaml`. Commit and push both files.
4. Create a CI token and add it as a GitHub secret:
   - Shorebird Console → Account → API keys → Create key
     (or run `shorebird login:ci` locally to print a token)
   - GitHub repo → Settings → Secrets and variables → Actions →
     New repository secret → name `SHOREBIRD_TOKEN`, paste the key.
5. Create the first Shorebird release and install it on your phone:
   ```
   shorebird release android --artifact apk
   ```
   Install the produced APK
   (`build/app/outputs/flutter-apk/app-release.apk`) on your phone.
   This replaces any older Flora install — same app, now OTA-capable.
6. Done. From now on:
   - Push to `main` → **Shorebird Patch** workflow patches the
     installed app automatically (Dart code changes only).
   - Native changes (new plugins, AndroidManifest, assets, pubspec
     dependency changes) can't be patched — for those, bump the
     version in `pubspec.yaml`, run `shorebird release android
     --artifact apk` again, and install the new APK once.

## How the patch workflow stays out of the way

`.github/workflows/shorebird-patch.yml` checks three things and
**skips cleanly** (green, not red) until all are true:

- `shorebird.yaml` exists,
- its `app_id` is no longer the placeholder,
- the `SHOREBIRD_TOKEN` secret is set.

## Good to know

- `applicationId` is still `com.example.flora`. Fine for personal
  use; change it before any store release (changing it later means
  a fresh install, since Android treats it as a different app).
- The existing `flutter.yml` workflow (analyze + test + debug APK)
  is untouched and keeps running alongside the new ones.
