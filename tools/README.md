# tools/

*(Español: [README.es.md](README.es.md))*

Run them in this order, as [`../docs/INSTALL.md`](../docs/INSTALL.md) says:

| | |
|---|---|
| `preparar.ps1` | Downloads the game's project and what it is built with, and applies the patch |
| `compilar.ps1` | Builds the game. If it is cut, or you change something, it goes on from where it was |
| `empaquetar.ps1 -Version 1.0.0.0` | Packages it and signs it with your certificate |
| `datos.ps1 -Rom <your ROM>` | Gets the game's data out of your ROM |

`comun.ps1` is what they share; it is not run on its own.

There is no path to edit: everything goes in the folder that contains this repository. Each step leaves everything it says in
`registros\`, next to it.

`-Version` has to go up with every package. The console will not replace an installed package with
another one carrying the same version, and the failure looks like the new build is broken.
