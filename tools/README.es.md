# tools/

*(English: [README.md](README.md))*

Se ejecutan en este orden, como dice [`../docs/INSTALL.es.md`](../docs/INSTALL.es.md):

| | |
|---|---|
| `preparar.ps1` | Descarga el proyecto del juego y aquello con lo que se compila, y aplica el parche |
| `compilar.ps1` | Compila el juego. Si se corta, o si cambias algo, sigue por donde iba |
| `empaquetar.ps1 -Version 1.0.0.0` | Lo empaqueta y lo firma con tu certificado |
| `datos.ps1 -Rom <tu ROM>` | Saca de tu ROM los datos del juego |

`comun.ps1` es lo que comparten; no se ejecuta solo.

No hay ninguna ruta que cambiar: todo va en la carpeta que contiene a este repositorio. Cada paso deja todo lo que dice en
`registros\`, al lado.

`-Version` tiene que subir en cada paquete. La consola no reemplaza un paquete instalado por otro que
lleve la misma versión, y el fallo se parece a que la compilación nueva está rota.
