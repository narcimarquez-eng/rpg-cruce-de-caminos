// Copia animaciones de un GLB a otro con los mismos huesos y lo deja listo para Godot.
// node sumar_clips.mjs <base.glb> <animaciones.glb|-> <clip,clip|-> <salida.glb> [clips que se quedan de la base]
import { abrir, limpiar } from './convertir_glb.mjs';
import { prune } from '@gltf-transform/functions';
const [base, otro, clips, salida, quedan] = process.argv.slice(2);
const io = await abrir(), d = await limpiar(await io.read(base)), r = d.getRoot();
if (quedan) for (const a of r.listAnimations()) if (!quedan.split(',').includes(a.getName())) { a.listChannels().forEach(c => c.dispose()); a.listSamplers().forEach(s => s.dispose()); a.dispose(); }
if (otro !== '-') {
  const o = await limpiar(await io.read(otro)), nodos = new Map(r.listNodes().map(n => [n.getName(), n])), buf = r.listBuffers()[0];
  const copia = a => d.createAccessor().setType(a.getType()).setArray(a.getArray().slice()).setNormalized(a.getNormalized()).setBuffer(buf);
  for (const a of o.getRoot().listAnimations()) {
    if (!clips.split(',').includes(a.getName())) continue;
    r.listAnimations().filter(x => x.getName() === a.getName()).forEach(x => x.dispose());
    const n = d.createAnimation(a.getName());
    for (const c of a.listChannels()) {
      const hueso = nodos.get(c.getTargetNode()?.getName()), s = c.getSampler();
      if (!hueso) continue;                        // piezas que esta ropa no lleva
      const t = d.createAnimationSampler().setInput(copia(s.getInput())).setOutput(copia(s.getOutput())).setInterpolation(s.getInterpolation());
      n.addSampler(t).addChannel(d.createAnimationChannel().setTargetNode(hueso).setTargetPath(c.getTargetPath()).setSampler(t));
    }
  }
}
await d.transform(prune());
await io.write(salida, d);
