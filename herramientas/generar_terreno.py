"""Relieve, caminos y máscaras del cruce. 1 unidad = 1 metro; x hacia el este, z hacia el sur; el cruce está en (0, 0).
  altura_cerca.bin  float32 257x257, 128 m, cada 0,5 m      altura_lejos.bin  float32 129x129, 512 m, cada 4 m
  control.png 1024², 256 m: R = distancia al camino (0-6 m) · G = roca · B = bosque · A = explanada de la aldea
  ruido.png 256² repetible, 4 canales"""
import pathlib, numpy as np
from PIL import Image
sal = pathlib.Path(__file__).parent.parent / "assets/terreno"
def ruido_rep(n, pico, sem, k=1.6):
    r = np.random.default_rng(sem); f = np.hypot(*np.meshgrid(np.fft.fftfreq(n) * n, np.fft.fftfreq(n) * n))
    a = np.fft.ifft2(np.fft.fft2(r.normal(size=(n, n))) * np.where(f > 0, 1 / (1 + (f / pico) ** (2 * k)), 0)).real
    return np.argsort(np.argsort(a.ravel())).reshape(n, n) / (n * n - 1)          # reparto uniforme 0-1
R = [ruido_rep(256, p, s) for p, s in ((3, 1), (6, 2), (4, 3), (22, 4))]
Image.fromarray((np.dstack(R) * 255).astype("uint8"), "RGBA").save(sal / "ruido.png")
def muestra(a, u, v):
    n = a.shape[0]; u, v = u * n, v * n; i, j = np.floor(v).astype(int), np.floor(u).astype(int); fy, fx = v - i, u - j
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx); g = lambda y, x: a[y % n, x % n]
    return (g(i, j) * (1 - fx) + g(i, j + 1) * fx) * (1 - fy) + (g(i + 1, j) * (1 - fx) + g(i + 1, j + 1) * fx) * fy
sm = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
CAMINOS = [[(0, 0), (9, -5), (20, -7), (34, -15), (52, -17), (78, -30), (118, -34)],        # aldea, al este
           [(0, 0), (-7, -9), (-10, -22), (-21, -36), (-23, -56), (-38, -80), (-44, -118)],    # bosque, al norte
           [(0, 0), (-11, 4), (-24, 3), (-38, 12), (-58, 14), (-84, 27), (-118, 28)],        # oeste
           [(0, 0), (3, 10), (11, 22), (10, 38), (19, 56), (17, 84), (30, 118)],              # sur
           [(34, -15), (32, -21), (34, -28), (33, -36)],            # ramal a la plaza
           [(78, -30), (90, -46), (93, -64), (82, -80), (86, -103)],       # subida a la fortaleza
           [(-10, -22), (-7, -27), (-3, -30)],                      # senda de la cabaña
           [(-11, 4), (-12.5, 11), (-10.2, 19.5)]]                  # el quinto camino: acaba en el arco
def curva(p, n=14):
    p = np.array(p, float); p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); o = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        for t in np.arange(n) / n: o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(o + [p[-2]])
CURVAS = [curva(c) for c in CAMINOS]
def distancia(x, z, curvas=None):
    d = np.full(x.shape, 1e9)
    for c in curvas or CURVAS:
        for a, b in zip(c, c[1:]):
            v = b - a; t = np.clip(((x - a[0]) * v[0] + (z - a[1]) * v[1]) / (v @ v), 0, 1); d = np.minimum(d, np.hypot(x - a[0] - t * v[0], z - a[1] - t * v[1]))
    return d
