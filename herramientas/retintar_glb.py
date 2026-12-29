"""Cambia el tono de la ropa de un vecino sin tocar piel ni pelo. Uso: python3 retintar_glb.py <entrada.glb> <salida.glb> <grados de tono> [saturación] [claridad] [saturación que se suma]
Solo toca el torso y la falda del atlas de los habitantes de Mundos-2.0."""
import sys, io, json, struct, numpy as np
from PIL import Image
ent, sal, giro = sys.argv[1], sys.argv[2], float(sys.argv[3]); sat, cla, mas = list(map(float, sys.argv[4:])) + [1, 1, 0][len(sys.argv) - 4:]
b = open(ent, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); datos = b[28 + n:]; m = j["materials"]
base = {t.get("source", t.get("extensions", {}).get("EXT_texture_webp", {}).get("source")) for k in m if "Pelo" not in k["name"] and "baseColorTexture" in k.get("pbrMetallicRoughness", {}) for t in [j["textures"][k["pbrMetallicRoughness"]["baseColorTexture"]["index"]]]}
cambia = {}
for i in base:
    v = j["bufferViews"][j["images"][i]["bufferView"]]; o = v.get("byteOffset", 0); im = Image.open(io.BytesIO(datos[o:o + v["byteLength"]])).convert("RGB"); h, s, l = (np.asarray(c, float) for c in im.convert("HSV").split())
    H, W = h.shape; ropa = np.zeros((H, W)); ropa[:H // 2, W // 2:] = 1; ropa[H // 2:, :int(W * .47)] = 1
    f = Image.merge("HSV", [Image.fromarray(x.astype("uint8")) for x in ((h + giro / 360 * 256) % 256, np.clip(s * sat + mas, 0, 255), np.clip(l * cla, 0, 255))]).convert("RGB"); k = 1 - ropa[..., None]
    o = io.BytesIO(); Image.fromarray((np.asarray(im) * k + np.asarray(f) * (1 - k)).astype("uint8")).save(o, "WEBP", quality=88); cambia[j["images"][i]["bufferView"]] = o.getvalue()
nuevo = b""
for i, v in enumerate(j["bufferViews"]):
    o = v.get("byteOffset", 0); t = cambia.get(i, datos[o:o + v["byteLength"]]); v["byteOffset"], v["byteLength"] = len(nuevo), len(t); nuevo += t + b"\0" * (-len(t) % 4)
j["buffers"][0]["byteLength"] = len(nuevo); t = json.dumps(j).encode(); t += b" " * (-len(t) % 4)
open(sal, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(t) + len(nuevo)) + struct.pack("<I4s", len(t), b"JSON") + t + struct.pack("<I4s", len(nuevo), b"BIN\0") + nuevo); print(sal, len(cambia), "texturas")
