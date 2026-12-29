"""El Árbol Madre de Cantalba: tronco, raíces que abrazan la hondonada, ramas y la puerta de raíces. Uso: python3 construir_arbol_madre.py
Deja arbol_madre.glb y raices_puerta.glb en assets/modelos/bosque, y los sitios de la copa en arbol_madre.json. UV en metros."""
import json, struct, pathlib, numpy as np
sal = pathlib.Path(__file__).parent.parent / "assets/modelos/bosque"; rng = np.random.default_rng(12)
datos = np.fromfile(sal.parent.parent / "terreno/cantalba/altura_cerca.bin", "<f4").reshape(257, 257)
def suelo(x, z):
    u, v = np.clip((x + 64) * 2, 0, 255.99), np.clip((z + 64) * 2, 0, 255.99); i, j = int(v), int(u); a, b = v - i, u - j
    return float((datos[i, j] * (1 - b) + datos[i, j + 1] * b) * (1 - a) + (datos[i + 1, j] * (1 - b) + datos[i + 1, j + 1] * b) * a)
class Malla:
    def __init__(s): s.p, s.n, s.t, s.c, s.i = [], [], [], [], []
    def tubo(s, eje, radio, lados=10, nudo=.12, costillas=0, tono=lambda p: 1.0):
        """Barre un perfil abollado a lo largo de una curva; la corteza corre a lo largo."""
        eje = np.array(eje, float); radio = np.array(radio, float); m = len(eje); tan = np.gradient(eje, axis=0); tan /= np.linalg.norm(tan, axis=1, keepdims=True)
        a = np.array([1., 0, 0]) if abs(tan[0][0]) < .8 else np.array([0, 0, 1.]); largo = np.r_[0, np.cumsum(np.linalg.norm(np.diff(eje, axis=0), axis=1))]; f1, f2 = rng.uniform(0, 6.28, 2)
        g = np.arange(lados + 1) / lados * 2 * np.pi; base = len(s.p); P = np.zeros((m, lados + 1, 3)); vuelta = max(1, round(2 * np.pi * radio.max() / 2.4))
        for k in range(m):
            u = a - tan[k] * (a @ tan[k]); u /= np.linalg.norm(u); a = u; w = np.cross(tan[k], u)
            r = radio[k] * (1 + nudo * np.sin(3 * g + f1 + largo[k] * .5) * .6 + nudo * np.sin(5 * g + f2 - largo[k] * .8) * .4)
            if costillas: r *= 1 + .30 * np.clip(1 - k / (m * .45), 0, 1) * np.abs(np.sin(costillas / 2 * g + f1)) ** 1.5
            P[k] = eje[k] + np.outer(np.cos(g) * r, u) + np.outer(np.sin(g) * r, w)
        du = np.gradient(P, axis=1); du[:, 0] = du[:, -1] = (P[:, 1] - P[:, -2]) / 2; dv = np.gradient(P, axis=0); N = np.cross(du, dv); N /= np.linalg.norm(N, axis=2, keepdims=True) + 1e-9
        if (N[0, 0] @ (P[0, 0] - eje[0])) < 0: N = -N; giro = True
        else: giro = False
        for k in range(m):
            for q in range(lados + 1):
                x, y, z = P[k, q]; mancha = 1 + .16 * np.sin(x * .9 + y * .55) + .13 * np.sin(z * 1.1 - y * .8 + 2) + .10 * np.sin(y * 2.3 + x * .4); t = float(np.clip(tono(P[k, q]) * mancha, .22, 1.25)); s.p.append(P[k, q]); s.n.append(N[k, q]); s.t.append((q / lados * vuelta, largo[k] / 2.4 * (.62 if costillas else 1))); s.c.append((t * (1 - .10 * (mancha - 1)), t, t * (1 - .25 * abs(mancha - 1)), 1))
        for k in range(m - 1):
            for q in range(lados):
                a0, b0, c0, d0 = base + k * (lados + 1) + q, base + k * (lados + 1) + q + 1, base + (k + 1) * (lados + 1) + q + 1, base + (k + 1) * (lados + 1) + q
                s.i += [a0, c0, b0, a0, d0, c0] if giro else [a0, b0, c0, a0, c0, d0]
    def guardar(s, nombre):
        def alinea(b): return b + b"\0" * (-len(b) % 4)
        partes = [np.array(s.p, "<f4"), np.array(s.n, "<f4"), np.array(s.t, "<f4"), np.array(s.c, "<f4"), np.array(s.i, "<u4")]; bin_, vistas, acc = b"", [], []
        for a, (tipo, comp) in zip(partes, (("VEC3", 5126), ("VEC3", 5126), ("VEC2", 5126), ("VEC4", 5126), ("SCALAR", 5125))):
            b = alinea(a.tobytes()); vistas.append({"buffer": 0, "byteOffset": len(bin_), "byteLength": len(b)}); acc.append({"bufferView": len(vistas) - 1, "componentType": comp, "count": len(a), "type": tipo}); bin_ += b
        acc[0].update(min=partes[0].min(0).tolist(), max=partes[0].max(0).tolist())
        j = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0, "name": nombre}], "materials": [{"name": "corteza"}],
             "meshes": [{"name": nombre, "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2, "COLOR_0": 3}, "indices": 4, "material": 0}]}], "accessors": acc, "bufferViews": vistas, "buffers": [{"byteLength": len(bin_)}]}
        t = json.dumps(j).encode(); t += b" " * (-len(t) % 4)
        (sal / f"{nombre}.glb").write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(t) + len(bin_)) + struct.pack("<I4s", len(t), b"JSON") + t + struct.pack("<I4s", len(bin_), b"BIN\0") + bin_); print(nombre, len(s.i) // 3, "triángulos")
def curva(p, n=6):
    p = np.array(p, float); p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); o = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        for t in np.arange(n) / n: o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(o + [p[-2]])
