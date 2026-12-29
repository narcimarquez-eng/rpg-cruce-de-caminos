"""Une los mapas de cada capa en dos tiras de cinco (Texture2DArray en Godot): hierba, tierra, roca, empedrado y arena.
  color_altura: RGB = albedo (sRGB) · A = altura
  nra:          RG = normal OpenGL (Y+) · B = rugosidad · A = oclusión   (lineal; el suelo no es metálico)
La hierba definitiva es propia: después hay que pasar empaquetar_pradera.py, que cambia la primera capa.
Uso: python3 empaquetar_terreno.py <carpeta de Poly Haven>"""
import sys, pathlib, numpy as np
from PIL import Image
ph = pathlib.Path(sys.argv[1]); raiz = pathlib.Path(__file__).parent.parent; N = 1024
def lee(p, modo): return np.asarray(Image.open(p).convert(modo).resize((N, N), Image.LANCZOS), float) / 255
def gauss(a, s):      # desenfoque periódico: no crea costuras
    f = np.fft.fftfreq(N); g = np.exp(-2 * (np.pi * s) ** 2 * (f[:, None] ** 2 + f[None] ** 2)); return np.fft.ifft2(np.fft.fft2(a) * g).real
def norma(a): lo, hi = np.percentile(a, [1, 99]); return np.clip((a - lo) / (hi - lo), 0, 1)
def polyhaven(n):
    d = Image.open(ph / f"{n}_disp.png"); d = np.asarray(d.resize((N, N)), float); d = d if d.ndim == 2 else d[..., 0]
    arm, nor = lee(ph / f"{n}_arm.jpg", "RGB"), lee(ph / f"{n}_nor.jpg", "RGB")
    return lee(ph / f"{n}_diff.jpg", "RGB"), norma(d), nor[..., :2], arm[..., 1], arm[..., 0]
def derivada(p):      # solo hay color: altura desde la luminosidad, y de ella normal, rugosidad y oclusión
    c = lee(p, "RGB")
    for eje in (0, 1):  # la foto no cierra: en el borde se funde con ella misma desplazada media lámina
        t = np.clip(np.minimum(np.arange(N), N - 1 - np.arange(N)) / 70, 0, 1); t = t * t * (3 - 2 * t); t = t[:, None, None] if eje == 0 else t[None, :, None]
        c = c * t + np.roll(c, N // 2, eje) * (1 - t)
    y = c @ [.3, .59, .11]
    h = norma(gauss(y, 3) - .75 * gauss(y, 60)); h = norma(gauss(h ** .7, 1.5))
    dx, dy = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2
    n = np.dstack([-dx * 13, dy * 13, np.ones_like(h)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
    return c, h, n[..., :2] * .5 + .5, .93 - .22 * h, np.clip(.45 + .75 * norma(h - gauss(h, 14) + .3 * h), 0, 1)
capas = [polyhaven("leafy_grass"), polyhaven("brown_mud_leaves_01"), polyhaven("mossy_rock"), derivada(raiz / "assets/origen/suelo_t06.jpg"), polyhaven("sand_01")]
def lamina(f, sal):
    im = np.vstack([np.dstack(f(c)) for c in capas])
    Image.fromarray((np.clip(im, 0, 1) * 255 + .5).astype("uint8"), "RGBA").save(raiz / "assets/terreno" / sal)
lamina(lambda c: (c[0], c[1]), "color_altura.png"); lamina(lambda c: (c[2], c[3], c[4]), "nra.png")
for i, c in enumerate(capas):
    y = c[0].mean(2); print(i, "color medio", c[0].mean((0, 1)).round(2), "costura/interior", round(abs(y[:, 0] - y[:, -1]).mean() / abs(np.diff(y, axis=1)).mean(), 2), round(abs(y[0] - y[-1]).mean() / abs(np.diff(y, axis=0)).mean(), 2))
