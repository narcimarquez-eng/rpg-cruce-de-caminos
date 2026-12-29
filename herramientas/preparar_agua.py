"""Une en una lámina lo que necesita el mar: R = cáusticas (agua_t01) · G = espuma (agua_t07) · BA = normal de las ondas (OpenGL).
Uso: python3 preparar_agua.py <waternormals.jpg>"""
import sys, pathlib, numpy as np
from PIL import Image
raiz = pathlib.Path(__file__).parent.parent; N = 512
def cierra(a):      # cada foto se funde en los bordes con ella misma desplazada media lámina
    for e in (0, 1):
        t = np.clip(np.minimum(np.arange(N), N - 1 - np.arange(N)) / 60, 0, 1); t = t * t * (3 - 2 * t); t = t[:, None] if e == 0 else t[None]
        a = a * t + np.roll(a, N // 2, e) * (1 - t)
    return a
def foto(n, lo, hi):      # las láminas vienen con los cuartos cruzados: vuelven a su sitio
    a = cierra(np.roll(np.asarray(Image.open(raiz / "assets/origen" / n).convert("RGB").resize((N, N)), float).min(2), (N // 2, N // 2), (0, 1)))
    a0, a1 = np.percentile(a, [lo, hi]); return np.clip((a - a0) / (a1 - a0), 0, 1)
n = np.asarray(Image.open(sys.argv[1]).convert("RGB").resize((N, N), Image.LANCZOS), float) / 255
im = np.dstack([foto("agua_t01.jpg", 45, 99.5), foto("agua_t07.jpg", 25, 98), n[..., 0], n[..., 1]])
Image.fromarray((im * 255).astype("uint8"), "RGBA").save(raiz / "assets/materiales/agua.png")
