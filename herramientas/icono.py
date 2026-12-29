"""Icono de la app: el aro de los sellos y la esquirla. uso: python icono.py <carpeta>"""
import sys, math, numpy as np
from PIL import Image, ImageDraw, ImageFilter
D = sys.argv[1]; N = 1728; c = N / 2
y, x = np.mgrid[0:N, 0:N]; r = np.hypot(x - c, y - c) / c; k = np.clip(1 - r / 1.15, 0, 1)[..., None]
f = np.array([24, 14, 38]) * (1 - k) + np.array([122, 66, 158]) * k
fondo = Image.fromarray(f.astype("uint8"), "RGB")
def P(a, q): return (c + math.cos(a) * q, c + math.sin(a) * q)
luz = Image.new("RGBA", (N, N)); d = ImageDraw.Draw(luz); R = N * .29
d.ellipse([c - R, c - R, c + R, c + R], outline=(255, 190, 90, 255), width=70); luz = luz.filter(ImageFilter.GaussianBlur(45))
l = Image.new("RGBA", (N, N)); d = ImageDraw.Draw(l)
for i in range(12):                                          # doce sellos
    a, b = (2 * math.pi * (i + e) / 12 for e in (.06, .94)); pts = [P(a + (b - a) * t / 12, N * .325) for t in range(13)] + [P(b - (b - a) * t / 12, N * .255) for t in range(13)]
    d.polygon(pts, fill=(226, 168, 78, 255)); d.polygon([P(a + (b - a) * t / 12, N * .325) for t in range(13)] + [P(b - (b - a) * t / 12, N * .305) for t in range(13)], fill=(255, 220, 140, 255))
    m = P((a + b) / 2, N * .28); d.ellipse([m[0] - 15, m[1] - 15, m[0] + 15, m[1] + 15], fill=(92, 46, 20, 255))
A, B = N * .225, N * .062                                    # la esquirla: cuatro caminos, cuatro puntas
for i in range(4):
    a = math.pi / 2 * i - math.pi / 2; q = A if i % 2 == 0 else A * .72
    for s, col in ((-1, (255, 246, 226, 255)), (1, (178, 126, 232, 255))): d.polygon([(c, c), P(a, q), P(a + s * math.pi / 4, B)], fill=col)
capa = Image.alpha_composite(luz, l)
fondo.resize((432, 432), Image.LANCZOS).save(D + "/fondo.png"); capa.resize((432, 432), Image.LANCZOS).save(D + "/frente.png")
t = Image.alpha_composite(fondo.convert("RGBA"), capa).crop((N // 8, N // 8, N * 7 // 8, N * 7 // 8)); t.resize((512, 512), Image.LANCZOS).convert("RGB").save(D + "/icono.png")
