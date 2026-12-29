// Construye la taberna, el poste del cruce y las piezas de la costa (las demás casas salen de exportar_pueblo.mjs): paredes con huecos, vigas biseladas y tejado por hiladas.
// Las UV van en metros; los materiales se asignan en Godot por nombre.   node construir_casas.mjs <carpeta de salida>
import { Document, NodeIO } from '@gltf-transform/core';
const add = (a, b, k = 1) => a.map((v, i) => v + b[i] * k), sub = (a, b) => add(a, b, -1), mul = (a, k) => a.map(v => v * k), dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cruz = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]], uni = a => mul(a, 1 / Math.hypot(...a)), mix = (a, b, t) => add(a, sub(b, a), t);
const suave = (x, a, b) => { const t = Math.min(1, Math.max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t); }, Y = [0, 1, 0];
let M, semilla, alero;
const az = (a = 0, b = 1) => { semilla = (semilla * 16807) % 2147483647; return a + (b - a) * semilla / 2147483647; };
// Oclusión y suciedad horneadas en el vértice: junto al suelo y bajo el alero
const tono = p => (.58 + .42 * suave(p[1], -.1, .9)) * (alero ? 1 - .42 * suave(p[1], alero - 1, alero) * (p[1] < alero + .05 ? 1 : 0) : 1);
const mat = m => M[m] ||= { p: [], n: [], t: [], c: [], i: [] };
function vert(m, p, n, uv, k) { const g = mat(m), t = m == 'pizarra' ? k : tono(p) * k; g.p.push(...p); g.n.push(...n); g.t.push(uv[0], -uv[1]); g.c.push(t, t, t, 1); return g.p.length / 3 - 1; }
// Cuadrilátero a-b-c-d (antihorario visto desde fuera), subdividido
function cara(m, a, b, c, d, uv, { nx = 1, ny = 1, k = 1, nrm } = {}) {
  const n = nrm || uni(cruz(sub(b, a), sub(d, a))), g = mat(m), id = [];
  for (let j = 0; j <= ny; j++) for (let i = 0; i <= nx; i++) { const u = i / nx, v = j / ny; id.push(vert(m, mix(mix(a, b, u), mix(d, c, u), v), n, mix(mix(uv[0], uv[1], u), mix(uv[3], uv[2], u), v), k)); }
  for (let j = 0; j < ny; j++) for (let i = 0; i < nx; i++) { const q = j * (nx + 1) + i, r = q + nx + 1; g.i.push(id[q], id[q + 1], id[r + 1], id[q], id[r + 1], id[r]); }
}
// Pieza biselada: centro, tamaño (el eje Y local es el largo), ejes propios
function pieza(m, c, t, ej = [[1, 0, 0], Y, [0, 0, 1]], bis = .018, k = az(.82, 1.05)) {
  const h = mul(t, .5), P = v => add(add(add(c, ej[0], v[0]), ej[1], v[1]), ej[2], v[2]), D = v => uni(add(add(mul(ej[0], v[0]), ej[1], v[1]), ej[2], v[2])), o = [az(0, 3), az(0, 3)];
  bis = Math.min(bis, ...h.map(x => x * .6)); const g = mat(m);
  for (let e = 0; e < 3; e++) for (const s of [-1, 1]) {
    const u = (e + 1) % 3, v = (e + 2) % 3, pt = (a, b) => { const x = [0, 0, 0]; x[e] = s * h[e]; x[u] = a * (h[u] - bis); x[v] = b * (h[v] - bis); return x; }, q = s > 0 ? [[-1, -1], [1, -1], [1, 1], [-1, 1]] : [[-1, -1], [-1, 1], [1, 1], [1, -1]];
    const w = q.map(([a, b]) => pt(a, b)), uv = w.map(x => e == 1 ? [x[0] + o[0], x[2] + o[1]] : [(e == 0 ? x[2] : x[0]) + o[0], x[1] + o[1]]), L = m == 'pizarra' ? 1 : Math.max(1, Math.round(t[1] / 1.2));
    const eje = {}; const dU = Math.abs(w[1][1] - w[0][1]) > .01; cara(m, ...w.map(P), uv, { nx: e != 1 && dU ? L : 1, ny: e != 1 && !dU ? L : 1, k, nrm: D([0, 0, 0].map((_, i) => i == e ? s : 0)) });
  }
  for (let e = 0; e < 3; e++) for (const a of [-1, 1]) for (const b of [-1, 1]) {      // aristas
    const u = (e + 1) % 3, v = (e + 2) % 3, n = [0, 0, 0]; n[u] = a; n[v] = b; const q = (z, w) => { const x = [0, 0, 0]; x[e] = z * (h[e] - bis); x[u] = a * (h[u] - (w ? bis : 0)); x[v] = b * (h[v] - (w ? 0 : bis)); return x; };
    let w = [q(-1, 0), q(1, 0), q(1, 1), q(-1, 1)]; const N = D(n); if (dot(cruz(sub(P(w[1]), P(w[0])), sub(P(w[3]), P(w[0]))), N) < 0) w.reverse();
    cara(m, ...w.map(P), w.map(x => [x[0] + x[2] + o[0], x[1] + o[1]]), { k: k * 1.08, nrm: N });
  }
  for (const a of [-1, 1]) for (const b of [-1, 1]) for (const d of [-1, 1]) { const s = [a, b, d], N = D(s), w = [0, 1, 2].map(e => P(s.map((q, i) => q * (h[i] - (i == e ? 0 : bis))))); if (dot(cruz(sub(w[1], w[0]), sub(w[2], w[0])), N) < 0) w.reverse(); g.i.push(...w.map(p => vert(m, p, N, [o[0], o[1]], k))); }
}
// Viga entre dos puntos; n = hacia fuera de la pared
function viga(a, b, ancho, grueso, n, m = 'madera', bis = .02) { const d = sub(b, a), y = uni(d), z = uni(sub(n, mul(y, dot(n, y)))); pieza(m, mix(a, b, .5), [ancho * az(.92, 1.08), Math.hypot(...d), grueso], [uni(cruz(y, z)), y, z], bis); }
// Pared con huecos {x, y, w, h, tipo}; o = esquina inferior izquierda vista desde fuera
function pared(m, o, u, w, h, huecos = []) {
  const n = uni(cruz(u, Y)), P = (x, y, z = 0) => add(add(add(o, u, x), Y, y), n, z), xs = [0, w], ys = [0, h], of = [az(0, 5), az(0, 5)];
  for (const q of huecos) { xs.push(q.x, q.x + q.w); ys.push(q.y, q.y + q.h); } xs.sort((a, b) => a - b); ys.sort((a, b) => a - b);
  for (let i = 0; i < xs.length - 1; i++) for (let j = 0; j < ys.length - 1; j++) {
    const [x0, x1, y0, y1] = [xs[i], xs[i + 1], ys[j], ys[j + 1]]; if (x1 - x0 < .001 || y1 - y0 < .001) continue;
    const cx = (x0 + x1) / 2, cy = (y0 + y1) / 2; if (huecos.some(q => cx > q.x && cx < q.x + q.w && cy > q.y && cy < q.y + q.h)) continue;
    cara(m, P(x0, y0), P(x1, y0), P(x1, y1), P(x0, y1), [[x0, y0], [x1, y0], [x1, y1], [x0, y1]].map(q => [q[0] + of[0], q[1] + of[1]]), { nx: Math.ceil((x1 - x0) / 1.2), ny: Math.ceil((y1 - y0) / .5) });
  }
  for (const q of huecos) {
    const f = .26, a = P(q.x, q.y), b = P(q.x + q.w, q.y), c = P(q.x + q.w, q.y + q.h), d = P(q.x, q.y + q.h), at = p => add(p, n, -f);
    for (const [s, t] of [[b, a], [c, b], [d, c], [a, d]]) { const l = Math.hypot(...sub(t, s)); cara(m, t, s, at(s), at(t), [[0, 0], [l, 0], [l, f], [0, f]], { k: .7 }); }
    const V = (x0, y0, x1, y1, an, gr, z, mm) => viga(P(q.x + x0, q.y + y0, z), P(q.x + x1, q.y + y1, z), an, gr, n, mm), { w: W, h: H } = q;
    V(-.07, -.05, -.07, H + .05, .16, .2, 0); V(W + .07, -.05, W + .07, H + .05, .16, .2, 0); V(-.24, H + .08, W + .24, H + .08, .2, .26, .02);
    if (q.tipo == 'puerta') {
      const np = 5; for (let i = 0; i < np; i++) V((i + .5) * W / np, 0, (i + .5) * W / np, H, W / np - .012, .06, -.17 + az(-.008, .008));
      for (const y of [.35, H - .4]) V(.02, y, W - .15, y, .07, .025, -.125, 'hierro');
      V(W - .16, H * .46, W - .16, H * .46 + .2, .035, .05, -.1, 'hierro');
      pieza('piedra', P(q.x + W / 2, q.y - .09, .34), [W + .5, .2, .75], [u, Y, n], .03);
    } else {
      cara('ventana', P(q.x, q.y, -.2), P(q.x + W, q.y, -.2), P(q.x + W, q.y + H, -.2), P(q.x, q.y + H, -.2), [[0, 0], [1, 0], [1, 1], [0, 1]], { nx: 2, ny: 2 });
      V(W / 2, 0, W / 2, H, .05, .06, -.16); V(0, H * .55, W, H * .55, .05, .06, -.16); V(-.2, -.06, W + .2, -.06, .13, .34, .05);
      if (q.hojas) for (const s of [-1, 1]) { const x = s < 0 ? -.16 - W * .27 : W + .16 + W * .27; for (let i = -1; i <= 1; i++) V(x + i * W * .17, 0, x + i * W * .17, H, W * .165, .045, .05); for (const y of [.18, H - .18]) V(x - W * .25, y, x + W * .25, y, .08, .03, .085); }
    }
  }
}
// Faldón de pizarra por hiladas solapadas. o = esquina baja, a = a lo largo, s = pendiente arriba
function faldon(o, a, s, La, Ls, hundido = 0) {
  const n = uni(cruz(a, s)), paso = .30, filas = Math.ceil(Ls / paso), nx = Math.max(2, Math.round(La / .42)), H = x => -hundido * Math.sin(Math.PI * Math.min(1, Math.max(0, x / La)));
  const P = (x, y, z) => add(add(add(add(o, a, x), s, y), n, z), Y, H(x));
  for (let f = 0; f < filas; f++) {
    const y0 = f * paso, y1 = Math.min(Ls, y0 + paso * 1.35), des = (f % 2) * .21; let prev;
    for (let i = 0; i <= nx; i++) {
      const x0 = Math.max(0, i * La / nx - des), x1 = Math.min(La, (i + 1) * La / nx - des); if (x1 - x0 < .02) continue;
      const j = az(-.035, .02), z = .055 + az(-.012, .016), k = az(.72, 1.08), g = .006, A = P(x0 + g, y0 + j, z), B = P(x1 - g, y0 + j, z), C = P(x1 - g, y1, .012), D = P(x0 + g, y1, .012), uv = [[x0, y0 + j], [x1, y0 + j], [x1, y1], [x0, y1]];
      cara('pizarra', A, B, C, D, uv, { k }); const A2 = P(x0 + g, y0 + j, z - .05), B2 = P(x1 - g, y0 + j, z - .05); cara('pizarra', A2, B2, B, A, [[x0, 0], [x1, 0], [x1, .05], [x0, .05]], { k: k * .6 });
    }
  }
  cara('madera', P(0, 0, -.02), P(0, Ls, -.02), P(La, Ls, -.02), P(La, 0, -.02), [[0, 0], [0, Ls], [La, Ls], [La, 0]], { k: .4 });
}
function tejado(W, D, y, pend, vuelo, sag) {      // cumbrera a lo largo de z
  const an = Math.atan(pend), Ls = (W / 2 + vuelo) / Math.cos(an), yc = y + W / 2 * pend, yb = y - vuelo * pend, L = D + 2 * vuelo;
  for (const s of [-1, 1]) {
    faldon([s * (W / 2 + vuelo), yb + .1, s * L / 2], [0, 0, -s], [-s * Math.cos(an), Math.sin(an), 0], L, Ls, sag);
    for (const z of [-1, 1]) viga([s * (W / 2 + vuelo + .02), yb + .02, z * (L / 2 - .05)], [0, yc + .04, z * (L / 2 - .05)], .24, .09, [0, 0, z]);
    for (let z = -L / 2 + .5; z < L / 2 - .3; z += .75) viga([s * (W / 2 - .1), y + .1 * pend - .08, z], [s * (W / 2 + vuelo - .06), yb - .04, z], .12, .1, [s, 0, 0]);
  }
  const nc = Math.round(L / .42); for (let i = 0; i < nc; i++) { const z = -L / 2 + (i + .5) * L / nc, h = -sag * Math.sin(Math.PI * (z / L + .5)); for (const s of [-1, 1]) pieza('pizarra', [s * .1, yc + .15 + h, z], [.27, L / nc + .03, .045], [[Math.cos(an) * .9, -s * Math.sin(an) * .8, 0], [0, 0, 1], [s * Math.sin(an) * .8, Math.cos(an) * .9, 0]].map(uni), .01, az(.7, 1)); }
  return yc;
}
const repartir = (w, hs, m = 1.35) => { const f = [.1, ...hs.flatMap(q => [q.x - .12, q.x + q.w + .12]), w - .1].sort((a, b) => a - b), r = []; for (let i = 0; i < f.length; i++) { r.push(f[i]); const g = (f[i + 1] ?? f[i]) - f[i], enH = hs.some(q => f[i] > q.x - .2 && f[i] < q.x); if (g > m * 1.2 && !enH) { const n = Math.round(g / m); for (let k = 1; k < n; k++) r.push(f[i] + g * k / n); } } return r; };
function entramado(o, u, w, h, hs) {      // pies derechos, soleras, travesaños y tornapuntas
  const n = uni(cruz(u, Y)), P = (x, y) => add(add(add(o, u, x), Y, y), n, .03), xs = repartir(w, hs);
  viga(P(0, .1), P(w, .1), .22, .2, n); viga(P(0, h - .1), P(w, h - .1), .22, .2, n);
  xs.forEach((x, i) => { viga(P(x, .15), P(x, h - .15), i == 0 || i == xs.length - 1 ? .24 : .17, .16, n); const b = xs[i + 1]; if (!b || hs.some(q => q.x > x - .05 && q.x < b)) return;
    if (i == 0) viga(P(x, .2), P(b, h * .62), .15, .13, n); else if (i == xs.length - 2) viga(P(b, .2), P(x, h * .62), .15, .13, n); else viga(P(x, h * .5), P(b, h * .5), .15, .13, n); });
}
function casa(nombre, { W, D, h1, h2, vol, pend, frente, lados, alto, chim, porche }, sem) {
  M = {}; semilla = sem; const b = -.7, Wu = W + 2 * vol, Du = D + 2 * vol; alero = h1 + h2;
  const L = (w, d, y) => [[[-w / 2, y, d / 2], [1, 0, 0], w, frente], [[w / 2, y, d / 2], [0, 0, -1], d, lados[0]], [[w / 2, y, -d / 2], [-1, 0, 0], w, []], [[-w / 2, y, -d / 2], [0, 0, 1], d, lados[1]]];
  const guarda = alero; alero = h1; for (const [o, u, w, hs] of L(W, D, b)) pared('piedra', o, u, w, h1 - b, hs.map(q => ({ ...q, y: q.y - b })));
  // Zócalo, esquinas de sillería y losa de entrada
  for (const [o, u, w, hs] of L(W, D, 0)) { const n = uni(cruz(u, Y)), pt = hs.filter(q => q.tipo == 'puerta'); let x = -.1; const tr = [...pt.flatMap(q => [q.x - .15, q.x + q.w + .15]), w + .1]; for (let i = 0; i < tr.length; i += 2) { const a = x, c = tr[i]; let z = a; while (z < c - .05) { const l = Math.min(c - z, az(.55, .95)); pieza('piedra', add(add(o, u, z + l / 2), [0, -.12 + az(0, .05), 0]), [l - .015, .95, .26], [u, Y, n], .03); z += l; } x = tr[i + 1]; } }
  for (const x of [-1, 1]) for (const z of [-1, 1]) for (let y = .38, i = 0; y < h1 - .2; y += .36, i++) pieza('piedra', [x * (W / 2 - .12), y + .17, z * (D / 2 - .12)], i % 2 ? [.62, .34, .34] : [.34, .34, .62], undefined, .03);
  alero = guarda;
  for (const [i, [o, u, w]] of L(Wu, Du, h1).entries()) { const n = uni(cruz(u, Y)), hs = (alto[i] || []); pared('revoco', o, u, w, h2, hs); entramado(o, u, w, h2, hs); if (vol) for (let x = .3; x < w - .2; x += .62) viga(add(add(add(o, u, x), Y, -.1), n, -vol - .1), add(add(add(o, u, x), Y, -.1), n, .1), .17, .17, Y); }
  if (vol) cara('madera', [-Wu / 2, h1, -Du / 2], [Wu / 2, h1, -Du / 2], [Wu / 2, h1, Du / 2], [-Wu / 2, h1, Du / 2], [[0, 0], [Wu, 0], [Wu, Du], [0, Du]], { k: .35 });
  const y = h1 + h2, yt = y + Wu / 2 * pend; alero = 0;
  for (const s of [-1, 1]) {      // hastiales
    const z = s * Du / 2, n = [0, 0, s], N = 8, g = mat('revoco'); for (let i = 0; i < N; i++) { const x0 = -Wu / 2 + i * Wu / N, x1 = x0 + Wu / N, H = x => y + (Wu / 2 - Math.abs(x)) * pend, q = [[x0, y, z], [x1, y, z], [x1, H(x1), z], [x0, H(x0), z]]; if (s < 0) q.reverse(); cara('revoco', ...q, q.map(p => [p[0], p[1]]), { nrm: n, k: .86 }); }
    const hh = yt - y, P = (x, k) => [x, y + k * hh, z + s * .03]; viga(P(-Wu / 2 * .56, .42), P(Wu / 2 * .56, .42), .18, .15, n); viga(P(0, .45), P(0, .95), .17, .15, n);
    for (const x of [-1, 1]) { viga(P(x * Wu * .27, .03), P(x * Wu * .27, .42), .17, .14, n); viga(P(x * Wu * .27, .06), P(x * Wu * .1, .4), .13, .12, n); viga(P(x * Wu * .2, .45), P(0, .75), .13, .12, n); }
    if (s > 0) { const a = .34, c = [0, y + hh * .21, z]; cara('ventana', add(c, [-a, -a, .05]), add(c, [a, -a, .05]), add(c, [a, a, .05]), add(c, [-a, a, .05]), [[0, 0], [1, 0], [1, 1], [0, 1]]); for (const e of [-1, 1]) { viga(add(c, [e * a, -a - .08, .08]), add(c, [e * a, a + .08, .08]), .11, .16, n); viga(add(c, [-a, e * a, .08]), add(c, [a, e * a, .08]), .11, .15, n); } viga(add(c, [0, -a, .07]), add(c, [0, a, .07]), .04, .06, n); }
  }
  const yc = tejado(Wu, Du, y, pend, .5, .13);
  if (chim) { const [cx, cz] = [chim[0] * (W / 2 + .3), chim[1] * D], H = yc + .7; pieza('piedra', [cx, h1 / 2 - .3, cz], [1.0, h1 + .8, 1.5], undefined, .06, .95); pieza('piedra', [cx, (h1 + H) / 2, cz], [.8, H - h1 + .4, 1.0], undefined, .05, .9); pieza('piedra', [cx, H + .2, cz], [1.0, .18, 1.2], undefined, .04, .85); for (const z of [-.25, .25]) pieza('piedra', [cx, H + .42, cz + z], [.3, .34, .3], undefined, .05, .55); }
  if (porche) { const { x, w, f, y: yp } = porche, z = D / 2; for (const e of [x - w / 2 + .1, x + w / 2 - .1]) { viga([e, .1, z + f - .15], [e, yp, z + f - .15], .2, .2, [0, 0, 1]); pieza('piedra', [e, -.05, z + f - .15], [.36, .5, .36], undefined, .04); viga([e, yp - .7, z + f - .15], [e + (e < x ? .55 : -.55), yp - .05, z + f - .15], .12, .12, [0, 0, 1]); viga([e, yp, z + f], [e, yp + .55, z], .15, .15, Y); }
    viga([x - w / 2 - .1, yp, z + f - .15], [x + w / 2 + .1, yp, z + f - .15], .2, .18, [0, 0, 1]); const s = uni([0, .62, -f - .25]); faldon([x - w / 2 - .25, yp + .06, z + f + .2], [1, 0, 0], s, w + .5, Math.hypot(.62, f + .25), .03); }
  return nombre;
}
const io = new NodeIO();
async function guardar(nombre) {
  const d = new Document(), bf = d.createBuffer(), me = d.createMesh(nombre), ac = (a, t) => d.createAccessor().setArray(a).setType(t).setBuffer(bf); let t = 0;
  for (const [k, g] of Object.entries(M)) { t += g.i.length / 3; me.addPrimitive(d.createPrimitive().setMaterial(d.createMaterial(k)).setIndices(ac(new Uint32Array(g.i), 'SCALAR')).setAttribute('POSITION', ac(new Float32Array(g.p), 'VEC3')).setAttribute('NORMAL', ac(new Float32Array(g.n), 'VEC3')).setAttribute('TEXCOORD_0', ac(new Float32Array(g.t), 'VEC2')).setAttribute('COLOR_0', ac(new Float32Array(g.c), 'VEC4'))); }
  d.createScene().addChild(d.createNode(nombre).setMesh(me)); await io.write(`${process.argv[2]}/${nombre}.glb`, d); console.log(nombre, t, 'triángulos', Object.keys(M).join());
}
const V = (x, y = 1.05, w = .85, h = .95, hojas = false) => ({ x, y, w, h, hojas }), P = (x, w = 1.1, h = 2.05) => ({ x, y: .02, w, h, tipo: 'puerta' });
casa('taberna', { W: 7.4, D: 9, h1: 2.8, h2: 2.3, vol: .45, pend: 1.05, frente: [V(.9, 1.05, 1.1), P(3.1, 1.25, 2.15), V(5.4, 1.05, 1.1)], lados: [[V(1.4), V(4), V(6.6)], [V(2), V(6)]], alto: { 0: [V(1.3, .75, .9, 1, true), V(3.7, .75, .9, 1), V(6.1, .75, .9, 1, true)], 1: [V(2, .75), V(6.8, .75)], 3: [V(2, .75), V(6.8, .75)] }, chim: [-1, .1], porche: { x: 0, w: 3.2, f: 1.7, y: 2.5 } }, 23); await guardar('taberna');
M = {}; semilla = 5; alero = 0;      // poste indicador del cruce
viga([0, -.5, 0], [.03, 2.75, .02], .17, .17, [0, 0, 1], 'madera', .03); pieza('madera', [.03, 2.8, .02], [.27, .08, .27], undefined, .03);
[[2.35, 72, 1], [2.0, 165, 1], [1.65, 262, 1], [1.3, 340, 1]].forEach(([y, g]) => { const a = g * Math.PI / 180, u = [Math.sin(a), 0, -Math.cos(a)], n = [u[2], 0, -u[0]]; viga(add([0, y, 0], u, -.22), add([0, y + .02, 0], u, 1.0), .25, .045, n, 'madera', .012); });
for (let i = 0; i < 7; i++) { const a = i * .9; pieza('piedra', [Math.cos(a) * .27, .02, Math.sin(a) * .27], [az(.2, .32), az(.18, .32), az(.2, .3)], [[Math.cos(a), 0, Math.sin(a)], Y, [-Math.sin(a), 0, Math.cos(a)]], .06); }
await guardar('poste');

