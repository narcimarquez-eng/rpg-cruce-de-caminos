"""Balidos, rebuzno, tambor y troncos del cruce, sintetizados. uso: python3 sonidos_cruce.py"""
import pathlib, subprocess, numpy as np
SR = 44100; SAL = pathlib.Path(__file__).parent.parent / "assets/sonido"
def guardar(n, a, pico=.7):
    a = a / np.abs(a).max() * pico; k = int(.04 * SR); a[-k:] *= np.linspace(1, 0, k)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', str(SAL / f'{n}.ogg')], input=a.astype(np.float32).tobytes(), check=True)
def voz(f, formas, soplo=.05, sem=1):
    """Una garganta: pulsos a la nota `f` filtrados por las resonancias `formas` [(Hz, ancho, fuerza)]."""
    n = len(f); fase = np.cumsum(f) / SR; s = 2 * (fase % 1) - 1 + soplo * np.random.default_rng(sem).normal(size=n) * 4; X = np.fft.rfft(s); q = np.fft.rfftfreq(n, 1 / SR)
    return np.fft.irfft(X * sum(g * np.exp(-((q - c) / a) ** 2) for c, a, g in formas), n)
def balido(f0, dura, sem):
    t = np.arange(int(dura * SR)) / SR; k = t / dura; tiembla = np.sin(2 * np.pi * 8.5 * t + .6 * np.sin(5 * t))
    s = voz(f0 * (1 + .07 * np.sin(np.pi * k) - .10 * k) * (1 + .045 * tiembla), ((640, 190, 1), (1250, 260, .7), (2500, 420, .3)), .06, sem); return s * np.minimum(t / .05, 1) * (1 - k) ** .4 * (.62 + .38 * tiembla)
for i, (f, d) in enumerate(((255, .85), (310, .65), (225, 1.05)), 1): guardar(f'balido_{i}', balido(f, d, i), .5)
def rebuzno():
    o = np.zeros(int(2.5 * SR))
    for ini, dura, a, b in ((0, .42, 520, 640), (.46, .40, 230, 190), (.92, .42, 540, 660), (1.38, .38, 220, 180), (1.8, .55, 200, 150)):
        t = np.arange(int(dura * SR)) / SR; k = t / dura; s = voz(a + (b - a) * k + 18 * np.sin(2 * np.pi * 27 * t), ((520, 200, 1), (1100, 300, .8), (2100, 500, .35)), .14, int(a)); i = int(ini * SR); o[i:i + len(t)] += s / np.abs(s).max() * np.sin(np.pi * k) ** .5
    return o
guardar('rebuzno_1', rebuzno(), .5)
t = np.arange(int(1.1 * SR)) / SR; guardar('tambor_1', np.sin(2 * np.pi * (58 * t + 34 * (1 - np.exp(-t * 26)) / 26)) * np.exp(-t * 5) + .25 * np.random.default_rng(3).normal(size=len(t)) * np.exp(-t * 60), .8)
def troncos():
    n = int(2.6 * SR); r = np.random.default_rng(8); o = np.zeros(n); q = np.fft.rfftfreq(n, 1 / SR); X = np.fft.rfft(r.normal(size=n)); X *= np.exp(-(q / 170) ** 2); b = np.fft.irfft(X, n); k = np.arange(n) / n; o += b / b.std() * .22 * np.sin(np.pi * k ** .6)
    for ini in np.sort(r.uniform(0, 1.9, 22)):
        t = np.arange(int(.22 * SR)) / SR; f = r.uniform(110, 320); i = int(ini * SR); o[i:i + len(t)] += r.uniform(.4, 1) * sum(g * np.sin(2 * np.pi * f * m * t) * np.exp(-t * c) for m, g, c in ((1, 1, 26), (2.4, .5, 40), (4.1, .25, 60)))
    return o
guardar('troncos_1', troncos(), .85)
