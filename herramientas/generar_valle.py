"""Relieve y máscaras del Valle Quieto (los tres Sellos), con los formatos de generar_claraluz.py. El agua está en y = 0.
Al sur, el arco por el que se llega; al oeste, la poza y el cortado de la cascada; de la poza sale el cauce, que cruza el valle hacia el este
por el bosque quemado, con tres acequias; al norte, en alto, la torre.
  control.png: R = distancia al camino (0-6 m) · G = roca · B = bosque · A = arena (la orilla y el lecho)"""
import sys, numpy as np
from PIL import Image
from generar_terreno import R, muestra, sm, curva, distancia, eje, sal
sal = sal / "valle"; sal.mkdir(exist_ok=True)
CAMINO = [curva([(2, 118), (2, 100), (-3, 84), (3, 66), (1, 53), (2, 42), (4, 30), (5, 18), (6, 4), (6, -10), (4, -24), (9, -40), (-3, -56), (-1, -74), (2, -83)])]
SENDA = [curva([(4, 27), (-6, 21), (-16, 17), (-26, 17), (-42, 17), (-54, 16), (-65, 13)]), curva([(5, 20), (16, 19), (27, 15), (35, 13)]), curva([(2, 42), (-5, 42)]), curva([(3, 64), (18, 60), (36, 66), (52, 64), (66, 62)])]
POZA, SALTO, ARCO, TORRE, CLARO, ALDEA = (-76, -4), (-76, -23.5), (2, 104), (2, -86), (35, 13), (60, 64)
CAUCE = [curva([(-64, -3), (-52, 1), (-38, -1), (-24, -2), (-12, 1), (6, -1), (20, 1), (33, 0), (46, -4), (62, -7), (90, -4), (118, -10)])]
ACEQUIAS = [curva([(20, 1), (19, 6), (21, 11.5)]), curva([(33, 0), (35, -6), (36, -12)]), curva([(46, -4), (47.5, 2), (47, 8)])]
BARRANCO = [curva([(-22, -124), (-26, -90), (-42, -64), (-38, -36), (-29, -14), (-33.5, 4), (-33.5, 17), (-33.5, 29), (-47, 50), (-42, 74), (-27, 96), (-30, 124)])]      # el tajo que parte el valle
def altura(x, z):
    X = x + 40                                                                                                # la poza y el cortado, con las cuentas de cuando estaban más cerca
    d = np.minimum(distancia(x, z, CAMINO), distancia(x, z, SENDA) + .5); n = lambda k, i, o=0: muestra(R[i], x / k + o, z / k + o) - .5
    r = np.hypot(x, z); h = 2.4 + 2.6 * n(170, 0, .2) + 1.2 * n(90, 1, .6); llano = np.zeros(x.shape)
    monte = sm(-z + .25 * abs(x - 2) * -1, 12, 30) * 5.8; h += monte                                          # el alto de la torre
    borde = np.maximum(abs(x) * .96, abs(z + 2)) + 9 * n(60, 1, .3); h += sm(borde, 104, 124) * 9 * sm(np.hypot(x - 2, z - 120), 6, 17); h += sm(r, 125, 330) * (6 + 40 * muestra(R[2], x / 600 + .7, z / 600 + .2))
    for (cx, cz), rad, y in ((ARCO, 9, 2.9), (TORRE, 14.5, 8.6), (CLARO, 10, 2.3), (ALDEA, 19, 3.1), ((-23.5, 16.5), 5, 2.1), ((-44, 17), 5, 2.1)):
        a = 1 - sm(np.hypot(x - cx, z - cz), rad * .85, rad * 1.5); h = h * (1 - a) + y * a; llano = np.maximum(llano, a)
    # El cortado: una pared al norte y al oeste de la poza
    q = np.hypot((X - (POZA[0] + 40)) / 1.05, z - POZA[1]) + 2.4 * n(26, 1, .4); ang = np.arctan2(z - POZA[1], X - (POZA[0] + 40))
    detras = np.maximum(sm(-(z + 8) , 2, 10) * sm(-X + 11 * n(34, 1, .7) + 5 * n(12, 3, .1), 13, 20), sm(-X - 46, 0, 8) * sm(-z, -22, -12)); alto = 13.4 + 2.5 * n(40, 0, .1) - 1.2 * np.exp(-((X - (SALTO[0] + 40)) / 3.4) ** 2)
    pared = detras * sm(q, 18.2, 20.4 + 1.5 * (n(11, 3, .2) + .5)); h = h * (1 - pared) + np.maximum(h, alto) * pared
    fondo = -2.1 * sm(16.8 - q, 0, 6.5) - .25; cerca = sm(17.6 - q, -2.6, .4); h = h * (1 - cerca) + np.minimum(h, fondo) * cerca
    # El cauce y las acequias, con sus taludes
    c = distancia(x, z, CAUCE) + .9 * n(18, 1, .3); a = distancia(x, z, ACEQUIAS) + .25 * n(9, 1, .5)
    k = 1 - sm(c, 2.3 - .9 * (1 - sm(distancia(x, z, CAMINO), 1.6, 5)), 5.6 + 4.6 * (1 - sm(distancia(x, z, CAMINO), 1.6, 5))); fuera_poza = sm(q, 13, 17); vado = -.85 + .60 * (1 - sm(distancia(x, z, CAMINO), 1.8, 3.6)); h = h * (1 - k * fuera_poza) + np.minimum(h, vado) * k * fuera_poza      # el camino lo cruza por un vado
    k = 1 - sm(a, .8, 2.3); h = h * (1 - k) + np.minimum(h, -.55) * k
    b = distancia(x, z, BARRANCO) + (3.6 * n(26, 1, .2) - .4 + .9 * n(9, 1, .6)) * sm(abs(z - 17), 4, 14); k = 1 - sm(b, 3.5, 5.0); h = h * (1 - k) + np.minimum(h, -3.4) * k
    agua = np.minimum(np.minimum(c - 3.4, a - 1.3), np.minimum(q - 17, b - 4.6))                                               # metros a la orilla
    h += sm(d, 1.4, 7) * (1 - .9 * llano) * sm(agua, 1, 5) * (n(95, 3) * .34 + n(120, 1, .5) * 1.3)
    aflora = sm(muestra(R[2], x / 120 + .35, z / 120 + .6), .78, .97) * sm(d, 5, 12) * (1 - llano) * sm(agua, 3, 7) * (1 - detras); h += aflora * (.6 + 1.1 * muestra(R[3], x / 60 + .3, z / 60))
    h += pared * sm(q, 18, 24) * (.9 * muestra(R[3], x / 38 + .3, z / 38) - .4); h -= .13 * (1 - sm(d, .9, 2.6)) * sm(agua, 1, 4)
    return h, d, agua, np.maximum(aflora, pared * .9 * (1 - sm(q, 24, 30))), llano
