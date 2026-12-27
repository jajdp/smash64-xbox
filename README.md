# Super Smash Bros. on Xbox — packaging the UWP port

**The UWP port of this game is the author's, not ours.** [JRickey/BattleShip](https://github.com/JRickey/BattleShip)
carries it on its `codex/uwp-perf-trace` branch, and it works. What was missing was everything between that
branch and a package installed on a console: how to build it, how to get the tiles in, how to sign
it, and what the console does that a desktop never does.

That is what this repository is: publish the half that is ours, and say plainly that the other
half is not.

*(Español: [README.es.md](README.es.md))*

It is not a theory: it has been played on two Xbox Series X consoles since 2026-09-20, at 59.9 frames per second with the HD texture pack, and on a Series S since December 2026, at 59.8.

**To build it and install it: [docs/INSTALL.md](docs/INSTALL.md)**, from an empty folder to the game on the console.

## Which console this was tested on

**An Xbox Series X and an Xbox Series S**, both in Developer Mode.

- **Series X** — where it was built and measured. Any figure here that does not name a console comes
  from this one.
- **Series S** — played with a controller in December 2026, and **it runs well**: the same package, with
  nothing changed for this console. Over three minutes of the one-player mode, the game's own log gives
  **59.8 FPS** on average, with the HD texture pack on.

## What is here

| | |
|---|---|
| `tools/` | Four scripts that go from an empty folder to a signed package and the game's data: they download, build, package and read your ROM, with everything in the exact version this was tested with |
| `patches/01-package-all-tiles.patch` | Our one change to the author's CMake: the tile list was a fixed set of six filenames, and it becomes the whole `Assets/` folder, so no tile can silently stay out of the package |
| `docs/` | [The step-by-step](docs/INSTALL.md), [how it works](docs/HOW-IT-WORKS.md), [the exact versions](docs/DEPENDENCIES.md) and [the package's images](docs/ASSETS.md), in English and Spanish |

## What is **not** here

No ROM, no `.o2r` archive, no built binary, no package, and **no code of the author's** beyond the
six context lines the patch needs. No artwork either, and no signing certificate.

## What you need first

| | |
|---|---|
| A PC | With Windows 10 or 11, Git, Python 3 and Visual Studio 2022. [INSTALL.md](docs/INSTALL.md) says which parts of it |
| Your own ROM | *Super Smash Bros.*, the American version 1.0. The game's data come out of it, on your PC |
| An Xbox | In Developer Mode |

## What it had to solve

These are the things that cost time, and none of them is in the author's README. The scripts already deal with all of them:

| | Symptom | Fix |
|---|---|---|
| 1 | It ran at 41 FPS on a Series X | There are two UWP branches, and nothing says which one to build. `codex/uwp-perf-trace` is all of `codex/uwp-xbox` plus eleven commits: with it, the shaders are prepared when the game starts instead of in the middle of a fight, and it goes up to 59.9 |
| 2 | `Could not clone vcpkg`, with vcpkg right there | Visual Studio's environment can leave `VCPKG_ROOT` pointing at its own copy, which is not a Git clone, and the project rejects it. It is set to the one inside the game's folder |
| 3 | The project builds with whatever vcpkg is that day | It is given the one this was tested with |
| 4 | The build stops because Python has no `PIL` | The project draws two small images with Pillow while building. It gets a Python of its own, with it inside, and yours is left alone |
| 5 | Packaging stops with `APPX3207` when an image is larger than 200 KB | It is a rule of the Store, and the console does not have it: that check is turned off |

## Credits and license

**Almost none of what makes this work is ours.** This repository is a recipe that glues together other people's work; without any one of these pieces there would be no port at all.

| What it does | Who made it | License |
|---|---|---|
| **[BattleShip](https://github.com/JRickey/BattleShip)** — the *Super Smash Bros.* PC port, **including all of its UWP work** | **JRickey** and contributors | MIT, for what is the port's own |
| **[ssb-decomp-re](https://github.com/VetriTheRetri/ssb-decomp-re)** — the decompilation underneath | **VetriTheRetri** and contributors | none declared |
| **[libultraship](https://github.com/Kenix3/libultraship)** — what replaces the Nintendo 64: graphics, sound and controllers | **Kenix3** and contributors, in **JRickey**'s fork | MIT |
| **[Torch](https://github.com/HarbourMasters/Torch)** — turns the ROM into the archive the game reads | **Lywx** and contributors, in **JRickey**'s fork | MIT |
| **[uwp-dep](https://github.com/worleydl/uwp-dep)** — SDL2, GLFW, libuwp and Mesa, built for UWP | put together by **Daniel Worley**; Mesa for UWP, by **aerisarn** | each its own: zlib, zlib, zlib and MIT. It also carries Microsoft's `dxil.dll`, under Microsoft's terms |
| **[SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB)** — the controllers it recognizes | its contributors | zlib |
| **[Montserrat](https://github.com/JulietaUla/Montserrat)** and **[Inconsolata](https://github.com/cyrealtype/Inconsolata)** — the menu's typefaces | their authors | SIL OFL 1.1 |
| **The libraries the game and its tool are built with** — Dear ImGui, spdlog, fmt, nlohmann-json, libzip, zlib, bzip2, tinyxml2, yaml-cpp, GLEW, HIDAPI, stb, thread-pool and Prism | their authors | MIT, BSD, zlib or public domain; the text of each one comes with it when it is downloaded |
| **[SSB Reloaded](https://github.com/GhostlyDark/SSB-Reloaded)** — the HD textures it was played with. Optional, and not in the package | **GhostlyDark** | see the project |

**The packaging recipe, the scripts and this documentation** are by **Recompilaciones**, under the [MIT License](LICENSE).

*Super Smash Bros.* is © Nintendo / HAL Laboratory. This project is not affiliated with them, with Microsoft or with the
authors of the projects above, and it distributes nothing that belongs to them — see
[`NOTICE.md`](NOTICE.md). Rights holders can write to **jajdpmail@gmail.com**.
