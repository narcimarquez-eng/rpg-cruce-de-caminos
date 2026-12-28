// node aligerar_personaje.mjs <entrada.glb> <salida.glb> <triángulos objetivo> [px]
// Simplifica, une y reduce texturas SIN meshopt ni cuantización: Godot 4.5 rechaza ambas extensiones.
import { NodeIO } from '@gltf-transform/core';
import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import { dedup, prune, weld, simplifyPrimitive, joinPrimitives, textureCompress, resample } from '@gltf-transform/functions';
import { MeshoptSimplifier } from 'meshoptimizer'; import sharp from 'sharp'; import fs from 'node:fs';
const [ent, sal, meta, px = '1024'] = process.argv.slice(2);
await MeshoptSimplifier.ready;
const doc = await new NodeIO().registerExtensions(ALL_EXTENSIONS).read(ent), root = doc.getRoot();
const tri = () => root.listMeshes().reduce((s, m) => s + m.listPrimitives().reduce((a, p) => a + (p.getIndices()?.getCount() ?? p.getAttribute('POSITION').getCount()) / 3, 0), 0);
const antes = tri();
// CLIPS=idle,talk… deja solo esas animaciones
if (process.env.CLIPS) root.listAnimations().filter(c => !process.env.CLIPS.split(',').includes(c.getName())).forEach(c => c.dispose());
await doc.transform(dedup(), weld(), resample());
if (process.env.VER) for (const m of root.listMeshes()) for (const p of m.listPrimitives()) console.log(m.getName(), Math.round(p.getIndices().getCount() / 3), p.getMaterial()?.getName());
const ratio = Math.min(1, +meta / antes);
for (const m of root.listMeshes()) for (const p of m.listPrimitives()) {
  const n = p.getIndices().getCount() / 3, mat = p.getMaterial()?.getName() || '';
  if (n < 300) continue;
  const cara = /Rostro/.test(mat), pelo = /Cabello/.test(mat);   // la cara conserva más; el pelo no admite tanta poda
  simplifyPrimitive(p, { simplifier: MeshoptSimplifier, ratio: Math.min(1, ratio * (cara ? 1.8 : pelo ? 1.3 : 1)), error: +(process.env.ERROR || 0) || (pelo ? .02 : .006), lockBorder: false });
}
// 1K solo donde se mira de cerca (cara, peto, escudo); el resto a la mitad
const cerca = new Set(root.listMaterials().filter(m => /Rostro|Peto|Escudo/.test(m.getName())).flatMap(m => [m.getBaseColorTexture(), m.getNormalTexture()]).filter(Boolean));
root.listTextures().forEach((t, i) => t.setName((cerca.has(t) ? 'cerca_' : 'lejos_') + i));
await doc.transform(prune(), ...[[/^cerca_/, +px], [/^lejos_/, +px / 2]].map(([pattern, n]) => textureCompress({ encoder: sharp, targetFormat: 'webp', resize: [n, n], quality: 88, pattern })));
await new NodeIO().registerExtensions(ALL_EXTENSIONS).write(sal, doc);
console.log(`${Math.round(antes)} -> ${Math.round(tri())} triángulos, ${root.listMeshes().length} mallas, ${root.listMaterials().length} materiales, ${root.listSkins().map(s => s.listJoints().length)} huesos, ${(fs.statSync(sal).size / 1e6).toFixed(1)} MB, ext ${root.listExtensionsUsed().map(e => e.extensionName)}`);
