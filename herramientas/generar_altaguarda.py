"""Relieve y máscaras de Altaguarda, con los mismos formatos que generar_calallave.py (256 m). El pueblo al sur, abajo; la Guarda, arriba, al norte.
  control.png: R = distancia al camino (0-6 m) · G = roca · B = abetos · A = suelo pisado (plaza y patio de armas)"""
import numpy as np
from PIL import Image
from generar_terreno import R, muestra, sm, curva, distancia, eje, sal
sal = sal / "altaguarda"; sal.mkdir(exist_ok=True)
CURVAS = [curva(c) for c in ([(4, 128), (3, 112), (-1, 99), (2, 86), (3, 72), (1, 62), (3, 52), (0, 42)],               # del cruce a la plaza, por la barrera
                             [(0, 42), (9, 36), (18, 29), (16, 20), (4, 17), (0, 11), (0, 2), (0, -14)],        # la cuesta, hasta el portón
                             [(0, 42), (-14, 41), (-26, 36), (-37, 35)],                                        # a casa de los Vharek
                             [(0, 42), (12, 44), (23, 46.5), (36, 50), (50, 53), (60, 57)],                      # al cementerio
                             [(-37, 35), (-48, 27), (-56, 17), (-60, 9), (-66, -6), (-76, -14), (-80, -20)],     # a la almenara del oeste y al cuartel
                             [(18, 29), (32, 24), (46, 14), (60, 7), (70, -8), (78, -26), (84, -40)])]           # a las almenaras del este y del norte
ARRIBA, PLAZA, CASA = 10.5, (0, 42), (-38, 36)
LLANOS = [(66, 59, 13, 27, 5.0), (-80, -31, 15, 27, 8.5), (62, 5, 5, 20, 9.0), (-62, 8, 5, 20, 8.6), (86, -44, 6, 20, 13.0), (2, 86, 9, 20, 3.0)]      # cementerio, cuartel, las tres almenaras y la barrera: x, z, radio llano, radio del pie, altura
def caja(x, z, x0, x1, z0, z1): return np.hypot(np.maximum(np.maximum(x0 - x, x - x1), 0), np.maximum(np.maximum(z0 - z, z - z1), 0))
def altura(x, z):
    d = distancia(x, z, CURVAS); n = lambda k, i, o=0: muestra(R[i], x / k + o, z / k + o) - .5
    h = 2.2 + n(230, 0, .4) * 5 + n(110, 1) * 1.5 + 7 * sm(-z, -34, 8) + 5 * sm(np.abs(x), 34, 66) * sm(z, 0, 40)
    r = np.hypot(x, z); h += sm(r, 92, 260) * (10 + 74 * muestra(R[2], x / 620 + .3, z / 620 + .7) ** 1.5) * (1 - .75 * sm(z, 40, 150))   # sierra al norte, valle al sur
    for (cx, cz), rad, y in ((PLAZA, 17, 2.4), (CASA, 9, 4.6)):
        a = 1 - sm(np.hypot((x - cx) / 1.1, z - cz), rad * .75, rad * 1.6); h = h * (1 - a) + y * a
    for lx, lz, ra, rb, ly in LLANOS:
        a = 1 - sm(np.hypot(x - lx, z - lz) + 4 * n(50, 1, .3), ra, rb); h = h * (1 - a) + ly * a
    c = caja(x, z, -31, 32, -57, 4); a = 1 - sm(c + 7 * n(60, 1, .3) * sm(c, 2.5, 6), 5, 14); h = h * (1 - a) + ARRIBA * a       # la peña de la fortaleza
    s = 1 - sm(d, 1.8, 6.5); cuesta = s * sm(z, 3, 9) * (1 - sm(z, 34, 40)) * sm(x, -9, -5)                                  # el camino sube parejo
    h = h * (1 - cuesta) + np.interp(z, [8, 17, 21, 29, 38], [ARRIBA, 8.6, 7.4, 4.3, 2.4]) * cuesta
    llano = np.maximum(1 - sm(np.hypot(x - PLAZA[0], z - PLAZA[1]), 14, 25), 1 - sm(c, 2, 8))
    for lx, lz, ra, rb, ly in LLANOS: llano = np.maximum(llano, 1 - sm(np.hypot(x - lx, z - lz), ra, rb * .8))
    fuera = sm(d, 1.6, 8) * (1 - llano)
    h += fuera * (n(95, 3) * .34 + n(120, 1, .5) * 1.6)
    aflora = sm(muestra(R[2], x / 120 + .55, z / 120 + .15), .70, .95) * sm(d, 5, 13) * (1 - llano); h += aflora * (.6 + 1.1 * muestra(R[3], x / 60 + .3, z / 60))
    h -= .18 * (1 - sm(d, .9, 2.6)) * (1 - sm(c, 0, 1) * 0)
    patio = np.maximum((1 - sm(caja(x, z, -22, 23, -44, -4), 0, 4)), .8 * (1 - sm(np.hypot(x - PLAZA[0], z - PLAZA[1]), 9, 15)))
    for lx, lz, ra, k in ((66, 59, 17, .30), (-80, -31, 8, .95), (62, 5, 4, .8), (-62, 8, 4, .8), (86, -44, 4, .8), (2, 86, 4, .7)):      # pisado: ahí no crecen árboles
        patio = np.maximum(patio, k * (1 - sm(np.hypot(x - lx, z - lz), ra * .7, ra * 1.25)))
    d = np.minimum(d, 1.6 * caja(x, z, -85.4, -74.6, -39, -23.5))                          # el suelo empedrado del cuartel
    return h, d, aflora, patio, c