// --- La costa de Calallave: faro, muelle, barca, tablón, arca y secadero ---
// Superficie de revolución; perfil = [[radio, y]…] de abajo arriba
function torno(m, perfil, n = 24, k = 1) {
  let largo = 0; for (let j = 0; j < perfil.length - 1; j++) { const [r0, y0] = perfil[j], [r1, y1] = perfil[j + 1], l = Math.hypot(r1 - r0, y1 - y0), R = Math.max(r0, r1);
    for (let i = 0; i < n; i++) { const A = [i, i + 1].map(q => q / n * 2 * Math.PI), P = (a, r, y) => [Math.cos(a) * r, y, Math.sin(a) * r], g = mat(m), N = a => uni([Math.cos(a) * (y1 - y0) / l, (r0 - r1) / l, Math.sin(a) * (y1 - y0) / l]), b = [[A[1], r0, y0, largo], [A[0], r0, y0, largo], [A[0], r1, y1, largo + l], [A[1], r1, y1, largo + l]];
      const id = b.map(q => vert(m, P(q[0], q[1], q[2]), N(q[0]), [q[0] * R, q[3]], k)); g.i.push(id[0], id[1], id[2], id[0], id[2], id[3]); } largo += l; }
}
M = {}; semilla = 11; alero = 0;      // faro: 15 m, encalado, con basa de sillares
torno('piedra', [[2.9, -1.5], [2.75, .9], [2.55, 1.0], [2.4, 1.0]], 20);
for (let f = 0; f < 3; f++) for (let i = 0; i < 14; i++) { const a = (i + f % 2 / 2) / 14 * 2 * Math.PI; if (Math.abs(a - Math.PI / 2) < .3 && f < 3) continue; pieza('piedra', [Math.cos(a) * 2.72, .1 + f * .36, Math.sin(a) * 2.72], [.4, .35, 1.18], [[Math.cos(a), 0, Math.sin(a)], Y, [-Math.sin(a), 0, Math.cos(a)]], .04); }
torno('cal', [[2.35, 1.0], [2.05, 4.5], [1.8, 8], [1.62, 11.2]], 28); torno('teja', [[2.12, 4.9], [2.06, 5.6]], 28, .9); torno('teja', [[1.93, 7.6], [1.87, 8.3]], 28, .9);
torno('piedra', [[1.62, 11.0], [2.3, 11.45], [2.3, 11.65], [1.1, 11.68]], 24);
for (let i = 0; i < 12; i++) { const a = i / 12 * 2 * Math.PI, b = (i + 1) / 12 * 2 * Math.PI, P = (q, y, r = 2.15) => [Math.cos(q) * r, y, Math.sin(q) * r]; viga(P(a, 11.6), P(a, 12.6), .07, .07, [Math.cos(a), 0, Math.sin(a)], 'hierro', .01); for (const y of [12.1, 12.58]) viga(P(a, y), P(b, y), .05, .05, Y, 'hierro', .01); }
torno('luz_faro', [[.05, 11.7], [.62, 11.9], [.7, 12.6], [.62, 13.3], [.05, 13.5]], 16);
for (let i = 0; i < 8; i++) { const a = i / 8 * 2 * Math.PI; viga([Math.cos(a) * 1.15, 11.6, Math.sin(a) * 1.15], [Math.cos(a) * 1.15, 13.8, Math.sin(a) * 1.15], .1, .1, [Math.cos(a), 0, Math.sin(a)], 'hierro', .015); }
torno('teja', [[1.5, 13.72], [1.0, 14.35], [.18, 15.0], [.12, 15.3], [0, 15.45]], 20, .85); torno('hierro', [[1.5, 13.72], [1.05, 13.7]], 20);
{ const z = 2.28; pieza('madera', [0, 1.0, z + .1], [1.05, 2.1, .12], undefined, .03); for (const s of [-1, 1]) pieza('piedra', [s * .72, 1.0, z + .05], [.34, 2.3, .6], undefined, .04); pieza('piedra', [0, 2.3, z + .02], [1.9, .36, .62], undefined, .05); pieza('piedra', [0, -.08, z + .7], [1.9, .3, 1.0], undefined, .05); viga([.35, .95, z + .18], [.35, 1.15, z + .18], .04, .05, [0, 0, 1], 'hierro'); }
for (const [a, y, r] of [[Math.PI / 2, 6.6, 1.9], [2.6, 3.4, 2.15], [.2, 9.4, 1.72]]) { const u = [Math.cos(a), 0, Math.sin(a)], t = [-u[2], 0, u[0]], c = add([0, y, 0], u, r - .02); pieza('piedra', c, [.75, 1.05, .16], [t, Y, u], .04); pieza('hierro', add(c, u, .05), [.4, .7, .1], [t, Y, u], .02); }
await guardar('faro');
M = {}; semilla = 31;      // tramo de muelle: 4 m a lo largo de z, tablero en y = 0
for (let i = 0; i < 17; i++) pieza('madera', [az(-.05, .05), -.05 + az(-.012, .012), -2 + (i + .5) * 4 / 17], [2.6, .07, 4 / 17 - .018], [[0, 0, 1], [1, 0, 0], Y].map((v, i) => [[1, 0, 0], Y, [0, 0, 1]][i]), .012, az(.7, 1.05));
for (const x of [-1, 1]) { viga([x * .95, -.2, -2.02], [x * .95, -.2, 2.02], .18, .2, [x, 0, 0]); for (const z of [-1.9]) { torno('madera', [], 8); const c = mat('madera'); viga([x * 1.22, -5.2, z], [x * 1.22, x > 0 ? .75 : .35, z], .24, .24, [x, 0, 0], 'madera', .07); viga([x * 1.22, -.55, z + .1], [x * .1, -1.9, z + .1], .1, .08, [0, 0, 1]); } }
viga([-1.35, -.32, -1.9], [1.35, -.32, -1.9], .2, .2, [0, 0, 1]);
await guardar('muelle');
M = {}; semilla = 77;      // barca de 4,6 m, proa hacia +z
{ const L = 2.3, sec = z => { const t = z / L, w = .82 * Math.sqrt(Math.max(0, 1 - Math.pow(Math.abs(t), t > 0 ? 2.4 : 5))) + .02, b = .02 + .34 * Math.pow(Math.max(0, t), 2.5), h = .62 + .3 * t * t * (t > 0 ? 1 : .45); return [[0, b], [w * .55, b + .05], [w * .86, b + (h - b) * .4], [w, b + (h - b) * .75], [w * 1.03, h]]; }, N = 14;
  for (const s of [-1, 1]) for (let i = 0; i < N; i++) { const z0 = -L + i * 2 * L / N, z1 = z0 + 2 * L / N, a = sec(z0), b = sec(z1); for (let j = 0; j < 4; j++) for (const d of [1, -1]) { const g = d > 0 ? 0 : -.045, P = (q, z) => [s * Math.max(0, q[0] + g), q[1] - g * .6, z], v = [P(a[j], z0), P(b[j], z1), P(b[j + 1], z1), P(a[j + 1], z0)]; if (s * d < 0) v.reverse(); const n = uni(cruz(sub(v[1], v[0]), sub(v[3], v[0]))); if (!isFinite(n[0])) continue; const m = d > 0 ? (j == 3 ? 'pintura' : 'casco') : 'madera', V = v.map(p => [p[2], p[1] * 1.3 + j]); cara(m, ...v, V, { k: (.85 + .12 * (j % 2)) * (d > 0 ? 1.25 : 1.1) }); } viga([s * a[4][0], a[4][1] + .01, z0], [s * b[4][0], b[4][1] + .01, z1], .09, .06, Y); }
  for (const z of [-1.5, -.4, .8]) { const q = sec(z); pieza('madera', [0, .42, z], [q[3][0] * 1.9, .05, .26], undefined, .01); } viga([0, -.03, -L], [0, .34, L * .99], .08, .1, Y); viga([0, .3, L * .97], [0, 1.02, L + .12], .1, .12, [0, 0, 1]);
  for (const s of [-1, 1]) { viga([s * .35, .52, -1.6], [s * .5, .56, 1.3], .06, .06, Y); pieza('madera', [s * .5, .56, 1.55], [.16, .03, .6], undefined, .01); } }
