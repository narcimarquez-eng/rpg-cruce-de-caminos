"""Recorta, iguala y convierte los sonidos CC0 de OpenGameArt (ver CREDITOS.md).
uso: python3 preparar_sonidos.py <carpeta con las descargas> <salida>"""
import subprocess, sys, os
import numpy as np
E, SAL = sys.argv[1], sys.argv[2]
SR = 44100
os.makedirs(SAL, exist_ok=True)

def leer(f, extra=()):
    r = subprocess.run(['ffmpeg', '-v', 'error', *extra, '-i', os.path.join(E, f), '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, stdin=subprocess.DEVNULL)
    a = np.frombuffer(r.stdout, np.float32).copy()
    assert len(a), f
    return a

def guardar(n, a, q=3, sr=SR):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '1', '-i', '-', '-ar', str(sr), '-c:a', 'libvorbis', '-q:a', str(q), f'{SAL}/{n}.ogg'], input=a.astype(np.float32).tobytes(), check=True)

def efecto(n, a, pico=.8, cola=.06):
    """Sin silencio delante ni detrás, para que suene justo cuando toca."""
    e = np.abs(a); t = np.flatnonzero(e > e.max() * .03)
    a = a[max(0, t[0] - 80):t[-1] + 1].copy()
    k = min(len(a) // 3, int(cola * SR)); a[-k:] *= np.linspace(1, 0, k); a[:60] *= np.linspace(0, 1, min(60, len(a)))
    guardar(n, a / np.abs(a).max() * pico)

def bucle(a, minimo, maximo, inicio=0.0, fundido=1.5):
    """Busca el tramo que mejor enlaza consigo mismo y cruza los extremos."""
    h = 2048; m = len(a) // h
    F = np.abs(np.fft.rfft(a[:m * h].reshape(m, h) * np.hanning(h)))[:, 2:200]; F = np.log1p(F * 20)
    F = (F - F.mean(0)) / (F.std(0) + 1e-6)
    v = int(4 * SR / h); i0 = int(inicio * SR / h); mejor = (1e9, 0, 0)
    for i in range(i0, i0 + int(12 * SR / h)):
        for j in range(i + int(minimo * SR / h), min(i + int(maximo * SR / h), m - v)):
            d = ((F[i:i + v] - F[j:j + v]) ** 2).mean()
            if d < mejor[0]: mejor = (d, i, j)
    d, i, j = mejor; i *= h; j *= h
    r = a[i:i + 2 * SR]; c = np.correlate(a[max(0, j - h):j + h + len(r)], r, 'valid') if False else None
    n = 1 << 18; X = np.fft.rfft(a[j - h:j + h + len(r)], n); Y = np.fft.rfft(r, n)
    j = j - h + int(np.argmax(np.fft.irfft(X * np.conj(Y), n)[:2 * h]))
    k = int(fundido * SR); t = np.linspace(0, np.pi / 2, k)
    o = a[i:j].copy(); o[:k] = a[i:i + k] * np.sin(t) + a[j:j + k] * np.cos(t) if j + k <= len(a) else o[:k]
    print(f'  bucle {i / SR:.1f}-{j / SR:.1f} s, diferencia {d:.2f}')
    return o

def nivel(a, rms):
    a = a * rms / np.sqrt((a ** 2).mean()); return np.tanh(a * 1.05) / 1.05

F = 'x/fan/Fantozzi-footsteps/ogg/Fantozzi-'
for i, p in enumerate(['L1', 'R1', 'L2', 'R2', 'L3', 'R3'], 1):
    efecto(f'paso_hierba_{i}', leer(F + f'Sand{p}.ogg'), .6); efecto(f'paso_piedra_{i}', leer(F + f'Stone{p}.ogg'), .6)
for i, p in enumerate(['', ' (2)', ' (3)', ' (4)'], 1): efecto(f'armadura_{i}', leer(f'x/footsteps/footsteps/step_metal{p}.ogg'), .5)
for i, p in enumerate([1, 5, 8, 9], 1): efecto(f'aire_{i}', leer(f'x/swishes/swishes/swish-{p}.wav'), .7)
for i, p in enumerate([2, 6, 10], 1): efecto(f'golpe_{i}', leer(f'x/impact_-_starninjas/impact.{p}.ogg'))
for i, p in enumerate([2, 5, 10], 1): efecto(f'choque_{i}', leer(f'x/sword_clash_-_starninjas_0/sword_clash.{p}.ogg'))
for i, p in enumerate([4, 5, 12], 1): efecto(f'orco_{i}', leer(f'x/monster_-_starninjas/monster.{p}.ogg'))
m = leer('mino1.wav'); g = leer('death_pain_grunts.wav'); c = lambda a, x, y: a[int(x * SR):int(y * SR)]
efecto('orco_ve_1', c(m, 3.8, 4.7)); efecto('orco_duele_1', c(m, .62, 1.3)); efecto('orco_duele_2', c(m, 1.98, 2.5)); efecto('orco_muere_1', leer('x/monster_-_starninjas/monster.11.ogg'))
for i, (x, y) in enumerate([(6.9, 7.45), (29.8, 30.4), (40.36, 41.1)], 1): efecto(f'aren_duele_{i}', c(g, x, y), .7)
efecto('aren_muere_1', c(g, .45, 1.9), .7)

# Cuerda pulsada sintetizada: avisos de la interfaz, sin depender de terceros
def cuerda(f, dura, brillo=.5):
    n = int(SR / f); b = np.random.default_rng(int(f)).uniform(-1, 1, n); o = np.empty(int(dura * SR)); 
    for i in range(0, len(o), n):
        o[i:i + n] = b[:len(o[i:i + n])]; b = .996 * ((1 - brillo / 2) * b + brillo / 2 * np.roll(b, 1))
    return o * np.exp(-np.arange(len(o)) / SR * 1.6)
def notas(l, dura):
    o = np.zeros(int(dura * SR))
    for t, f in l: s = cuerda(f, dura - t); o[int(t * SR):int(t * SR) + len(s)] += s[:len(o) - int(t * SR)]
    return o
efecto('toque_1', cuerda(660, .16), .35); efecto('hablar_1', notas([(0, 392), (.07, 587.3)], .7), .4)
efecto('logro_1', notas([(0, 293.7), (.13, 370), (.26, 440), (.39, 587.3), (.39, 440), (.62, 740)], 2.4), .6, .4)
efecto('caida_1', notas([(0, 293.7), (.3, 261.6), (.6, 220), (.6, 146.8)], 2.6), .6, .4)

guardar('musica_calma', nivel(bucle(leer('Exploration_0.mp3'), 85, 125, 2), .11), 3, 32000)
guardar('musica_lucha', nivel(bucle(leer('battle_8.mp3'), 40, 70, 1), .13), 3, 32000)
v = leer('wind.wav')[:48 * SR]; b = leer('birds.ogg'); print('  pájaros', len(b) / SR)
b = np.resize(b, 44 * SR); k = 2 * SR; am = nivel(v[:len(b)] - v[:len(b)].mean(), .03) + nivel(b, .035)[:len(b)]
t = np.linspace(0, np.pi / 2, k); o = am[:-k].copy(); o[:k] = am[:k] * np.sin(t) + am[-k:] * np.cos(t); guardar('ambiente', o, 2, 32000)

# Arco y magia, sintetizados aquí
def tono(f0, f1, dura, caida, arm=((1, 1), (2, .4), (3, .15))):
    t = np.arange(int(dura * SR)) / SR; f = f0 * (f1 / f0) ** (t / dura); fase = 2 * np.pi * np.cumsum(f) / SR
    return sum(g * np.sin(k * fase) for k, g in arm) * np.exp(-t * caida)
def soplo(dura, lo, hi, caida, semilla):
    n = int(dura * SR); r = np.random.default_rng(semilla).normal(size=n); X = np.fft.rfft(r); q = np.fft.rfftfreq(n, 1 / SR)
    X[(q < lo) | (q > hi)] = 0; r = np.fft.irfft(X, n); t = np.arange(n) / SR; return r / np.abs(r).max() * np.exp(-t * caida)
def suma(*v):
    a = np.zeros(max(len(x) for x in v)); 
    for x in v: a[:len(x)] += x
    return a
for i, k in enumerate((1, 1.08, .93), 1):
    efecto(f'arco_{i}', suma(tono(190 * k, 120 * k, .22, 22), .7 * soplo(.3, 900, 5200, 13, i)), .7)
    efecto(f'magia_{i}', suma(.6 * tono(520 * k, 1240 * k, .42, 8, ((1, 1), (1.5, .5), (2.01, .3))), .35 * soplo(.45, 2500, 9000, 9, 9 + i)), .6)
efecto('poder_1', suma(tono(110, 330, .8, 4, ((1, 1), (2, .5), (3.01, .4), (4.5, .2))), .5 * soplo(.9, 300, 6000, 5, 21)), .75)
efecto('esquirla_1', suma(*[np.concatenate([np.zeros(int(j * .11 * SR)), tono(f, f, 1.6, 3.2, ((1, 1), (2.76, .3), (5.4, .1)))]) for j, f in enumerate((659, 831, 988, 1319))]), .6, .3)

# El mar: tres trenes de olas que rompen y se retiran, en un bucle de 24 s
def olas(n=24):
    N = n * SR; t = np.arange(N) / SR; r = np.random.default_rng(5); o = np.zeros(N); q = np.fft.rfftfreq(N, 1 / SR)
    def banda(lo, hi): X = np.fft.rfft(r.normal(size=N)) * np.exp(-((np.log(np.maximum(q, 1)) - np.log((lo * hi) ** .5)) / np.log(hi / lo) * 2) ** 2); a = np.fft.irfft(X, N); return a / a.std()
    for periodo, fase, lo, hi, g in ((8, 0, 180, 1400, 1), (12, .35, 300, 2600, .6), (6, .7, 900, 6000, .28)):
        f = (t / periodo + fase) % 1; e = np.minimum(f / .22, 1) ** 2 * np.exp(-np.maximum(f - .22, 0) * 4.2); o += g * e * banda(lo, hi)
    return o + .22 * banda(60, 400)
guardar('olas', nivel(olas(), .09), 2, 32000)

def cuerno():
    """Tres toques largos de cuerno, con el eco del valle."""
    o = np.zeros(int(6.4 * SR)); r = np.random.default_rng(9)
    for ini, dura, f0 in ((0, 1.15, 146.8), (1.45, 1.15, 146.8), (2.9, 1.9, 196.0)):
        t = np.arange(int(dura * SR)) / SR; sube = np.minimum(t / .16, 1); e = sube ** 1.5 * np.minimum((dura - t) / .30, 1)
        f = f0 * (1 - .055 * np.exp(-t / .07)) * (1 + .004 * np.sin(2 * np.pi * 4.6 * t) * sube); fase = 2 * np.pi * np.cumsum(f) / SR
        s = sum(np.sin(k * fase + k) * k ** -.75 * np.exp(-((k - 3.2) / 4.2) ** 2) * np.minimum(e * 1.6, 1) ** (k * .55) for k in range(1, 15))
        s += .10 * np.convolve(r.normal(size=len(t)), np.ones(12) / 12, 'same'); i = int(ini * SR); o[i:i + len(t)] += s * e
    for d, g in ((.21, .34), (.37, .27), (.61, .21), (.94, .13)): n = int(d * SR); o[n:] += g * np.convolve(o[:-n], np.ones(24) / 24, 'same')
    return o * np.minimum((len(o) - np.arange(len(o))) / SR, 1)
guardar('cuerno_1', nivel(cuerno(), .16), 3, 32000)

def flauta(notas, dura, eco=True):
    """Flauta de Pan sintetizada: soplo, un armónico y un vibrato que llega tarde."""
    o = np.zeros(int(dura * SR)); r = np.random.default_rng(17)
    for ini, larga, f0 in notas:
        t = np.arange(int(larga * SR)) / SR; e = np.minimum(t / .07, 1) * np.minimum((larga - t) / .16, 1); f = f0 * (1 - .03 * np.exp(-t / .03)) * (1 + .006 * np.sin(2 * np.pi * 5.1 * t) * np.minimum(t / .5, 1)); fase = 2 * np.pi * np.cumsum(f) / SR
        aire = np.convolve(r.normal(size=len(t)), np.ones(9) / 9, 'same'); s = np.sin(fase) + .16 * np.sin(2 * fase + 1) + .10 * np.sin(3 * fase) + .16 * aire * (.4 + np.exp(-t / .05)); i = int(ini * SR); o[i:i + len(t)] += s * e
    if eco:
        for d, g in ((.29, .30), (.53, .22), (.88, .14)): n = int(d * SR); o[n:] += g * np.convolve(o[:-n], np.ones(16) / 16, 'same')
    return o * np.minimum((len(o) - np.arange(len(o))) / SR / .5, 1)
guardar('flauta_1', nivel(flauta([(0, .55, 587.3), (.55, .3, 698.5), (.85, .75, 659.3), (1.7, .35, 523.3), (2.05, 1.1, 440)], 4.4), .13), 3, 32000)
# Las tres campanas que responden: cada una con su nota
def campana(f, dura=3.0):
    t = np.arange(int(dura * SR)) / SR; return sum(g * np.sin(2 * np.pi * f * k * t + k) * np.exp(-t * c) for k, g, c in ((.5, .5, 1.1), (1, 1, 1.5), (1.19, .45, 2.2), (1.5, .3, 2.8), (2, .5, 3.2), (2.74, .22, 5), (3.76, .14, 8)))
for n, f in (('campana_a', 220.0), ('campana_b', 329.6), ('campana_c', 493.9)): efecto(n + '_1', campana(f), .75, .5)
# Un trino de mirlo, y el bosque sin pájaros: solo viento
def trino():
    o = np.zeros(int(1.3 * SR)); 
    for ini, larga, a, b in ((0, .13, 2300, 2900), (.16, .10, 3100, 2500), (.29, .20, 2100, 2700), (.52, .07, 3400, 3800), (.61, .07, 3800, 3300), (.70, .30, 2600, 1900)):
        t = np.arange(int(larga * SR)) / SR; f = a + (b - a) * t / larga + 90 * np.sin(2 * np.pi * 28 * t); s = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.sin(np.pi * t / larga) ** .7; i = int(ini * SR); o[i:i + len(t)] += s
    n = int(.16 * SR); o[n:] += .25 * o[:-n]; return o
efecto('trino_1', trino(), .45, .2)
def viento(n=30):
    N = n * SR; r = np.random.default_rng(23); q = np.fft.rfftfreq(N, 1 / SR); t = np.arange(N) / N * 2 * np.pi; o = np.zeros(N)
    for lo, hi, g, k in ((70, 420, 1, 2), (260, 1300, .5, 3), (900, 3600, .16, 5)):
        X = np.fft.rfft(r.normal(size=N)); X[(q < lo) | (q > hi)] = 0; b = np.fft.irfft(X, N); o += g * b / b.std() * (.65 + .35 * np.sin(k * t + k))
    return o
guardar('viento', nivel(viento(), .05), 2, 32000)
# Vidrio que se toca y la luz que vuelve: parciales de cristal sin fundamental fuerte
def vidrio(f=1480.0, dura=1.6):
    t = np.arange(int(dura * SR)) / SR; return sum(g * np.sin(2 * np.pi * f * k * t) * np.exp(-t * c) for k, g, c in ((1, 1, 4.5), (2.32, .55, 7), (4.25, .3, 11), (6.6, .16, 18))) * np.minimum(t / .002, 1)
efecto('vidrio_1', vidrio(), .5, .3)
def luz():
    o = np.zeros(int(4.2 * SR)); r = np.random.default_rng(31)
    for i, f in enumerate((293.7, 440.0, 587.3, 740.0, 880.0, 1174.7)):
        t = np.arange(int(3.2 * SR)) / SR; ini = int(i * .13 * SR); o[ini:ini + len(t)] += np.sin(2 * np.pi * f * t + r.random() * 6) * np.minimum(t / .25, 1) * np.exp(-t * 1.1) * (1 + .15 * np.sin(2 * np.pi * 4.3 * t)) / (1 + .25 * i)
        if i > 1: v = vidrio(f * 2, 1.4); o[ini:ini + len(v)] += .12 * v
    n = int(.31 * SR); o[n:] += .3 * o[:-n]; return o
efecto('luz_1', luz(), .7, .8)
