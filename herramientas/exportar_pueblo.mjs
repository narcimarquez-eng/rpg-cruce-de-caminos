// Saca a GLB las casas y piezas del "Creador de Pueblos" (Mundos-2.0, js/pueblo-casas.js y js/pueblo-piezas.js).
// Los materiales se asignan en Godot por nombre.   node exportar_pueblo.mjs <Mundos-2.0> <paquete three> <salida> <lista.json>
import { Document, NodeIO } from '@gltf-transform/core'; import path from 'path'; import fs from 'fs'; import os from 'os'; import { pathToFileURL } from 'url';
const [, , repo, tres, sal, lista] = process.argv, imp = (...p) => import(pathToFileURL(path.resolve(...p)));
const THREE = await imp(tres, 'build/three.module.js'), { disenarCasa, cajasCasa, levantarCasa } = await imp(repo, 'js/pueblo-casas.js'), cercas = await imp(repo, 'js/pueblo-cercas.js');
// Las piezas sueltas (pozo, carro…) son internas del módulo: se lee una copia que también las exporta
const base = pathToFileURL(path.resolve(repo, 'js')).href, copia = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'pueblo-')), 'piezas.mjs');
fs.writeFileSync(copia, fs.readFileSync(path.join(repo, 'js/pueblo-piezas.js'), 'utf8').replace(/from '\.\//g, `from '${base}/`) + '\nexport const SUELTAS = { cajon, banco, carro, sacos, lena, abrevadero, pozo, bala };');
const { Taller, SUELTAS } = await imp(copia);
const { planificarPueblo } = await imp(repo, 'js/pueblo-plano.js'), { levantarMuralla } = await imp(repo, 'js/pueblo-murallas.js'), { levantarFortaleza } = await imp(repo, 'js/pueblo-castillo.js');
const mats = new Proxy({}, { get: () => ({ vertexColors: true }) }), io = new NodeIO(), indice = {};
for (const e of JSON.parse(fs.readFileSync(lista))) {
  const t = new Taller(THREE, mats, () => 0); let info = {};
  if (e.casa) { const h = { x: 0, z: 0, rot: 0, adosada: false, ...e.casa }, f = disenarCasa(h, { style: e.estilo, seed: e.semilla, maxFloors: e.plantas || 2 }); Object.assign(f, e.ajustes || {}); const q = levantarCasa(t, h, f); info = { cajas: cajasCasa(f), chimenea: q.chimenea, puerta: [f.puertaX, f.puertaZ ?? f.D] }; }
  if (e.fortaleza) { // recinto entero sobre terreno llano, con la puerta hacia +z
    const f = e.fortaleza, plano = planificarPueblo({ forma: 'fortaleza', hasWalls: true, exits: [], ...f }), nada = () => {}, cx = { muro: f.muro, muroCastillo: f.muro, color: f.color };
    if (f.homenaje && plano.fortaleza.torre) plano.fortaleza.torre.alto = f.homenaje;
    levantarMuralla(t, plano, cx, nada); levantarFortaleza(t, plano, cx, nada, []);
  }
  if (e.cerca) cercas.levantarCerca(t, { x: -e.largo / 2, z: 0 }, { x: e.largo / 2, z: 0 }, e.cerca);
  if (e.pieza) SUELTAS[e.pieza](t.sitio(0, 0, 0), ...(e.args || []));
  const u = new Map(); let n = 0;          // une las parcelas de cada material
  for (const l of t.lotes.values()) { let g = u.get(l.mat); if (!g) u.set(l.mat, g = { p: [], n: [], u: [], c: [], i: [] }); const b = g.p.length / 3; for (const k of 'pnuc') if (k == 'u' && /madera/i.test(l.mat)) for (let q = 0; q < l.u.length; q += 2) g.u.push(l.u[q + 1], l.u[q]); else for (const v of l[k]) g[k].push(v); /* la veta, a lo largo de V */ for (const i of l.i) g.i.push(b + i); n += l.i.length / 3; }
  const d = new Document(), bf = d.createBuffer(), me = d.createMesh(e.nombre), ac = (a, T) => d.createAccessor().setArray(a).setType(T).setBuffer(bf);
  for (const [k, g] of u) { const c = []; for (let i = 0; i < g.c.length; i += 3) c.push(Math.min(1, g.c[i]), Math.min(1, g.c[i + 1]), Math.min(1, g.c[i + 2]), 1);
    me.addPrimitive(d.createPrimitive().setMaterial(d.createMaterial(k)).setIndices(ac(new Uint32Array(g.i), 'SCALAR')).setAttribute('POSITION', ac(new Float32Array(g.p), 'VEC3')).setAttribute('NORMAL', ac(new Float32Array(g.n), 'VEC3')).setAttribute('TEXCOORD_0', ac(new Float32Array(g.u.map((v, i) => i % 2 ? 1 - v : v)), 'VEC2')).setAttribute('COLOR_0', ac(new Float32Array(c), 'VEC4'))); }
  d.createScene().addChild(d.createNode(e.nombre).setMesh(me)); await io.write(path.join(sal, e.nombre + '.glb'), d); indice[e.nombre] = info; console.log(e.nombre, n, 'tris', [...u.keys()].join());
}
fs.writeFileSync(path.join(sal, 'indice.json'), JSON.stringify(indice, null, 1));
