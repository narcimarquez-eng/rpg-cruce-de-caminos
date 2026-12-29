"""Pradera: briznas curvas modeladas en Blender, y de ellas la mata cercana, las matas pintadas y el suelo visto desde arriba.
uso: python pradera.py <mata|matas|suelo> <carpeta de salida>
  mata   prado_mata.glb: 20 briznas con volumen para los primeros metros (color: r altura, g azar)
  matas  prado_matas.png: cuatro mechones densos con transparencia, 1 × 0,5 m cada uno
  suelo  prado_{diff,nor,alt}.png: 2 × 2 m que se repiten sin costura"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from taller import *
import numpy as np
QUE, SAL = sys.argv[1], os.path.abspath(sys.argv[2]); os.makedirs(SAL, exist_ok=True); r = np.random.default_rng(23)
VERDES = np.array([[.085, .180, .022], [.130, .225, .030], [.060, .135, .024], [.190, .270, .040], [.100, .200, .045]]); PAJA = np.array([.34, .27, .12])

def briznas(base, largo, ancho, inclina, curva, tramos=6, giro=None):
    """Cada brizna sale de su base, se inclina y se dobla por su peso. Devuelve vértices (n, tramos, 2, 3)."""
    n = len(base); a = r.uniform(0, 2 * np.pi, n) if giro is None else giro; d = np.stack([np.cos(a), np.sin(a), 0 * a], 1); t = np.linspace(0, 1, tramos)
    torsion = r.uniform(-.7, .7, n); p = base.copy(); V = np.zeros((n, tramos, 2, 3)); l = np.stack([-np.sin(a + torsion), np.cos(a + torsion), 0 * a], 1)
    for i, k in enumerate(t):
        w = ancho * (1 - k ** 2.2) * (.55 + .45 * min(1, k * 4)); V[:, i, 0] = p - l * w[:, None] / 2; V[:, i, 1] = p + l * w[:, None] / 2
        th = np.minimum(inclina + curva * k ** 1.3, 2.2); p = p + (d * np.sin(th)[:, None] + np.array([0, 0, 1]) * np.cos(th)[:, None]) * (largo / (tramos - 1))[:, None]
        p[:, 2] = np.maximum(p[:, 2], .004)
    return V
def malla(nombre, V, color, mat):
    n, t = V.shape[:2]; m = bpy.data.meshes.new(nombre); i = np.arange(n * t * 2).reshape(n, t, 2); f = np.stack([i[:, :-1, 0], i[:, :-1, 1], i[:, 1:, 1], i[:, 1:, 0]], -1).reshape(-1, 4)
    m.vertices.add(n * t * 2); m.vertices.foreach_set("co", V.reshape(-1)); m.loops.add(f.size); m.loops.foreach_set("vertex_index", f.reshape(-1)); m.polygons.add(len(f)); m.polygons.foreach_set("loop_start", np.arange(len(f)) * 4); m.update()
    c = m.color_attributes.new("Color", 'FLOAT_COLOR', 'POINT'); k = np.concatenate([np.repeat(color, 2, 1).reshape(-1, 3), np.ones((n * t * 2, 1))], 1); c.data.foreach_set("color", k.reshape(-1)); m.color_attributes.active_color = c
    m.polygons.foreach_set("use_smooth", np.ones(len(f), bool)); m.materials.append(mat); o = bpy.data.objects.new(nombre, m); bpy.context.collection.objects.link(o); return o
def tonos(n, tramos, secas=.05):
    c = VERDES[r.integers(0, len(VERDES), n)] * r.uniform(.8, 1.25, (n, 1)); s = r.random(n) < secas; c[s] = PAJA * r.uniform(.6, 1.1, (s.sum(), 1)); k = np.linspace(0, 1, tramos)[None, :, None]
    return c[:, None] * (.62 + .55 * k) * (1 + np.array([.22, .06, -.1]) * k ** 2)
def hoja(tipo='luz'):
    m = bpy.data.materials.new("hoja"); m.use_nodes = True; N, L = m.node_tree.nodes, m.node_tree.links; N.clear(); s = N.new('ShaderNodeOutputMaterial')
    if tipo == 'luz':
        c = N.new('ShaderNodeVertexColor'); c.layer_name = "Color"; a, b, q = N.new('ShaderNodeBsdfDiffuse'), N.new('ShaderNodeBsdfTranslucent'), N.new('ShaderNodeMixShader'); q.inputs[0].default_value = .35
        for x in (a, b): L.new(c.outputs[0], x.inputs[0])
        L.new(a.outputs[0], q.inputs[1]); L.new(b.outputs[0], q.inputs[2]); L.new(q.outputs[0], s.inputs[0])
    else:
        g, e = N.new('ShaderNodeNewGeometry'), N.new('ShaderNodeEmission'); v = N.new('ShaderNodeVectorMath'); v.operation = 'MULTIPLY_ADD'
        if tipo == 'normal': v.inputs[1].default_value = (.5, .5, .5); v.inputs[2].default_value = (.5, .5, .5); L.new(g.outputs['Normal'], v.inputs[0])
        else: # altura
            z = N.new('ShaderNodeSeparateXYZ'); L.new(g.outputs['Position'], z.inputs[0]); k = N.new('ShaderNodeCombineXYZ'); [L.new(z.outputs[2], k.inputs[i]) for i in range(3)]; v.inputs[1].default_value = (6, 6, 6); v.inputs[2].default_value = (.1, .1, .1); L.new(k.outputs[0], v.inputs[0])
        L.new(v.outputs[0], e.inputs[0]); L.new(e.outputs[0], s.inputs[0])
    return m
def camara(pos, rot, escala):
    c = bpy.data.cameras.new("c"); c.type = 'ORTHO'; c.ortho_scale = escala; o = bpy.data.objects.new("c", c); o.location = pos; o.rotation_euler = rot; bpy.context.collection.objects.link(o); bpy.context.scene.camera = o; return o
def pintar(archivo, w, h, muestras, crudo=False, transparente=False):
    e = bpy.context.scene; e.render.engine = 'CYCLES'; e.cycles.samples = muestras; e.cycles.use_denoising = False; e.cycles.max_bounces = 5; e.render.resolution_x, e.render.resolution_y = w, h; e.render.resolution_percentage = 100
    e.render.film_transparent = transparente; e.view_settings.view_transform = 'Raw' if crudo else 'Standard'; e.render.image_settings.file_format = 'PNG'; e.render.image_settings.color_mode = 'RGBA' if transparente else 'RGB'; e.render.filepath = os.path.join(SAL, archivo); bpy.ops.render.render(write_still=True)
def cielo(f):
    w = bpy.context.scene.world or bpy.data.worlds.new("w"); bpy.context.scene.world = w; w.use_nodes = True; b = w.node_tree.nodes['Background']; b.inputs[0].default_value = (1, 1, 1, 1); b.inputs[1].default_value = f

limpiar()
if QUE == "mata":
    n, T = 20, 3; a = r.uniform(0, 2 * np.pi, n); b = np.stack([np.cos(a), np.sin(a), 0 * a], 1) * (.19 * np.sqrt(r.random(n)))[:, None]
    V = briznas(b, r.uniform(.20, .46, n), r.uniform(.008, .0135, n), r.uniform(.05, .55, n), r.uniform(.5, 1.7, n), T); g = r.random(n)
    c = np.zeros((n, T, 3)); c[..., 0] = np.linspace(0, 1, T); c[..., 1] = g[:, None]; o = malla("mata", V, c, hoja()); activar(o); o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(SAL, "prado_mata.glb"), export_format='GLB', use_selection=True, export_yup=True, export_vertex_color='ACTIVE', export_materials='NONE', export_normals=False, export_animations=False)
elif QUE == "matas":
    cielo(1.15); m = hoja()
    for k in range(4):
        n = [330, 260, 300, 220][k]; T = 9; b = np.stack([np.clip(r.normal(0, .15, n), -.30, .30), r.uniform(-.16, .16, n), np.zeros(n)], 1); alto = [1, .8, .92, .7][k] * (1 - 1.6 * np.abs(b[:, 0]) ** 1.3)
        largo = r.uniform(.24, .56, n) * alto; V = briznas(b, largo, r.uniform(.006, .012, n), r.uniform(.02, .40, n), r.uniform(.3, 1.9, n), T); V[..., 0] = np.clip(V[..., 0], -.485, .485); V[..., 2] = np.minimum(V[..., 2], .485); V[..., 0] += 1.5 * k; malla(f"m{k}", V, tonos(n, T, .07), m)
        # espigas finas que asoman
        n = [5, 9, 3, 12][k]; b = np.stack([r.uniform(-.25, .25, n), r.uniform(-.1, .1, n), np.zeros(n)], 1); V = briznas(b, r.uniform(.40, .52, n), np.full(n, .0035), r.uniform(0, .2, n), r.uniform(.1, .6, n), T); V[:, -3:-1] += (V[:, -3:-1] - V[:, -3:-1].mean(2, keepdims=True)) * 2.2; V[..., 2] = np.minimum(V[..., 2], .485); V[..., 0] += 1.5 * k; malla(f"e{k}", V, np.tile(PAJA * .75, (n, T, 1)), m)
    c = camara((0, -5, .25), (np.pi / 2, 0, 0), 1.0)
    for k in range(4): c.location.x = 1.5 * k; pintar(f"_m{k}.png", 1024, 512, 96, transparente=True)
else:
    LADO = 2.0; n, T = 15000, 8; b = np.concatenate([r.uniform(-1, 1, (n, 2)), np.zeros((n, 1))], 1) # el peine: la hierba cae por zonas hacia el mismo lado
    f = lambda x, y, q: sum(np.sin(np.pi * (i * x + j * y) + q[i, j + 2]) / (1 + abs(i) + abs(j)) for i in range(3) for j in range(-2, 3)); q1, q2 = r.uniform(0, 6.3, (2, 3, 5)); g = np.arctan2(f(b[:, 0], b[:, 1], q1), f(b[:, 0], b[:, 1], q2)) + r.normal(0, .75, n)
    mech = .5 + .5 * np.tanh(1.2 * f(b[:, 0], b[:, 1], q1[::-1])); largo = r.uniform(.10, .30, n) * (.65 + .55 * mech); V = briznas(b, largo, r.uniform(.005, .0115, n), r.uniform(.25, 1.0, n), r.uniform(.6, 1.6, n), T, g); C = tonos(n, T, .08)
    VV, CC = [], []
    for dx in (-2, 0, 2):
        for dy in (-2, 0, 2):
            W = V + np.array([dx, dy, 0]); s = (np.abs(W[..., 0]).min((1, 2)) < 1.06) & (np.abs(W[..., 1]).min((1, 2)) < 1.06); VV.append(W[s]); CC.append(C[s])
    o = malla("prado", np.concatenate(VV), np.concatenate(CC), hoja()); p = cubo_suelo = bpy.data.meshes.new("s"); p.from_pydata([(-3, -3, 0), (3, -3, 0), (3, 3, 0), (-3, 3, 0)], [], [(0, 1, 2, 3)]); s = bpy.data.objects.new("s", p); bpy.context.collection.objects.link(s)
    tierra = bpy.data.materials.new("t"); tierra.use_nodes = True; tierra.node_tree.nodes['Principled BSDF'].inputs[0].default_value = (.035, .030, .014, 1); p.materials.append(tierra); camara((0, 0, 4), (0, 0, 0), LADO); cielo(1.25); pintar("prado_diff.png", 1024, 1024, 96)
    for t, a in (('normal', "prado_nor.png"), ('altura', "prado_alt.png")):
        k = hoja(t); o.data.materials[0] = k; p.materials[0] = k; pintar(a, 1024, 1024, 24, crudo=True)
