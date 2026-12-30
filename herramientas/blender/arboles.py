"""Prepara un árbol de Mundos-2.0 para el juego sin perder su aspecto. uso: SIMPLIFICADOR=<meshopt_simplifier.module.js de three> python arboles.py <original.glb> <nombre> <carpeta>
Niveles: cerca (todas las hojas del original), medio, lejos y sombra (menos tarjetas, algo mayores, repartidas por toda la copa).
Deja <nombre>.glb, sus dos texturas y <nombre>_lejano.png, la silueta para la distancia, hecha con el original."""
import bpy, sys, json, struct, io, os, subprocess
import numpy as np
from PIL import Image

orig, nombre, sal = sys.argv[-3:]
b = open(orig, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]
def leer(a):
    A = j["accessors"][a]; v = j["bufferViews"][A["bufferView"]]; k = {"VEC2": 2, "VEC3": 3}[A["type"]]
    return np.frombuffer(B, np.float32, A["count"] * k, v.get("byteOffset", 0) + A.get("byteOffset", 0)).reshape(-1, k).copy()
def imagen(i):
    v = j["bufferViews"][j["images"][i]["bufferView"]]; return Image.open(io.BytesIO(B[v.get("byteOffset", 0):][:v["byteLength"]]))
def malla(i):
    at = j["meshes"][i]["primitives"][0]["attributes"]; p = leer(at["POSITION"]); p[:, 1] += j["nodes"][i + 1]["matrix"][13]
    return p, leer(at["NORMAL"]), leer(at["TEXCOORD_0"]), leer(at["COLOR_0"]) if "COLOR_0" in at else np.ones_like(p)

# --- Copa: tarjetas de 12 vértices (4 triángulos) ---
P, N, U, C = (q.reshape(-1, 12, q.shape[1]) for q in malla(1))
def tarjetas(parte, dobla, aire):
    if parte >= 1:
        cual = np.arange(len(P))
    else:                          # en orden por casillas del espacio, una de cada tantas: ninguna zona se queda calva
        c = P.mean(1); q = ((c - c.min(0)) / (np.ptp(c, 0).max() + 1e-6) * 63).astype(int); m = np.zeros(len(c), int)
        for k in range(6):
            for e in range(3): m |= ((q[:, e] >> k) & 1) << (3 * k + e)
        cual = np.argsort(m, kind="stable")[(np.arange(int(len(P) * parte)) / parte).astype(int)]
    p, nn, u, c = P[cual], N[cual], U[cual], C[cual]
    p = p.mean(1, keepdims=True) + (p - p.mean(1, keepdims=True)) * (parte ** -.5 * aire if parte < 1 else 1)
    if not dobla:                  # de lejos, la tarjeta es un rectángulo: sus cuatro esquinas
        d = u - u.mean(1, keepdims=True); d /= np.abs(d).max(1, keepdims=True); i = np.arange(len(u))
        e = [np.argmax(d @ np.array(s, float), 1) for s in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        o = [e[0], e[1], e[2], e[0], e[2], e[3]]
        p, nn, u, c = (np.stack([q[i, k] for k in o], 1) for q in (p, nn, u, c))
    return [q.reshape(-1, q.shape[2]).astype(np.float32) for q in (p, nn, u, c)]

# --- Tronco: normales suaves y meshoptimizer ---
tp, tn, tu, tc = malla(0)
NIVELES = [("cerca", 1, True, 1, .35), ("medio", .42, False, .95, .09), ("lejos", .2, False, .92, .03), ("sombra", .1, False, .9, .02)]
def troncos():
    un, inv = np.unique(np.round(tp, 4), axis=0, return_inverse=True); inv = inv.ravel()
    sn = np.zeros_like(un); np.add.at(sn, inv, tn); sn /= np.linalg.norm(sn, axis=1, keepdims=True) + 1e-9
    t = np.concatenate((tp, sn[inv], tu, tc), 1).astype(np.float32); v, ix = np.unique(np.round(t, 4), axis=0, return_inverse=True)
    e, s = f"/tmp/{nombre}_e.json", f"/tmp/{nombre}_s.json"
    json.dump({"pos": v[:, :3].ravel().tolist(), "uv": v[:, 6:8].ravel().tolist(), "idx": ix.ravel().tolist(), "partes": [q[4] for q in NIVELES]}, open(e, "w"))
    subprocess.run(["node", os.path.dirname(os.path.abspath(__file__)) + "/aligerar.mjs", os.environ["SIMPLIFICADOR"], e, s], check=True)
    return [[v[q][:, a:b] for a, b in ((0, 3), (3, 6), (6, 8), (8, 11))] for q in json.load(open(s))]

def une(q):                        # vértices repetidos fuera
    t = np.concatenate(q, 1).astype(np.float32); un, inv = np.unique(np.round(t, 5), axis=0, return_inverse=True)
    return [un[:, :3], un[:, 3:6], un[:, 6:8], np.clip(un[:, 8:11], 0, 1)], inv.ravel()

J = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0, 1, 2, 3]}], "nodes": [], "meshes": [], "accessors": [], "bufferViews": [], "samplers": [{"wrapS": 10497, "wrapT": 10497}],
     "materials": [{"name": "hojas", "alphaMode": "MASK", "alphaCutoff": .5, "doubleSided": True, "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}}},
                   {"name": "corteza", "pbrMetallicRoughness": {"baseColorTexture": {"index": 1}}}],
     "textures": [{"source": 0, "sampler": 0}, {"source": 1, "sampler": 0}], "images": []}
