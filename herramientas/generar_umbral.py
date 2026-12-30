"""Relieve y máscaras de la Escalera del Umbral: salas de piedra sobre el vacío, unidas por escaleras. Mismos formatos que generar_terreno.py y mismas medidas que mundo/plano_umbral.gd.
  control.png: R = distancia al camino (0-6 m) · G = roca · B = bosque (nada) · A = enlosado"""
import sys, numpy as np
from PIL import Image
from generar_terreno import R, muestra, sm, curva, distancia, eje, sal
sal = sal / "umbral"; sal.mkdir(exist_ok=True)
SALAS = [(0, 104, 8, 0), (0, 86, 8, 0), (0, 50, 8, 0), (0, -45, 5, 14), (-12, -58, 4, 14), (-24, -70, 4, 14), (-12, -82, 4, 14), (12, -58, 4, 14), (-24, -46, 4, 14), (-36, -82, 4, 14), (0, 17, 12, 4), (-33, 16, 10, 6), (-33, -16, 10, 8), (0, -16, 8, 10), (33, -16, 10, 8), (33, 16, 10, 6), (0, -27.5, 4, 10), (0, -107, 10.5, 26)]
# pasos rectos: (x0, z0, x1, z1), medio ancho, y dónde sube: metro inicial y final sobre el paso, alturas
PASOS = [((0, 98, 0, 92), 3.3, 0, 1, 0, 0), ((0, 44, 0, 28), 3.3, 6, 14, 0, 4), ((-11, 17, -24, 17), 3.3, 3, 7, 4, 6), ((11, 17, 24, 17), 3.3, 3, 7, 4, 6), ((0, 6, 0, -9), 3.3, 2, 14, 4, 10), ((-24, -16, -7, -16), 3.3, 10, 14, 8, 10), ((24, -16, 7, -16), 3.3, 10, 14, 8, 10), ((0, -22, 0, -28), 3.3, 0, 1, 10, 10), ((0, -28, 0, -42), 3.3, 3, 11, 10, 14)]
VUELO = curva([(-39, 11.4), (-46, 8.6), (-52, 1.5), (-52.5, -7), (-48, -14), (-41, -17)])
def altura(x, z):
    n = lambda k, i, o=0: muestra(R[i], x / k + o, z / k + o) - .5
    borde = 1.1 + 2.0 * n(13, 1, .2) + .8 * n(5, 3, .1); D = np.full(x.shape, 1e3); H = np.zeros(x.shape); losa = np.zeros(x.shape)
    def pon(d, h, piso): nonlocal D, H, losa; m = d < D; H = np.where(m, h, H); losa = np.where(m, piso, losa); D = np.minimum(D, d)
    for (a, b, c, e), w, s0, s1, h0, h1 in PASOS:
        L = np.hypot(c - a, e - b); u = ((x - a) * (c - a) + (z - b) * (e - b)) / L; v = abs((x - a) * (e - b) - (z - b) * (c - a)) / L
        pon(np.maximum(v - w - .3 * borde, np.maximum(-u, u - L)), h0 + (h1 - h0) * np.clip((u - s0) / (s1 - s0), 0, 1), 1.)
    P = np.array(VUELO); dist = np.full(x.shape, 1e3); t = np.zeros(x.shape); largo = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
    for i in range(len(P) - 1):                                                                              # el paso oscuro: una cresta de roca
        a, d = P[i], P[i + 1] - P[i]; L = np.hypot(*d); u = np.clip(((x - a[0]) * d[0] + (z - a[1]) * d[1]) / L ** 2, 0, 1); q = np.hypot(x - a[0] - u * d[0], z - a[1] - u * d[1]); m = q < dist; dist = np.where(m, q, dist); t = np.where(m, (largo[i] + u * L) / largo[-1], t)
    pon(dist - 3.4 - .5 * borde, 6 + 2 * sm(t, .08, .92), 0.)
    for a, b, r, h in SALAS: pon(np.hypot(x - a, z - b) - r - borde * (.35 if (a, b) in ((33, 16), (33, -16)) else 1) * 1., h, 1.)
    fuera = np.maximum(D, 0); h = H - (40 + np.maximum(H - 14, 0)) * sm(fuera, .25, 6.5) ** .8 - .5 * sm(fuera, 0, .8) + sm(fuera, .8, 3) * 5 * n(9, 3, .4)
    return np.maximum(h, -30), D, losa, dist
if __name__ == "__main__":
    altura(*eje(513, 256))[0].astype("<f4").tofile(sal / "altura_cerca.bin"); np.full((129, 129), -30., "<f4").tofile(sal / "altura_lejos.bin")
    c = (np.arange(1024) + .5) / 1024 * 256 - 128; x, z = np.meshgrid(c, c); h, D, losa, vuelo = altura(x, z)
    roca = sm(D, -.25, .25); polvo = .6 * muestra(R[1], (x * .8 + z * .6) / 71 + .2, (z * .8 - x * .6) / 71) + .4 * muestra(R[3], (x * .6 - z * .8) / 23, (z * .6 + x * .8) / 23); piso = losa * (1 - sm(D, -.7, -.1)) * (1 - .75 * sm(polvo, .60, .74))
    tramo = ((abs(x) < 3.2) & (((z > 29) & (z < 39)) | ((z > -9) & (z < 5)) | ((z < -30) & (z > -40)))) | ((abs(z - 17) < 3.2) & (abs(abs(x) - 16) < 2.6)) | ((abs(z + 16) < 3.2) & (abs(abs(x) - 12) < 2.6)) | (np.hypot(x, z - 17) < 5.4); camino = np.where(tramo, 0, 1 - piso); roca = np.maximum(roca, (1 - losa) * .55)
    Image.fromarray((np.dstack([camino, np.clip(roca, 0, 1), np.zeros_like(h), (D < .3) * 1.]) * 255 + .5).astype("uint8"), "RGBA").save(sal / "control.png")
    print("altura %.1f a %.1f m" % (h.min(), h.max()))
    if len(sys.argv) > 1: Image.fromarray(np.dstack([(h + 30) * 4.4, piso * 200, roca * 120]).clip(0, 255).astype("uint8")).resize((900, 900)).save(sys.argv[1])
