"""Piezas de la subida nueva de la Escalera. uso: python escalera2.py <huella_losa|giro_centro|giro_brazo|piedra_flota|petate|escudo_roto|rayas> <salida.glb>
Las que se pisan tienen el piso en Z = 0."""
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
if CUAL == "huella_losa":                  # 2,7 m, con la marca de una bota gastada en el centro
    o = piedra((0, 0, -.22), (2.7, 2.7, .44), "sillar", .035, .05, 3)
    tira("talla", [(a, b, .004) for a, b in ((-1.12, -1.12), (1.12, -1.12), (1.12, 1.12), (-1.12, 1.12))], rect(.05, .018), True, (0, 0, 1))
    for s, d in ((-1, -.25), (1, .28)):
        S = [(math.cos(i / 14 * tau) * (.13 if math.sin(i / 14 * tau) > 0 else .10) + s * .2, math.sin(i / 14 * tau) * .25 + d, .006) for i in range(14)]; tira("runa", S, rect(.014, .012), True, (0, 0, 1))
        tira("runa", [(s * .2 + math.cos(i / 10 * tau) * .085, d - .37 + math.sin(i / 10 * tau) * .09, .006) for i in range(10)], rect(.014, .012), True, (0, 0, 1))
    roca((0, 0, -.55), (1.0, 1.0, .35)); TOPE = 620
elif CUAL == "giro_centro":                # tambor de 6 m con su roca debajo, y un torno de cuatro barras en medio
    P.append(torno("sillar", [(.01, 0), (2.86, 0), (3.0, -.06), (3.0, -.5), (2.8, -.62), (2.55, -1.1), (.01, -1.1)], 40)); tira("talla", [(2.5 * math.cos(i / 40 * tau), 2.5 * math.sin(i / 40 * tau), .01) for i in range(40)], rect(.09, .03), True, (0, 0, 1))
    for i in range(12): a = i / 12 * tau; runa((math.cos(a) * 2.1, math.sin(a) * 2.1, .012), (-math.sin(a), math.cos(a), 0), (math.cos(a), math.sin(a), 0), .2, .02)
    for i in range(16): a = i / 16 * tau; o = piedra((0, 0, 0), (.9, .3, .4), "talla", .02, .04, 1); girar(o, a + pi / 2, 'Z', (math.cos(a) * 2.98, math.sin(a) * 2.98, -.28))
    roca((0, 0, -2.4), (2.3, 2.3, 1.7), corte=3); roca((.3, -.2, -4.6), (1.2, 1.1, 1.6))
    P.append(torno("madera", [(.36, 0), (.38, .1), (.27, .2), (.25, .8), (.33, .9), (.33, 1.12), (.01, 1.18)], 18))
    for z in (.24, .76): P.append(torno("hierro", [(.27, z), (.30, z + .01), (.30, z + .08), (.27, z + .09)], 18, tapas=False))
    for i in range(4): a = i / 4 * tau + .5; o = piedra((0, 0, 0), (1.05, .1, .1), "madera", .008, .02, 1); girar(o, a, 'Z', (math.cos(a) * .72, math.sin(a) * .72, 1.0))
    TOPE = 3600
elif CUAL == "giro_brazo":                 # un brazo de puente: de 2,7 a 8,5 m hacia +Y, 2,7 de ancho
    y = 2.7
    while y < 8.4:
        l = min(r.uniform(.85, 1.15), 8.5 - y); l = 8.5 - y if 8.5 - y - l < .4 else l; x = -1.3
        for w in r.choice(((1.1, 1.5), (1.5, 1.1), (.8, 1.0, .8))): piedra((x + w / 2, y + l / 2, -.2), (w - .015, l - .015, .4), "sillar_viejo" if r.random() < .3 else "sillar", .02, .03, 1); x += w
        y += l
    for s in (-1, 1):
        tira("sillar", [(s * 1.05, 2.4, -1.0), (s * 1.05, 4.2, -.62), (s * 1.05, 6.2, -.5), (s * 1.05, 8.3, -.46)], rect(.17, .2), arriba=(0, 0, 1))
        for q in (3.2, 4.9, 6.6, 8.2): P.append(torno("hierro", [(.05, 0), (.04, .1), (.03, .75), (.055, .8), (.01, .88)], 8)); mover(P[-1], (s * 1.24, q, 0))
        tira("hierro", [(s * 1.24, 3.2 + i * 5 / 24, .74 - .13 * abs(math.sin(i / 24 * pi * 3))) for i in range(25)], rect(.022, .022))
    TOPE = 1500
