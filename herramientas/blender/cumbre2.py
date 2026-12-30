"""Piezas nuevas de La Cumbre. uso: python cumbre2.py <ventana_umbral|abrigo|nudo|caracola|nidito|pincel> <salida.glb>
Las que se pisan tienen el piso en Z = 0. La ventana mira a -Y y lleva el cristal aparte, con el material «vista»."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from taller import *
CUAL, SALIDA = sys.argv[1:3]; limpiar(sum(map(ord, CUAL))); r = random; P = []; TOPE = 9000; pi, tau = math.pi, math.tau
def mover(o, en): o.location = Vector(o.location) + Vector(en); fijar(o); return o
def girar(o, ang, eje, en=(0, 0, 0)): o.matrix_world = Matrix.Translation(en) @ Matrix.Rotation(ang, 4, eje) @ o.matrix_world; fijar(o); return o
def piedra(c, m, mat="sillar", tosco=.05, bisel=.035, corte=2): P.append(cubo(mat, c, m, bisel, tosco, corte)); return P[-1]
def tira(mat, cam, sec, cerrado=False, arriba=(0, 1, 0)): P.append(barrer(mat, cam, sec, cerrado, Vector(arriba))); return P[-1]
def rect(a, b): return [(-a, -b), (-a, b), (a, b), (a, -b)]
def runa(c, u, t, k=.08, g=.012):
    """Un signo grabado en el plano que forman u y t."""
    c, u, t = Vector(c), Vector(u), Vector(t); n = u.cross(t); F = [[(-1, -.7), (1, -.7)], [(-1, 0), (0, .6), (1, 0)], [(0, -.6), (0, .7)], [(-1, .7), (.2, .1), (-1, -.5)], [(1, .6), (-1, .6), (1, -.5)]]
    for trazo in r.sample(F, 2): tira("runa", [c + u * p * k + t * q * k for p, q in trazo], rect(g, g), arriba=n)
def ojiva(a, h, n=8):
    """Contorno de un arco apuntado de media anchura a que arranca en h: de izquierda a derecha."""
    R = 2 * a * .92; cx = R - a; t = math.acos(cx / R); izq = [(cx - R * math.cos(t * i / n), h + R * math.sin(t * i / n)) for i in range(n + 1)]
    return izq + [(-x, z) for x, z in reversed(izq[:-1])]
def roca(c, k, mat="pena_umbral", s=None, corte=2):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=corte, radius=1, location=(0, 0, 0)); o = bpy.context.object; o.data.materials.append(material(mat)); s = r.random() * 99 if s is None else s
    for v in o.data.vertices: d = v.co.normalized(); v.co = Vector((d.x * k[0], d.y * k[1], d.z * k[2])) * (1 + .55 * noise.noise(d * 1.7 + Vector((s, 0, 0))) + .22 * noise.noise(d * 4.3 + Vector((0, s, 0))))
    for p in o.data.polygons: p.use_smooth = False
    o.rotation_euler = (0, 0, r.random() * 6); o.location = c; fijar(o); P.append(o); return o

OSC = .6
if CUAL == "ventana_umbral":               # arco apuntado de 2,2 por 3,4 m de hueco, sobre un escalón
    a = 1.1; c = [(-a, 0)] + ojiva(a, 1.55) + [(a, 0)]
    def fuera(k): return [(x * (1 + k / a), z + (k * .9 if z > 1.5 else 0)) for x, z in c]
    tira("sillar", [(x, 0, z + .5) for x, z in fuera(.24)], rect(.24, .30)); tira("talla", [(x, -.33, z + .5) for x, z in fuera(.12)], rect(.07, .06)); tira("talla", [(x, -.30, z + .5) for x, z in fuera(.42)], rect(.05, .07))
    piedra((0, -.1, .24), (3.5, 1.3, .48), "sillar", .03, .05, 2); piedra((0, -.75, .1), (3.0, .7, .22), "sillar_viejo", .03, .05, 2)
    for s in (-1, 1):
        piedra((s * 1.72, .02, 1.35), (.42, .52, 1.8), "sillar_viejo", .05, .05, 2); piedra((s * 1.72, .02, 2.36), (.54, .64, .22), "talla", .02, .03, 1)
        for i in range(3): runa((s * 1.72, -.255, .85 + i * .5), (1, 0, 0), (0, 0, 1), .12, .014)
    P.append(torno("bronce", [(.01, 0), (.16, .03), (.2, .12), (.12, .26), (.05, .32), (.01, .42)], 12)); mover(P[-1], (0, 0, 4.28))
    v = [(x, .02, z + .5) for x, z in c]; o = objeto("vista", "vista", v, [tuple(range(len(v)))[::-1]], False); P.append(o)
    uv = o.data.uv_layers.new(name="UV")
    for l in o.data.loops: q = o.data.vertices[l.vertex_index].co; uv.data[l.index].uv = ((q.x + a) / (2 * a), (q.z - .5) / 3.4)
    TOPE = 3400
elif CUAL == "abrigo":                     # losa de pie, rota por arriba, con dos puntales: por detrás no llega el viento
    x = -1.45
    for w, h in ((.72, 2.3), (.8, 2.75), (.68, 2.45), (.7, 1.95)): piedra((x + w / 2, 0, h / 2 - .1), (w - .02, .46, h + .2), "sillar" if r.random() < .7 else "sillar_viejo", .05, .05, 2); x += w
    piedra((0, 0, .1), (3.2, .95, .34), "sillar_viejo", .04, .05, 2); piedra((0, -.26, 1.5), (2.8, .08, .18), "talla", .01, .02, 1)
    for s in (-1, 1): o = piedra((0, 0, 0), (.34, .3, 1.9), "sillar_viejo", .03, .05, 2); girar(o, -.55, 'X'); mover(o, (s * .85, -.62, .72))
    for i in range(4): runa((-1.0 + i * .66, .235, 1.35), (1, 0, 0), (0, 0, 1), .16, .016)
    roca((1.5, .5, .1), (.38, .3, .28), "sillar_viejo"); roca((-1.4, .45, .06), (.26, .22, .2), "sillar_viejo"); TOPE = 1500
elif CUAL == "nudo":                       # piedra redonda con un ojal en medio, como el de una aguja
    P.append(torno("sillar", [(.01, .02), (1.0, .02), (1.12, -.02), (1.16, -.2), (.01, -.3)], 28)); tira("runa", [(.86 * math.cos(i / 28 * tau), .86 * math.sin(i / 28 * tau), .024) for i in range(28)], rect(.035, .014), True, (0, 0, 1))
    tira("bronce", [(.34 * math.cos(i / 20 * tau), .34 * math.sin(i / 20 * tau), .03) for i in range(20)], rect(.06, .04), True, (0, 0, 1))
    for i in range(6): a = i / 6 * tau; runa((math.cos(a) * .6, math.sin(a) * .6, .024), (-math.sin(a), math.cos(a), 0), (math.cos(a), math.sin(a), 0), .1, .014)
    TOPE = 900
elif CUAL == "caracola":                   # tumbada, con las vueltas marcadas, puntas en el hombro y la boca abierta hacia el frente
    V, C, F, n, m, vu = [], [], [], 150, 16, 5.2; g0 = 1.62
    for i in range(n + 1):
        a = i / n * vu * tau; g = g0 ** (a / tau - vu); R, q = .15 * g, .155 * g; z = .60 * (1 - g); ab = max(0, i / n - .93) / .07; pico = max(0, math.cos(a * 4)) ** 6 * (1 if i / n > .35 else 0)
        for k in range(m):
            b = k / m * tau; w = q * (1 + .16 * ab * (math.cos(b) > -.3) + .42 * pico * max(0, math.cos(b - .75)) ** 6 + .02 * math.sin(b * 7)); V.append((math.cos(a) * (R + w * math.cos(b)), math.sin(a) * (R + w * math.cos(b)), z + w * (1.12 if math.sin(b) > 0 else 1.45 + .5 * ab) * math.sin(b)))
    for i in range(n):
        for k in range(m): C.append((i * m + k, (i + 1) * m + k, (i + 1) * m + (k + 1) % m, i * m + (k + 1) % m))
    P.append(objeto("caracola", "miga", V, C)); L = [Vector(V[n * m + k]) for k in range(m)]; o = sum(L, Vector()) / m
    d = Vector((-math.sin(vu * tau), math.cos(vu * tau), 0)); W = [o + (p - o) * s + d * h for s, h in ((1.10, -.004), (1.0, .012), (.80, -.02), (.5, -.09)) for p in L]
    P.append(objeto("boca", "carne_caracola", W, [(s * m + k, (s + 1) * m + k, (s + 1) * m + (k + 1) % m, s * m + (k + 1) % m) for s in range(3) for k in range(m)] + [tuple(3 * m + k for k in reversed(range(m)))]))
    c = [];
    for i in range(24, n + 1, 2): a = i / n * vu * tau; g = g0 ** (a / tau - vu); R, q = .15 * g, .155 * g; b = 1.35; c.append((math.cos(a) * (R + q * 1.02 * math.cos(b)), math.sin(a) * (R + q * 1.02 * math.cos(b)), .60 * (1 - g) + q * 1.14 * math.sin(b)))
    tira("corteza_pan", c, rect(.007, .005))
    for o in P: girar(o, -vu * tau - pi, 'Z'); girar(o, -1.25, 'X'); girar(o, -1.0, 'Z'); mover(o, (0, 0, .26))
    TOPE = 2600
elif CUAL == "nidito":                     # nido de un palmo con tres huevos
    for i in range(46):
        a0 = r.random() * tau; R = r.uniform(.17, .25); z = .04 + (R - .17) * 1.5 + r.uniform(-.01, .04); L = r.uniform(.8, 1.9)
        tira(r.choice(("corteza", "paja", "paja", "mimbre")), [((R + .012 * math.sin(k * 2 + i)) * math.cos(a0 + L * k / 6), (R + .012 * math.cos(k + i)) * math.sin(a0 + L * k / 6), z + .02 * math.sin(k * 1.3 + i)) for k in range(7)], rect(.009, .008))
    P.append(torno("paja", [(.01, .015), (.14, .02), (.2, .06), (.215, .1), (.18, .02), (.01, 0)], 18))
    for x, y in ((.06, .03), (-.05, .05), (0, -.06)):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=9, radius=.046, location=(x, y, .075)); o = bpy.context.object; o.scale = (1, 1, 1.32); o.rotation_euler = (.5, x * 8, 0); o.data.materials.append(material("cal")); fijar(o); P.append(o)
        for p in o.data.polygons: p.use_smooth = True
    TOPE = 2300
elif CUAL == "pincel":                     # de medio metro, de pie, con la punta cargada de granate
    P.append(torno("madera", [(.006, 0), (.017, .02), (.026, .16), (.030, .30), (.024, .36)], 14)); P.append(torno("bronce", [(.025, .35), (.031, .36), (.029, .385), (.032, .40), (.036, .46), (.033, .465)], 16))
    P.append(torno("tela_roja", curva([(.031, .455), (.050, .52), (.046, .58), (.022, .645), (.002, .69)], 3), 16))
    for i in range(9): a = i / 9 * tau; tira("tela_roja", [((.036 + .016 * math.sin(k / 5 * pi)) * math.cos(a) * (1 - k / 6), (.036 + .016 * math.sin(k / 5 * pi)) * math.sin(a) * (1 - k / 6), .46 + k * .042) for k in range(6)], rect(.004, .004))
    TOPE = 800
for o in P: o.data.validate()
o = unir(P, CUAL); aligerar(o, TOPE); sombrear(o, OSC, 32); guardar(o, SALIDA)