await guardar('barca');
M = {}; semilla = 13;      // tablón con el aviso del Fiador
for (const x of [-.55, .55]) viga([x, -.5, 0], [x, 1.95, 0], .12, .12, [0, 0, 1]); for (let i = 0; i < 4; i++) viga([-.72, 1.0 + i * .22, .07], [.72, 1.0 + i * .22, .07], .2, .04, [0, 0, 1]); viga([-.85, 1.98, .02], [.85, 1.98, .02], .3, .07, Y);
cara('papel', [-.3, .98, .105], [.3, 1.0, .1], [.28, 1.76, .1], [-.31, 1.74, .105], [[0, 0], [1, 0], [1, 1], [0, 1]], { k: 1.3 }); for (let i = 0; i < 7; i++) viga([-.22, 1.62 - i * .08, .109], [.2 - az(0, .2), 1.62 - i * .08, .109], .016, .004, [0, 0, 1], 'hierro', .001);
await guardar('aviso');
M = {}; semilla = 19;      // el arca de las prendas
for (const z of [-.36, .36]) for (let i = 0; i < 3; i++) viga([-.62, .12 + i * .2, z], [.62, .12 + i * .2, z], .19, .06, [0, 0, z]); for (const x of [-.6, .6]) for (let i = 0; i < 3; i++) viga([x, .12 + i * .2, -.34], [x, .12 + i * .2, .34], .19, .06, [x, 0, 0]);
for (let i = 0; i < 5; i++) { const a = (i + .5) / 5 * Math.PI, u = [0, Math.sin(a), Math.cos(a)]; viga([-.66, .62 + u[1] * .3, u[2] * .36], [.66, .62 + u[1] * .3, u[2] * .36], .25, .06, u); }
for (const x of [-.42, .42]) { for (const z of [-1, 1]) viga([x, .02, z * .4], [x, .64, z * .4], .08, .03, [0, 0, z], 'hierro', .006); for (let i = 0; i < 5; i++) { const q = t => [x, .62 + Math.sin(t) * .34, Math.cos(t) * .4], a = i / 5 * Math.PI, b = (i + 1) / 5 * Math.PI, m = (a + b) / 2; viga(q(a), q(b), .08, .03, [0, Math.sin(m), Math.cos(m)], 'hierro', .006); } }
pieza('brillo', [0, .58, .43], [.2, .24, .05], undefined, .02); await guardar('arca');
M = {}; semilla = 41;      // secadero de redes
for (const x of [-1.5, 1.5]) { viga([x, -.4, -.35], [x, 1.9, .02], .09, .09, [1, 0, 0]); viga([x, -.4, .35], [x, 1.9, -.02], .09, .09, [1, 0, 0]); } viga([-1.75, 1.88, 0], [1.75, 1.88, 0], .09, .09, Y);
for (const s of [-1, 1]) { const N = 8, H = i => 1.9, P = (i, v) => [-1.45 + i * 2.9 / N, 1.92 - v * (1.35 + .16 * Math.sin(i * 2.1 + s)), s * (.05 + v * .3 + .05 * Math.sin(i * 1.7 + v * 2))]; for (let i = 0; i < N; i++) { const q = [P(i, 1), P(i + 1, 1), P(i + 1, 0), P(i, 0)], t = [[i, 1], [i + 1, 1], [i + 1, 0], [i, 0]].map(([a, b]) => [a * .36, b * 1.4]); if (s < 0) { q.reverse(); t.reverse(); } cara('red', ...q, t, { ny: 3 }); } }
for (let i = 0; i < 7; i++) pieza('casco', [-1.4 + i * .46, .5 + az(-.05, .05), .4], [.11, .11, .11], undefined, .04, 1.2); await guardar('secadero');
// --- Altaguarda: portón, estela, brasero, cadena y libro de guardia ---
const medias = (m, c, t, ...r) => pieza(m, c, mul(t, 2), ...r);      // aquí las medidas van en mitades
M = {}; semilla = 31; alero = 0;      // una hoja del portón: 3,4 × 5,2 m, gozne en x = 0
for (let i = 0; i < 9; i++) medias('madera', [.19 + i * .378, 2.6 - .012 * i % .03, 0], [.186, 2.58, .07], undefined, .014);
for (const y of [.55, 2.6, 4.6]) { medias('hierro', [1.7, y, .09], [1.68, .09, .025], undefined, .01); medias('hierro', [1.7, y, -.09], [1.68, .09, .025], undefined, .01); for (let i = 0; i < 9; i++) torno2([.19 + i * .378, y, .11], .035); }
for (const s of [1, -1]) viga([.2, .7, s * .1], [3.2, 4.45, s * .1], .11, .05, [0, 0, 1], 'madera');
function torno2(c, r) { medias('hierro', c, [r, r, r * .8], undefined, r * .45); }
await guardar('porton');
M = {}; semilla = 41;      // estela de los Vharek
medias('piedra', [0, .1, 0], [.62, .22, .34], undefined, .05); medias('piedra', [0, .98, 0], [.42, .72, .13], [uni([1, .02, 0]), uni([-.02, 1, .03]), [0, 0, 1]], .06);
medias('mTrim', [0, 1.05, .135], [.30, .46, .012], undefined, .01); await guardar('estela');
M = {}; semilla = 51;      // brasero de hierro
for (let i = 0; i < 3; i++) { const a = i / 3 * 6.283; viga([Math.cos(a) * .42, 0, Math.sin(a) * .42], [Math.cos(a) * .20, .95, Math.sin(a) * .20], .035, .035, [Math.sin(a), 0, -Math.cos(a)], 'hierro', .008); }
torno('hierro', [[.12, .82], [.36, .92], [.44, 1.12], [.46, 1.14], [.40, 1.12], [.0, 1.0]], 16); for (let i = 0; i < 7; i++) { const a = i * 2.4, r = .06 + .032 * i; medias('brasa', [Math.cos(a) * r, 1.12 + az(0, .06), Math.sin(a) * r], [.09, .06, .07], [uni([Math.cos(a), .3, Math.sin(a)]), uni([-.3 * Math.cos(a), 1, -.3 * Math.sin(a)]), [Math.sin(a), 0, -Math.cos(a)]], .02); }
await guardar('brasero');
M = {}; semilla = 61;      // torno con la cadena que sujeta la jaula
medias('piedra', [0, .12, 0], [.75, .24, .55], undefined, .05); for (const s of [1, -1]) { viga([s * .5, .2, .38], [s * .5, 1.5, 0], .09, .07, [1, 0, 0]); viga([s * .5, .2, -.38], [s * .5, 1.5, 0], .09, .07, [1, 0, 0]); }
{ const X = [0, 1, 0], n = 12; for (let i = 0; i < n; i++) { const a = (i + .5) / n * 6.283, c = [0, 1.22 + Math.cos(a) * .17, Math.sin(a) * .17]; medias('madera', c, [.46, .03, .048], [[1, 0, 0], [0, Math.cos(a), Math.sin(a)], [0, -Math.sin(a), Math.cos(a)]], .008); }
  for (let v = 0; v < 9; v++) for (let i = 0; i < 10; i++) { const a = i / 10 * 6.283, c = [-.32 + v * .08, 1.22 + Math.cos(a) * .23, Math.sin(a) * .23]; medias('hierro', c, [.022, .022, .066], [[1, 0, 0], [0, Math.cos(a), Math.sin(a)], [0, -Math.sin(a), Math.cos(a)]], .008); }
  for (let i = 0; i < 4; i++) { const a = i * 1.571 + .4; viga([.62, 1.22, 0], [.62, 1.22 + Math.cos(a) * .5, Math.sin(a) * .5], .03, .03, [1, 0, 0], 'madera', .006); } } await guardar('cadena');
