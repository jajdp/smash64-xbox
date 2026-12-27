# Compilarlo e instalarlo

*(English: [INSTALL.md](INSTALL.md))*

De una carpeta vacía al juego en la consola. Los pasos del 2 al 6 se siguieron así, con las órdenes de esta página, antes de
publicarla. En un PC de 24 hilos tardan unos 24 minutos, casi todos sin nadie delante.

## 1. Qué hace falta en el PC

| | |
|---|---|
| **Windows** | 10 u 11, de 64 bits, y unos 3 GB libres en el disco donde se compile |
| **[Git](https://git-scm.com/downloads/win)** | Cualquier versión reciente |
| **[Python](https://www.python.org/downloads/windows/)** | 3.10 o más nuevo. Lo usa el propio proyecto del juego al compilarse |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Basta la Community, que es gratuita. En su instalador: la carga de trabajo **Desktop development with C++** (Desarrollo para el escritorio con C++) y, en **Componentes individuales**, **Universal Windows Platform tools** (`Microsoft.VisualStudio.ComponentGroup.UWP.Support`), que su buscador encuentra por el nombre |
| **Tu propia ROM** | *Super Smash Bros.*, la versión americana 1.0, en un archivo `.z64` |

Si falta algo, los guiones se paran al momento y dicen qué.

**Todas las órdenes de esta página van en el mismo sitio:**

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde la carpeta hecha para esto, `C:\smash64`.

## 2. Descargarlo todo

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Estas líneas hacen la carpeta, `C:\smash64`, y entran en ella.

```powershell
mkdir C:\smash64
cd C:\smash64
git clone https://github.com/jajdp/smash64-xbox
powershell -ExecutionPolicy Bypass -File smash64-xbox\tools\preparar.ps1
```

La carpeta puede ser otra, con tal de que su ruta sea corta y **no lleve espacios**.

`preparar.ps1` trae la rama UWP de BattleShip que hizo su autor y las bibliotecas con las que se compila, cada una en la versión
exacta con la que esto se probó, y aplica el parche. Nada del juego: esa parte la pones tú.

**Ha ido bien si** termina con una línea verde, `todo listo en C:\smash64\game`. Si se corta a medias, ejecútalo otra vez: lo que
ya está se queda como está.

## 3. Compilar el juego

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde `C:\smash64` (escribe antes `cd C:\smash64`).

```powershell
powershell -ExecutionPolicy Bypass -File smash64-xbox\tools\compilar.ps1
```

Es el paso largo: unos 22 minutos. Va diciendo cada parte que termina, y corre con prioridad baja, así que el PC se puede
seguir usando.

**Ha ido bien si** la última línea es `listo: C:\smash64\game\build-windows\Release\BattleShip.dll`. Si un paso falla, se para ahí,
enseña las líneas que importan y dice en qué archivo de `C:\smash64\registros` está el resto.

## 4. El certificado

La consola solo instala paquetes firmados, y la firma es tuya. **Una vez y nunca más**, crea un certificado:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde cualquier carpeta.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

Se queda en tu usuario de Windows, y la consola no necesita copia.

## 5. El paquete

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde `C:\smash64` (escribe antes `cd C:\smash64`).

```powershell
powershell -ExecutionPolicy Bypass -File smash64-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**Ha ido bien si** termina con `listo: C:\smash64\paquetes\BattleShip-UWP_1.0.0.0_x64.msixbundle`, de unos 8 MB. Al lado deja
`Microsoft.VCLibs.x64.14.00.appx`, las bibliotecas de C++ de Microsoft, que la consola pide. Si ya tenías certificados tuyos, se para y
los enseña: elige uno con `-Certificado 'CN=My Xbox packages'`.

El paquete lleva las imágenes que le puso su autor. Para usar las tuyas, [ASSETS.es.md](ASSETS.es.md).

## 6. Los datos del juego

Salen de tu ROM, en el PC. En la línea va la ruta de **tu** ROM:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde `C:\smash64` (escribe antes `cd C:\smash64`).

```powershell
powershell -ExecutionPolicy Bypass -File smash64-xbox\tools\datos.ps1 -Rom 'D:\roms\Super Smash Bros. (USA).z64'
```

Son unos segundos. **Ha ido bien si** termina con `listo: C:\smash64\datos\BattleShip.o2r`, 12 MB. ⚠ Ese archivo **es** el juego:
no lo compartas.

Si dice que la tuya no es la versión americana 1.0, es otra versión, está modificada, o es un archivo `.n64` o `.v64`, que llevan los
mismos bytes en otro orden. La que vale tiene el SHA-1 `e2929e10fccc0aa84e5776227e798abc07cedabf`.

## 7. Instalarlo

La consola tiene que estar en **modo desarrollador** ([cómo se activa](https://learn.microsoft.com/windows/uwp/xbox-apps/devkit-activation)),
**con un perfil iniciado** y con su portal encendido: en **Dev Home**, pestaña **Home**, **Remote Access Settings**, marca **Enable Xbox
Device Portal** y pon un usuario y una contraseña. Dev Home enseña ahí la dirección.

1. En el PC, abre esa dirección en un navegador: `https://`, los números de la consola y `:11443` al final. El navegador avisa de que el
   sitio no es de confianza, porque el certificado es el de la propia consola: sigue adelante, y escribe ese usuario y esa contraseña.
2. En **Home**, bajo **My games & apps**, pulsa **Add**.
3. Elige `C:\smash64\paquetes\BattleShip-UWP_1.0.0.0_x64.msixbundle` y pulsa **Next**.
4. Como dependencia, elige `C:\smash64\paquetes\Microsoft.VCLibs.x64.14.00.appx`, y pulsa **Start**.

**Ha ido bien si** **BattleShip** aparece en esa lista.

## 8. Darle sus datos

1. En la consola, abre **BattleShip** una vez. Vuelve enseguida a Dev Home, porque todavía no tiene datos: esa primera vez es la que crea
   su carpeta.
2. En el portal, **File explorer** → **LocalAppData** → la carpeta que empieza por `BattleShip.UWP` → `LocalState` → `BattleShip`. Elige
   ahí `C:\smash64\datos\BattleShip.o2r` y pulsa **Upload**. ⚠ Tal cual, no dentro de un `.zip`: lo que la consola descomprime por su
   cuenta, el juego no lo puede leer.
3. Ábrelo otra vez.

**Ha ido bien si** empieza la introducción. Los primeros segundos tarda algo más: prepara sus sombreadores. Con el mando, el botón
**View** abre el menú del propio port.

También funciona desde un disco USB puesto en la consola, como `E:\BattleShip\BattleShip.o2r`: el juego mira ahí si el archivo no está en
su carpeta.

## 9. Las texturas en alta, si las quieres

Son **SSB Reloaded**, de GhostlyDark, y son opcionales.

1. Descarga la versión para este port, `ssb-reloaded-v2.0.1-battleship.zip` (210 MB), de
   [su página](https://github.com/GhostlyDark/SSB-Reloaded/releases/tag/v2.0.1). ⚠ **No la descomprimas.**
2. En el portal, en la misma carpeta `LocalState` → `BattleShip`, entra en `mods`, o créala si no está, y sube el `.zip`. ⚠ Este, desde un
   disco USB no funciona: el juego solo lo busca ahí.
3. Cierra el juego y ábrelo otra vez. En su menú (botón **View**): **Assets** → **Mods** → **Enable Hi-Res Texture Pack**.

## 10. Actualizarlo o quitarlo

**Un paquete nuevo**, con otras imágenes o porque esta receta ha cambiado: `git -C smash64-xbox pull`, y otra vez los pasos 2 (solo su
última línea), 3 y 5, con la versión un número más alta cada vez: la consola no acepta otro paquete con el mismo número, ni uno más bajo.
Se instala encima: las partidas, los ajustes y los datos se quedan.

**Quitarlo de la consola**: en Dev Home, sobre el juego, el botón **View** y **Uninstall**. ⚠ Se lo lleva todo, **también tu
partida**: es `LocalState\BattleShip\ssb64_save.bin`.

**Quitarlo del PC**: borra `C:\smash64`, y el certificado si no lo usas para nada más: en `certmgr.msc`, en **Personal**, y la copia que
Windows deja en **Entidades de certificación intermedias**.

## Si algo falla

| Qué se ve | Qué es |
|---|---|
| `A Visual Studio 2022 le falta: …` | Ese componente no está instalado: se añade con el instalador de Visual Studio |
| `Falta Python 3.10 o más nuevo` | No hay Python, o es uno viejo. Un Windows nuevo trae un `python` que solo abre la Tienda: ese no es |
| Falla `preparar-1-juego` o `preparar-3-vcpkg` | No hay conexión con GitHub, o se cortó. Ejecútalo otra vez |
| La consola rechaza el paquete, o lo instala y sigue siendo el de antes | La versión no ha subido: el paso 5 con un `-Version` más alto |
| Se abre y vuelve al momento a Dev Home | No tiene datos: falta `BattleShip.o2r` en `LocalState\BattleShip`, o se subió dentro de un `.zip` (el paso 8). O no hay nadie con la sesión iniciada en la consola: pasa después de cada reinicio |
| Las texturas en alta no salen | El `.zip` no está en `LocalState\BattleShip\mods`, o se descomprimió, o la casilla del menú está sin marcar |

Lo que el juego cuenta de sí mismo está en `LocalState\BattleShip\ssb64.log`.
