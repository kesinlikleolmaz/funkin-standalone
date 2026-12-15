# Funkin' Standalone — cross-platform starter engine

A new HaxeFlixel/OpenFL project inspired by the menu/mod workflow of Psych Engine. It is not a full Psych Engine fork and does not include copyrighted FNF/Psych art, music, code, or fonts.

## Included

- Haxe source code and HaxeFlixel project definition.
- Desktop and Android target configuration.
- Main menu, Freeplay placeholder, installed-mod list, and GameBanana popular-mod browser.
- GameBanana API lookup for Friday Night Funkin' mods (GameBanana game ID 8694), download-page lookup, ZIP download, and automatic extraction into `mods/`.
- ZIP path traversal protection, file-count limit, 250 MB archive limit, and 700 MB unpacked-size limit.
- Downloaded mods remain data-only and are not enabled or executed automatically.
- Original UI drawn with code; no third-party art/music is bundled.

## Build prerequisites

Install Haxe 4.3.x, HaxeFlixel, OpenFL/Lime, and the platform toolchains. Android builds require Android SDK/NDK and Java configured for Lime.

```sh
haxelib install lime
haxelib install openfl
haxelib install flixel
haxelib run lime setup
```

### Windows development build

Run `setup\build-windows.bat` from a Developer Command Prompt with the C++ build tools installed. The output is placed under `export\windows\`.

### Android development build

Run `setup/build-android.sh` from a shell after `lime setup android` has completed. Connect an Android device with USB debugging enabled for `lime test android`.

## Mod installation behavior

The GameBanana browser currently lists popular FNF mods. Select a row and press Enter to request its download page, choose the first ZIP file, download it, and extract it under `mods/<mod-name>/`. Existing folders are never overwritten; a numeric suffix is added. If GameBanana rejects the request or the device/network blocks it, open the mod page in a normal browser and import the ZIP manually in a future file-picker workflow.

On desktop, `mods/` is beside the app's working directory. On Android, the app uses its private application storage directory, because Android apps cannot silently write into arbitrary shared folders. The app does not silently request broad storage access.

## Compatibility status

This is a starter engine, not a finished FNF game. Freeplay is currently a placeholder. It does not yet parse Psych charts, play songs, render note lanes/characters/stages, or run Lua/HScript mod scripts. The GameBanana API and download host may change or reject native requests; a browser-based download fallback is documented. ZIP extraction is implemented with safety checks. RAR/7z are not supported.

## Next implementation milestones

1. Song/chart data model and note-lane gameplay.
2. Audio synchronization and input judgement.
3. Character/stage asset loaders and atlas support.
4. Touch controls and Android file picker.
5. Sandboxed, permission-gated scripting compatibility layer.
6. Mod enable/disable, metadata, update checks, and import UI.

## Credits and licensing

This starter is built on HaxeFlixel/OpenFL/Lime; see their upstream licenses and documentation. The architecture is Psych-inspired, but this package does not copy Psych Engine source. If you later integrate code from Psych Engine or community mods, preserve the applicable license notices and comply with each asset's license.

## Build an Android APK without owning a PC

This project includes a GitHub Actions workflow at `.github/workflows/android-apk.yml`.
You can use GitHub's website from an Android phone to upload this project to a repository.
Open the repository's **Actions** tab, choose **Build Android APK**, and press **Run workflow**.
When the run finishes, open it and download the `Funkin-Standalone-Android-APK` artifact.
GitHub may require an account and repository Actions to be enabled. The APK is a test build;
Android may show an install warning because it is not distributed through the Play Store.

The workflow has not been run in this environment, so successful compilation is not guaranteed.
If the build fails, open the failed workflow and share the error log so the project can be corrected.
