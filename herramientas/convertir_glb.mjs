// Quita las compresiones que Godot no lee (meshopt, cuantización) y deja un GLB corriente.
// node convertir_glb.mjs <entrada.glb> <salida.glb>
import { NodeIO } from '@gltf-transform/core'; import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import { dequantize, prune } from '@gltf-transform/functions'; import { MeshoptDecoder } from 'meshoptimizer';
export const abrir = async () => { await MeshoptDecoder.ready; return new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({ 'meshopt.decoder': MeshoptDecoder }); };
export async function limpiar(doc) { await doc.transform(dequantize(), prune()); for (const e of doc.getRoot().listExtensionsUsed()) if (/meshopt|quantization/.test(e.extensionName)) e.dispose(); return doc; }
if (process.argv[1].endsWith('convertir_glb.mjs')) { const io = await abrir(); await io.write(process.argv[3], await limpiar(await io.read(process.argv[2]))); }
