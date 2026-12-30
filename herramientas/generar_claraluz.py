"""Relieve y máscaras de Claraluz, con los mismos formatos que generar_calallave.py. El lago está en y = 0: el pueblo al este, la isla de la ermita dentro y la senda de los juncos por el sur.
  control.png: R = distancia al camino (0-6 m) · G = roca · B = bosque · A = arena"""
import sys, numpy as np
from PIL import Image
from generar_terreno import R, muestra, sm, curva, distancia, eje, sal
sal = sal / "claraluz"; sal.mkdir(exist_ok=True)
CAMINO = [curva([(118, 3), (100, 6), (84, 10), (62, 9), (47, 12), (32, 12), (20, 15), (9, 17), (-2, 17), (-8, 12.5)])]
SENDA = [curva([(-2, 17), (-12, 23), (-25, 28), (-38, 27), (-48, 20)]), curva([(31, 11), (29.4, 5), (29, -2), (29, -8), (29.5, -15), (32.6, -20), (30.4, -20)]),      # al embarcadero de Casto
         curva([(62, 9), (64, -8), (72, -22), (75, -30)]),                # a la tintorería
         curva([(32, 12), (38, 26), (37, 40), (37.5, 48)])]               # a la laguna de los nenúfares
ISLA = [curva([(-8, -8), (-10, -11), (-17, -14), (-17, -26)]), curva([(-17, -18), (-27, -17), (-38, -14)])]
PLAZA, NAVE, LENGUA, ISLOTE, LAGUNA = (31, 11), (-17, -21), (-40, -13), (-46, -66), (38, 71)
LLANOS = [(76, -36, 11, 25, 3.0), (88, 9, 15, 30, 2.8)]      # tintorería y arrabal: x, z, radio llano, radio del pie, altura
def orilla(x, z):      # metros desde el agua: positivo en tierra
    n = lambda k, i, o=0: muestra(R[i], x / k + o, z / k + o) - .5
    lago = np.hypot((x + 26) / 1.05, z + 38) - 52 + 7 * n(120, 0, .3) + 3 * n(44, 1, .1)                     # fuera del óvalo grande hay tierra
    lago = np.maximum(lago, 0) * 1.0 + np.minimum(lago, 0)
    isla = np.maximum(17.5 - np.hypot(x - NAVE[0], (z - NAVE[1]) * 1.0), 13.0 - np.hypot(x - LENGUA[0], (z - LENGUA[1]) * 1.05))
    union = 6.5 - np.hypot(np.clip(x, -34, -24) - x, (z + 16)); isla = np.maximum(isla, union); isla = np.maximum(isla, 8.5 - np.hypot(x - ISLOTE[0], z - ISLOTE[1])) + 1.6 * n(30, 1, .6)
    s = np.maximum(lago, isla); q = np.hypot(x - LAGUNA[0], z - LAGUNA[1]) + 1.6 * n(26, 2, .2); poza = np.maximum(q - 20, 4.6 - q)
    return np.where(poza < s, poza, s), np.where(q < 9, 4.6 - q, isla), q
def altura(x, z):
    d = np.minimum.reduce([distancia(x, z, CAMINO), distancia(x, z, SENDA) + .8, distancia(x, z, ISLA) + .5]); s, isla, q = orilla(x, z); n = lambda k, i, o=0: muestra(R[i], x / k + o, z / k + o) - .5
    h = np.where(s < 0, np.where(q < 24, np.maximum(.55 * s, -1.9), np.maximum(.21 * s, -5.5)), .16 * np.minimum(s, 8)) + 1.5 * sm(s, 7, 22)
    r = np.hypot(x, z); tierra = isla < s; h += sm(s, 26, 60) * (n(210, 0, .4) * 6 + 1.5) * tierra; h += sm(r, 80, 240) * sm(s, 20, 100) * (8 + 46 * muestra(R[2], x / 640 + .4, z / 640 + .1))
    llano = np.zeros(x.shape)
    for (cx, cz), rad, y in ((PLAZA, 18, 2.6), (NAVE, 10.5, 1.45)):
        a = 1 - sm(np.hypot(x - cx, z - cz), rad * .8, rad * 1.45); a = a * sm(s, .5, 5); h = h * (1 - a) + y * a; llano = np.maximum(llano, a)
    for lx, lz, ra, rb, ly in LLANOS: a = 1 - sm(np.hypot(x - lx, z - lz) + 4 * n(50, 1, .3), ra, rb); h = h * (1 - a) + ly * a; llano = np.maximum(llano, a)
    a = 1 - sm(np.hypot(x - LENGUA[0], z - LENGUA[1]), 7, 12); h = h * (1 - a) + np.minimum(h, .75) * a
    for z0 in (11.9, -10.9):      # los dos apoyos de la pasarela, a ras de las tablas
        a = (1 - sm(abs(x + 8), 1.9, 3.6)) * (1 - sm(abs(z - z0), 1.5, 3.4)); h = h * (1 - a) + np.maximum(h, .60) * a if z0 < 0 else h * (1 - a) + .60 * a
    fuera = sm(d, 1.4, 7) * (1 - .85 * llano) * sm(s, 3, 10); h += fuera * (n(95, 3) * .34 + n(120, 1, .5) * 1.5)
    aflora = sm(muestra(R[2], x / 120 + .1, z / 120 + .3), .76, .97) * sm(d, 5, 12) * (1 - llano) * sm(s, 7, 14) * tierra; h += aflora * (.6 + 1.0 * muestra(R[3], x / 60 + .3, z / 60))
    h -= .13 * (1 - sm(d, .9, 2.6)) * sm(s, 3, 7)
    return h, d, s, aflora, llano, isla
