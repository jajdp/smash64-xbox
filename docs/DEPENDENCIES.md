# Dependencies

*(Español: [DEPENDENCIES.es.md](DEPENDENCIES.es.md))*

## What the scripts bring, and in which version

`preparar.ps1` fetches each one at that exact commit; the last two are fetched by the game's own CMake, which already has theirs fixed.

| | Version |
|---|---|
| [JRickey/BattleShip](https://github.com/JRickey/BattleShip), branch **`codex/uwp-perf-trace`** | commit `1a9c03eb`, of 2026-09-16: BattleShip 1.6 plus the UWP work. MIT |
| [JRickey/ssb-decomp-re](https://github.com/JRickey/ssb-decomp-re), its decompilation | commit `1c44aecb` |
| [JRickey/libultraship](https://github.com/JRickey/libultraship) | commit `c4401484`. MIT |
| [JRickey/Torch](https://github.com/JRickey/Torch) | commit `3aa9c973`. MIT |
| [microsoft/vcpkg](https://github.com/microsoft/vcpkg) | commit `5f96cd15`: from there come zlib, bzip2, GLEW, libzip, nlohmann-json, tinyxml2 and spdlog |
| [Pillow](https://pypi.org/project/pillow/) | 12.3.0, in a Python that lives in `C:\smash64\python`. It is only used while building |
| [worleydl/uwp-dep](https://github.com/worleydl/uwp-dep) | commit `0ec87d24`: SDL2, GLFW, libuwp, Mesa and `dxil.dll`, already built |
| Dear ImGui, Prism, yaml-cpp and others | the ones libultraship and Torch ask for |

## What you put

| | |
|---|---|
| Visual Studio 2022 | With **Desktop development with C++** and **Universal Windows Platform tools**. Its CMake and its MSBuild are the ones used, even if the PC has others |
| Git | Any recent version |
| Python | 3.10 or newer. Nothing is installed in it |
| PowerShell | The **5.1** that Windows ships. The commands carry `-ExecutionPolicy Bypass` because a Windows as it comes does not run scripts |
| Your own ROM | The American version 1.0, SHA-1 `e2929e10fccc0aa84e5776227e798abc07cedabf` |
| An Xbox | In **Developer Mode**, with a user signed in |