M = {}; semilla = 71;      // atril con el libro de guardia
medias('piedra', [0, .08, 0], [.42, .10, .36], undefined, .03); medias('madera', [0, .55, 0], [.09, .42, .09], undefined, .015);
{ const y = uni([0, .86, .5]), z = uni([0, -.5, .86]); medias('madera', [0, 1.05, 0], [.40, .025, .30], [[1, 0, 0], y, z], .01); for (const s of [1, -1]) medias('papel', [s * .175, 1.09, .02], [.165, .022, .235], [uni([1, -s * .10, 0]), y, z], .012); medias('casco', [0, 1.072, .012], [.36, .01, .255], [[1, 0, 0], y, z], .006); } await guardar('libro');
// --- Cantalba: campana de respuesta, jaula colgada, pajarera y el tocón de la flauta ---
M = {}; semilla = 81;      // campana: 3,2 m, colgada de una horca de troncos
for (const s of [-1, 1]) { viga([s * 1.15, -.5, .0], [s * .95, 2.95, 0], .2, .2, [0, 0, 1], 'madera', .05); viga([s * 1.12, -.3, .75], [s * 1.0, 1.7, .05], .12, .12, [1, 0, 0], 'madera', .03); }
viga([-1.5, 2.95, 0], [1.5, 2.95, 0], .24, .24, Y, 'madera', .06); viga([-1.4, 3.16, 0], [1.4, 3.16, 0], .5, .07, Y, 'madera', .02);
torno('hierro', [[.05, 2.9], [.07, 2.7], [.05, 2.55]], 8);
torno('bronce', [[0, 2.6], [.12, 2.58], [.24, 2.5], [.30, 2.34], [.33, 2.05], [.39, 1.75], [.50, 1.52], [.56, 1.44], [.555, 1.40], [.50, 1.41], [.42, 1.55], [.30, 1.9], [.2, 2.3], [0, 2.4]], 28); torno('bronce', [[.345, 1.98], [.375, 1.96], [.375, 1.92], [.36, 1.90]], 28); torno('bronce', [[.0, 1.30], [.075, 1.33], [.09, 1.40], [.06, 1.47], [.02, 1.6], [.02, 2.2]], 10);
for (let i = 0; i < 9; i++) pieza('piedra', [(i % 2 ? 1 : -1) * 1.15 + az(-.3, .3), .02, az(-.4, .4)], [az(.2, .4), az(.14, .26), az(.2, .36)], undefined, .06);
await guardar('campana');
M = {}; semilla = 83;      // jaula vacía, con la puerta abierta, colgada de un poste torcido
viga([0, -.5, 0], [.06, 2.55, 0], .14, .14, [0, 0, 1], 'madera', .035); viga([.02, 2.42, 0], [.95, 2.62, 0], .1, .1, Y, 'madera', .025); viga([.05, 1.9, 0], [.5, 2.5, 0], .07, .07, Y, 'madera', .02);
{ const X = .8, y0 = 1.35, h = .52, r = .25, Q = (a, y, k = 1) => [X + Math.cos(a) * r * k, y, Math.sin(a) * r * k], hilo = (a, b, n) => viga(a, b, .016, .016, n, 'hierro', .004); hilo([X, y0 + h + .24, 0], [X, 2.6, 0], [1, 0, 0]);
  for (const y of [0, h]) for (let i = 0; i < 12; i++) { const a = i / 12 * 6.283, b = a + 6.283 / 12; viga(Q(a, y0 + y), Q(b, y0 + y), .05, .04, [Math.cos(a), 0, Math.sin(a)], 'madera', .01); } medias('madera', [X, y0, 0], [.2, .012, .2], undefined, .005);
  for (let i = 0; i < 15; i++) { const a = i / 15 * 6.283, n = [Math.cos(a), 0, Math.sin(a)]; if (i < 2 || i > 13) continue; hilo(Q(a, y0), Q(a, y0 + h), n); if (i % 2) hilo(Q(a, y0 + h), Q(a, y0 + h + .24, .08), n); }
  for (let i = 0; i < 4; i++) hilo([X + .26 + i * .05, y0 + .05, .17 + i * .055], [X + .26 + i * .05, y0 + .42, .17 + i * .055], [1, 0, 0]); for (const y of [.06, .41]) hilo([X + .25, y0 + y, .16], [X + .42, y0 + y, .35], Y); viga([X - r, y0 + .2, 0], [X + r, y0 + .2, 0], .025, .025, Y, 'madera', .006); }