if __name__ == "__main__":
    cerca = altura(*eje(513, 256))[0]; lejos = altura(*eje(129, 1024))[0]; k = np.arange(513)
    for e in (np.s_[0, :], np.s_[-1, :], np.s_[:, 0], np.s_[:, -1]): cerca[e] = np.interp(k, k[::16], cerca[e][::16])
    cerca.astype("<f4").tofile(sal / "altura_cerca.bin"); lejos.astype("<f4").tofile(sal / "altura_lejos.bin")
    c = (np.arange(1024) + .5) / 1024 * 256 - 128; x, z = np.meshgrid(c, c); h, d, s, af, llano, isla = altura(x, z)
    gy, gx = np.gradient(h, .25); pend = np.hypot(gx, gy); d = np.maximum(d, 6 * sm(np.maximum(abs(x), abs(z)), 122, 127)); d = np.maximum(d, 6 * (1 - sm(s, .5, 3)))
    arena = 1 - sm(s + 4 * (muestra(R[1], x / 40, z / 40) - .5), 1.2, 4.2); arena = np.maximum(arena, 1 - sm(np.hypot(x - LENGUA[0], z - LENGUA[1]) + 3 * (muestra(R[1], x / 30, z / 30) - .5), 8, 13))
    dentro = 1 - sm(np.maximum(abs(x - NAVE[0]) / 8.6, abs(z - NAVE[1]) / 9.4), .92, 1.06)                     # bajo las losas no crece hierba
    roca = np.clip(np.maximum(af + sm(pend, .55, .85) * sm(s, 1, 4), dentro * .95), 0, 1); lejos_de = lambda p, a, b: sm(np.hypot(x - p[0], z - p[1]), a, b)
    bosque = sm(d, 2.4, 6) * lejos_de(PLAZA, 22, 31) * lejos_de(LAGUNA, 22, 30) * sm(s, 10, 17) * (.55 + .45 * sm(muestra(R[1], x / 80, z / 80), .35, .65))
    for lx, lz, ra, rb, ly in LLANOS: bosque = bosque * sm(np.hypot(x - lx, z - lz), ra + 1, ra + 8)
    bosque = bosque * (1 - .95 * sm(np.hypot(x, z), 42, 62) * sm(muestra(R[2], x / 80 + .2, z / 80 + .6), .30, .52))          # claros
    arena = np.maximum(arena, 1.0 * (1 - sm(np.hypot(x - 77.5, z + 35), 6.5, 10.5)))
    Image.fromarray((np.dstack([np.clip(d / 6, 0, 1), roca, bosque, arena]) * 255 + .5).astype("uint8"), "RGBA").save(sal / "control.png")
    print("altura %.1f a %.1f m; lejos hasta %.0f" % (cerca.min(), cerca.max(), lejos.max()))
    fuera = (h < 0) & (np.hypot(x + 26, z + 38) > 70) & (np.hypot(x - 38, z - 71) > 24); print("agua donde no toca:", int(fuera.sum()), "· lejos bajo el agua fuera del lago:", int((lejos < 0).sum()))
    if len(sys.argv) > 1:
        q = np.s_[:, :]; v = np.clip((h + 2) / 14, 0, 1)[q] * 200; som = np.clip(1 - (gx * .7 + gy * .7)[q] * .6, .4, 1.4); mar = (h < 0)[q]
        im = np.dstack([v + 60 * (d < 1.5)[q] + 60 * arena[q], v + 40 * bosque[q] + 45 * arena[q], v + 120 * mar]) * som[..., None]
        Image.fromarray(np.clip(im, 0, 255).astype("uint8")).resize((900, 900)).save(sys.argv[1])
