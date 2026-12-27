# Super Smash Bros. en la Xbox — empaquetar el port UWP

**El port UWP de este juego es del autor, no nuestro.** [JRickey/BattleShip](https://github.com/JRickey/BattleShip)
lo lleva en su rama `codex/uwp-perf-trace`, y funciona. Lo que faltaba era todo lo que va entre esa rama y un
paquete instalado en una consola: cómo compilarlo, cómo meter los mosaicos, cómo firmarlo y qué
hace la consola que un escritorio no hace nunca.

Eso es este repositorio: publicar la mitad que es nuestra y decir claramente que la otra no lo
es.

*(English: [README.md](README.md))*

No es una teoría: se ha jugado en dos Xbox Series X desde el 2026-09-20, a 59,9 cuadros por segundo con el paquete de texturas HD, y en una Series S desde diciembre de 2026, a 59,8.

**Para compilarlo e instalarlo: [docs/INSTALL.es.md](docs/INSTALL.es.md)**, de una carpeta vacía al juego en la consola.

## En qué consola se probó

**En una Xbox Series X y en una Xbox Series S**, las dos en modo desarrollador.

- **Series X** — donde se construyó y se midió. Toda cifra de aquí que no nombre una consola sale de
  esta.
- **Series S** — jugado con mando en diciembre de 2026, y **va bien**: es el mismo paquete, sin cambiar
  nada para esta consola. En tres minutos del modo de un jugador, el registro del propio juego da
  **59,8 FPS** de media, con el paquete de texturas HD puesto.

## Qué hay aquí

| | |
|---|---|
| `tools/` | Cuatro guiones que van de una carpeta vacía a un paquete firmado y los datos del juego: descargan, compilan, empaquetan y leen tu ROM, con todo en la versión exacta con la que esto se probó |
| `patches/01-package-all-tiles.patch` | Nuestro único cambio al CMake del autor: la lista de mosaicos era un conjunto fijo de seis nombres, y pasa a ser la carpeta `Assets/` entera, para que ningún mosaico se quede fuera del paquete en silencio |
| `docs/` | [El paso a paso](docs/INSTALL.es.md), [cómo funciona](docs/HOW-IT-WORKS.es.md), [las versiones exactas](docs/DEPENDENCIES.es.md) y [las imágenes del paquete](docs/ASSETS.es.md), en inglés y español |

## Qué **no** hay aquí

Ni ROM, ni archivo `.o2r`, ni binario compilado, ni paquete, y **ningún código del autor** más allá de las
seis líneas de contexto que necesita el parche. Tampoco arte, ni certificado de firma.

## Qué hace falta antes

| | |
|---|---|
| Un PC | Con Windows 10 u 11, Git, Python 3 y Visual Studio 2022. [INSTALL.es.md](docs/INSTALL.es.md) dice qué partes de él |
| Tu propia ROM | *Super Smash Bros.*, la versión americana 1.0. Los datos del juego salen de ella, en tu PC |
| Una Xbox | En modo desarrollador |

## Qué hubo que resolver

Esto es lo que costó tiempo, y nada de ello está en el README del autor. Los guiones ya se ocupan de todo:

| | Síntoma | Arreglo |
|---|---|---|
| 1 | Iba a 41 FPS en una Series X | Hay dos ramas UWP, y nada dice cuál se compila. `codex/uwp-perf-trace` es toda `codex/uwp-xbox` más once cambios: con ella los sombreadores se preparan al arrancar el juego, y no en mitad de una pelea, y sube a 59,9 |
| 2 | `Could not clone vcpkg`, con vcpkg ahí mismo | El entorno de Visual Studio puede dejar `VCPKG_ROOT` apuntando a su propia copia, que no es un clon de Git, y el proyecto la rechaza. Se le pone la de dentro de la carpeta del juego |
| 3 | El proyecto compila con el vcpkg que haya ese día | Se le da el que se probó |
| 4 | La compilación se para porque Python no tiene `PIL` | El proyecto dibuja dos imágenes pequeñas con Pillow mientras se compila. Se le hace un Python aparte que lo lleva, y el tuyo no se toca |
| 5 | Al empaquetar se para con `APPX3207` si una imagen pasa de 200 KB | Es una regla de la Tienda, y la consola no la tiene: esa comprobación se apaga |

## Créditos y licencia

**Casi nada de lo que hace funcionar esto es nuestro.** Este repositorio es una receta que junta trabajo de otros; sin cualquiera de estas piezas no habría port.

| Qué hace | De quién es | Licencia |
|---|---|---|
| **[BattleShip](https://github.com/JRickey/BattleShip)** — el port de *Super Smash Bros.* a PC, **con todo su trabajo de UWP** | **JRickey** y colaboradores | MIT, para lo que es propio del port |
| **[ssb-decomp-re](https://github.com/VetriTheRetri/ssb-decomp-re)** — la decompilación que hay debajo | **VetriTheRetri** y colaboradores | ninguna declarada |
| **[libultraship](https://github.com/Kenix3/libultraship)** — lo que hace de Nintendo 64: gráficos, sonido y mandos | **Kenix3** y colaboradores, en el fork de **JRickey** | MIT |
| **[Torch](https://github.com/HarbourMasters/Torch)** — convierte la ROM en el archivo que lee el juego | **Lywx** y colaboradores, en el fork de **JRickey** | MIT |
| **[uwp-dep](https://github.com/worleydl/uwp-dep)** — SDL2, GLFW, libuwp y Mesa, hechas para UWP | las reúne **Daniel Worley**; Mesa para UWP, de **aerisarn** | cada una la suya: zlib, zlib, zlib y MIT. Lleva además `dxil.dll`, de Microsoft, con las condiciones de Microsoft |
| **[SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB)** — los mandos que reconoce | sus colaboradores | zlib |
| **[Montserrat](https://github.com/JulietaUla/Montserrat)** e **[Inconsolata](https://github.com/cyrealtype/Inconsolata)** — las letras del menú | sus autores | SIL OFL 1.1 |
| **Las bibliotecas con las que se compilan el juego y su herramienta** — Dear ImGui, spdlog, fmt, nlohmann-json, libzip, zlib, bzip2, tinyxml2, yaml-cpp, GLEW, HIDAPI, stb, thread-pool y Prism | sus autores | MIT, BSD, zlib o dominio público; el texto de cada una viene con ella al descargarla |
| **[SSB Reloaded](https://github.com/GhostlyDark/SSB-Reloaded)** — las texturas en alta con las que se jugó. Opcionales, y no van en el paquete | **GhostlyDark** | ver el proyecto |

**La receta de empaquetado, los guiones y esta documentación** son de **Recompilaciones**, bajo la [licencia MIT](LICENSE).

*Super Smash Bros.* es © Nintendo / HAL Laboratory. Este proyecto no está afiliado con ellos, ni con Microsoft, ni con los
autores de los proyectos de arriba, y no distribuye nada que les pertenezca: ver
[`NOTICE.es.md`](NOTICE.es.md). Los titulares de derechos pueden escribir a **jajdpmail@gmail.com**.
