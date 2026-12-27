# The package's images

*(Español: [ASSETS.es.md](ASSETS.es.md))*

**There is nothing you have to do here.** The package comes out with the six images the author's branch already has: the icon and
its variants. This repository adds none: the ones on the real console were made from *Super Smash Bros.*'s own art, which belongs to
Nintendo ([`../NOTICE.md`](../NOTICE.md)).

## Putting your own

1. Copy your PNG files into `C:\smash64\game\uwp\Assets`, with the names in the table. The ones the author already had are
   replaced.
2. Make the package again, step 5 of [INSTALL.md](INSTALL.md#5-the-package), with a **higher** `-Version`: with the same one, the console
   keeps the old images.

| File | Size | What the console does with it |
|---|---|---|
| `Square150x150Logo.scale-200.png` | 300×300 | **The tile you see** in My games & apps. The author has one |
| `SplashScreen.scale-200.png` | 1240×600 | **The loading screen.** The author has none: if this file is there, `empaquetar.ps1` declares it in the manifest |
| `Square44x44Logo.scale-200.png` | 88×88 | The small icon, in lists. The author has one |
| `StoreLogo.png` | 50×50 | The package's logo. The author has one |

The first two are the ones that matter. Things that are easy to get wrong:

- **Exact sizes.** The console does not rescale them for you; an odd size shows up cropped or padded.
- **PNG, with real transparency where you want it.** `BackgroundColor` in the manifest is `transparent`: the dashboard shows
  through whatever is transparent in your image.
- **No text inside the file.** A PNG exported by a screenshot tool can carry a path or a machine name, which is a strange thing to
  hand over along with an image.

To go back to the author's, `git -C C:\smash64\game checkout -- uwp/Assets`, and take away the ones you added.
