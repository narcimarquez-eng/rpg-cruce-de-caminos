"""Une la copa del pino con su tronco: al aligerarlo se perdieron las ramas gruesas entre 4,5 y 7 m. uso: python ramas_pino.py <pino.glb>"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from taller import *
F = os.path.abspath(sys.argv[1]); limpiar(4); bpy.ops.import_scene.gltf(filepath=F)
RAMAS = [((2.2, 1.45, 7.0), .15), ((-1.45, -.9, 7.05), .15), ((.25, -2.6, 7.3), .14), ((.1, 2.3, 7.2), .14), ((.3, .1, 8.6), .16)]
for nombre, tramos, lados in (("cerca", 6, 9), ("lejos", 3, 6), ("sombra", 2, 4)):
    o = bpy.data.objects[nombre]; me = o.data; im = [m.name for m in me.materials].index("corteza"); uv0 = me.uv_layers.active.name
    alto = [me.vertices[v].co for p in me.polygons if p.material_index == im for v in p.vertices]; alto = [o.matrix_world @ v for v in alto]
    boca = [v for v in alto if 4.2 < v.z < 4.6 and v.length < 6 and abs(v.x) < 1.2 and abs(v.y) < 1.2]; c = sum(boca, Vector()) / len(boca); R = max((v - c).length for v in boca) * .92
    nuevas = []
    for (fin, r1) in RAMAS:
        f = Vector(fin); a = c - Vector((0, 0, .35)); d = f - a; P = [a + Vector((d.x * t ** 1.6, d.y * t ** 1.6, d.z * t)) for t in [k / tramos for k in range(tramos + 1)]]
        V, C, U = [], [], []
        for k, p in enumerate(P):
            t = (P[min(k + 1, tramos)] - P[max(k - 1, 0)]).normalized(); x = t.cross(Vector((0, 1, 0))).normalized(); y = t.cross(x); q = R * (.80 - .1 * k) * (1 - k / tramos) + r1 * k / tramos
            for i in range(lados + 1): g = i / lados * math.tau; V.append(p + (x * math.cos(g) + y * math.sin(g)) * q); U.append((i / lados, k * .55))
        n = lados + 1; C = [(k * n + i, k * n + i + 1, (k + 1) * n + i + 1, (k + 1) * n + i) for k in range(tramos) for i in range(lados)]
        m2 = bpy.data.meshes.new("rama"); m2.from_pydata([tuple(v) for v in V], [], C); m2.materials.append(me.materials[im]); u = m2.uv_layers.new(name=uv0)
        for l in m2.loops: u.data[l.index].uv = U[l.vertex_index]
        for p in m2.polygons: p.use_smooth = True
        for col in me.color_attributes:
            w = m2.color_attributes.new(col.name, col.data_type, col.domain)
            for e in w.data: e.color = (.8, .8, .8, 1)
        r = bpy.data.objects.new("rama", m2); bpy.context.collection.objects.link(r); normales(r); nuevas.append(r)
    activar(o)
    for r in nuevas: r.select_set(True)
    bpy.ops.object.join(); print("##", nombre, c, R, len(o.data.polygons), [m.name for m in o.data.materials])
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=F, export_format='GLB', export_yup=True, export_vertex_color='ACTIVE' if bpy.data.objects["cerca"].data.color_attributes else 'NONE', export_materials='EXPORT', export_animations=False)