await guardar('jaula');
M = {}; semilla = 87;      // la pajarera: ocho lados, celosía y techo de paja
{ const N = 8, R = 2.5, H = 3.1, E = (i, r = R) => [Math.cos((i + .5) / N * 6.283) * r, 0, Math.sin((i + .5) / N * 6.283) * r];
  for (let i = 0; i < N; i++) { const a = E(i), b = E(i + 1), m = mix(a, b, .5), n = uni(m), t = uni(sub(b, a)), puerta = i == 1; viga(add(a, Y, -.4), add(a, Y, H), .2, .2, n, 'madera', .04); viga(add(a, Y, H), add(b, Y, H), .2, .2, n, 'madera', .03);
    if (puerta) { viga(add(a, t, .42), add(add(a, t, .42), Y, 2.2), .1, .1, n); viga(add(b, t, -.42), add(add(b, t, -.42), Y, 2.2), .1, .1, n); viga(add(add(a, t, .3), Y, 2.2), add(add(b, t, -.3), Y, 2.2), .12, .1, n); }
    else { pieza('piedra', add(add(m, n, -.04), Y, .36), [Math.hypot(...sub(b, a)), .74, .30], [t, Y, n], .03, .8); for (let f = 0; f < 3; f++) for (let q = 0; q < 4; q++) { const w = (Math.hypot(...sub(b, a))) / 4; pieza('piedra', add(add(a, t, (q + .5 + (f % 2 ? .18 : -.08)) * w * .97), Y, .08 + f * .25), [w * .98, .25, .42 + az(-.04, .04)], [t, Y, n], .05); } viga(add(a, Y, .82), add(b, Y, .82), .14, .1, n); }
    const y0 = puerta ? 2.3 : .85; for (let q = 1; q < 9; q++) { const p = mix(a, b, q / 9); viga(add(p, Y, y0), add(p, Y, H), .035, .035, n, 'madera', .008); } if (!puerta) for (const y of [1.55, 2.3]) viga(add(a, Y, y), add(b, Y, y), .05, .05, n, 'madera', .01); }
  torno('paja', [[3.45, 2.85], [3.4, 3.1], [2.3, 4.15], [1.2, 5.05], [.35, 5.7], [0, 5.8]], 24); torno('paja', [[3.45, 2.85], [2.2, 3.15], [0, 3.6]].reverse().map(v => v), 24, .5); torno('madera', [[.1, 5.6], [.08, 6.3], [0, 6.4]], 8);
  for (const y of [1.5, 2.4]) viga([-2.2, y, az(-.8, .8)], [2.2, y + .15, az(-.8, .8)], .07, .07, Y); medias('madera', [0, 1.0, 0], [.09, 1.1, .09], undefined, .02); }
