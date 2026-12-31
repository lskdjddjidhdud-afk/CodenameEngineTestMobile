# Codename Engine 1.1.0 for Android and iOS

This update applies to [mobile-1.1.0 at 518a88f](https://github.com/lskdjddjidhdud-afk/CodenameEngineTestMobile/commit/518a88fabaaf0546dc41b5436e3d9bc8b4bc8171). Its direct parent is [the final v1.1.0 release at 5c0800f](https://github.com/CodenameCrew/CodenameEngine/releases/tag/v1.1.0). The engine uses mod API 4. Editors and the desktop updater remain excluded from the mobile jobs.

## Install the source update

Use the existing fork with its original game resources. The code ZIP contains the source tree, the workflow, the mobile build scripts, the mods icon and the animated pause control. It omits the original game media. The patch and the code ZIP contain the same changes. Apply just one.

For Termux, save one patch in Downloads. Use `CNE-1.1.0-Mobile-v2.patch` on a clean `518a88f` checkout. If you already applied `CNE-1.1.0-Mobile-Update.patch`, use `CNE-1.1.0-Pause.patch` instead in the command below. Run these commands in the root of your existing clone with a clean working tree. Inspect any local changes first with `git status`.

```sh
git switch mobile-1.1.0 &&
git pull --ff-only origin mobile-1.1.0 &&
git apply --index ~/storage/downloads/CNE-1.1.0-Mobile-v2.patch &&
git diff --cached --stat
```

After reviewing the staged changes, commit and push.

```sh
git commit -m "Update mobile controls and Android 17 builds for CNE 1.1.0" &&
git push origin mobile-1.1.0
```

If using the ZIP, unpack it into the existing checkout. Include the hidden `.github` folder. Keep all existing assets and the app icon in `art/icons/icon.png`.

## Run a build

Push to `main` or `mobile-1.1.0` to build both platforms. With the workflow on the default branch, open **Actions → CNE 1.1.0 Mobile → Run workflow** to select Android, iOS, Both or Check. Check runs Haxe type checks, layout and gesture tests, HScript tests and shader checks without packaging. On a fork you may need to enable Actions.

After a build finishes, open **Artifacts** on its summary page. The jobs run independently.

| File | Contents |
| --- | --- |
| CNE-1.1.0-Android-arm64.apk | Signed release APK for arm64-v8a, minSdk 28 (Android 9), targetSdk 37 (Android 17) |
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

Keep the keystore private and retain a backup. Never commit signing files or passwords. The iOS job uses a device build with code signing disabled. It packages the app under Payload and checks its bundle ID, version, platform and architecture. The Android job verifies the version, SDK levels, vibration permission, ARM64 libraries, APK signature and 16 KB alignment. It does not submit to Apple or publish a GitHub release.

## Shaders

The [OpenFL assembler](https://github.com/CodenameCrew/cne-openfl/blob/bb49d3216b7f1d3689b0df1e56b334828c543e30/src/openfl/utils/GLSLSourceAssembler.hx) defaults to GLSL ES 3.00 on mobile, GLSL 3.30 core on Windows and Linux, and GLSL 4.10 core on macOS. The driver and any explicit version in the mod can affect the final source.

For a test, put a .frag file and its optional matching .vert file under `shader-tests/` in the repository root. Keep include paths relative to that directory. The Linux job checks the generated source with glslangValidator for the three default profiles. The built-in shader pairs also run through a GLSL ES 1.00 check. Run on a real device to check rendering and performance.


## Controls and scripting

In **Options → Mobile**, choose **V-Slice** for the split touch layout or **Hitboxes** for the original lanes. **Screen** offers **1280x720** and **Full**. The mods button opens the built-in mod selector from the main menu. Tap the round pause control near the top right during a song.

**Haptics** offers **None**, **Only Notes**, **Only Menus** and **All**. New installs start at **All**. Saved settings are preserved. Adjust **Strength** to taste. Menu changes and successful player hits use short pulses. The game groups simultaneous hits and skips repeated hold segments and CPU hits. Physical feedback depends on device support and system settings.

The mobile build retains the CNE HScript interpreter, custom classes, imports, abstract support and global scripts. The four native formats are `.hx`, `.hxs`, `.hsc` and `.hscript`. A script written against another engine's API can still need porting.

## Pause art

The bundled artwork is a new 33-frame animation based on the supplied mobile screenshots. It uses the Sparrow atlas format. The three files live under `assets/images/ui/`. Replace `pause-button.png` and `pause-button.xml` together if you have a different matching atlas. The separate `pause-circle.png` supplies the translucent background.

Both the song and the pause menu use this atlas. At 24 fps, frame 0 is idle, frame 5 is held and frames 6 through 32 confirm the tap. Numeric suffixes use the `pause` or `back` prefix. The button is scaled by 0.8 and anchored 35 logical pixels from the top and right safe edges. The touch must start and end on the control within 200 ms. Sliding off, holding longer or releasing another finger cancels or leaves the tap alone.

## Device checks after a build

1. In both screen modes, open the mod selector and go back. Verify that a tap on the icon never starts a song or selects the menu item behind it.
2. Load an ordinary chart and a pixel chart. Check the four centers and all three adjacent pairs. Hold one note and tap another. Repeat with downscroll enabled and after rotating the phone to the other landscape orientation.
3. Pause with a finger on a held note. Resume, retry and exit. Check that no note is triggered by the pause touch. Switch to Hitboxes and verify the original lane positions.
4. Test **Only Menus** while scrolling songs and **Only Notes** in a chart. Set **None**, restart and confirm vibration stays off.
5. Load a trusted CNE test mod. Check the HScript output and shader rendering on the actual GPU. The validator cannot measure device performance.
