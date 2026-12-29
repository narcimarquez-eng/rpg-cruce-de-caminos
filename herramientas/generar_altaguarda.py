"""Relieve y máscaras de Altaguarda, con los mismos formatos que generar_terreno.py. El pueblo al sur, abajo; la Guarda, arriba, al norte.
  control.png: R = distancia al camino (0-6 m) · G = roca · B = abetos · A = suelo pisado (plaza y patio de armas)"""
import numpy as np
from PIL import Image
from generar_terreno import R, muestra, sm, curva, distancia, eje, sal
sal = sal / "altaguarda"; sal.mkdir(exist_ok=True)
CURVAS = [curva(c) for c in ([(6, 118), (3, 84), (1, 62), (3, 52), (0, 42)],                                    # del cruce a la plaza
                             [(0, 42), (9, 36), (18, 29), (16, 20), (4, 17), (0, 11), (0, 2), (0, -14)],        # la cuesta, hasta el portón
                             [(0, 42), (-14, 41), (-26, 36), (-37, 35)])]                                       # a casa de los Vharek
ARRIBA, PLAZA, CASA = 10.5, (0, 42), (-38, 36)
def caja(x, z, x0, x1, z0, z1): return np.hypot(np.maximum(np.maximum(x0 - x, x - x1), 0), np.maximum(np.maximum(z0 - z, z - z1), 0))
def altura(x, z):
    d = distancia(x, z, CURVAS); n = lambda k, i, o=0: muestra(R[i], x / k + o, z / k + o) - .5
    h = 2.2 + n(230, 0, .4) * 5 + n(110, 1) * 1.5 + 7 * sm(-z, -34, 8) + 5 * sm(np.abs(x), 34, 66) * sm(z, 0, 40)
    r = np.hypot(x, z); h += sm(r, 82, 240) * (10 + 74 * muestra(R[2], x / 620 + .3, z / 620 + .7) ** 1.5) * (1 - .75 * sm(z, 40, 150))   # sierra al norte, valle al sur
    for (cx, cz), rad, y in ((PLAZA, 17, 2.4), (CASA, 9, 4.6)):
        a = 1 - sm(np.hypot((x - cx) / 1.1, z - cz), rad * .75, rad * 1.6); h = h * (1 - a) + y * a
    c = caja(x, z, -31, 32, -57, 4); a = 1 - sm(c + 7 * n(60, 1, .3) * sm(c, 2.5, 6), 5, 14); h = h * (1 - a) + ARRIBA * a       # la peña de la fortaleza
    s = 1 - sm(d, 1.8, 6.5); cuesta = s * sm(z, 3, 9) * (1 - sm(z, 34, 40)) * sm(x, -9, -5)                                  # el camino sube parejo
    h = h * (1 - cuesta) + np.interp(z, [8, 17, 21, 29, 38], [ARRIBA, 8.6, 7.4, 4.3, 2.4]) * cuesta
    llano = np.maximum(1 - sm(np.hypot(x - PLAZA[0], z - PLAZA[1]), 14, 25), 1 - sm(c, 2, 8)); fuera = sm(d, 1.6, 8) * (1 - llano)
    h += fuera * (n(95, 3) * .34 + n(120, 1, .5) * 1.6)
    aflora = sm(muestra(R[2], x / 120 + .55, z / 120 + .15), .70, .95) * sm(d, 5, 13) * (1 - llano); h += aflora * (.6 + 1.1 * muestra(R[3], x / 60 + .3, z / 60))
    h -= .18 * (1 - sm(d, .9, 2.6)) * (1 - sm(c, 0, 1) * 0)
    patio = np.maximum((1 - sm(caja(x, z, -22, 23, -44, -4), 0, 4)), .8 * (1 - sm(np.hypot(x - PLAZA[0], z - PLAZA[1]), 9, 15)))
    return h, d, aflora, patio, c
if __name__ == "__main__":
    import sys
    cerca = altura(*eje(257, 128))[0]; lejos = altura(*eje(129, 512))[0]; k = np.arange(257)
    for e in (np.s_[0, :], np.s_[-1, :], np.s_[:, 0], np.s_[:, -1]): cerca[e] = np.interp(k, k[::8], cerca[e][::8])
    cerca.astype("<f4").tofile(sal / "altura_cerca.bin"); lejos.astype("<f4").tofile(sal / "altura_lejos.bin")
    c = (np.arange(1024) + .5) / 1024 * 256 - 128; x, z = np.meshgrid(c, c); h, d, af, patio, cj = altura(x, z)
    gy, gx = np.gradient(h, .25); pend = np.hypot(gx, gy); d = np.maximum(d, 6 * sm(np.maximum(abs(x), abs(z)), 105, 116))
    roca = np.clip(af + sm(pend, .55, .9) * sm(d, 1.2, 2.6), 0, 1)
    bosque = sm(np.maximum(np.abs(x) - 30, 0) + 22 * (muestra(R[1], x / 90, z / 90) - .5), 4, 20) * sm(d, 2, 6) * sm(cj, 8, 13) * sm(np.hypot(x - CASA[0], z - CASA[1]), 10, 16)
    bosque = np.maximum(bosque, sm(z, 60, 76) * sm(d, 2, 6))
    Image.fromarray((np.dstack([np.clip(d / 6, 0, 1), roca, bosque, patio]) * 255 + .5).astype("uint8"), "RGBA").save(sal / "control.png")
    print("altura %.1f a %.1f m; lejos hasta %.0f" % (cerca.min(), cerca.max(), lejos.max()))
    if len(sys.argv) > 1:
        q = np.s_[256:768, 256:768]; v = np.clip((h - 0) / 16, 0, 1)[q] * 200; som = np.clip(1 - (gx * .7 + gy * .7)[q] * .6, .4, 1.4)
        im = np.dstack([v + 60 * (d < 1.5)[q] + 50 * roca[q], v + 40 * bosque[q], v + 50 * patio[q]]) * som[..., None]
        Image.fromarray(np.clip(im, 0, 255).astype("uint8")).resize((768, 768)).save(sys.argv[1])
