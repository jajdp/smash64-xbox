# Cómo funciona

*(English: [HOW-IT-WORKS.md](HOW-IT-WORKS.md))*

## De quién es cada parte

El objetivo UWP —el punto de entrada de WinRT, la ventana, el backend que dibuja en una consola— es
del autor, en la rama `codex/uwp-perf-trace` de [JRickey/BattleShip](https://github.com/JRickey/BattleShip). Leer esa rama es
cómo se aprende cómo funciona el port, y este repositorio no lo duplica.

Lo que faltaba, y lo que hay aquí, es el camino de esa rama a un paquete firmado en una consola, y el puñado de
comportamientos de la consola que parecen fallos de tu compilación y no lo son.

## El camino, guion por guion

| Guion | Qué hace |
|---|---|
| `preparar.ps1` | Trae la rama, sus tres submódulos y vcpkg, cada uno en un commit y sin su historia. Hace un Python aparte con Pillow dentro y aplica el parche |
| `compilar.ps1` | Compila el juego con Visual Studio 2022: `BattleShip.dll`, el juego entero en forma de biblioteca, y `torch.exe`, la herramienta que lee la ROM |
| `empaquetar.ps1` | Pone el nombre de tu certificado en el manifiesto del autor, compila el programa pequeño que carga esa biblioteca (`uwp\main.cpp`, del autor), y MSBuild lo empaqueta y lo firma todo |
| `datos.ps1` | Comprueba tu ROM y saca de ella los datos del juego, `BattleShip.o2r`, con ese `torch.exe` |

Lo que comparten está en `comun.ps1`: dónde va cada cosa, cómo se encuentra Visual Studio y cómo deja cada paso su registro.

**Los datos tienen que salir de la misma rama que el juego.** La versión de escritorio de BattleShip hace un archivo con el mismo nombre, y
el juego avisa cuando el que encuentra lo hizo otra versión de la herramienta.

## El único cambio de código

El `uwp/CMakeLists.txt` del autor lista por nombre los mosaicos que entran en el paquete: seis.
Cualquier mosaico que añadas más allá de esos seis no se empaqueta, y nada te avisa: la consola
enseña un icono por defecto y ninguna pantalla de carga. El parche sustituye esa lista por lo que
haya en `Assets/`.

Son tres líneas. También son la diferencia entre un paquete que parece un juego y uno que parece
una carga lateral rota, que es por lo que es el cambio que merece publicarse.

## Por qué pasó de 41 a 59,9 cuadros por segundo

El primer paquete, de la rama `codex/uwp-xbox`, iba a 41,2 en una Series X. Parecían las texturas en alta, y no lo eran: sin ellas, 39,9.
El juego dibuja con 74 combinaciones de sombreadores, y construía cada una la primera vez que le hacía falta, en mitad de un cuadro.
`codex/uwp-perf-trace` las construye todas al arrancar, en 3,3 segundos: la misma pelea, con las mismas texturas, a 59,9.

## Lo que estorba al compilar

**`VCPKG_ROOT` puede apuntar a otro vcpkg.** El entorno de Visual Studio puede ponerla en su propia copia, que no es un clon de Git; el
proyecto intenta actualizarla con Git y se para con `Could not clone vcpkg`. Los guiones la ponen en la que han traído ellos.

**El proyecto necesita Pillow, y no lo dice hasta que falla.** Dibuja la flecha y los nombres de los escenarios de un menú mientras se
compila. Los guiones le dan un Python con Pillow en la carpeta del juego, para no instalar nada en el tuyo.

**A un árbol en el que ya se ha compilado no le gusta que lo muevan.** Los proyectos de Visual Studio guardan la ruta completa de la
carpeta en cientos de archivos, y algunos pasos entran en ella por su letra de unidad. Si lo mueves, borra `game\build-windows` y
`game\build-uwp` y compila otra vez.

**MSBuild rechaza las imágenes de más de 200 KB** (`APPX3207`). Es un límite de la Tienda, y lo comprueba un paso que se apaga con
`AppxPackageValidationEnabled=false`; los otros dos ajustes que se le parecen, `AppxValidateAppxManifest` y
`SkipAppxManifestValidation`, son comprobaciones distintas. Una consola en modo desarrollador no tiene ese límite.

## Lo que hace la consola y no hace un escritorio

- **No reemplaza un paquete por otro de la misma versión.** Cada ciclo necesita un número de
  versión nuevo, o instalas y ejecutas la compilación vieja creyendo que has probado la nueva.
- **La carpeta de datos de la app no existe hasta que la app ha corrido una vez.** Subir algo antes
  falla con «cannot find the path».
- **Los archivos subidos dentro de un `.zip` no se pueden leer.** Extraídos por el Device Portal
  quedan con permisos que el AppContainer no abre, y el juego se comporta como si los datos no
  estuvieran.
- **Sin usuario conectado, un paquete se instala y luego no hace nada.** Este se parece exactamente
  a un paquete roto.
- **Las texturas en alta solo se buscan en la carpeta de la aplicación.** El archivo del juego también se encuentra en un disco USB, en
  `E:\BattleShip`; el pack de texturas, no.

## Cómo se verificó esto

El 2026-12-27 se siguió, desde una carpeta vacía, todo lo que [INSTALL.es.md](INSTALL.es.md) hace en el PC, con las órdenes de esa
página y en una ventana que solo conocía Windows, Git, Python y Visual Studio:

- **Descargar, compilar, empaquetar, firmar y sacar los datos de la ROM.** 24 minutos en total, en un PC de 24 hilos que a la vez
  compilaba otros juegos. Repetir `preparar.ps1` no cambia nada.
- **El paquete** lleva los mismos archivos que el que se ha jugado en las consolas, menos cinco imágenes nuestras que llevaba aquel.
  Las siete bibliotecas que no son del propio juego son idénticas, byte a byte.
- **Los datos del juego** tienen los mismos 2159 recursos que el archivo de esas consolas.

**El paquete hecho ese día no se ha instalado en una consola.** El que se ha jugado en ellas se compiló el 2026-09-20 desde el mismo
commit, con los guiones de entonces.
