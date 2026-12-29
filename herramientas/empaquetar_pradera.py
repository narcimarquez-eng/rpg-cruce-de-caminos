"""Pone la pradera de herramientas/blender/pradera.py en el juego: capa 0 del suelo y prado_matas.png.
Uso: python3 empaquetar_pradera.py <carpeta con lo que ha pintado pradera.py>"""
import sys, pathlib, shutil, numpy as np
from PIL import Image
P = pathlib.Path(sys.argv[1]); T = pathlib.Path(__file__).parent.parent / "assets/terreno"; N = 1024
lee = lambda f, m="RGB": np.asarray(Image.open(P / f).convert(m), float) / 255
def gauss(a, s):
    f = np.fft.fftfreq(a.shape[0]); g = np.exp(-2 * (np.pi * s) ** 2 * (f[:, None] ** 2 + f[None] ** 2)); return np.fft.ifft2(np.fft.fft2(a) * g).real
aviva = lambda c: np.clip(np.clip(c, 0, 1) ** 2.2 * [2.0, 2.15, 3.2], 0, 1) ** (1 / 2.2)      # el juego expone más oscuro que Blender
c, n, h = lee("prado_diff.png"), lee("prado_nor.png")[..., :2], lee("prado_alt.png", "L")
for i in (0, 1): n[..., i] = np.clip(.5 + (n[..., i] - gauss(n[..., i], 40)) * .85, 0, 1)      # sin la inclinación de conjunto
h = np.clip(.5 + (h - gauss(h, 60)) * .9 + (gauss(h, 60) - h.mean()) * .4, 0, 1); ao = np.clip(.45 + .75 * (h - gauss(h, 12) + .4), 0, 1)
for f, capa in (("color_altura.png", np.dstack([aviva(c), h])), ("nra.png", np.dstack([n, .94 - .22 * h, ao]))):
    a = np.asarray(Image.open(T / f)).copy(); a[:N] = (np.clip(capa, 0, 1) * 255 + .5).astype("uint8"); Image.fromarray(a, "RGBA").save(T / f)
A = np.zeros((1024, 2048, 4))
for k in range(4): A[k // 2 * 512:k // 2 * 512 + 512, k % 2 * 1024:k % 2 * 1024 + 1024] = np.asarray(Image.open(P / f"_m{k}.png").convert("RGBA"), float) / 255
rgb, a = A[..., :3].copy(), A[..., 3]; lleno = a > .3; suma, peso = rgb * lleno[..., None], lleno.astype(float)       # el color se extiende bajo lo transparente: sin halos al alejarse
for s in (2, 4, 8, 16, 32):
    q = np.dstack([np.asarray(Image.fromarray(x).resize((2048 // s, 1024 // s), Image.BOX).resize((2048, 1024), Image.BILINEAR)) for x in [*(suma[..., i].astype("f4") for i in range(3)), peso.astype("f4")]]); m = (~lleno) & (q[..., 3] > .02); rgb[m] = q[m][:, :3] / q[m][:, 3:]; lleno |= m
rgb[~lleno] = rgb[a > .5].mean(0); Image.fromarray((np.dstack([aviva(rgb), a]).clip(0, 1) * 255 + .5).astype("uint8"), "RGBA").save(T / "prado_matas.png")
shutil.copy(P / "prado_mata.glb", T.parent / "modelos/prado_mata.glb"); print("capa 0", aviva(c).mean((0, 1)).round(3))
