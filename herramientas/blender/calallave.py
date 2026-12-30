"""Piezas de las zonas nuevas de Calallave. uso: python calallave.py <pieza> <salida.glb>
pieza: pecio, molino, molino_aspas, taller, taller_hoja, rueda, monton_sal, mesa_mapa, tienda, hoguera, torre_vieja"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from taller import *
PIEZA, SALE = sys.argv[1:3]; limpiar(hash(PIEZA) % 1 + len(PIEZA) * 7); r = random
sm = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(min(1, max(0, (x - a) / (b - a))))
def tabla(mat, P, N, ancho, grueso):
    """Tabla que sigue los puntos P; N, hacia dónde mira en cada uno."""
    V, C = [], []; n = len(P)
    for i in range(n):
        t = (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized(); no = N[i].normalized(); l = t.cross(no).normalized()
        for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)): V.append(P[i] + l * a * ancho / 2 + no * b * grueso / 2)
    for i in range(n - 1): C += [(i * 4 + k, i * 4 + (k + 1) % 4, (i + 1) * 4 + (k + 1) % 4, (i + 1) * 4 + k) for k in range(4)]
    C += [(3, 2, 1, 0), tuple((n - 1) * 4 + k for k in range(4))]; o = objeto("tabla", mat, V, C, False); normales(o); return o

def pecio():
    L = 8.6; o = []
    def casco(t, a):           # t: -1 popa a 1 proa; a: 0 quilla a 1 borda
        w = 2.7 * max(0, 1 - abs(t) ** (3.4 if t < 0 else 2.2)) ** .62 + (.55 if t < 0 else 0) * sm(-t, .7, 1); g = a * 1.62
        return Vector((t * L + .9 * a * (t > 0) * t ** 4, w * math.sin(min(g, 1.571)) * (1 - .08 * max(0, g - 1.2)), 3.3 * (1 - math.cos(g)) * .92 + .9 * abs(t) ** 3 * (.4 + a)))
    def normal(t, a): return (casco(t + .01, a) - casco(t - .01, a)).cross(casco(t, a + .01) - casco(t, a - .01)).normalized()
    esp = lambda v, s: Vector((v.x, v.y * s, v.z))
    for s in (-1, 1):
        for k in range(13):                                             # tracas
            a = (k + .5) / 13; t = -.97
            while t < .95:
                d = r.uniform(.26, .5); b = min(.965, t + d); m = (t + b) / 2
                roto = (s < 0 and abs(m - .12) < .30 and .22 < a < .95) or r.random() < (.10 + .30 * (a > .8) + .25 * (m > .75))      # el boquete por el que se entra
                if not roto:
                    q = 7; dz = r.gauss(0, .018); T = [t + (b - t) * i / (q - 1) for i in range(q)]
                    suelta = r.random() < .10
                    P = [esp(casco(x, a) + normal(x, a) * (dz + (.35 * (i / (q - 1)) ** 2 if suelta else 0)), s) for i, x in enumerate(T)]
                    o.append(tabla("madera", P, [esp(normal(x, a), s) for x in T], .335 * (1 - .28 * abs(m) ** 3), .055))
                t = b + .008
    for i in range(15):                                                  # cuadernas
        t = -.9 + i * .125; alto = r.uniform(.72, 1.12) if i % 3 else r.uniform(.9, 1.16)
        for s in (-1, 1): o.append(barrer("carbon", [esp(casco(t, a * alto / 12) - normal(t, a * alto / 12) * .12, s) for a in range(13)], [(-.09, -.08), (.09, -.08), (.09, .08), (-.09, .08)], arriba=Vector((1, 0, 0))))
    o.append(barrer("carbon", [Vector((casco(t / 12, 0).x, 0, casco(t / 12, 0).z - .1)) for t in range(-12, 13)] + [Vector((L + .5, 0, 2.2)), Vector((L + 1.1, 0, 4.4))], [(-.14, -.16), (.14, -.16), (.14, .16), (-.14, .16)], arriba=Vector((0, 1, 0))))
    for i in range(17):                                                  # cubierta a medias, en la popa
        y = -2.5 + i * .31; x0 = -L * .92; x1 = x0 + r.uniform(3.2, 6.6)
        if r.random() < .85 and abs(y) < 2.45: o.append(tabla("madera", [Vector((x0 + (x1 - x0) * k / 4, y, 2.95 + .05 * r.random() - .10 * abs(y))) for k in range(5)], [Vector((0, 0, 1))] * 5, .28, .06))
    for i in range(4): o.append(madera((-L * .85 + i * 1.7, -2.6, 2.78), (-L * .85 + i * 1.7, 2.6, 2.78), .1))
    o.append(madera((-.6, .3, .3), (-.2, .5, 5.6), .24, n=12)); o.append(madera((.4, .8, 5.2), (6.9, 3.9, -.1), .19, n=12))      # el mástil, partido
    for i in range(6): a = i / 6 * math.tau; o.append(madera((-.2 + .15 * math.cos(a), .5 + .15 * math.sin(a), 5.4), (-.15 + .2 * math.cos(a), .5 + .2 * math.sin(a), 5.8 + r.random() * .5), .05, n=5, tramos=3))
    o.append(madera((-7.6, -1.2, 3.0), (-7.4, 1.3, 4.6), .09)); g = Matrix.Rotation(math.radians(-15), 4, 'X') @ Matrix.Rotation(math.radians(4), 4, 'Y')
    x = unir(o, "pecio"); x.data.transform(Matrix.Translation((0, 0, -.55)) @ g); return x, 1.6

def molino():
    o = []; P = [(2.75, -.6), (2.72, .3), (2.5, 2.2), (2.3, 4.4), (2.2, 5.9), (2.32, 6.0), (2.32, 6.22), (2.1, 6.25)]
    c = torno("cal", P, 40); [setattr(v, "co", v.co * (1 + .012 * noise.noise(v.co * 1.3))) for v in c.data.vertices]; o.append(c)
    o.append(torno("piedra", [(2.95, -.6), (2.93, .5), (2.72, .62)], 40, tapas=False))
    o.append(torno("cTeja2", curva([(2.55, 5.95), (2.5, 6.4), (1.75, 7.3), (.75, 8.05), (.05, 8.3)], 4), 28))
    for i in range(26): a = i / 26 * math.tau; o.append(madera((2.5 * math.cos(a), 2.5 * math.sin(a), 6.12), (.2 * math.cos(a), .2 * math.sin(a), 8.32), .035, n=4, tramos=3))
    for z, w, h in ((.95, 1.05, 2.0),):
        o.append(cubo("madera", (0, -2.62, z), (w, .12, h), .02)); o.append(cubo("trim", (0, -2.66, z + h / 2 + .13), (w + .5, .32, .22), .03))
        for s in (-1, 1): o.append(cubo("trim", (s * (w / 2 + .12), -2.66, z), (.22, .32, h), .03))
        for k in (-.3, 0, .3): o.append(cubo("carbon", (k, -2.70, z), (.03, .03, h - .1), .005))
    for a, z in ((40, 3.4), (140, 3.4), (-60, 4.6), (200, 4.4)):
        w = cubo("mOscuro", (0, -2.33, z), (.5, .2, .7), .02); q = cubo("trim", (0, -2.40, z - .42), (.72, .24, .12), .02)
        for e in (w, q): e.data.transform(Matrix.Rotation(math.radians(a), 4, 'Z')); o.append(e)
    o.append(madera((0, 1.2, 6.75), (0, -3.25, 6.95), .17, n=12)); o.append(madera((0, 1.8, 6.6), (.4, 4.8, .2), .09))
    return unir(o, "molino"), 1.2

def molino_aspas():
    o = [torno("carbon", [(.26, -.16), (.3, 0), (.26, .16)], 14)]; o[0].data.transform(Matrix.Rotation(math.pi / 2, 4, 'X')); n = 8; R = 4.3
    for i in range(n):
        a = i / n * math.tau; u = Vector((math.cos(a), 0, math.sin(a))); v = Vector((-math.sin(a), 0, math.cos(a))); o.append(madera(u * .1, u * R, .055, n=6, tramos=5))
        k = 6; V = [u * (.7 + (R - .85) * t / k) + v * w * (.06 + 1.15 * t / k * (1 if w else 0)) * 1.0 + Vector((0, -.05 - .22 * math.sin(math.pi * w) * t / k, 0)) for t in range(k + 1) for w in (0, .33, .66, 1)]
        me = objeto("vela", "vela", V, [(t * 4 + w, t * 4 + w + 1, (t + 1) * 4 + w + 1, (t + 1) * 4 + w) for t in range(k) for w in range(3)]); o.append(me)
        b = (i + 1) / n * math.tau; o.append(barrer("soga", [u * R * .98, (u + Vector((math.cos(b), 0, math.sin(b)))) * R * .487, Vector((math.cos(b), 0, math.sin(b))) * R * .98], redondo(.014, 4), arriba=Vector((0, 1, 0))))
    return unir(o, "molino_aspas"), .3

def taller():
    """La fachada del taller de Nerea, metida en la roca: puerta redonda con forma de cerradura y tres ruedas."""
    o = []
    for f in range(9):                                                   # sillares, con el hueco de la puerta
        z = .28 + f * .56; x = -4.4 + (f % 2) * .45
        while x < 4.3:
            w = r.uniform(.8, 1.25); c = x + w / 2; alto = 4.9 - .30 * abs(c) ** 1.35 * .35
            if not (abs(c) - w / 2 < 1.42 and z < 3.4) and z < alto: o.append(cubo("sillar", (c, .3 + r.gauss(0, .02), z), (w - .02, 1.0, .545), .035, .03, 1))
            x += w
    for i in range(13): a = math.pi * i / 12; o.append(cubo("trim", (0, 0, 0), (.42, 1.2, .5), .03)); o[-1].data.transform(Matrix.Translation((0, .24, 1.95)) @ Matrix.Rotation(a, 4, 'Y').inverted() @ Matrix.Translation((1.62, 0, 0)))
    for s in (-1, 1):
        for k in range(4): o.append(cubo("trim", (s * 1.62, .24, .25 + k * .48), (.42, 1.2, .46), .03))
    o.append(cubo("mOscuro", (0, 2.6, 1.7), (3.4, .1, 3.8), .01)); o.append(cubo("sillar_viejo", (0, 1.6, -.03), (3.4, 2.4, .12), .02))       # dentro: banco y estantes
    for s in (-1, 1): o.append(cubo("sillar_viejo", (s * 1.68, 1.7, 1.7), (.16, 2.0, 3.6), .02))
    o.append(cubo("madera", (0, 2.0, .92), (2.4, .7, .1), .02)); o += [madera((x, 2.0 + y, 0), (x, 2.0 + y, .9), .05) for x in (-1.1, 1.1) for y in (-.28, .28)]
    for z in (1.75, 2.45): o.append(cubo("madera", (0, 2.38, z), (2.8, .3, .06), .01)); o += [cubo("bronce" if r.random() < .5 else "hierro", (r.uniform(-1.3, 1.3), 2.34, z + .14), (r.uniform(.12, .26), .16, r.uniform(.16, .24)), .03) for _ in range(6)]
    for x in (-2.55, 0, 2.55): o.append(torno("trim", [(.60, 0), (.60, .1), (.52, .16)], 24, tapas=True)); o[-1].data.transform(Matrix.Translation((x, -.21, 1.35 if x else 3.95)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
    for i in range(16): o.append(cubo("pena", (r.uniform(-5.2, 5.2), r.uniform(1.1, 2.6), 0), (r.uniform(1.4, 2.4), r.uniform(1.2, 2), r.uniform(1.4, 2.2)), .12, .35)); x = o[-1].data; c = r.uniform(3.6, 5.2) if i < 7 else r.uniform(.2, 3.4); x.transform(Matrix.Translation(((0 if i < 7 else 0), .6 if i < 7 else 0, c)))
    for q in list(o):
        if q.data.materials[0].name == "pena":
            b = q.data.vertices; cx = sum(v.co.x for v in b) / len(b); cz = sum(v.co.z for v in b) / len(b)
            if abs(cx) < 2.9 and cz < 4.6: o.remove(q); bpy.data.objects.remove(q)
    return unir(o, "taller"), 1.0

def taller_hoja():
    o = [torno("hierro", [(1.40, 0), (1.40, .16), (1.3, .2)], 48)]; o[0].data.transform(Matrix.Rotation(math.pi / 2, 4, 'X')); o[0].data.transform(Matrix.Translation((0, .1, 1.95)))
    o.append(cubo("hierro", (0, .02, .97), (2.80, .16, 1.94), .02))
    for z in (.35, 1.3, 2.4): o.append(cubo("bronce", (0, -.10, z), (2.5, .05, .14), .01)); o += [torno("bronce", [(.05, 0), (.03, .05)], 8) for _ in range(1)]; o[-1].data.transform(Matrix.Translation((-1.1, -.12, z)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
    o.append(torno("bronce", [(.52, 0), (.52, .06), (.44, .10)], 32)); o[-1].data.transform(Matrix.Translation((0, -.08, 1.85)) @ Matrix.Rotation(math.pi / 2, 4, 'X'))
    o.append(torno("mOscuro", [(.14, 0), (.14, .13)], 20)); o[-1].data.transform(Matrix.Translation((0, -.08, 1.95)) @ Matrix.Rotation(math.pi / 2, 4, 'X')); o.append(cubo("mOscuro", (0, -.18, 1.68), (.13, .06, .4), .005))
    return unir(o, "taller_hoja"), .3

def rueda():
    """Rueda de cuatro dibujos en relieve: arriba, sol; luego, en el sentido del reloj, llave, ola y gaviota. Radio 0,5; mira a -Y."""
    o = [torno("bronce", [(.50, 0), (.50, .07), (.46, .10), (.44, .08), (.13, .08), (.12, .13), (.05, .15)], 40)]
    for i in range(8): a = i / 8 * math.tau; q = torno("hierro", [(.028, .07), (.018, .12)], 8, tapas=True); q.data.transform(Matrix.Translation((.48 * math.cos(a), .48 * math.sin(a), -.0))); o.append(q)
    def en(ang, piezas):
        for q in piezas: q.data.transform(Matrix.Rotation(-ang, 4, 'Z') @ Matrix.Translation((0, .28, 0)))
        o.extend(piezas)
    linea = lambda P, g=.016: barrer("oro", [Vector((x, y, .095)) for x, y in P], redondo(g, 6), arriba=Vector((0, 0, 1)))
    en(0, [torno("oro", [(.055, .08), (.055, .105), (.03, .12)], 16)] + [linea([(.072 * math.cos(a), .072 * math.sin(a)), (.115 * math.cos(a), .115 * math.sin(a))], .012) for a in [k / 8 * math.tau for k in range(8)]])
    en(math.pi / 2, [linea([(.045 * math.cos(a) , .065 + .045 * math.sin(a)) for a in [k / 12 * math.tau for k in range(13)]]), linea([(0, .02), (0, -.10)]), linea([(0, -.09), (.05, -.09)]), linea([(0, -.05), (.04, -.05)])])
    en(math.pi, [linea([(-.12 + .24 * k / 16, y + .025 * math.sin(k / 16 * math.tau * 2)) for k in range(17)]) for y in (-.05, .02, .09)])
    en(-math.pi / 2, [linea([(-.12, .02), (-.08, .065), (-.035, .06), (0, .0)]), linea([(.12, .02), (.08, .065), (.035, .06), (0, .0)])])
    for q in o: q.data.transform(Matrix.Rotation(math.pi / 2, 4, 'X'))
    return unir(o, "rueda"), .12

def monton_sal():
    n = 34; m = 12; V, C = [Vector((0, 0, .92))], []
    for k in range(1, m + 1):
        for i in range(n):
            a = i / n * math.tau; t = k / m; p = Vector((math.cos(a) * 1.15 * t, math.sin(a) * 1.15 * t, .92 * (1 - t) ** .82 - .06 * t)); V.append(p * (1 + .10 * noise.noise(p * 1.7)) + Vector((0, 0, .03 * noise.noise(p * 9))))
    C += [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)] + [(1 + k * n + i, 1 + (k + 1) * n + i, 1 + (k + 1) * n + (i + 1) % n, 1 + k * n + (i + 1) % n) for k in range(m - 1) for i in range(n)]
    return unir([objeto("sal", "sal", V, C)], "monton_sal"), .4

def mesa_mapa():
    o = [cubo("madera", (0, y, .80), (1.5, .235, .055), .012, .01, 1) for y in (-.36, -.12, .12, .36)] + [madera((x, y, 0), (x * .94, y * .9, .78), .045) for x in (-.62, .62) for y in (-.36, .36)] + [madera((-.62, 0, .28), (.62, 0, .28), .03)]
    k = 10; V = [Vector((-.52 + 1.04 * i / k, -.36 + .72 * j / 6, .836 + .05 * max(0, abs(i / k - .5) * 2 - .8) * 5 + .006 * noise.noise((i * .7, j * .7, 3)))) for i in range(k + 1) for j in range(7)]
    o.append(objeto("mapa", "papel", V, [(i * 7 + j, (i + 1) * 7 + j, (i + 1) * 7 + j + 1, i * 7 + j + 1) for i in range(k) for j in range(6)]))
    for P in ([(-.4, -.2), (-.2, -.05), (0, -.12), (.2, .1), (.42, .05)], [(-.1, .3), (0, .1), (0, -.12), (.1, -.3)]): o.append(barrer("carbon", [Vector((x, y, .843)) for x, y in P], redondo(.009, 4)))
    for x, y in ((0, -.12), (.2, .1), (-.2, -.05), (.1, -.3)): o.append(torno("runa_roja", [(.03, .84), (.03, .85)], 10)); o[-1].data.transform(Matrix.Translation((x, y, 0)))
    o.append(torno("bronce", [(.05, .835), (.06, .9), (.02, .92)], 12)); o[-1].data.transform(Matrix.Translation((.6, .3, 0)))
    return unir(o, "mesa_mapa"), .3

def tienda():
    o = []; W, D, H = 1.9, 1.7, 2.5
    for s in (-1, 1):
        n = 9; V = [Vector((s * W * (1 - j / n) ** 1.0 * (1 - .10 * math.sin(math.pi * j / n)), -D + 2 * D * i / n, H * j / n - .10 * math.sin(math.pi * i / n) * (j / n) - .05 * math.sin(math.pi * j / n) + .03 * noise.noise((i, j, s)))) for i in range(n + 1) for j in range(n + 1)]
        o.append(objeto("lona", "lona", V, [(i * 10 + j, (i + 1) * 10 + j, (i + 1) * 10 + j + 1, i * 10 + j + 1) for i in range(n) for j in range(n)]))
    V = [Vector((x, D, z)) for x, z in ((-W, 0), (0, 0), (W, 0), (0, H - .05))]; o.append(objeto("fondo", "lona", V, [(0, 1, 3), (1, 2, 3)]))
    for y in (-D, D): o += [madera((-W * 1.05, y, -.1), (.14, y, H + .35), .05), madera((W * 1.05, y, -.1), (-.14, y, H + .35), .05)]
    o.append(madera((0, -D - .3, H + .05), (0, D + .3, H + .05), .05)); o.append(cubo("lona", (0, .4, .06), (1.1, 2.0, .12), .05, .05))
    return unir(o, "tienda"), .8

def hoguera():
    o = []
    for i in range(14): a = i / 14 * math.tau + r.random() * .2; R = r.uniform(.75, .95); o.append(madera((R * math.cos(a), R * math.sin(a), -.1), (-.12 * math.cos(a), -.12 * math.sin(a), r.uniform(1.5, 1.95)), r.uniform(.05, .085), n=7, tramos=5))
    for i in range(18): a = i / 18 * math.tau; o.append(cubo("pena", (0, 0, 0), (.34, .28, .26), .05, .10)); o[-1].data.transform(Matrix.Translation((1.2 * math.cos(a), 1.2 * math.sin(a), .06)) @ Matrix.Rotation(a + r.random(), 4, 'Z'))
    return unir(o, "hoguera"), .6

def torre_vieja():
    """Atalaya medio caída: tres cuartos de cilindro de sillares, más alta por detrás."""
    o = []; R = 3.3; n = 22
    for f in range(17):
        for i in range(n):
            a = (i + .5 * (f % 2)) / n * math.tau; b = (a + math.pi / 2 + math.pi) % math.tau - math.pi        # 0: hacia el frente
            alto = 9.2 - 7.4 * math.exp(-(b / 1.0) ** 2) - 2.4 * math.exp(-((b - 2.0) / .5) ** 2) + r.uniform(-.4, .4)
            if f * .54 > alto or (abs(b) < .30 and f < 5): continue
            q = cubo("sillar_viejo" if r.random() < .3 else "sillar", (0, 0, 0), (.62, 2 * math.pi * R / n * .985, .525), .035, .03, 1); q.data.transform(Matrix.Translation((R * math.cos(a), R * math.sin(a), .2 + f * .54)) @ Matrix.Rotation(a, 4, 'Z')); o.append(q)
    for i in range(16): a = r.uniform(-2.6, -.5); d = r.uniform(3.9, 6); o.append(cubo("sillar", (0, 0, 0), (.6, .85, .5), .05, .06, 1)); o[-1].data.transform(Matrix.Translation((d * math.cos(a), d * math.sin(a), r.uniform(0, .2))) @ Matrix.Rotation(r.random() * 3, 4, 'Z') @ Matrix.Rotation(r.gauss(0, .3), 4, 'X'))
    for x in (-1.6, 0, 1.6): o.append(madera((x, -2.6, 4.6), (x + .1, 2.9, 4.75), .13))
    return unir(o, "torre_vieja"), 1.2

o, ao = globals()[PIEZA](); aligerar(o, {'torre_vieja': 15000, 'taller': 11000, 'hoguera': 4500}.get(PIEZA, 99999)); sombrear(o, ao, 32, .8); guardar(o, SALE)
