// Aligera una malla sin deformarla, con meshoptimizer (MIT). La llama arboles.py: node aligerar.mjs <meshopt_simplifier.module.js> <entra.json> <sale.json>
import fs from 'node:fs';
const [, , lib, entra, sale] = process.argv;
const { MeshoptSimplifier: M } = await import(lib); await M.ready;
const { pos, uv, idx, partes } = JSON.parse(fs.readFileSync(entra)), p = Float32Array.from(pos), u = Float32Array.from(uv), i = Uint32Array.from(idx);
fs.writeFileSync(sale, JSON.stringify(partes.map(k => k >= 1 ? idx : [...M.simplifyWithAttributes(i, p, 3, u, 2, [0.02, 0.02], null, Math.floor(i.length * k / 3) * 3, 1, ['Prune'])[0]])));