elif CUAL == "piedra_flota":               # roca plana de 3 m para saltar encima
    o = roca((0, 0, -.95), (1.75, 1.7, 1.3), corte=3)
    for v in o.data.vertices: v.co.z = min(v.co.z, -.06)
    n = 9; q = [(1.42 + r.uniform(-.1, .1)) for _ in range(n)]
    P.append(torno("sillar", [(.01, 0), (1.42, 0), (1.5, -.06), (1.46, -.34), (.01, -.4)], 11)); tira("talla", [(1.12 * math.cos(i / 24 * tau), 1.12 * math.sin(i / 24 * tau), .008) for i in range(24)], rect(.05, .02), True, (0, 0, 1))
    for i in range(4): a = i / 4 * tau; runa((math.cos(a) * .6, math.sin(a) * .6, .01), (-math.sin(a), math.cos(a), 0), (math.cos(a), math.sin(a), 0), .2, .02)
    roca((.2, .1, -2.3), (.8, .7, .9)); TOPE = 1000
elif CUAL == "petate":                     # donde durmió: manta enrollada, taza y un candil apagado
    P.append(barrer("lona", [(-.75, 0, .17), (.75, 0, .17)], [(.17 * math.cos(i / 14 * tau), .17 * math.sin(i / 14 * tau)) for i in range(14)]))
    for s in (-1, 1):
        tira("tela_roja", [(s * (.752), .015 * i * math.cos(i * .8), .17 + .015 * i * math.sin(i * .8)) for i in range(1, 11)], rect(.008, .012), arriba=(1, 0, 0)); tira("cuero", [(s * .42, .182 * math.cos(i / 16 * tau), .17 + .182 * math.sin(i / 16 * tau)) for i in range(16)], rect(.03, .01), True, (1, 0, 0))
    o = piedra((.1, .62, .02), (1.7, .75, .05), "tela_roja", .03, .02, 4)
    P.append(torno("hierro", [(.05, .0), (.06, .02), (.062, .13), (.054, .13), (.05, .02), (.01, .02)], 14)); mover(P[-1], (-1.05, .3, 0)); tira("hierro", [(-1.05 - .06 - .04 * math.sin(i / 6 * pi), .3, .03 + .08 * i / 6) for i in range(7)], rect(.008, .012))
    P.append(torno("bronce", [(.1, 0), (.12, .02), (.05, .06), (.05, .12), (.09, .16), (.10, .2), (.02, .24)], 14)); mover(P[-1], (-1.0, -.25, 0)); TOPE = 1400
elif CUAL == "escudo_roto":                # partido en dos, apoyado en una piedra
    roca((0, .25, .15), (.55, .35, .45))
    for s in (-1, 1):
        n = 9; cont = [(s * x, z) for x, z in ((.03, .72), (.22, .76), (.40, .70), (.42, .35), (.33, .0), (.16, -.28), (.02, -.42), (.07, -.1), (-.02, .2), (.08, .45))]; V = [(x, -.05 - .10 * (1 - (x / .45) ** 2) + d, z) for d in (0, .035) for x, z in cont]; m = len(cont)
        C = [tuple(range(m))[::-s], tuple(range(m, 2 * m))[::s]] + [((i + 1) % m, i, m + i, m + (i + 1) % m)[::-s] for i in range(m)]; o = objeto("mitad", "acero", V, C); P.append(o)
        tira("oro_viejo", [(x, -.06 - .10 * (1 - (x / .45) ** 2), z) for x, z in cont[:7]], rect(.022, .018), arriba=(0, 1, 0))
        if s < 0: girar(o, .16, 'X', (0, 0, .46)); mover(P[-1], (0, 0, .46)); girar(P[-1], .16, 'X')
        else: girar(o, 1.42, 'X', (.62, -.45, .13)); mover(P[-1], (0, 0, 0)); girar(P[-1], 1.42, 'X', (.62, -.45, .13))
    TOPE = 900
elif CUAL == "rayas":                      # losa de pie llena de rayas, de cinco en cinco
    piedra((0, .08, .85), (1.8, .32, 1.9), "sillar", .05, .08, 3); piedra((0, .08, .0), (2.1, .7, .3), "sillar_viejo", .04, .05, 2)
    for f in range(6):
        for c in range(6):
            if f == 0 and c > 3: continue
            x, z = -.72 + c * .27, .28 + f * .22; k = 5 if (f, c) != (0, 3) else 3
            for i in range(min(k, 4)): tira("runa", [(x + i * .04, -.095, z), (x + i * .04 + r.uniform(-.008, .008), -.095, z + .13)], rect(.007, .012), arriba=(0, 1, 0))
            if k == 5: tira("runa", [(x - .025, -.097, z + .03), (x + .145, -.097, z + .10)], rect(.007, .012), arriba=(0, 1, 0))
    roca((.95, -.3, .08), (.2, .16, .14), "sillar_viejo"); TOPE = 1700
for o in P: o.data.validate()
o = unir(P, CUAL); aligerar(o, TOPE); sombrear(o, OSC, 32); guardar(o, SALIDA)
