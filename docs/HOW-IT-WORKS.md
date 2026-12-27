# How it works

*(Español: [HOW-IT-WORKS.es.md](HOW-IT-WORKS.es.md))*

## Whose work is whose

The UWP target — the WinRT entry point, the window, the backend that draws on a console — is the
author's, on the `codex/uwp-perf-trace` branch of [JRickey/BattleShip](https://github.com/JRickey/BattleShip). Reading that
branch is how you learn how the port works, and this repository does not duplicate it.

What was missing, and what is here, is the path from that branch to a signed package sitting on a
console, and the handful of console behaviours that look like bugs in your build and are not.

## The path, script by script

| Script | What it does |
|---|---|
| `preparar.ps1` | Fetches the branch, its three submodules and vcpkg, each at one commit and without its history. It makes a Python of its own with Pillow inside, and applies the patch |
| `compilar.ps1` | Builds the game with Visual Studio 2022: `BattleShip.dll`, the whole game as a library, and `torch.exe`, the tool that reads the ROM |
| `empaquetar.ps1` | Puts your certificate's name in the author's manifest, builds the small program that loads that library (`uwp\main.cpp`, the author's), and MSBuild packs and signs everything |
| `datos.ps1` | Checks your ROM and gets the game's data out of it, `BattleShip.o2r`, with that `torch.exe` |

What they share is in `comun.ps1`: where each thing goes, how Visual Studio is found, and how each step leaves its log.

**The data have to come from the same branch as the game.** The desktop version of BattleShip makes an archive with the same name,
and the game warns when the one it finds was made by another version of the tool.

## The one code change

The author's `uwp/CMakeLists.txt` lists the tiles that go into the package by name — six of them.
Any tile you add beyond those six is not packaged, and nothing warns you: the console just shows a
default icon and no splash screen. The patch replaces that list with whatever `Assets/` has.

It is three lines. It is also the difference between a package that looks like a game and one that
looks like a broken sideload, which is why it is the one change worth publishing.

## Why it went from 41 to 59.9 frames per second

The first package, from the `codex/uwp-xbox` branch, ran at 41.2 on a Series X. It looked like the HD textures, and it was not:
without them, 39.9. The game draws with 74 combinations of shaders, and it was building each one the first time it was needed, in
the middle of a frame. `codex/uwp-perf-trace` builds all of them when the game starts, in 3.3 seconds: same fight, same textures,
59.9.

## What gets in the way when building

**`VCPKG_ROOT` can point at the wrong vcpkg.** Visual Studio's environment may set it to its own copy, which is not a Git clone;
the project tries to update it with Git and stops with `Could not clone vcpkg`. The scripts set it to the one they fetched.

**The project needs Pillow, and does not say so until it fails.** It draws the arrow and the stage names of a menu while it is
being built. The scripts give it a Python with Pillow in the game's folder, so that nothing is installed in yours.

**A tree that has been built in does not like to be moved.** Visual Studio's projects keep the absolute path of the folder in
hundreds of files, and some steps change to it by its drive letter. If you move it, delete `game\build-windows` and
`game\build-uwp` and build again.

**MSBuild rejects images over 200 KB** (`APPX3207`). It is a limit of the Store, checked by a step that
`AppxPackageValidationEnabled=false` turns off; the other two switches that look like it, `AppxValidateAppxManifest` and
`SkipAppxManifestValidation`, are different checks. A console in Developer Mode does not have that limit.

## What the console does that a desktop does not

- **It will not replace a package with another of the same version.** Every cycle needs a new
  version number, or you install and run the old build while believing you tested the new one.
- **The app's data folder does not exist until the app has run once.** Uploading before that fails
  with "cannot find the path".
- **Files uploaded inside a `.zip` are unreadable.** Unpacked by the Device Portal they end up with
  permissions the AppContainer cannot open, and the game behaves as if the data were not there.
- **With no user signed in, a package installs and then does nothing.** This one looks exactly like
  a broken package.
- **The HD textures are only looked for in the app's folder.** The game's archive is also found on a USB drive, in
  `E:\BattleShip`; the texture pack is not.

## How this was verified

On 2026-12-27, everything in [INSTALL.md](INSTALL.md) that happens on the PC was followed from an empty folder, with the commands on
that page and in a window that only knew Windows, Git, Python and Visual Studio:

- **Downloading, building, packaging, signing and getting the data out of the ROM.** 24 minutes in all, on a 24-thread PC that was
  building other games at the same time. Running `preparar.ps1` again changes nothing.
- **The package** has the same files as the one that has been played on the consoles, except for five images of ours that one
  carried. The seven libraries that are not the game's own are identical, byte for byte.
- **The game's data** have the same 2,159 resources as the file those consoles have.

**The package made that day has not been installed on a console.** The one that has been played there was built on 2026-09-20 from
the same commit, with the scripts of that time.
