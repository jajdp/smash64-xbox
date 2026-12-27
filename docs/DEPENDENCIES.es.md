# Dependencias

*(English: [DEPENDENCIES.md](DEPENDENCIES.md))*

## Lo que traen los guiones, y en qué versión

`preparar.ps1` trae cada cosa en ese commit exacto; las dos últimas las trae el CMake del propio juego, que ya tiene fijadas las suyas.

| | Versión |
|---|---|
| [JRickey/BattleShip](https://github.com/JRickey/BattleShip), rama **`codex/uwp-perf-trace`** | commit `1a9c03eb`, del 2026-09-16: BattleShip 1.6 más el trabajo de UWP. MIT |
| [JRickey/ssb-decomp-re](https://github.com/JRickey/ssb-decomp-re), su decompilación | commit `1c44aecb` |
| [JRickey/libultraship](https://github.com/JRickey/libultraship) | commit `c4401484`. MIT |
| [JRickey/Torch](https://github.com/JRickey/Torch) | commit `3aa9c973`. MIT |
| [microsoft/vcpkg](https://github.com/microsoft/vcpkg) | commit `5f96cd15`: de ahí salen zlib, bzip2, GLEW, libzip, nlohmann-json, tinyxml2 y spdlog |
| [Pillow](https://pypi.org/project/pillow/) | 12.3.0, en un Python que vive en `C:\smash64\python`. Solo se usa al compilar |
| [worleydl/uwp-dep](https://github.com/worleydl/uwp-dep) | commit `0ec87d24`: SDL2, GLFW, libuwp, Mesa y `dxil.dll`, ya compilados |
| Dear ImGui, Prism, yaml-cpp y otros | los que piden libultraship y Torch |

## Lo que pones tú

| | |
|---|---|
| Visual Studio 2022 | Con **Desktop development with C++** y **Universal Windows Platform tools**. Se usan su CMake y su MSBuild, aunque el PC tenga otros |
| Git | Cualquier versión reciente |
| Python | 3.10 o más nuevo. No se le instala nada |
| PowerShell | La **5.1** que trae Windows. Las órdenes llevan `-ExecutionPolicy Bypass` porque un Windows tal como viene no ejecuta guiones |
| Tu propia ROM | La versión americana 1.0, SHA-1 `e2929e10fccc0aa84e5776227e798abc07cedabf` |
| Una Xbox | En **modo desarrollador**, con un usuario con la sesión iniciada |
