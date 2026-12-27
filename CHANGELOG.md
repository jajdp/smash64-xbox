# Changelog

All notable changes to this recipe. Dates are `YYYY-MM-DD`.

## 1.1.0 — 2026-12-27

### Fixed

- **The instructions could not be followed, and now they can.** They called scripts with options they did not have,
  they asked for a desktop build that is not needed, and the packaging script looked for a folder that only existed
  on the PC where it was written. [docs/INSTALL.md](docs/INSTALL.md) is new: ten steps, from an empty folder to the
  game on the console. Everything that happens on the PC — downloading, building, packaging, signing and getting the
  game's data out of the ROM — was done that way, with the commands on that page, before publishing it. The package
  that came out of it has not been installed on a console: the one that has been played there was built in
  September, from the same commit.
- **The branch that is not the one to build is called `codex/uwp-xbox`**, not `xbox`.
- **The game's archive can also be on a USB drive**, in `E:\BattleShip`. The instructions only gave the app's folder.

### Added

- `tools/preparar.ps1`, `tools/compilar.ps1` and `tools/datos.ps1`, and `tools/empaquetar.ps1` instead of the old
  packaging script. No path to edit: everything goes in the folder that contains the repository. They say which part
  of Visual Studio is missing, use its own CMake even if the PC has others, leave a log of each step, and go on from
  where they were if they are cut.
- Every piece is fetched in one fixed version: the author's branch, its three submodules, vcpkg and Pillow.
- How to put the HD textures it was played with.
- In the credits, everything that travels in the package, each with its license: the decompilation, libultraship, Torch,
  the controller database, the menu's typefaces, the libraries the game is built with, and the SDL2, GLFW, libuwp, Mesa
  and `dxil.dll` of `uwp-dep`.

### Changed

- The package keeps the name and the images the author gave it. Before, it needed a manifest and thirteen images that
  this repository did not have.
- `patches/01-package-all-tiles.patch` does the same, with its comment in English.

### Removed

- `tools/ssb_empaquetar.ps1`, `tools/ssb_parche_uwp.py` and `package/`. The author's manifest is used as it is, with
  your certificate's name in it.

## 1.0.6 — 2026-12-26

### Changed

- **It has now been played on an Xbox Series S, and it runs well.** The README used to say that console
  had never been tried, because it had not. It is the same package as on the Series X, with nothing
  changed for it. Over three minutes of the one-player mode, the game's own log gives 59.8 FPS on
  average, with the HD texture pack on. The recipe and the tools are the same as in 1.0.5.

## 1.0.5 — 2026-11-03

### Changed

- **Passages that introduced a fact as "the same as in the other port" now state the fact.** They
  named no repository, so there was nothing for the reader to go and look up, and the fact itself
  went unsaid. Four comments compared this port with the others: the wrapper being the author's, the
  signing certificate and where the manifest version comes from.

  Still said, because the reader can act on it: everything that is **not** ours — the upstream
  project, the third-party forks, the files taken under their own license — and the sentences that
  place this port among others without naming any, which stand on their own.

## 1.0.4 — 2026-11-03

### Changed

- **The opening paragraph still pointed at another repository of this catalogue.** 1.0.3 said this
  repository had stopped explaining itself that way, and line 8 of both README files was still
  doing it: it introduced the split between what is ours and what is not as "the same decision as
  in" another port of ours, named outright. The sentence now states the thing itself, which is all
  it ever carried. No other file in the tree named one.

  Why 1.0.3 claimed zero and was wrong: that sweep looked for **links** to other repositories and
  for **game names written in prose**, and this was neither — a repository name, with hyphens, in
  running text. The check that found it compares the exact name of every other repository of the
  catalogue against every text file of the tree.

## 1.0.3 — 2026-11-03

### Changed

- **This repository no longer explains itself by pointing at other repositories of this
  catalogue.** Comments and documentation introduced a decision, a trap or a default as "the same
  as in such-and-such other port of ours" — which asked anyone who came here for this game to go
  and read about a different one first. Each of those comparisons carried a fact that reads better
  stated outright, so that is what is written now.

  What is still cited is everything that is **not** ours: the upstream project, the third-party
  forks the recipe is built on, and the files taken from them under their own license.

- **`ssb_empaquetar.ps1` works again.** An earlier automatic substitution had left the placeholder
  `<tree>` as the default *value* of `-Arbol`. It is now empty and the script fails early with a
  message naming what is missing, instead of searching an invented path.

## 1.0.2 — 2026-10-20

### Changed

- **The README now says which console this was tested on, and which one it was not.** Everything here
  was built and measured on an **Xbox Series X** in Developer Mode; a **Series S has never been tried**,
  so nothing here says anything about one. The wording used to say "Xbox Series", which reads as if it
  covered both, and it does not.

## 1.0.1 — 2026-10-16

### Fixed

- **`LICENSE`: the explanatory block named the wrong project.** Everything after the MIT text had
  been copied from another repository in this catalogue and never adapted: it said this was a
  derivative of a different project altogether, denied granting rights in a game that is not this
  one, quoted "the 57 lines of the upstream project", and listed folders this repository does not
  have. The MIT grant itself was correct all along, and `NOTICE.md` always had the right figures.
  The block now names JRickey/BattleShip (MIT) and Super Smash Bros., and points at `NOTICE.md` for
  the measurements instead of repeating a number.

## 1.0.0 — 2026-10-14

First release. The package built this way has been on an Xbox Series X since 2026-09-20.

### Included

- `patches/01-package-all-tiles.patch`: the tile list in the author's UWP CMake becomes a glob, so
  no tile stays out of the package by being missing from a hard-coded list.
- `package/Package.appxmanifest`: the manifest as it ended up, identity blanked to `CHANGE-ME`.
- `tools/`: `ssb_empaquetar.ps1` and `ssb_parche_uwp.py`.
- Documentation in English and Spanish, including the traps that are not in the author's README.

### Not included, on purpose

The UWP port itself, which is the author's and lives on the `codex/uwp-perf-trace` branch of
[JRickey/BattleShip](https://github.com/JRickey/BattleShip). This repository is the packaging half; `NOTICE.md`
measures exactly what is quoted from the author's tree: six context lines.
