# Codename Engine 1.1.0 for Android and iOS

This build combines [Codename Engine v1.1.0](https://github.com/CodenameCrew/CodenameEngine/releases/tag/v1.1.0) at `5c0800f` with the controls and mobile file handling from [CodenameEngineTestMobile](https://github.com/lskdjddjidhdud-afk/CodenameEngineTestMobile/tree/3f0dc7caf410179d0d04f89c20e26b2986608593) at `3f0dc7c`. It uses mod API 4. Editors and the desktop updater are excluded from mobile builds.

## Run a build

Push to `main` or `mobile-1.1.0` to build both platforms. With the workflow on the default branch, open **Actions → CNE 1.1.0 Mobile → Run workflow** to select Android, iOS, Both or Check. Check runs the Haxe, touch and shader tests without packaging. On a fork you may need to enable Actions.

After a build finishes, open **Artifacts** on its summary page. The jobs run independently.

| File | Contents |
| --- | --- |
| CNE-1.1.0-Android-arm64.apk | Release APK for Android arm64-v8a, signed by the Android job |
| CNE-1.1.0-iOS-unsigned.ipa | Release build for arm64 iPhones and iPads. Sign it before installing. |
| shaders.txt | Shader results from the Linux job |

The application ID is `org.codenameengine.mobile`. It installs separately from `org.codenameengine.mobile.rc4`. Keep your original installation and back up mods and saves before switching. The new ID has a separate data directory.

## Signing

Without secrets, Android generates a temporary signing key for each run. Android cannot update an installed APK signed by a different key. To keep one signing identity, save all four values in **Settings → Secrets and variables → Actions → Repository secrets** before your first build.

| Secret | Value |
| --- | --- |
| ANDROID_KEYSTORE_BASE64 | Base64 of your Android keystore file |
| ANDROID_STORE_PASSWORD | Keystore password |
| ANDROID_KEY_ALIAS | Signing key alias |
| ANDROID_KEY_PASSWORD | Key password |

Keep the keystore private and retain a backup. Never commit signing files or passwords. The iOS job uses a device build with code signing disabled. It packages the app under Payload and checks its bundle ID, platform and architecture. It does not submit to Apple or publish a GitHub release.

## Shaders

The [OpenFL assembler](https://github.com/CodenameCrew/cne-openfl/blob/bb49d3216b7f1d3689b0df1e56b334828c543e30/src/openfl/utils/GLSLSourceAssembler.hx) defaults to GLSL ES 3.00 on mobile, GLSL 3.30 core on Windows and Linux, and GLSL 4.10 core on macOS. The driver and any explicit version in the mod can affect the final source.

For a test, put a .frag file and its optional matching .vert file under `shader-tests/` in the repository root. Keep include paths relative to that directory. The Linux job checks the generated source with glslangValidator for all three profiles. Run on a real device to check rendering and performance.