await guardar('pajarera');
M = {}; semilla = 91;      // el tocón donde Silvan deja la flauta
torno('madera', [[.62, -.3], [.52, .1], [.44, .45], [.43, .62], [0, .64]], 14); for (let i = 0; i < 6; i++) { const a = i * 1.05 + az(0, .3); viga([Math.cos(a) * .35, .28, Math.sin(a) * .35], [Math.cos(a) * 1.0, -.2, Math.sin(a) * 1.0], .2, .16, Y, 'madera', .05); }
for (let i = 0; i < 7; i++) { const L = .46 - i * .042, x = -.17 + i * .055; viga([x, .69, -.2], [x, .71, -.2 + L], .048, .048, Y, 'bronce', .018); } for (const z of [-.12, .02]) viga([-.21, .735, z], [.19, .735, z], .04, .02, Y, 'madera', .006);
await guardar('flauta');
// --- Claraluz: ermita sin techo, espejo, lente, horno de vidrio, telas, botellas, vidrio caído, juncos y nenúfar ---
M = {}; semilla = 97;      // la ermita: nave de 17 x 19 m; el muro del norte guarda el rosetón y tres lancetas
{ // Sillar de seis caras, sin bisel: son mil trescientos
  const bloque = (x, y, z, w, h, f, k = az(.78, 1.06), abajo = true) => { const o = [az(0, 3), az(0, 3)], H = [w / 2, h / 2, f / 2]; for (let e = 0; e < 3; e++) for (const s of [-1, 1]) { if (!abajo && e == 1 && s < 0) continue; const u = (e + 1) % 3, v = (e + 2) % 3, q = (s > 0 ? [[-1, -1], [1, -1], [1, 1], [-1, 1]] : [[-1, -1], [-1, 1], [1, 1], [1, -1]]).map(([a, b]) => { const l = [0, 0, 0]; l[e] = s * H[e]; l[u] = a * H[u]; l[v] = b * H[v]; return l; }); cara('piedra', ...q.map(l => [x + l[0], y + l[1], z + l[2]]), q.map(l => e == 1 ? [l[0] + o[0], l[2] + o[1]] : [(e ? l[0] : l[2]) + o[0], l[1] + o[1]]), { k }); } }, HW = 8.7, ZN = -9.7, ZS = 9.2, GR = .9;
  // Muro del norte por sillares, con los huecos de verdad
  const hueco = (x, y) => Math.hypot(x, y - 7.4) < 2.05 || [-6.4, 0, 6.4].some(c => Math.abs(x - c) < .85 && y > 1.0 && y < 3.5 + Math.sqrt(Math.max(0, .85 * .85 - (x - c) ** 2)));
  const cima = x => 10.6 - Math.max(0, Math.abs(x) - 2.6) * .78 + .5 * Math.sin(x * 2.3), fila = .5;
  for (let j = 0; j < 23; j++) { let x = -HW - .4 + (j % 2) * .35; while (x < HW + .4) { const w = az(.62, 1.05), cx = x + w / 2, cy = j * fila + .1; if (cy < cima(cx)) { const pts = [-.45, -.2, 0, .2, .45].flatMap(a => [-.18, .18].map(b => hueco(cx + a * w, cy + b))), n = pts.filter(q => q).length; if (n == 0) bloque(cx, cy, ZN, w - .015, fila - .015, GR + az(-.05, .05)); else if (n < 10) { const izq = !hueco(cx - .45 * w, cy), L = w * (1 - n / 10); bloque(izq ? cx - w / 2 + L / 2 : cx + w / 2 - L / 2, cy, ZN, L, fila - .015, GR); } } x += w; } }
  // Molduras: aro del rosetón y arcos de las lancetas
  for (const s of [1, -1]) { for (let i = 0; i < 28; i++) { const a = i / 28 * 6.283, b = a + 6.283 / 28, q = (t, r) => [Math.cos(t) * r, 7.4 + Math.sin(t) * r, ZN + s * .42]; viga(q(a, 2.12), q(b, 2.12), .34, .34, [0, 0, s], 'trim', .06); } for (const c of [-6.4, 0, 6.4]) { for (const l of [-1, 1]) viga([c + l * .9, .9, ZN + s * .42], [c + l * .9, 3.5, ZN + s * .42], .24, .26, [0, 0, s], 'trim', .05); for (let i = 0; i < 8; i++) { const q = t => [c + Math.cos(t) * .9, 3.5 + Math.sin(t) * .95, ZN + s * .42]; viga(q(i / 8 * 3.1416), q((i + 1) / 8 * 3.1416), .24, .26, [0, 0, s], 'trim', .05); } pieza('trim', [c, .86, ZN + s * .45], [2.3, .2, .42], undefined, .05); } }
  // Tracería del rosetón
  for (let i = 0; i < 12; i++) { const a = i / 12 * 6.283, q = r => [Math.cos(a) * r, 7.4 + Math.sin(a) * r, ZN]; viga(q(.36), q(2.0), .09, .22, [0, 0, 1], 'trim', .02); } for (const R of [.36, 1.22]) for (let i = 0; i < 24; i++) { const q = t => [Math.cos(t) * R, 7.4 + Math.sin(t) * R, ZN]; viga(q(i / 24 * 6.283), q((i + 1) / 24 * 6.283), .1, .24, [0, 0, 1], 'trim', .02); }
  // Vidrios, por las dos caras
  for (const s of [1, -1]) { const z = ZN + s * .03, u = (x) => x * s; cara('vid_rosa', [u(-2.0), 5.4, z], [u(2.0), 5.4, z], [u(2.0), 9.4, z], [u(-2.0), 9.4, z], [[0, 0], [.5, 0], [.5, 1], [0, 1]].map(q => [s > 0 ? q[0] : .5 - q[0], q[1]]), { nrm: [0, 0, s] });
    [['vid_ambar', -6.4], ['vid_verde', 0], ['vid_azul', 6.4]].forEach(([m, c]) => cara(m, [c + u(-.88), .95, z], [c + u(.88), .95, z], [c + u(.88), 4.45, z], [c + u(-.88), 4.45, z], [[.5, 0], [1, 0], [1, 1], [.5, 1]], { nrm: [0, 0, s] })); }
  // Muros de los lados, mordidos por el tiempo; el del oeste abre a la lengua de arena
  const lado = (s, alto) => { for (let j = 0; j < 12; j++) { let z = ZN + .5 + (j % 2) * .3; while (z < ZS) { const w = az(.6, 1.0), cz = z + w / 2, cy = j * fila + .1; if (cy < alto(cz)) bloque(s * HW, cy, cz, .8 + az(-.05, .05), fila - .015, w - .015); z += w; } } };
  lado(1, z => 1.6 + 3.8 * suave(-z, -2, 8) + .5 * Math.sin(z * 1.7)); lado(-1, z => z > .2 && z < 7.4 ? -1 : 1.3 + 4.0 * suave(-z, 0, 8) + .5 * Math.sin(z * 2.1 + 1));
  for (let j = 0; j < 6; j++) { let x = -HW; while (x < HW) { const w = az(.6, 1.0), cx = x + w / 2, cy = j * fila + .1; if (Math.abs(cx) > 2.2 && cy < 1.0 + 1.5 * suave(Math.abs(cx), 4, 8) + .4 * Math.sin(cx * 2)) bloque(cx, cy, ZS, w - .015, fila - .015, .8); x += w; } }
  // Columnas rotas entre los espejos y losas a trozos
  for (const [x, z, h] of [[-3.2, -3.2, 3.4], [3.2, -3.2, 4.6], [-3.2, 3.2, 1.1], [3.2, 3.2, 2.2]]) { pieza('trim', [x, .2, z], [1.0, .5, 1.0], undefined, .05); for (let y = .45, i = 0; y < h; y += .55, i++) { const d = az(-.03, .03); torno('trim', [[0, y], [.36, y], [.37, y + .03], [.36, y + .5], [.34, y + .53], [0, y + .53]].map(q => [q[0], q[1]]), 14, 1, [x + d, 0, z - d]); } }
  for (let i = -8; i <= 8; i++) for (let j = -9; j <= 8; j++) { if (az() < .26) continue; bloque(i * 1.02 + az(-.03, .03), -.035 + az(-.02, .02), j * 1.02 + az(-.03, .03), .99, .12, .99, az(.62, .92), false); }
  for (let i = 0; i < 46; i++) { const a = az(0, 6.283), r = az(9.3, 11.5); pieza('piedra', [Math.cos(a) * r, .05, Math.sin(a) * r], [az(.25, .8), az(.2, .45), az(.25, .6)], [[Math.cos(i), 0, Math.sin(i)], Y, [-Math.sin(i), 0, Math.cos(i)]], .07); } }
