"""Relieve y máscaras de Calallave, con los mismos formatos que generar_terreno.py. El mar está en y = 0 y al sur (z positiva).
  control.png: R = distancia al camino (0-6 m) · G = roca · B = pinar · A = arena"""
import numpy as np
from PIL import Image
from generar_terreno import R, muestra, sm, curva, distancia, eje, sal
sal = sal / "calallave"; sal.mkdir(exist_ok=True)
CURVAS = [curva(c) for c in ([(6, -118), (0, -84), (3, -62), (-2, -44), (4, -28), (2, -10)],          # del cruce a la plaza
                             [(2, -10), (6, 2), (8, 12), (8, 26)],                                       # al muelle
                             [(6, 2), (19, 7), (32, 12), (41, 17)],                                      # al faro
                             [(2, -10), (-13, -3), (-26, 3), (-36, 11), (-42, 19)])]                     # a la cala del Fiador
FARO, CALA = (47, 21), (-44, 22)
def costa(x):          # z de la orilla
    return 25 + 3 * np.sin(x / 17 + .6) + 5 * (muestra(R[0], x / 190 + .2, x * 0 + .3) - .5) + 12 * np.exp(-((x - 47) / 9) ** 2) - 2 * np.exp(-((x + 43) / 9) ** 2)
def altura(x, z):
    d = distancia(x, z, CURVAS); s = costa(x) - z; n = lambda k, i, o=0: muestra(R[i], x / k + o, z / k + o) - .5
    h = np.where(s < 0, np.maximum(.13 * s, -.13 * 60), .085 * np.minimum(s, 13)) + 2.1 * sm(s, 11, 27)
    h += sm(s, 24, 62) * (n(230, 0, .4) * 5 + 1.2) + sm(s, 16, 40) * n(110, 1) * 1.6
    r = np.hypot(x, z); h += sm(r, 80, 240) * sm(s, 25, 110) * (6 + 30 * (n(700, 2, .3) + .5))
    al = 1 - sm(np.hypot((x - 2) / 1.15, z + 10), 15, 27); h = h * (1 - al) + 3.2 * al
    rf = np.hypot((x - FARO[0]) / 1.1, z - FARO[1]); h += 3.6 * (1 - sm(rf + 5 * n(40, 1), 6, 15))                       # el cabo del faro
    ux, uz = x - CALA[0], z - CALA[1]; rc = np.hypot(ux, uz) + 5 * n(45, 1, .2); cierra = 1 - sm(uz / np.maximum(np.hypot(ux, uz), .1), .25, .6)
    muro = sm(rc, 11.5, 16.5) * (1 - sm(rc, 21, 36)) * cierra * sm(d, 2.6, 8); h += muro * (6.5 + 1.8 * n(70, 1))          # paredes de la cala
    fondo = 1 - sm(rc, 9, 14); h = h * (1 - fondo * .8) + (.075 * np.clip(s, -8, 12)) * fondo * .8
    fuera = sm(d, 1.4, 7) * (1 - .8 * al); h += fuera * sm(s, 6, 16) * (n(95, 3) * .3 + n(120, 1, .5) * 1.2)
    h += (1 - sm(s, 8, 18)) * sm(s, -30, -2) * n(38, 3) * .22                                                            # ondas de la arena
    h -= .16 * (1 - sm(d, .9, 2.6)) * sm(s, 9, 14)
    return h, d, s, rc
cerca = altura(*eje(257, 128))[0]; lejos = altura(*eje(129, 512))[0]; k = np.arange(257)
for e in (np.s_[0, :], np.s_[-1, :], np.s_[:, 0], np.s_[:, -1]): cerca[e] = np.interp(k, k[::8], cerca[e][::8])
cerca.astype("<f4").tofile(sal / "altura_cerca.bin"); lejos.astype("<f4").tofile(sal / "altura_lejos.bin")
c = (np.arange(1024) + .5) / 1024 * 256 - 128; x, z = np.meshgrid(c, c); h, d, s, rc = altura(x, z)
gy, gx = np.gradient(h, .25); pend = np.hypot(gx, gy); d = np.maximum(d, 6 * sm(np.maximum(abs(x), abs(z)), 105, 116)); d = np.maximum(d, 6 * (1 - sm(s, 8, 15)))
arena = np.maximum(1 - sm(s + 9 * (muestra(R[1], x / 60, z / 60) - .5), 11, 17), 1 - sm(rc, 10, 14)) * (1 - sm(h, 2.6, 3.4)); arena = np.maximum(arena, sm(-s, -4, 0))
roca = np.clip(sm(pend, .50, .85), 0, 1) * (1 - .6 * (arena > .8) * (pend < .7))
pinar = sm(s + 34 * (muestra(R[1], x / 90, z / 90) - .5), 38, 58) * sm(d, 2, 6) * (1 - arena)
Image.fromarray((np.dstack([np.clip(d / 6, 0, 1), roca, pinar, arena]) * 255 + .5).astype("uint8"), "RGBA").save(sal / "control.png")
print("altura %.1f a %.1f m, pendiente máx %.0f°" % (cerca.min(), cerca.max(), np.degrees(np.arctan(np.percentile(pend[256:768, 256:768], 99.9)))))
if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1:
        v = np.clip((h + 4) / 16, 0, 1)[256:768, 256:768]; im = np.dstack([v * 200 + 55 * (d < 1.5)[256:768, 256:768], v * 200 + 40 * pinar[256:768, 256:768], v * 200 + 90 * (h < 0)[256:768, 256:768]]) + 50 * arena[256:768, 256:768, None] * [1, .9, .3] + 60 * roca[256:768, 256:768, None] * [1, 0, 0]
        Image.fromarray(np.clip(im, 0, 255).astype("uint8")).resize((768, 768)).save(sys.argv[1])