if __name__ == "__main__":
    cerca = altura(*eje(513, 256))[0]; lejos = altura(*eje(129, 1024))[0]; k = np.arange(513)
    for e in (np.s_[0, :], np.s_[-1, :], np.s_[:, 0], np.s_[:, -1]): cerca[e] = np.interp(k, k[::16], cerca[e][::16])
    cerca.astype("<f4").tofile(sal / "altura_cerca.bin"); lejos.astype("<f4").tofile(sal / "altura_lejos.bin")
    c = (np.arange(1024) + .5) / 1024 * 256 - 128; x, z = np.meshgrid(c, c); h, d, agua, af, llano = altura(x, z)
    gy, gx = np.gradient(h, .25); pend = np.hypot(gx, gy); d = np.maximum(d, 6 * sm(np.maximum(abs(x), abs(z)), 122, 127)); d = np.maximum(d, 6 * (1 - sm(agua, .3, 2)) * (np.hypot(x - 6, z + 1) > 6))
    arena = 1 - sm(agua + 2.4 * (muestra(R[1], x / 30, z / 30) - .5), -.2, 1.9)
    for px, pz, pr in [(-1.8, -75.6, 1.5), (5.8, -75.6, 1.5), (-1.8, -82.4, 1.5), (5.8, -82.4, 1.5), (-59.8, 10.6, 2.0), (38.6, 16.2, 2.0), (2, -86.6, 2.0), (-26, 14, 2.0)]: arena = np.maximum(arena, 1 - sm(np.hypot(x - px, z - pz), pr, pr + .7))      # tierra pelada bajo losas y Sellos
    roca = np.clip(af + sm(pend, .62, .95) * sm(agua, .5, 2.5), 0, 1); lejos_de = lambda p, a, b: sm(np.hypot(x - p[0], z - p[1]), a, b)
    verde = .55 + .45 * sm(muestra(R[1], x / 80, z / 80), .35, .65)
    quemado = sm(x, 8, 16) * (1 - sm(z, 26, 33)) * sm(z, -30, -22) * (1 - sm(x, 58, 66))                      # aquí los árboles los pone Valle, no Bosque
    bosque = sm(d, 2.6, 6.5) * lejos_de(ARCO, 15, 22) * lejos_de(TORRE, 19, 26) * sm(agua, 4, 8) * verde * (1 - quemado) * lejos_de(ALDEA, 23, 31)
    bosque = bosque * (1 - .95 * sm(np.hypot(x, z), 46, 64) * sm(muestra(R[2], x / 80 + .2, z / 80 + .6), .30, .52))          # claros
    Image.fromarray((np.dstack([np.clip(d / 6, 0, 1), roca, bosque, arena]) * 255 + .5).astype("uint8"), "RGBA").save(sal / "control.png")
    print("altura %.1f a %.1f m; lejos hasta %.0f" % (cerca.min(), cerca.max(), lejos.max()))
    if len(sys.argv) > 1:
        q = np.s_[:, :]; v = np.clip((h + 2) / 18, 0, 1)[q] * 200; som = np.clip(1 - (gx * .7 + gy * .7)[q] * .6, .4, 1.4); mar = (h < 0)[q]
        im = np.dstack([v + 60 * (d < 1.5)[q] + 50 * arena[q] + 50 * quemado[q], v + 40 * bosque[q] + 35 * arena[q], v + 120 * mar]) * som[..., None]
        Image.fromarray(np.clip(im, 0, 255).astype("uint8")).resize((900, 900)).save(sys.argv[1])