await guardar('ermita');
M = {}; semilla = 101;     // espejo giratorio: pie de piedra, horquilla y disco de dos caras
torno('trim', [[0, .5], [.30, .5], [.34, .44], [.30, .36], [.27, .1], [.42, 0], [.46, -.3]].reverse().map(q => q), 18); torno('bronce', [[.05, .45], [.07, .5], [.05, .62]], 10);
{ const r = .62, cy = 1.45; for (let i = 0; i < 24; i++) { const q = (t, R = r) => [Math.cos(t) * R, cy + Math.sin(t) * R, 0], a = i / 24 * 6.283, b = (i + 1) / 24 * 6.283; viga(q(a), q(b), .09, .13, [0, 0, 1], 'bronce', .02); for (const s of [1, -1]) { const z = [0, 0, s * .03], P = [[0, cy, s * .03], add(q(a, r - .02), z), add(q(b, r - .02), z)]; if (s < 0) P.reverse(); const g = mat('espejo'); g.i.push(...P.map(p => vert('espejo', p, [0, 0, s], [p[0] + .5, p[1]], 1))); } }
  for (let i = 0; i < 8; i++) { const q = t => [Math.cos(t) * .76, cy + Math.sin(t) * .76, 0], a = 3.1416 + i / 8 * 3.1416, b = a + 3.1416 / 8; viga(q(a), q(b), .08, .08, [0, 0, 1], 'bronce', .02); } for (const s of [-1, 1]) pieza('bronce', [s * .7, cy, 0], [.2, .09, .09], undefined, .02); }
