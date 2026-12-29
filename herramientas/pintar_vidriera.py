"""Dibuja los vidrios emplomados de Claraluz: assets/materiales/vidriera.png, 1024x512. Izquierda, el rosetón (a color); derecha, una lanceta en gris que cada vidrio tiñe."""
import pathlib, numpy as np
from PIL import Image
N, K = 512, 2; r = np.random.default_rng(5); y, x = np.mgrid[0:N * K, 0:N * K] / (N * K) * 2 - 1
ap = lambda d, g: np.clip((np.abs(d) - g) / .006, 0, 1)
def ruido(shape, q):
    a = r.normal(size=(q, q)); return np.asarray(Image.fromarray(a.astype("f4")).resize(shape[::-1], Image.BICUBIC))
# --- Rosetón: ojo, doce pétalos y corona
rad, ang = np.hypot(x, y), (np.arctan2(y, x) / (2 * np.pi)) % 1; col = np.zeros((*rad.shape, 3)); pl = np.ones(rad.shape)
P = {"a": (1, .60, .10), "r": (.92, .12, .10), "v": (.16, .74, .30), "z": (.10, .34, .95), "c": (.25, .75, .95), "m": (.60, .22, .95)}; hx = lambda k: np.array(P[k])
for k, (r0, r1, n, giro, tonos) in enumerate([(0, .17, 1, 0, "m"), (.17, .34, 6, .5, "ma"), (.34, .60, 12, 0, "azv"), (.60, .80, 24, .5, "zcar"), (.80, .985, 24, 0, "vzma")]):
    q = (rad >= r0) & (rad < r1); i = np.floor(ang * n + giro).astype(int) % n; f = (ang * n + giro) % 1; paleta = np.array([hx(tonos[j % len(tonos)]) * r.uniform(.75, 1.1) for j in range(n)]); col[q] = paleta[i][q]
    pl = np.where(q, pl * ap(rad - r0, .011) * ap(rad - r1, .011), pl)
    if n > 1: pl = np.where(q, pl * ap(np.minimum(f, 1 - f) * 2 * np.pi * rad / n, .010), pl)
for a in np.arange(12) / 12 * 2 * np.pi:                                                                 # medallones entre los pétalos
    d = np.hypot(x - .47 * np.cos(a + .26), y - .47 * np.sin(a + .26)); q = d < .075; col[q] = hx("r" if int(round(a / .5236)) % 2 else "a"); pl = np.where(q, 1, pl) * ap(d - .075, .009)
pl *= rad < .985
# --- Lanceta: rombos con medallones
u, v = x, y * 2; g = np.ones(u.shape); val = np.zeros(u.shape); a, b = (u * 2.2 + v * 1.5), (u * 2.2 - v * 1.5); ia, ib = np.floor(a).astype(int), np.floor(b).astype(int); T = r.uniform(.45, 1.1, (40, 40)); val = T[ia % 40, ib % 40]
for f in (a % 1, b % 1): g *= ap(np.minimum(f, 1 - f) * .42, .018)
for cy in (-1.2, 0, 1.2):
    d = np.hypot(u, v - cy); q = d < .52; val = np.where(q, np.where(d < .22, 1.25, .62 + .25 * (np.floor((np.arctan2(v - cy, u) / 6.2832 % 1) * 8) % 2)), val); g = np.where(q, 1, g); g *= ap(d - .52, .02) * ap(d - .22, .016)
g *= ap(np.abs(u) - .93, .02)
liso = np.clip(1 + .13 * ruido(rad.shape, 40) + .06 * ruido(rad.shape, 160), .5, 1.4)[..., None]
izq = np.where(pl[..., None] > 0, col * liso, 0) * pl[..., None] + .035 * (1 - pl[..., None]); der = (val[..., None] * liso).repeat(3, 2) * g[..., None] + .035 * (1 - g[..., None])
im = np.hstack([izq, der]); Image.fromarray((np.clip(im, 0, 1) * 255).astype("uint8")).resize((1024, 512), Image.LANCZOS).save(pathlib.Path(__file__).parent.parent / "assets/materiales/vidriera.png")
