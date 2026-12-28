// Aldeanos: persona = aldeano:<oficio>[:hombre|mujer|anciano|anciana] (herrero, tabernero, mercader…)
// node extraer.mjs <Armaduras-glb> <three> <persona> <conjunto(subcadena)|-> <salida.glb> <ratio> [accion js]
import http from 'node:http'; import fs from 'node:fs'; import path from 'node:path'; import { createRequire } from 'node:module';
const { chromium } = createRequire(import.meta.url)('playwright');
const [repo, three, quien, conjunto, salida, ratio, extra = ''] = process.argv.slice(2);
const PAG = 'public/assets/aistudio/Parametric_Character_Outfitter___Wardrobe_Studio__10__fc55dc6c.html';
const TIPO = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.glb': 'model/gltf-binary', '.png': 'image/png', '.jpg': 'image/jpeg', '.webp': 'image/webp' };
const DENTRO = 'window.__int = { generateVillagerCharacter, ROSTRO, PERSONAS, ENEMIGOS, ponerPersona, buildLightweightExportScene, CABEZA, faltanBlender, updateWardrobePieces, getLightExportClips, aligeraClips, loadMeshoptSimplifier, flushPaintedBake, restoreAllClothRestPose, restoreBindPose: typeof restoreBindPose === "function" ? restoreBindPose : null };\n';
const srv = http.createServer((q, r) => {
  const f = path.join(repo, decodeURIComponent(q.url.split('?')[0]));
  if (!f.startsWith(repo + path.sep) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) { r.writeHead(404); return r.end(); }
  let d = fs.readFileSync(f); if (f.endsWith('.html')) d = d.toString().replace('window.__studio = {', DENTRO + 'window.__studio = {');
  r.writeHead(200, { 'Content-Type': TIPO[path.extname(f)] || 'application/octet-stream' }); r.end(d);
});
await new Promise(ok => srv.listen(0, '127.0.0.1', ok));
const nav = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] }), p = await nav.newPage({ viewport: { width: 640, height: 480 } });
p.on('pageerror', e => console.log('ERR', e.message.slice(0, 200)));
const t0 = Date.now(), log = m => console.log(((Date.now() - t0) / 1000).toFixed(0) + 's', m);
try {
  await p.route(/^https:/, r => { const u = r.request().url(), m = u.match(/npm\/three@[\d.]+\/(.*)$/); const h = { 'access-control-allow-origin': '*' };
    if (m) return r.fulfill({ path: path.join(three, m[1]), contentType: 'text/javascript', headers: h });
    if (/meshopt/.test(u)) log('meshopt pedido: ' + u);
    return r.fulfill({ contentType: 'text/javascript', headers: h, body: 'window.lucide={createIcons(){}};window.tailwind={};' }); });
  await p.addInitScript(() => { let s = 20261222; Math.random = () => { s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; });
  await p.goto(`http://127.0.0.1:${srv.address().port}/${PAG}`, { waitUntil: 'load' });
  await p.waitForFunction(() => window.__int && window.__int.CABEZA.datos, null, { timeout: 90000 }); log('estudio listo');
  const r = await p.evaluate(async ([quien, conjunto, ratio, extra]) => {
    const I = window.__int, E = window.__studio, M = window.__motor, espera = ms => new Promise(ok => setTimeout(ok, ms));
    const info = { conjuntos: window.__tarjetasConjunto.map(q => `${q[1].grado || '-'} ${q[1].clase || '-'} ${q[1].name}`) };
    const oficio = quien.startsWith('aldeano:') && quien.split(':')[1], d = oficio ? null : (I.PERSONAS[quien] || I.ENEMIGOS[quien]); if (oficio) { I.ROSTRO.fijo = true; I.generateVillagerCharacter({ professionId: oficio, gender: quien.split(':')[2] || 'hombre', build: 'fornido' }); await espera(1500); } else { if (M.cargarPeinado) await M.cargarPeinado(d.q[4]);
    I.ROSTRO.fijo = true; const cj = d.conjunto || conjunto;
    const t = window.__tarjetasConjunto.find(q => q[1].name.includes(cj) || q[1].id === cj); info.puesto = t && t[1].name; if (t) t[0].click();
    I.ponerPersona(quien); await espera(800); } if (extra) await (new (async () => {}).constructor('M', 'E', 'I', extra))(M, E, I);
    I.updateWardrobePieces(); for (let i = 0; i < 80 && (i < 6 || I.faltanBlender()); i++) await espera(400);
    I.flushPaintedBake(); if (I.restoreBindPose) I.restoreBindPose(); I.restoreAllClothRestPose();
    const MS = ratio < 1 ? await I.loadMeshoptSimplifier() : null; info.ms = !!MS;
    const clips = I.getLightExportClips(30), o = I.buildLightweightExportScene({ maxTex: 1024, clips, simplifyRatio: ratio, simplifyError: .004 });
    const cs = o.clips || clips; info.clips = cs.map(c => c.name + ':' + c.duration.toFixed(2)); info.claves = Object.keys(o);
    const glb = await new Promise((ok, no) => new THREE.GLTFExporter().parse(o.scene, ok, no, { binary: true, animations: I.aligeraClips(cs), maxTextureSize: 1024 }));
    const b = new Uint8Array(glb); let s = ''; for (let i = 0; i < b.length; i += 32768) s += String.fromCharCode(...b.subarray(i, i + 32768));
    return { ...info, tri: o.triangles, mat: o.materials, eq: JSON.stringify(E.STATE.equipment), glb: btoa(s) };
  }, [quien, conjunto, +ratio, extra]);
  fs.writeFileSync(salida, Buffer.from(r.glb, 'base64')); delete r.glb; if (!process.env.LISTA) r.conjuntos = r.conjuntos.length; log(JSON.stringify(r, null, 1)); log((fs.statSync(salida).size / 1e6).toFixed(1) + ' MB');
} finally { await nav.close(); srv.close(); }