if __name__ == "__main__":
    import sys
    cerca = altura(*eje(513, 256))[0]; lejos = altura(*eje(129, 1024))[0]; k = np.arange(513)
    for e in (np.s_[0, :], np.s_[-1, :], np.s_[:, 0], np.s_[:, -1]): cerca[e] = np.interp(k, k[::16], cerca[e][::16])
    cerca.astype("<f4").tofile(sal / "altura_cerca.bin"); lejos.astype("<f4").tofile(sal / "altura_lejos.bin")
    c = (np.arange(1024) + .5) / 1024 * 256 - 128; x, z = np.meshgrid(c, c); h, d, af, patio, cj = altura(x, z)
    gy, gx = np.gradient(h, .25); pend = np.hypot(gx, gy); d = np.maximum(d, 6 * sm(np.maximum(abs(x), abs(z)), 122, 127))
    roca = np.clip(af + sm(pend, .55, .9) * sm(d, 1.2, 2.6), 0, 1)
    bosque = sm(np.maximum(np.abs(x) - 30, 0) + 22 * (muestra(R[1], x / 90, z / 90) - .5), 4, 20) * sm(d, 2, 6) * sm(cj, 8, 13) * sm(np.hypot(x - CASA[0], z - CASA[1]), 10, 16)
    bosque = np.maximum(bosque, sm(z + 16 * (muestra(R[1], x / 60 + .4, z / 60) - .5), 60, 76) * sm(d, 3, 8))
    for lx, lz, ra, rb, ly in LLANOS: bosque = bosque * sm(np.hypot(x - lx, z - lz), ra + 4, ra + 11)
    bosque = bosque * (1 - .9 * sm(np.hypot(x, z), 56, 76) * sm(muestra(R[2], x / 80 + .2, z / 80 + .6), .45, .62))          # claros
    Image.fromarray((np.dstack([np.clip(d / 6, 0, 1), roca, bosque, patio]) * 255 + .5).astype("uint8"), "RGBA").save(sal / "control.png")
    print("altura %.1f a %.1f m; lejos hasta %.0f" % (cerca.min(), cerca.max(), lejos.max()))
    if len(sys.argv) > 1:
        q = np.s_[:, :]; v = np.clip((h - 0) / 16, 0, 1)[q] * 200; som = np.clip(1 - (gx * .7 + gy * .7)[q] * .6, .4, 1.4)
        im = np.dstack([v + 60 * (d < 1.5)[q] + 50 * roca[q], v + 40 * bosque[q], v + 50 * patio[q]]) * som[..., None]
        Image.fromarray(np.clip(im, 0, 255).astype("uint8")).resize((900, 900)).save(sys.argv[1])
