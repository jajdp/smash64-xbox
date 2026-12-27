# Building and installing it

*(Español: [INSTALL.es.md](INSTALL.es.md))*

From an empty folder to the game on the console. Steps 2 to 6 were followed that way, with the commands on this page, before
publishing it. On a 24-thread PC they take about 24 minutes, and most of that needs nobody in front.

## 1. What the PC needs

| | |
|---|---|
| **Windows** | 10 or 11, 64-bit, and some 3 GB free on the drive you build on |
| **[Git](https://git-scm.com/downloads/win)** | Any recent version |
| **[Python](https://www.python.org/downloads/windows/)** | 3.10 or newer. The game's own project uses it while building |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Community is enough, and free. In its installer: the **Desktop development with C++** workload, and under **Individual components**, **Universal Windows Platform tools** (`Microsoft.VisualStudio.ComponentGroup.UWP.Support`), which its search box finds by name |
| **Your own ROM** | *Super Smash Bros.*, the American version 1.0, as a `.z64` file |

If something is missing, the scripts stop at once and say what.

**Every command on this page goes in the same place:**

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From the folder made for this, `C:\smash64`.

## 2. Download everything

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. These lines make the folder, `C:\smash64`, and go into it.

```powershell
mkdir C:\smash64
cd C:\smash64
git clone https://github.com/jajdp/smash64-xbox
powershell -ExecutionPolicy Bypass -File smash64-xbox\tools\preparar.ps1
```

The folder can be another one, as long as its path is short and **has no spaces**.

`preparar.ps1` brings the author's UWP branch of BattleShip and the libraries it is built with, each in the exact version this was
tested with, and applies the patch. Nothing of the game: that part is yours.

**It worked if** it ends with a green line, `todo listo en C:\smash64\game`. If it is cut halfway, run it again: what is
already there is left alone.

## 3. Build the game

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\smash64` (type `cd C:\smash64` first).

```powershell
powershell -ExecutionPolicy Bypass -File smash64-xbox\tools\compilar.ps1
```

This is the long one: about 22 minutes. It shows each part as it finishes, and it runs at low priority, so the PC stays
usable.

**It worked if** the last line is `listo: C:\smash64\game\build-windows\Release\BattleShip.dll`. When a step fails it stops there,
shows the lines that matter and says which file in `C:\smash64\registros` has the rest.

## 4. The certificate

A console only installs signed packages, and the signature is yours. **Once and never again**, create a certificate:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From any folder.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

It stays in your Windows user, and the console does not need a copy.

## 5. The package

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\smash64` (type `cd C:\smash64` first).

```powershell
powershell -ExecutionPolicy Bypass -File smash64-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**It worked if** it ends with `listo: C:\smash64\paquetes\BattleShip-UWP_1.0.0.0_x64.msixbundle`, some 8 MB. Next to it, it leaves
`Microsoft.VCLibs.x64.14.00.appx`, Microsoft's C++ libraries, which the console asks for. If you already had certificates of your
own it stops and lists them: pick one with `-Certificado 'CN=My Xbox packages'`.

The package carries the images the author gave it. To use your own, see [ASSETS.md](ASSETS.md).

## 6. The game's data

They come out of your ROM, on the PC. Put the path of **your** ROM in the line:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\smash64` (type `cd C:\smash64` first).

```powershell
powershell -ExecutionPolicy Bypass -File smash64-xbox\tools\datos.ps1 -Rom 'D:\roms\Super Smash Bros. (USA).z64'
```

It takes a few seconds. **It worked if** it ends with `listo: C:\smash64\datos\BattleShip.o2r`, 12 MB. ⚠ That file **is** the
game: do not share it.

If it says that yours is not the American version 1.0, it is another version, it is modified, or it is a `.n64` or `.v64` file, which
have the same bytes in another order. The one it takes has the SHA-1 `e2929e10fccc0aa84e5776227e798abc07cedabf`.

## 7. Install it

The console has to be in **Developer Mode** ([how to turn it on](https://learn.microsoft.com/windows/uwp/xbox-apps/devkit-activation)),
**with a profile signed in**, and with its portal enabled: in **Dev Home**, on the **Home** tab, **Remote Access Settings**,
tick **Enable Xbox Device Portal** and set a user name and a password. Dev Home shows the address there.

1. On the PC, open that address in a browser: `https://`, the console's numbers and `:11443` at the end. The browser warns that
   the site is not trusted, because the certificate is the console's own: go on anyway, and type that user name and password.
2. On **Home**, under **My games & apps**, press **Add**.
3. Choose `C:\smash64\paquetes\BattleShip-UWP_1.0.0.0_x64.msixbundle` and press **Next**.
4. As a dependency, choose `C:\smash64\paquetes\Microsoft.VCLibs.x64.14.00.appx`, and press **Start**.

**It worked if** **BattleShip** shows up in that list.

## 8. Give it its data

1. On the console, open **BattleShip** once. It goes straight back to Dev Home, because it has no data yet: that first run is what
   creates its folder.
2. In the portal, **File explorer** → **LocalAppData** → the folder that starts with `BattleShip.UWP` → `LocalState` → `BattleShip`.
   Choose `C:\smash64\datos\BattleShip.o2r` there and press **Upload**. ⚠ As it is, not inside a `.zip`: what the console unpacks
   by itself, the game cannot read.
3. Open it again.

**It worked if** the introduction starts. The first seconds are longer than usual: it prepares its shaders. With a controller, the
**View** button opens the port's own menu.

It also works from a USB drive in the console, as `E:\BattleShip\BattleShip.o2r`: the game looks there if the file is not in its
folder.

## 9. The HD textures, if you want them

They are **SSB Reloaded**, by GhostlyDark, and they are optional.

1. Download the version for this port, `ssb-reloaded-v2.0.1-battleship.zip` (210 MB), from
   [its page](https://github.com/GhostlyDark/SSB-Reloaded/releases/tag/v2.0.1). ⚠ **Do not unpack it.**
2. In the portal, in the same `LocalState` → `BattleShip` folder, go into `mods`, or create it if it is not there, and upload the
   `.zip`. ⚠ From a USB drive this one does not work: the game only looks for it there.
3. Close the game and open it again. In its menu (**View** button): **Assets** → **Mods** → **Enable Hi-Res Texture Pack**.

## 10. Update it, or remove it

**A new package**, with new images or because this recipe has changed: `git -C smash64-xbox pull`, then steps 2 (only its last
line), 3 and 5 again, with the version one higher each time — the console refuses a different package with the same number, and a lower
one. Install it on top: the saves, the settings and the data stay.

**Remove it from the console**: in Dev Home, on the game, the **View** button and **Uninstall**. ⚠ It takes everything with it,
**your save** included: it is `LocalState\BattleShip\ssb64_save.bin`.

**From the PC**: delete `C:\smash64`, and the certificate if you do not use it for anything else: in `certmgr.msc`, under
**Personal**, and the copy Windows leaves under **Intermediate Certification Authorities**.

## When it goes wrong

| What you see | What it is |
|---|---|
| `A Visual Studio 2022 le falta: …` | That component is not installed: add it with the Visual Studio Installer |
| `Falta Python 3.10 o más nuevo` | There is no Python, or it is an old one. A new Windows has a `python` that only opens the Store: that is not it |
| `preparar-1-juego` or `preparar-3-vcpkg` fails | There is no connection with GitHub, or it was cut. Run it again |
| The console rejects the package, or installs it and it is still the old one | The version did not go up: step 5 with a higher `-Version` |
| It opens and goes straight back to Dev Home | It has no data: `BattleShip.o2r` is missing from `LocalState\BattleShip`, or it was uploaded inside a `.zip` (step 8). Or nobody is signed in on the console: it happens after every restart |
| The HD textures do not show | The `.zip` is not in `LocalState\BattleShip\mods`, or it was unpacked, or the box in the menu is not ticked |

What the game says about itself is in `LocalState\BattleShip\ssb64.log`.
