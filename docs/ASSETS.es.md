# Las imágenes del paquete

*(English: [ASSETS.md](ASSETS.md))*

**Aquí no hay nada que tengas que hacer.** El paquete sale con las seis imágenes que ya trae la rama del autor: el icono y sus
variantes. Este repositorio no pone ninguna: las de la consola de verdad se hicieron con el arte de *Super Smash Bros.*, que es de
Nintendo ([`../NOTICE.es.md`](../NOTICE.es.md)).

## Poner las tuyas

1. Copia tus PNG en `C:\smash64\game\uwp\Assets`, con los nombres de la tabla. Los que ya tenía el autor se sustituyen.
2. Vuelve a hacer el paquete, el paso 5 de [INSTALL.es.md](INSTALL.es.md#5-el-paquete), con un `-Version` **más alto**: con el mismo, la
   consola se queda con las imágenes de antes.

| Archivo | Tamaño | Qué hace la consola con él |
|---|---|---|
| `Square150x150Logo.scale-200.png` | 300×300 | **El mosaico que se ve** en Mis juegos y aplicaciones. El autor trae uno |
| `SplashScreen.scale-200.png` | 1240×600 | **La pantalla de carga.** El autor no trae ninguna: si este archivo está, `empaquetar.ps1` la declara en el manifiesto |
| `Square44x44Logo.scale-200.png` | 88×88 | El icono pequeño, en las listas. El autor trae uno |
| `StoreLogo.png` | 50×50 | El logotipo del paquete. El autor trae uno |

Los dos primeros son los que importan. Tres cosas en las que es fácil equivocarse:

- **Medidas exactas.** La consola no los reescala por ti; una medida rara sale recortada o con bordes.
- **PNG, con transparencia de verdad donde la quieras.** `BackgroundColor` en el manifiesto es `transparent`: por lo que sea
  transparente en tu imagen se ve el panel de la consola.
- **Sin textos dentro del archivo.** Un PNG sacado con una herramienta de capturas puede llevar una ruta o el nombre del equipo, que
  es una cosa rara de entregar junto con una imagen.

Para volver a las del autor, `git -C C:\smash64\game checkout -- uwp/Assets`, y aparta las que añadiste.
