"""Descarga de Poly Haven (CC0) los mapas originales. Uso: python3 descargar_polyhaven.py <carpeta destino>"""
import json, sys, urllib.request, pathlib, concurrent.futures as cf
TEXTURAS = ["leafy_grass", "brown_mud_leaves_01", "mossy_rock", "sand_01", "clay_roof_tiles_02",
            "stone_wall", "clay_plaster", "rough_wood", "roof_slates_02", "reed_roof_04"]
MAPAS = {"Diffuse": "diff", "nor_gl": "nor", "arm": "arm", "Displacement": "disp"}   # nor_gl: Godot usa Y+
HDRI = [("kloppenheim_06_puresky", "2k")]
dst = pathlib.Path(sys.argv[1]); dst.mkdir(parents=True, exist_ok=True)
def pide(u): return urllib.request.urlopen(urllib.request.Request(u, headers={"User-Agent": "asset-fetch/1.0"}), timeout=60).read()
def fich(i): return json.loads(pide(f"https://api.polyhaven.com/files/{i}"))
tareas = []
for t in TEXTURAS:
    f = fich(t)
    for m, corto in MAPAS.items(): tareas.append((f[m]["1k"]["png" if m == "Displacement" else "jpg"]["url"], f"{t}_{corto}"))
for h, r in HDRI: tareas.append((fich(h)["hdri"][r]["hdr"]["url"], h))
def baja(t):
    p = dst / (t[1] + pathlib.Path(t[0]).suffix); p.write_bytes(pide(t[0])); return f"{p.name} {p.stat().st_size//1024} KB"
with cf.ThreadPoolExecutor(4) as e: print("\n".join(e.map(baja, tareas)))
