"""Deja en assets/materiales los mapas de la aldea a su resolución final. Uso: python3 preparar_materiales.py <carpeta de Poly Haven>"""
import sys, pathlib, numpy as np
from PIL import Image
ph = pathlib.Path(sys.argv[1]); sal = pathlib.Path(__file__).parent.parent / "assets/materiales"; sal.mkdir(parents=True, exist_ok=True)
for corto, n, pn in (("piedra", "stone_wall", 1024), ("revoco", "clay_plaster", 512), ("madera", "rough_wood", 1024), ("pizarra", "roof_slates_02", 1024), ("paja", "reed_roof_04", 512), ("teja", "clay_roof_tiles_02", 1024)):
    for m, px in (("diff", 1024), ("nor", pn), ("arm", 512)):
        im = Image.open(ph / f"{n}_{m}.jpg").convert("RGB")
        if corto == "paja":             # la foto trae hierba arriba: se recorta y se vuelve a cerrar en vertical
            a = np.asarray(im.crop((0, 110, im.width, im.height)).resize((1024, 1024), Image.LANCZOS), float)
            t = np.clip(np.minimum(np.arange(1024), 1023 - np.arange(1024)) / 90, 0, 1); t = (t * t * (3 - 2 * t))[:, None, None]
            im = Image.fromarray((a * t + np.roll(a, 512, 0) * (1 - t)).astype("uint8"))
        if m == "diff" and corto in ("revoco", "madera"):   # el color lo ponen los vértices: aquí solo queda el dibujo
            a = np.asarray(im, float); g = a.mean((0, 1)); a = a / g * (215 if corto == "revoco" else 150)
            g = a.mean(2, keepdims=True); im = Image.fromarray(np.clip(g + (a - g) * .6, 0, 255).astype("uint8"))
        im.resize((px, px), Image.LANCZOS).save(sal / f"{corto}_{m}.jpg", quality=92)