ALDEA = (33, -35, 21)
CABANA = (0, -36, 9)
ARCO = (-10, 22, 3.4)
CERRO = (100, -140, 52, 104, 27)      # fortaleza: x, z, radio llano, radio del pie, altura
def base(x, z):       # formas grandes: el camino las sigue tal cual
    h = (muestra(R[0], x / 260 + .13, z / 260 + .41) - .5) * 5 + (muestra(R[1], x / 210 + .7, z / 210 + .2) - .5) * 1.6
    r = np.hypot(x, z); h = h * sm(r, 4, 45) ** .7
    h += 7 * np.exp(-(((x + 44) / 24) ** 2 + ((z + 34) / 26) ** 2)) + 4.5 * np.exp(-(((x - 40) / 20) ** 2 + ((z - 38) / 17) ** 2)) + 3 * np.exp(-(((x + 34) / 15) ** 2 + ((z - 42) / 13) ** 2))
    return h + sm(r, 85, 250) * (5 + 26 * muestra(R[2], x / 700 + .3, z / 700 + .6))       # colinas del horizonte
LLANOS = [(x, z, r, float(base(np.array([[x]], float), np.array([[z]], float))[0, 0])) for x, z, r in (ALDEA, CABANA, ARCO)]
def altura(x, z):
    d = distancia(x, z); h = base(x, z); al = np.zeros(x.shape)
    for cx, cz, r, y in LLANOS:
        a = 1 - sm(np.hypot(x - cx, z - cz), r * .8, r * 1.7); h = h * (1 - a) + y * a; al = np.maximum(al, a)
    r = np.hypot(x - CERRO[0], z - CERRO[1]); a = 1 - sm(r + 16 * (muestra(R[1], x / 150, z / 150) - .5) * sm(r, 52, 62), CERRO[2], CERRO[3]); h = h * (1 - a) + CERRO[4] * a; al = np.maximum(al, 1 - sm(r, 50, 60))
    fuera = sm(d, 1.4, 8) * (1 - .8 * al)
    h += fuera * ((muestra(R[3], x / 95, z / 95) - .5) * .32 + (muestra(R[1], x / 120 + .5, z / 120) - .5) * 1.7)
    aflora = sm(muestra(R[2], x / 120 + .55, z / 120 + .15), .74, .97) * sm(d, 5, 13) * (1 - al)
    h += aflora * (.5 + .9 * muestra(R[3], x / 60 + .3, z / 60))
    h -= .20 * (1 - sm(d, .9, 2.6)) - .07 * np.exp(-((d - 2.9) / .6) ** 2)                 # calzada hundida y lomo en el borde
    return h, d, aflora, al
eje = lambda n, t: np.meshgrid(np.linspace(-t / 2, t / 2, n), np.linspace(-t / 2, t / 2, n))
cerca = altura(*eje(257, 128))[0]; lejos = altura(*eje(129, 512))[0]
k = np.arange(257)                                                                        # borde igual al de la malla lejana: sin grietas
for s in (np.s_[0, :], np.s_[-1, :], np.s_[:, 0], np.s_[:, -1]): cerca[s] = np.interp(k, k[::8], cerca[s][::8])
cerca.astype("<f4").tofile(sal / "altura_cerca.bin"); lejos.astype("<f4").tofile(sal / "altura_lejos.bin")
c = (np.arange(1024) + .5) / 1024 * 256 - 128; x, z = np.meshgrid(c, c); h, d, af, al = altura(x, z)
gy, gx = np.gradient(h, .25); pend = np.hypot(gx, gy); d = np.maximum(d, 6 * sm(np.maximum(abs(x), abs(z)), 105, 116))
bosque = sm(-(x * .8 + z * .75) + 26 * (muestra(R[1], x / 90, z / 90) - .5), 14, 34) * sm(d, 2, 6)
Image.fromarray((np.dstack([np.clip(d / 6, 0, 1), np.clip(af + sm(pend, .60, .95), 0, 1), bosque, al]) * 255 + .5).astype("uint8"), "RGBA").save(sal / "control.png")
print("altura cerca %.1f a %.1f m, lejos %.1f a %.1f m, pendiente máx %.0f°" % (cerca.min(), cerca.max(), lejos.min(), lejos.max(), np.degrees(np.arctan(np.percentile(pend[256:768, 256:768], 99.9)))))
