"""Relieve y máscaras de Cantalba, con los mismos formatos que generar_terreno.py. El pueblo al este; el Árbol Madre y la hondonada de sus raíces, al oeste.
  control.png: R = distancia al camino (0-6 m) · G = roca · B = bosque · A = suelo pisado"""
import sys, numpy as np
from PIL import Image
from generar_terreno import R, muestra, sm, curva, distancia, eje, sal
sal = sal / "cantalba"; sal.mkdir(exist_ok=True)
CAMINO = [curva(c) for c in ([(118, 4), (84, 14), (62, 10), (46, 13), (28, 12), (14, 8), (3, 3), (-4.5, -6), (-9, -12.5), (-13, -18.5)],)]
SENDA = [curva(c) for c in ([(26, 14), (18, 26), (2, 34), (-18, 37), (-33, 29), (-38, 14), (-22, 5), (0, 2)],          # el rastro, dando la vuelta por el bosque
                           [(18, 26), (23, 38), (18, 50), (6, 56), (-10, 53), (-18, 37)],                             # a la charca de los polluelos
                           [(46, 13), (51, -4), (55, -20), (51, -36), (55, -50), (58, -58)],                          # por la espesura, al corro de los músicos
                           [(46, 13), (47, 28), (55, 42), (61, 52), (64, 58)],                                        # al árbol de la urraca
                           [(-38, 14), (-52, 14), (-64, 9), (-74, 8)])]                                               # a las jaulas colgadas
PLAZA, CLARO, HONDO, ARBOL = (28, 12), (0, 2), (-17, -24), (-35, -31)
SUELO, PUEBLO = -1.4, 3.0
LLANOS = [(58, -62, 9, 20, 4.2), (64, 61, 9, 20, 4.4), (-75, 8, 10, 22, 3.8), (86, 12, 15, 30, 3.4), (6, 57, 6, 17, 2.6)]      # corro, urraca, jaulas, arrabal y charca: x, z, radio llano, radio del pie, altura
def altura(x, z):
    n = lambda k, i, o=0: muestra(R[i], x / k + o, z / k + o) - .5
    d = np.minimum(distancia(x, z, CAMINO), distancia(x, z, SENDA) + 1.0)
    h = 3.0 + n(210, 0, .2) * 6 + n(90, 1, .4) * 2.4; r = np.hypot(x, z); h += sm(r, 80, 240) * (6 + 44 * muestra(R[2], x / 640 + .1, z / 640 + .4))
    llano = np.zeros(x.shape)
    for (cx, cz), rad, y in ((PLAZA, 19, PUEBLO), (CLARO, 10, 2.6), (ARBOL, 9, 4.0)):
        a = 1 - sm(np.hypot(x - cx, z - cz), rad * .7, rad * 1.7); h = h * (1 - a) + y * a; llano = np.maximum(llano, a)
    for lx, lz, ra, rb, ly in LLANOS:
        a = 1 - sm(np.hypot(x - lx, z - lz) + 4 * n(50, 1, .3), ra, rb); h = h * (1 - a) + ly * a; llano = np.maximum(llano, a)
    dc = distancia(x, z, CAMINO); fuera = sm(d, 1.5, 8) * (1 - .85 * llano); h += fuera * (n(95, 3) * .36 + n(120, 1, .5) * 2.0)
    q = np.hypot(x - HONDO[0], z - HONDO[1]); f = q + 2.2 * n(46, 1, .7) * sm(q, 9, 13)                       # la hondonada y su borde de roca
    borde = h + 3.6 * sm(f, 14.8, 15.8) * (1 - sm(f, 16.2, 19.2)); y = SUELO + n(70, 3) * .3 + (borde - SUELO) * sm(f, 12.6, 15.6)
    paso = 1 - sm(dc, 2.6, 4.8); rampa = SUELO + (2.6 - SUELO) * sm(q, 9.5, 21); y = y * (1 - paso) + rampa * paso
    a = 1 - sm(q, 21, 24); h = h * (1 - a) + y * a
    aflora = sm(muestra(R[2], x / 120 + .25, z / 120 + .65), .74, .97) * sm(d, 5, 13) * (1 - llano) * sm(q, 20, 24); h += aflora * (.6 + 1.0 * muestra(R[3], x / 60 + .3, z / 60))
    h -= .16 * (1 - sm(d, .9, 2.6)) * sm(q, 11, 15)
    pisado = np.maximum.reduce([.75 * (1 - sm(np.hypot(x - PLAZA[0], z - PLAZA[1]), 8, 14)), .9 * (1 - sm(np.hypot(x - CLARO[0], z - CLARO[1]), 6, 10)), .8 * (1 - sm(q, 9, 13))])
    for lx, lz, ra, k in ((58, -62, 8, .6), (64, 59, 6, .75), (-75, 8, 9, .5), (86, 12, 9, .35), (6, 57, 5, .6)): pisado = np.maximum(pisado, k * (1 - sm(np.hypot(x - lx, z - lz), ra * .7, ra * 1.3)))
    return h, d, aflora, pisado, q
if __name__ == "__main__":
    cerca = altura(*eje(513, 256))[0]; lejos = altura(*eje(129, 1024))[0]; k = np.arange(513)
    for e in (np.s_[0, :], np.s_[-1, :], np.s_[:, 0], np.s_[:, -1]): cerca[e] = np.interp(k, k[::16], cerca[e][::16])
    cerca.astype("<f4").tofile(sal / "altura_cerca.bin"); lejos.astype("<f4").tofile(sal / "altura_lejos.bin")
    c = (np.arange(1024) + .5) / 1024 * 256 - 128; x, z = np.meshgrid(c, c); h, d, af, pisado, q = altura(x, z)
    gy, gx = np.gradient(h, .25); pend = np.hypot(gx, gy); d = np.maximum(d, 6 * sm(np.maximum(abs(x), abs(z)), 122, 127))
    roca = np.clip(af + sm(pend, .62, .95) * sm(d, 1.2, 2.6), 0, 1)
    lejos_de = lambda p, a, b: sm(np.hypot(x - p[0], z - p[1]), a, b)
    bosque = sm(d, 2.4, 6) * lejos_de(PLAZA, 21, 30) * lejos_de(CLARO, 11, 17) * lejos_de(ARBOL, 11, 18) * sm(q, 19, 23) * (.62 + .38 * sm(muestra(R[1], x / 80, z / 80), .35, .65))
    for lx, lz, ra, rb, ly in LLANOS: bosque = bosque * sm(np.hypot(x - lx, z - lz), ra + 1, ra + 8)
    bosque = bosque * (1 - .95 * sm(np.hypot(x, z), 42, 62) * sm(muestra(R[2], x / 80 + .2, z / 80 + .6), .30, .52))          # claros
    Image.fromarray((np.dstack([np.clip(d / 6, 0, 1), roca, bosque, pisado]) * 255 + .5).astype("uint8"), "RGBA").save(sal / "control.png")
    print("altura %.1f a %.1f m; lejos hasta %.0f" % (cerca.min(), cerca.max(), lejos.max()))
    if len(sys.argv) > 1:
        s = np.s_[:, :]; v = np.clip((h + 2) / 14, 0, 1)[s] * 200; som = np.clip(1 - (gx * .7 + gy * .7)[s] * .6, .4, 1.4)
        im = np.dstack([v + 60 * (d < 1.5)[s] + 50 * roca[s], v + 40 * bosque[s], v + 50 * pisado[s]]) * som[..., None]
        Image.fromarray(np.clip(im, 0, 255).astype("uint8")).resize((768, 768)).save(sys.argv[1])
