# Architecture

- `Main.hx`: OpenFL entry point and FlxGame bootstrap.
- `states/`: title/menu, freeplay placeholder, GameBanana browser, installed mods list.
- `mods/ModManager.hx`: GameBanana API calls, ZIP download, safe extraction, platform-specific mod directory.
- `assets/`: original project assets only. The icon is a simple original vector-style graphic.

The first iteration intentionally does not run code shipped inside mods. Downloaded archives are untrusted input. ZIP entries are checked for absolute paths, `..` traversal, entry count, declared uncompressed sizes, and extracted byte lengths. The installer does not overwrite existing mod folders.
