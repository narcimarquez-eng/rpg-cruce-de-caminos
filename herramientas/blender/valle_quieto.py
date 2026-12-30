"""Piezas de las zonas nuevas del Valle Quieto. uso: python valle_quieto.py <pieza> <salida.glb>
pieza: rueda_hora, puente_losa, estribo, farol_alto, cometa, hogaza, sombrero, campanilla"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from taller import *
PIEZA, SALE = sys.argv[1:3]; limpiar(len(PIEZA) * 7 + ord(PIEZA[-1])); r = random
def mover(o, en, eje='Z', a=0.0): o.data.transform(Matrix.Translation(en) @ Matrix.Rotation(a, 4, eje)); return o
def bola(mat, en, radios, n=16, giro=(0, 0, 0), tosco=0.0):
    """Elipsoide; giro en radianes sobre X, Y, Z."""
    bpy.ops.mesh.primitive_uv_sphere_add(segments=n, ring_count=max(6, n * 5 // 8), radius=1); o = bpy.context.object; o.data.materials.append(material(mat))
    M = Matrix.Translation(en) @ Matrix.Rotation(giro[2], 4, 'Z') @ Matrix.Rotation(giro[1], 4, 'Y') @ Matrix.Rotation(giro[0], 4, 'X') @ Matrix.Diagonal((*radios, 1)); o.data.transform(M)
    for v in o.data.vertices: v.co += v.co.normalized() * tosco * noise.noise(v.co * 9)
    for p in o.data.polygons: p.use_smooth = True
    return o
def rama(camino, grueso, fino, mat="corteza", n=9):
    """Tronco o rama que se afina a lo largo del camino."""
    P = [Vector(p) for p in curva(camino, 4)]; o = barrer(mat, P, redondo(1.0, n), arriba=Vector((.13, .97, .2)).normalized()); m = len(P); s = r.random() * 50
    for i, p in enumerate(P):
        g = grueso + (fino - grueso) * (i / (m - 1)) ** .8
        for j in range(n): v = o.data.vertices[i * n + j]; d = v.co - p; v.co = p + d * g * (1 + .28 * noise.noise(Vector((j * .9, i * .5, s))))
    normales(o); return o


def aro(mat, R, z, g, n=36, en=(0, 0)): return barrer(mat, [(en[0] + R * math.cos(i / n * math.tau), en[1] + R * math.sin(i / n * math.tau), z) for i in range(n)], redondo(g, 6), cerrado=True)


def girar(o, ang, eje, en=(0, 0, 0)): o.matrix_world = Matrix.Translation(en) @ Matrix.Rotation(ang, 4, eje) @ o.matrix_world; fijar(o); return o

def rueda_hora():
    """La rueda de la hora: esfera de bronce de 2 m con números grabados, en un pie de piedra. Mira a -Y. La aguja va aparte (aguja)."""
    o = [cubo("sillar", (0, .1, .18), (2.0, 1.1, .5), .05, .04, 2), cubo("trim", (0, .1, .5), (1.5, .8, .2), .04, .02, 2)]
    for s in (-1, 1): o += [barrer("sillar", [(s * .62, .12, .5), (s * .8, .12, 1.0), (s * 1.16, .12, 1.7), (s * 1.14, .12, 2.2)], redondo(.13, 8, .9)), bola("bronce", (s * 1.14, .12, 2.28), (.15, .15, .15), 12)]
    o.append(girar(torno("bronce", [(.01, -.05), (.92, -.05), (1.0, -.02), (1.0, .06), (.9, .07), (.86, .03), (.01, .03)], 48), math.pi / 2, 'X', (0, 0, 1.75)))
    for i in range(12):
        a = i / 12 * math.tau; q = cubo("hierro", (0, 0, 0), (.035 if i % 3 else .06, .03, .16 if i % 3 else .24), .006); mover(q, (0, 0, .74)); girar(q, a, 'Y'); o.append(mover(q, (0, -.045, 1.75)))
    for k in range(8):
        a = (k + .5) / 8 * math.tau; o.append(mover(girar(madera((0, 0, .98), (0, 0, 1.24), .035), a, 'Y'), (0, .02, 1.75)))
    o.append(barrer("bronce", [(1.0 * math.cos(i / 40 * math.tau), -.05, 1.75 + 1.0 * math.sin(i / 40 * math.tau)) for i in range(40)], redondo(.035, 6), cerrado=True))
    return unir(o, "rueda_hora"), .5

def puente_losa():
    """Un trozo del puente: 1,2 m a lo largo (X) y 3 de ancho. Se pisa en Z = 0."""
    o = [cubo("sillar", (0, y, -.17), (1.17, .97, .34), .04, .05, 2) for y in (-1.0, 0, 1.0)] + [cubo("trim", (0, s * 1.42, .16), (1.17, .24, .36), .035, .03, 2) for s in (-1, 1)]
    o += [cubo("sillar_viejo", (.05 * s, s * .62, -.5), (.9, .8, .38), .07, .09, 2) for s in (-1, 1)]; return unir(o, "puente_losa"), .4

def estribo():
    """Arranque del puente, con dos pilares. El puente sale hacia +X desde X = 0; se pisa en Z = 0."""
    o = [cubo("sillar", (-.9 + .02 * f, 0, -.35 - f * .62), (1.9, 3.5 + .22 * f, .6), .05, .05, 2) for f in range(6)]
    for s in (-1, 1): o += [cubo("sillar", (-.45, s * 1.55, .55), (.6, .6, 1.2), .05, .04, 2), cubo("trim", (-.45, s * 1.55, 1.2), (.76, .76, .16), .04, .02, 2), bola("sillar", (-.45, s * 1.55, 1.5), (.25, .25, .25), 14, tosco=.02), cubo("trim", (-1.3, s * 1.5, .16), (1.1, .26, .4), .04, .03, 2)]
    return unir(o, "estribo"), .5

def farol_alto():
    """Farol de la avenida: 3,4 m, de hierro, con el vidrio de «vidrio_boya»."""
    o = [torno("sillar", [(.42, -.2), (.42, .16), (.34, .24), (.3, .5), (.2, .56)], 8), torno("hierro", [(.12, .5), (.09, .7), (.055, .9), (.05, 2.3), (.09, 2.4), (.05, 2.46), (.2, 2.56), (.22, 2.6)], 10)]
    for i in range(6): a = i / 6 * math.tau; o += [barrer("hierro", [(.2 * math.cos(a), .2 * math.sin(a), 2.58), (.27 * math.cos(a), .27 * math.sin(a), 3.12)], redondo(.014, 5)), barrer("hierro", [(.06 * math.cos(a), .06 * math.sin(a), 2.2), (.2 * math.cos(a), .2 * math.sin(a), 2.32), (.17 * math.cos(a), .17 * math.sin(a), 2.52)], redondo(.012, 5))]
    o += [torno("vidrio_boya", [(.17, 2.6), (.235, 3.1)], 6), torno("bronce", [(.36, 3.1), (.32, 3.16), (.1, 3.38), (.06, 3.44), (.09, 3.5), (.01, 3.58)], 6)]
    return unir(o, "farol_alto"), .3

def cometa():
    """Cometa de tela y cañas, con su cola de lazos. 0,9 m."""
    v = [(0, 0, .95), (-.36, .03, .55), (0, -.05, .55), (.36, .03, .55), (0, 0, 0)]; o = [objeto("t1", "tela_roja", v, [(0, 1, 2), (2, 3, 4)]), objeto("t2", "oro_viejo", v, [(0, 2, 3), (1, 4, 2)])]
    o += [barrer("madera", [(0, .015, 0), (0, -.03, .5), (0, .015, .95)], redondo(.012, 6)), barrer("madera", [(-.36, .045, .55), (0, -.03, .55), (.36, .045, .55)], redondo(.01, 6))]
    c = [(.09 * math.sin(i * .9), .05 * math.cos(i * .7), -.1 * i) for i in range(12)]; o.append(barrer("soga", c, redondo(.007, 5)))
    for i in (2, 5, 8, 11):
        for s in (-1, 1): o.append(bola("tela_azul" if i % 2 else "tela_roja", (c[i][0] + s * .055, c[i][1], c[i][2]), (.055, .012, .03), 8))
    return unir(o, "cometa"), .15

def hogaza():
    o = [bola("corteza_pan", (0, 0, .1), (.21, .21, .12), 26, tosco=.02)]
    for s in (-1, 0, 1): o.append(barrer("miga", [(-.13 + .04 * abs(s), s * .075, .175 - .02 * abs(s)), (0, s * .08, .218 - .02 * abs(s)), (.13 - .04 * abs(s), s * .075, .175 - .02 * abs(s))], redondo(.014, 6)))
    return unir(o, "hogaza"), .15

def sombrero():
    """Sombrero de paja con cinta. 0,5 m."""
    o = [torno("mimbre", [(.27, .035), (.24, .015), (.13, .02), (.125, .1), (.1, .15), (.01, .165)], 30, tapas=False), torno("mimbre", [(.01, .15), (.095, .14), (.118, .1), (.125, .012), (.24, .005), (.27, .03)], 30, tapas=False), torno("tela_azul", [(.132, .022), (.131, .062)], 30, tapas=False)]
    o.append(bola("tela_azul", (.13, .02, .04), (.02, .05, .025), 8)); return unir(o, "sombrero"), .15

def campanilla():
    """Campanilla de mano, de bronce, con mango. 0,34 m."""
    o = [torno("bronce", [(.115, 0), (.118, .012), (.09, .05), (.072, .1), (.066, .14), (.04, .165), (.02, .17)], 26, tapas=False), torno("bronce", [(.02, .165), (.06, .135), (.066, .1), (.084, .05), (.11, .0)], 26, tapas=False), torno("madera", [(.018, .165), (.024, .19), (.018, .22), (.026, .29), (.02, .32), (.01, .33)], 12), bola("hierro", (0, 0, .02), (.024, .024, .03), 10)]
    return unir(o, "campanilla"), .12

o, ao = globals()[PIEZA](); aligerar(o, {"rueda_hora": 4200, "puente_losa": 700, "estribo": 2400, "farol_alto": 1500}.get(PIEZA, 900)); sombrear(o, ao, 32, .75); guardar(o, SALE)