await guardar('espejo');
M = {}; semilla = 103;     // la lente que recoge el sol, en su trípode
for (let i = 0; i < 3; i++) { const a = i * 2.094 + .5; viga([Math.cos(a) * .55, -.3, Math.sin(a) * .55], [Math.cos(a) * .10, 1.0, Math.sin(a) * .10], .09, .09, Y, 'madera', .02); } for (let i = 0; i < 24; i++) { const q = t => [0, 1.45 + Math.sin(t) * .5, Math.cos(t) * .5]; viga(q(i / 24 * 6.283), q((i + 1) / 24 * 6.283), .08, .2, [1, 0, 0], 'bronce', .02); }
for (const s of [1, -1]) for (let i = 0; i < 24; i++) { const q = (t, r, x) => [s * x, 1.45 + Math.sin(t) * r, Math.cos(t) * r], a = i / 24 * 6.283, b = (i + 1) / 24 * 6.283; const c = [q(a, .47, .02), q(a, .25, .09), q(b, .25, .09), q(b, .47, .02)], d = [q(a, .25, .09), q(a, 0, .11), q(b, 0, .11), q(b, .25, .09)]; for (const w of [c, d]) { if (s > 0) w.reverse(); cara('lente', ...w, [[0, 0], [0, 1], [1, 1], [1, 0]], { nrm: [s, 0, 0] }); } }
await guardar('lente');
M = {}; semilla = 107;     // horno de vidrio: cúpula de ladrillo con tres bocas encendidas
torno('piedra', [[2.0, -.4], [1.95, .35], [1.95, .9], [1.85, 1.6], [1.5, 2.3], [.95, 2.85], [.55, 3.2], [.50, 4.6], [.62, 4.7], [.62, 4.95], [.38, 4.95], [.36, 4.5]], 26); for (let i = 0; i < 20; i++) { const a = i / 20 * 6.283; pieza('trim', [Math.cos(a) * 1.98, .2, Math.sin(a) * 1.98], [.34, .55, .60], [[Math.cos(a), 0, Math.sin(a)], Y, [-Math.sin(a), 0, Math.cos(a)]], .05); }
for (const a of [1.571, 0.2, 2.94]) { const n = [Math.cos(a), 0, Math.sin(a)], t = [-Math.sin(a), 0, Math.cos(a)], P = (x, y, z) => add(add(add([0, 0, 0], n, z), t, x), Y, y); cara('brasa', P(.34, .85, 1.98), P(-.34, .85, 1.98), P(-.30, 1.45, 1.93), P(.30, 1.45, 1.93), [[0, 0], [1, 0], [1, 1], [0, 1]]); for (const s of [-1, 1]) viga(P(s * .42, .75, 2.0), P(s * .40, 1.45, 1.95), .2, .24, n, 'trim', .04); viga(P(-.55, 1.56, 1.93), P(.55, 1.56, 1.93), .24, .3, n, 'trim', .04); pieza('trim', P(0, .74, 2.12), [1.1, .14, .6], [t, Y, n], .03); }
viga([.6, .82, 2.5], [.25, 1.1, 1.6], .035, .035, Y, 'hierro', .008); await guardar('horno');
M = {}; semilla = 109;     // telas de la tintorera
for (const x of [-3.3, 0, 3.3]) { viga([x, -.4, 0], [x + az(-.05, .05), 2.75, 0], .13, .13, [0, 0, 1], 'madera', .03); viga([x, 2.6, -.5], [x, 2.6, .5], .08, .08, Y, 'madera', .02); }
for (const z of [-.42, .42]) viga([-3.3, 2.62, z], [3.3, 2.62, z], .025, .025, Y, 'madera', .006);
['tela_roja', 'tela_ambar', 'tela_verde', 'tela_azul', 'tela_violeta', 'tela_roja', 'tela_azul', 'tela_ambar'].forEach((m, i) => { const z = i % 2 ? .42 : -.42, x0 = -3.05 + i * .78, w = .72, h = az(1.35, 1.95), nx = 6, ny = 6, P = (u, v) => [x0 + u * w, 2.63 - v * h, z + .10 * v * Math.sin(u * 7 + i) + .06 * v * v]; for (let a = 0; a < nx; a++) for (let b = 0; b < ny; b++) { const q = [P(a / nx, (b + 1) / ny), P((a + 1) / nx, (b + 1) / ny), P((a + 1) / nx, b / ny), P(a / nx, b / ny)]; cara(m, ...q, [[0, 0], [1, 0], [1, 1], [0, 1]], { k: .86 + .24 * Math.sin((a + .5) / nx * 7 + i + 1.2) * b / ny }); } });
await guardar('telas');
M = {}; semilla = 113;     // estante de botellas
for (const s of [-1, 1]) viga([s * 1.1, -.2, 0], [s * 1.1, 1.75, 0], .1, .42, [0, 0, 1], 'madera', .02); for (const y of [.45, 1.0, 1.55]) pieza('madera', [0, y, 0], [2.3, .05, .42], undefined, .01);
{ const T = ['vaso_ambar', 'vaso_verde', 'vaso_azul', 'vaso_violeta', 'vaso_rojo']; [.475, 1.025, 1.575].forEach((y, f) => { for (let i = 0; i < 9; i++) { const x = -.95 + i * .235 + az(-.03, .03), h = az(.20, .40), r = az(.055, .09), z = az(-.08, .08); torno(T[Math.floor(az(0, 5))], [[r * .95, y], [r, y + .02], [r, y + h * .6], [r * .35, y + h * .78], [r * .3, y + h], [r * .42, y + h + .01], [0, y + h * .98]], 10, 1, [x, 0, z]); } }); }
await guardar('botellas');
M = {}; semilla = 127;     // vidrio caído del rosetón, clavado en la arena
for (let i = 0; i < 6; i++) { const a = i * 1.1, h = i ? az(.3, .6) : .95, w = i ? az(.12, .22) : .34, r = i ? az(.2, .5) : 0, n = uni([Math.cos(a), az(.2, .5), Math.sin(a)]), y = uni(add([az(-.3, .3), 1, az(-.3, .3)], n, 0)), x = uni(cruz(y, n)), z = uni(cruz(x, y)); pieza('cristal', [Math.cos(a) * r, h * .35, Math.sin(a) * r], [w, h, .035], [x, y, z], .012, 1); }
await guardar('cristal');
const hoja = (m, b, dir, L, w, curva, k) => { const lat = [-dir[1], 0, dir[0]], n = 4; for (let i = 0; i < n; i++) { const q = (t, s) => add(add(add(b, [dir[0], 0, dir[1]], curva * t * t * L), Y, L * t * (1 - .25 * curva * t)), lat, s * w * (1 - t * t)); cara(m, q(i / n, -1), q(i / n, 1), q((i + 1) / n, 1), q((i + 1) / n, -1), [[0, 0], [1, 0], [1, 1], [0, 1]], { k: k * (.6 + .4 * (i + 1) / n), nrm: uni([dir[0], .8, dir[1]]) }); } };
M = {}; semilla = 131;     // mata de juncos con sus espadañas
for (let i = 0; i < 17; i++) { const a = az(0, 6.283), r = az(.02, .38); hoja('junco', [Math.cos(a) * r, -.35, Math.sin(a) * r], [Math.cos(a), Math.sin(a)], az(1.1, 2.0), az(.014, .024), az(.08, .45), az(.7, 1.1)); }
for (let i = 0; i < 4; i++) { const a = az(0, 6.283), r = az(.05, .3), h = az(1.5, 2.0), x = Math.cos(a) * r, z = Math.sin(a) * r; viga([x, -.3, z], [x + .05, h, z], .012, .012, [0, 0, 1], 'junco', .003); viga([x + .045, h - .30, z], [x + .05, h - .08, z], .042, .042, [0, 0, 1], 'espadana', .012); }
await guardar('juncos');
M = {}; semilla = 137;     // nenúfares: hojas y una flor
for (let i = 0; i < 9; i++) { const a = i * 2.4, R = .28 + i * .11, c = [Math.cos(a) * R, .02 + i * .002, Math.sin(a) * R], r = az(.17, .30), o = az(0, 6); const g = mat('nenufar'); for (let k = 0; k < 11; k++) { const q = t => add(c, [Math.cos(o + t) * r, .012, Math.sin(o + t) * r]), t = k / 11 * 5.7, t2 = (k + 1) / 11 * 5.7; g.i.push(vert('nenufar', c, Y, [0, 0], 1.3), vert('nenufar', q(t2), Y, [1, 0], 1.7), vert('nenufar', q(t), Y, [1, 1], 1.7)); } }
for (let f = 0; f < 3; f++) for (let i = 0; i < 8; i++) { const a = i / 8 * 6.283 + f * .4, d = [Math.cos(a), Math.sin(a)]; hoja('petalo', [.1 + d[0] * .02, .05 + f * .015, d[1] * .02], d, .20 - f * .03, .035, 1.1 - f * .4, 1.8); }
await guardar('nenufar');
