// Árbol con tres niveles (cerca, lejos, sombra). Menos ramas pero mayores, normales de copa y oclusión en el vértice.
// node preparar_arboles.mjs <entrada.glb> <salida.glb> <ramas cerca> <ramas lejos> <ramas sombra> <altura limpia en m>
import { abrir, limpiar } from './convertir_glb.mjs'; import { Document, NodeIO } from '@gltf-transform/core'; import sharp from 'sharp'; import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
const [, , ent, sal, nc, nl, ns, limpio] = process.argv, r = (await limpiar(await (await abrir()).read(ent))).getRoot();
let sem = 7; const az = () => (sem = sem * 16807 % 2147483647) / 2147483647;
function islas(nombre) {      // piezas sueltas en coordenadas del mundo
  const nodo = r.listNodes().find(n => n.getName() == nombre), pr = nodo.getMesh().listPrimitives()[0], M = nodo.getWorldMatrix(), P = pr.getAttribute('POSITION'), T = pr.getAttribute('TEXCOORD_0'), I = pr.getIndices(), n = P.getCount(), p = [], t = [], cl = new Map(), pad = [], k = [];
  const f = a => { while (pad[a] != a) a = pad[a] = pad[pad[a]]; return a; };
  for (let i = 0; i < n; i++) { const [x, y, z] = P.getElement(i, []); p.push([M[0] * x + M[4] * y + M[8] * z + M[12], M[1] * x + M[5] * y + M[9] * z + M[13], M[2] * x + M[6] * y + M[10] * z + M[14]]); t.push(T.getElement(i, [])); const q = [x, y, z].map(v => v.toFixed(4)).join(); if (!cl.has(q)) { cl.set(q, pad.length); pad.push(pad.length); } k.push(cl.get(q)); }
  for (let i = 0; i < I.getCount(); i += 3) { const a = f(k[I.getScalar(i)]); pad[f(k[I.getScalar(i + 1)])] = a; pad[f(k[I.getScalar(i + 2)])] = f(a); }
  const g = new Map(); for (let i = 0; i < I.getCount(); i += 3) { const v = [0, 1, 2].map(j => I.getScalar(i + j)), a = f(k[v[0]]); if (!g.has(a)) g.set(a, []); g.get(a).push(v); }
  return { mat: pr.getMaterial(), l: [...g.values()].map(tr => { const u = [...new Set(tr.flat())], c = [0, 1, 2].map(e => u.reduce((s, i) => s + p[i][e], 0) / u.length); return { tr, u, c, min: Math.min(...u.map(i => p[i][1])) }; }), p, t };
}
const uni = a => { const l = Math.hypot(...a) || 1; return a.map(v => v / l); };
const copa = islas('copa'), tronco = islas('tronco'), medio = islas('tronco_medio'), alto = Math.max(...copa.p.map(p => p[1])), L = +limpio;
const radio = y => { let m = .5; for (const q of copa.l) if (Math.abs(q.c[1] - y) < 1) m = Math.max(m, Math.hypot(q.c[0], q.c[2])); return m; }, rad = Array.from({ length: 41 }, (_, i) => radio(i * alto / 40));
const d = new Document(), bf = d.createBuffer(), ac = (a, t) => d.createAccessor().setArray(a).setType(t).setBuffer(bf), esc = d.createScene();
const tex = async (m, n, px) => d.createTexture(n).setMimeType('image/png').setImage(await sharp(m.getBaseColorTexture().getImage()).resize(px).png().toBuffer());
const mh = d.createMaterial('hojas').setAlphaMode('MASK').setDoubleSided(true).setBaseColorTexture(await tex(copa.mat, 'hojas', 1024)), mt = d.createMaterial('corteza').setBaseColorTexture(await tex(tronco.mat, 'corteza', 512));
function prim(src, sel, k, hoja) {
  const p = [], n = [], t = [], c = [], ix = [];
  for (const q of sel) { const m = new Map(); const acum = new Map();
    if (!hoja) for (const v of q.tr) { const [a, b, e] = v.map(i => src.p[i]), u = b.map((x, i) => x - a[i]), w = e.map((x, i) => x - a[i]), N = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]]; for (const i of v) { const clave = src.p[i].map(x => x.toFixed(3)).join(), s = acum.get(clave) || [0, 0, 0]; acum.set(clave, s.map((x, j) => x + N[j])); } }
    for (const i of q.u) { m.set(i, p.length / 3); const w = src.p[i].map((v, e) => q.c[e] + (v - q.c[e]) * k), R = rad[Math.min(40, Math.max(0, Math.round(w[1] / alto * 40)))], h = Math.hypot(w[0], w[2]) / R;
      p.push(...w); t.push(...src.t[i]);
      if (hoja) { n.push(...uni([w[0] / R, .55, w[2] / R])); const o = Math.min(1, .38 + .62 * Math.min(1, h) ** 1.4) * (.75 + .25 * w[1] / alto); c.push(o, o, o, 1); }
      else { n.push(...uni(acum.get(src.p[i].map(x => x.toFixed(3)).join()))); const o = w[1] > L ? .55 : .85; c.push(o, o, o, 1); } }
    for (const v of q.tr) ix.push(...v.map(i => m.get(i))); }
  return d.createPrimitive().setMaterial(hoja ? mh : mt).setIndices(ac(new Uint32Array(ix), 'SCALAR')).setAttribute('POSITION', ac(new Float32Array(p), 'VEC3')).setAttribute('NORMAL', ac(new Float32Array(n), 'VEC3')).setAttribute('TEXCOORD_0', ac(new Float32Array(t), 'VEC2')).setAttribute('COLOR_0', ac(new Float32Array(c), 'VEC4'));
}
const buenas = copa.l.filter(q => q.c[1] > L + .4 && q.min > L - .6).map(q => ({ ...q, z: az() * (.6 + .4 * Math.hypot(q.c[0], q.c[2]) / rad[Math.min(40, Math.round(q.c[1] / alto * 40))]) })).sort((a, b) => b.z - a.z);   // se conservan antes las de fuera
for (const [nombre, n, src, ramas] of [['cerca', +nc, medio, 60], ['lejos', +nl, medio, 0], ['sombra', +ns, medio, 0]]) {
  const m = Math.min(n, buenas.length), k = Math.min(2.6, (buenas.length / m) ** .36), tr = [...src.l].sort((a, b) => a.min - b.min), fuste = tr.shift(), rs = tr.sort((a, b) => b.tr.length - a.tr.length).filter(q => q.min > L - .3).slice(0, ramas);
  const me = d.createMesh(nombre).addPrimitive(prim(copa, buenas.slice(0, m), k, true)).addPrimitive(prim(src, [fuste, ...rs], 1, false)); esc.addChild(d.createNode(nombre).setMesh(me));
  console.log(nombre, me.listPrimitives().reduce((s, p) => s + p.getIndices().getCount() / 3, 0), 'tris, escala', k.toFixed(2));
}
console.log('alto', alto.toFixed(1), 'radio', Math.max(...rad).toFixed(1)); await new NodeIO().registerExtensions(ALL_EXTENSIONS).write(sal, d);
