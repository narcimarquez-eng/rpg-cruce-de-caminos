"""Relieve y máscaras de La Cumbre: la llegada, la calzada del viento, el almacén con sus dos balcones y sus dos galerías, el hueco del puente y el regazo del Coloso. Mismos formatos que generar_umbral.py y mismas medidas que mundo/plano_cumbre.gd."""
import sys, numpy as np
from PIL import Image
from generar_terreno import R, muestra, sm, eje, sal
sal = sal / "cumbre"; sal.mkdir(exist_ok=True)
SALAS = [(0, 108, 8, 0), (-33, -14, 8, 7), (33, -14, 8, 7), (0, 47, 8, 0), (0, 14, 15, 4), (-31, 14, 8, 6), (31, 14, 8, 6), (0, -30, 20, 8)]
PASOS = [((0, 102, 0, 53), 3.4, 0, 1, 0, 0), ((-32, 8, -32, -8), 2.7, 3, 13, 6, 7), ((32, 8, 32, -8), 2.7, 3, 13, 6, 7), ((0, 40, 0, 30), 3.3, 2, 10, 0, 4), ((-13, 15, -25, 15), 3.3, 4, 8, 4, 6), ((13, 15, 25, 15), 3.3, 4, 8, 4, 6)]
def altura(x, z):
    n = lambda k, i, o=0: muestra(R[i], x / k + o, z / k + o) - .5
    borde = 1.1 + 2.0 * n(13, 1, .2) + .8 * n(5, 3, .1); D = np.full(x.shape, 1e3); H = np.zeros(x.shape)
    def pon(d, h): nonlocal D, H; H = np.where(d < D, h, H); D = np.minimum(D, d)
    for (a, b, c, e), w, s0, s1, h0, h1 in PASOS:
        L = np.hypot(c - a, e - b); u = ((x - a) * (c - a) + (z - b) * (e - b)) / L; v = abs((x - a) * (e - b) - (z - b) * (c - a)) / L
        pon(np.maximum(v - w - .3 * borde, np.maximum(-u, u - L)), h0 + (h1 - h0) * np.clip((u - s0) / (s1 - s0), 0, 1))
    puente = sm(abs(x), 6, 3.5) * (z > -12) * (z < 3)                    # en el hueco del puente, el borde no se come el paso
    for a, b, r, h in SALAS: pon(np.hypot(x - a, z - b) - r - borde * (1 - .8 * puente), h)
    fuera = np.maximum(D, 0); h = H - 40 * sm(fuera, .25, 6.5) ** .8 - .5 * sm(fuera, 0, .8) + sm(fuera, .8, 3) * 5 * n(9, 3, .4)
    h = np.where(puente * (D > .1) > .5, np.minimum(h, H - 12 * sm(fuera, .1, 1.2)), h)
    return np.maximum(h, -30), D
if __name__ == "__main__":
    altura(*eje(513, 256))[0].astype("<f4").tofile(sal / "altura_cerca.bin"); np.full((129, 129), -30., "<f4").tofile(sal / "altura_lejos.bin")
    c = (np.arange(1024) + .5) / 1024 * 256 - 128; x, z = np.meshgrid(c, c); h, D = altura(x, z)
    polvo = .6 * muestra(R[1], (x * .8 + z * .6) / 71 + .5, (z * .8 - x * .6) / 71) + .4 * muestra(R[3], (x * .6 - z * .8) / 23, (z * .6 + x * .8) / 23)
    roca = np.maximum(sm(D, -.25, .25), .5 * sm(polvo, .62, .75)); piso = (1 - sm(D, -.7, -.1)) * (1 - .7 * sm(polvo, .60, .74))
    tramo = ((abs(x) < 3.2) & (z > 31) & (z < 39)) | ((abs(z - 15) < 3.2) & (abs(abs(x) - 19) < 2.6)) | (np.hypot(x, z - 15) < 4.6) | (np.hypot(x, z + 30) < 6.0); camino = np.where(tramo, 0, 1 - piso)
    Image.fromarray((np.dstack([camino, np.clip(roca, 0, 1), np.zeros_like(h), (D < .3) * 1.]) * 255 + .5).astype("uint8"), "RGBA").save(sal / "control.png")
    print("altura %.1f a %.1f m" % (h.min(), h.max()))