D = bytearray()
def vista(x):
    while len(D) % 4: D.append(0)
    J["bufferViews"].append({"buffer": 0, "byteOffset": len(D), "byteLength": len(x)}); D.extend(x); return len(J["bufferViews"]) - 1
def acc(a, t, c):
    r = {"bufferView": vista(a.tobytes()), "componentType": c, "count": len(a) if t != "SCALAR" else a.size, "type": t}
    if t == "VEC3" and c == 5126: r |= {"min": a.min(0).tolist(), "max": a.max(0).tolist()}
    J["accessors"].append(r); return len(J["accessors"]) - 1
TR = troncos()
for i, (nv, f, dobla, aire, _) in enumerate(NIVELES):
    pr = []; cu = []
    for k, q in enumerate((tarjetas(f, dobla, aire), TR[i])):
        (p, nn, u, c), ix = une(q); cu.append(len(ix) // 3)
        pr.append({"attributes": {"POSITION": acc(p, "VEC3", 5126), "NORMAL": acc(nn, "VEC3", 5126), "TEXCOORD_0": acc(u, "VEC2", 5126),
                                  "COLOR_0": acc((np.c_[c, np.ones(len(c))] * 255).astype(np.uint8), "VEC4", 5121)}, "indices": acc(ix.astype(np.uint32), "SCALAR", 5125), "material": k})
        J["accessors"][pr[-1]["attributes"]["COLOR_0"]]["normalized"] = True
    J["meshes"].append({"name": nv, "primitives": pr}); J["nodes"].append({"name": nv, "mesh": i}); print(nombre, nv, cu)
hoj = imagen(1).convert("RGBA").resize((1024, 1024), 1); cor = imagen(0).convert("RGB")
for nm, im in (("hojas", hoj), ("corteza", cor)):
    t = io.BytesIO(); im.save(t, "PNG", optimize=True); open(f"{sal}/{nombre}_{nm}.png", "wb").write(t.getvalue()); J["images"].append({"name": nm, "mimeType": "image/png", "bufferView": vista(t.getvalue())})
while len(D) % 4: D.append(0)
J["buffers"] = [{"byteLength": len(D)}]; h = json.dumps(J).encode(); h += b" " * (-len(h) % 4)
open(f"{sal}/{nombre}.glb", "wb").write(struct.pack("<III", 0x46546C67, 2, 28 + len(h) + len(D)) + struct.pack("<II", len(h), 0x4E4F534A) + h + struct.pack("<II", len(D), 0x4E4942) + D)

# --- Silueta: el original de frente, sin luz ---
bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene
for i, (p, u, c, im) in enumerate(((tp, tu, tc, imagen(0)), (P.reshape(-1, 3), U.reshape(-1, 2), C.reshape(-1, 3), imagen(1)))):
    m = bpy.data.meshes.new("m"); m.from_pydata([(x, -z, y) for x, y, z in p.tolist()], [], np.arange(len(p)).reshape(-1, 3).tolist())
    q = u.copy(); q[:, 1] = 1 - q[:, 1]; m.uv_layers.new(name="uv").data.foreach_set("uv", q.ravel())
    m.color_attributes.new("c", "FLOAT_COLOR", "CORNER").data.foreach_set("color", np.c_[c, np.ones(len(c))].astype(np.float32).ravel())
    ruta = f"/tmp/{nombre}_{i}.png"; im.save(ruta); w = bpy.data.materials.new("w"); w.use_nodes = True; T = w.node_tree; T.nodes.clear(); A = lambda k: T.nodes.new("ShaderNode" + k)
    tx, vc, mu, em, tr, mx, ou, gt = A("TexImage"), A("VertexColor"), A("MixRGB"), A("Emission"), A("BsdfTransparent"), A("MixShader"), A("OutputMaterial"), A("Math")
    tx.image = bpy.data.images.load(ruta); vc.layer_name = "c"; mu.blend_type = "MULTIPLY"; mu.inputs[0].default_value = 1; gt.operation = "GREATER_THAN"; gt.inputs[1].default_value = .4
    L = T.links.new; L(tx.outputs[0], mu.inputs[1]); L(vc.outputs[0], mu.inputs[2]); L(mu.outputs[0], em.inputs[0]); L(tx.outputs[1], gt.inputs[0]); L(gt.outputs[0], mx.inputs[0]); L(tr.outputs[0], mx.inputs[1]); L(em.outputs[0], mx.inputs[2]); L(mx.outputs[0], ou.inputs[0])
    m.materials.append(w); s.collection.objects.link(bpy.data.objects.new("o", m))
todo = np.r_[tp, P.reshape(-1, 3)]; an = 2 * np.abs(todo[:, 0]).max() + .2; al = todo[:, 1].max() + .1
cam = bpy.data.cameras.new("c"); cam.type = "ORTHO"; cam.ortho_scale = max(an, al); o = bpy.data.objects.new("c", cam); o.location = (0, -40, al / 2); o.rotation_euler = (np.pi / 2, 0, 0); s.collection.objects.link(o); s.camera = o
s.render.engine = "CYCLES"; s.cycles.samples = 24; s.cycles.transparent_max_bounces = 64; s.render.film_transparent = True; s.view_settings.view_transform = "Standard"
s.render.resolution_x, s.render.resolution_y = (512, 512); 
if al > an: s.render.resolution_x = 512; s.render.resolution_y = 512; cam.ortho_scale = al; s.render.pixel_aspect_y = 1; s.render.pixel_aspect_x = 1
s.render.filepath = f"/tmp/{nombre}_s.png"; bpy.ops.render.render(write_still=True)
im = Image.open(s.render.filepath).convert("RGBA"); esc = cam.ortho_scale; W, Hh = im.size
im = im.crop((int(W / 2 - an / esc * W / 2), int(Hh / 2 - al / esc * Hh / 2), int(W / 2 + an / esc * W / 2), int(Hh / 2 + al / esc * Hh / 2))).resize((512, 512), 1)
a = np.asarray(im).astype(float)       # el color se extiende bajo lo transparente, para que no salga borde
for _ in range(24):
    k = a[..., 3:] > 8; v = np.zeros_like(a[..., :3]); w = np.zeros(a.shape[:2] + (1,))
    for d in ((1, 0), (-1, 0), (0, 1), (0, -1)): v += np.roll(a[..., :3] * k, d, (0, 1)); w += np.roll(k, d, (0, 1))
    a[..., :3] = np.where(k | (w == 0), a[..., :3], v / np.maximum(w, 1)); al2 = np.where(~k & (w > 0), 9., a[..., 3:]); a[..., 3:] = al2
a[..., 3][a[..., 3] <= 9] = 0
Image.fromarray(a.clip(0, 255).astype(np.uint8)).save(f"{sal}/{nombre}_lejano.png", optimize=True)
print(nombre, "tamano", round(an, 2), round(al, 2))