X, Z = -35, -31; Y = suelo(X, Z); HX, HZ = -17, -24
if __name__ == "__main__":
    m = Malla(); sombra = lambda p: .45 + .55 * np.clip((p[1] - Y) / 3.5, 0, 1)
    tronco = curva([(X, Y - 1.2, Z), (X + .3, Y + 3, Z), (X - .5, Y + 9, Z + .5), (X + .6, Y + 15, Z + .2), (X + .2, Y + 21, Z - .4)], 7); k = np.linspace(0, 1, len(tronco))
    m.tubo(tronco, 3.3 + 2.6 * np.exp(-k * 9) - 1.5 * k, 30, .10, 9, sombra)
    # Raíces: unas se hunden cerca; otras saltan el borde de la hondonada y se clavan en su suelo
    hacia = np.arctan2(HZ - Z, HX - X)
    for i in range(15):
        a = hacia + (i - 7) * .43 + rng.uniform(-.14, .14); dentro = abs(i - 7) <= 3; c, s = np.cos(a), np.sin(a); g = rng.uniform(.75, 1.25)
        pts = [(X + c * 1.6, Y + rng.uniform(2.2, 3.4), Z + s * 1.6), (X + c * 4.0, Y + rng.uniform(.9, 1.5), Z + s * 4.0)]
        if dentro:                                       # abren en abanico, montan el borde y caen dentro
            r = hacia + np.pi - (i - 7) * .40 + rng.uniform(-.1, .1); fin = np.array([HX + np.cos(r) * 9.0, HZ + np.sin(r) * 9.0]); medio = np.array([X + c * 7.2, Z + s * 7.2]); alto = np.array([HX + np.cos(r) * 15.4, HZ + np.sin(r) * 15.4])
            for (x, z), y in ((medio, .5), ((medio + alto) / 2 + rng.uniform(-.6, .6, 2), .7), (alto, .55), (alto * .55 + fin * .45, 1.1), (alto * .22 + fin * .78 + rng.uniform(-.8, .8, 2), .5), (fin, -.8)): pts.append((x, suelo(x, z) + y, z))
        else:
            L = rng.uniform(12, 17); w = rng.uniform(-.25, .25)
            for t, y in ((.45, .45), (.68, .5), (.86, .15), (1, -.8)): x, z = X + np.cos(a + w * t) * L * t, Z + np.sin(a + w * t) * L * t; pts.append((x, suelo(x, z) + y, z))
        e = curva(pts, 5); q = np.linspace(0, 1, len(e)); m.tubo(e, g * (.28 + 1.35 * (1 - q) ** 1.9), 10, .2, 0, lambda p: .5 + .5 * np.clip((p[1] - suelo(p[0], p[2])) / 1.2, 0, 1))
    # Raíces sueltas que asoman por todo el borde
    for i in range(16):
        a = i / 16 * 6.283 + rng.uniform(-.1, .1)
        if abs((a - np.arctan2(-6 - HZ, -4.5 - HX) + np.pi) % (2 * np.pi) - np.pi) < .42: continue
        pts = [(HX + np.cos(a + w) * r, suelo(HX + np.cos(a + w) * r, HZ + np.sin(a + w) * r) + y, HZ + np.sin(a + w) * r) for r, y, w in ((21, -.5, 0), (18.4, .5, .05), (16, .7, -.03), (13.6, .8, .06), (11.2, .35, rng.uniform(-.12, .12)), (8.8, -.4, rng.uniform(-.2, .2)))]
        e = curva(pts, 4); q = np.linspace(0, 1, len(e)); m.tubo(e, rng.uniform(.28, .5) * (1 - .6 * q), 7, .18, 0, lambda p: .5 + .5 * np.clip((p[1] - suelo(p[0], p[2])) / .8, 0, 1))
    copa = []
    for i in range(9):
        a = i * 2.4 + rng.uniform(-.2, .2); y = Y + 12.5 + i * 1.05; L = rng.uniform(11, 15) * (1 - .045 * i); b = tronco[int(np.argmin(abs(tronco[:, 1] - y)))]; c, s = np.cos(a), np.sin(a)
        pts = [b, b + [c * L * .3, 1.6, s * L * .3], b + [c * L * .65, 3.4 + rng.uniform(-.5, 1), s * L * .65], b + [c * L, 4.6 + rng.uniform(-.5, 2), s * L]]; e = curva(pts, 5); q = np.linspace(0, 1, len(e)); m.tubo(e, 1.15 * (1 - .82 * q), 9, .14)
        for t, r in ((.5, 3.6), (.78, 4.2), (1, 4.6)): copa.append([*(e[int(t * (len(e) - 1))] + [0, 1.2, 0]).round(2).tolist(), r])
        for lado in (-1, 1):
            o = e[len(e) // 2]; g = a + lado * .75; f = curva([o, o + [np.cos(g) * 3, 1.2, np.sin(g) * 3], o + [np.cos(g) * 6.2, 2.6, np.sin(g) * 6.2]], 4); q = np.linspace(0, 1, len(f)); m.tubo(f, .45 * (1 - .75 * q), 6); copa.append([*(f[-1] + [0, .8, 0]).round(2).tolist(), 4.0])
    for i in range(5): copa.append([round(X + np.cos(i * 1.26) * 4.0, 2), round(Y + 24 + (i % 2) * 1.4, 2), round(Z + np.sin(i * 1.26) * 4.0, 2), 4.6])
    copa.append([X, round(Y + 27.5, 2), Z, 4.8]); m.guardar("arbol_madre"); (sal / "arbol_madre.json").write_text(json.dumps(copa))
    # La puerta: raíces trenzadas de lado a lado, 9 m de ancho
    p = Malla()
    for i in range(17):
        x = -4.6 + i * .575 + rng.uniform(-.12, .12); pts = [(x, -1.4, rng.uniform(-.3, .3)), (x + rng.uniform(-.5, .5), .9, rng.uniform(-.35, .35)), (x + rng.uniform(-.7, .7), 2.5, rng.uniform(-.35, .35)), (x + rng.uniform(-.9, .9), 4.1 + rng.uniform(-.5, .5), rng.uniform(-.3, .3)), (x + rng.uniform(-1, 1), 5.0 + rng.uniform(-.3, .8), rng.uniform(-.5, .5))]
        e = curva(pts, 4); q = np.linspace(0, 1, len(e)); p.tubo(e, rng.uniform(.20, .36) * (1 - .72 * q), 7, .16, 0, lambda v: .5 + .5 * np.clip(v[1] / 1.5, 0, 1))
    for y in (1.1, 2.3, 3.4):
        e = curva([(-5.2, y + rng.uniform(-.4, .4), 0), (-2.4, y + rng.uniform(-.5, .5), .38), (.2, y + rng.uniform(-.5, .5), -.35), (2.6, y + rng.uniform(-.5, .5), .38), (5.2, y + rng.uniform(-.4, .4), 0)], 5); p.tubo(e, np.full(len(e), .24) * rng.uniform(.8, 1.2), 7, .16)
    p.guardar("raices_puerta")
    # La raíz que asoma en el claro, trenzada sobre sí misma, a la altura de la mano
    v = Malla()
    for i, (a, h, r) in enumerate(((0, 1.25, .17), (2.2, 1.0, .14), (4.1, .8, .12), (5.3, .5, .10))):
        c, s = np.cos(a), np.sin(a); e = curva([(c * 1.3, -.5, s * 1.3), (c * .75, h * .35, s * .75), (c * .2 + .1, h, s * .2), (-c * .35, h * .8, -s * .3 + .15), (-c * .75, h * .15, -s * .7), (-c * 1.2, -.5, -s * 1.1)], 5); q = np.linspace(0, 1, len(e)); v.tubo(e, r * (1.25 - .6 * q), 8, .18, 0, lambda p: .5 + .5 * np.clip(p[1] / .8, 0, 1))
    v.guardar("raiz"); (sal / "raiz.glb").replace(sal.parent / "aldea/raiz.glb")
