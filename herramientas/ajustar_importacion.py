"""Texturas recién sacadas de un GLB: les pone los ajustes de importación de las demás (comprimidas y con mipmaps). uso: python ajustar_importacion.py <modelo> …  Luego: godot --headless --import"""
import sys, re, glob, os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "modelos")
param = lambda f: open(f).read().split("[params]")[1]
for m in sys.argv[1:]:
    for f in glob.glob(f"{R}/*/{m}_*.webp.import"):
        tipo = re.search(r"_([a-z]+)\.webp", f); heroe = os.path.exists(f"{R}/heroes/{m}.glb")
        de = f"{R}/heroes/vibora_{tipo.group(1)}.webp.import" if heroe else f"{R}/entidades/nerthul_lejos_3.webp.import"
        t = open(f).read().split("[params]")[0]; open(f, "w").write(t + "[params]" + param(de)); print(os.path.basename(f))
