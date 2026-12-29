"""Reparte los dos paquetes del juego (uno por formato de textura) en una parte común y dos propias, y escribe la página.
uso: python repartir_pck.py <s.pck> <e.pck> <plantilla.html> <carpeta de salida>
El navegador une cabecera (va en la página) + común + propia y obtiene un PCK normal, con los archivos en otro orden."""
import base64, glob, gzip, hashlib, os, struct, sys
S, E, PLANTILLA, SALIDA = sys.argv[1:5]
TROZO = 24 << 20

def leer(ruta):
    d = open(ruta, 'rb').read(); base, indice = struct.unpack('<QQ', d[24:40])
    assert d[:4] == b'GDPC' and struct.unpack('<I', d[4:8])[0] == 3 and struct.unpack('<I', d[20:24])[0] == 2, 'formato de PCK desconocido'
    n = struct.unpack('<I', d[indice:indice + 4])[0]; p = indice + 4; archivos = {}
    for _ in range(n):
        l = struct.unpack('<I', d[p:p + 4])[0]; nombre = d[p + 4:p + 4 + l]; o, t = struct.unpack('<QQ', d[p + 4 + l:p + 20 + l])
        archivos[nombre] = (d[base + o:base + o + t], d[p + 20 + l:p + 40 + l]); p += 40 + l
    assert p == len(d)
    return d[:base], archivos

def guardar(nombre, datos):
    z = gzip.compress(datos, 6, mtime=0); lista = []
    for i in range(0, len(z), TROZO):
        f = f'{nombre}{i // TROZO}.bin'; open(os.path.join(SALIDA, f), 'wb').write(z[i:i + TROZO]); lista.append(f)
    return lista, len(z)

def poner(bloque, sitios, inicio, nombre, archivo):
    bloque += bytes(-(inicio + len(bloque)) % 32)
    sitios[nombre] = inicio + len(bloque); bloque += archivo[0]

for f in glob.glob(os.path.join(SALIDA, 'juego_*.bin')): os.remove(f)
lotes = {'S': leer(S), 'E': leer(E)}
comunes = sorted(k for k, v in lotes['S'][1].items() if lotes['E'][1].get(k) == v)
bloque, sitios = bytearray(), {}
for k in comunes: poner(bloque, sitios, 0, k, lotes['S'][1][k])
partes, total = guardar('juego_c', bytes(bloque)); motor = os.path.getsize(os.path.join(SALIDA, 'motor.bin'))
pagina = open(PLANTILLA, encoding='utf-8').read()
for letra, (cabeza, archivos) in lotes.items():
    propio, donde = bytearray(), dict(sitios)
    for k in sorted(set(archivos) - set(comunes)): poner(propio, donde, len(bloque), k, archivos[k])
    propio += bytes(-(len(bloque) + len(propio)) % 32); indice = len(cabeza) + len(bloque) + len(propio)
    propio += struct.pack('<I', len(archivos))
    for k in sorted(archivos): propio += struct.pack('<I', len(k)) + k + struct.pack('<QQ', donde[k], len(archivos[k][0])) + archivos[k][1]
    cabeza = cabeza[:32] + struct.pack('<Q', indice) + cabeza[40:]
    suyas, peso = guardar('juego_' + letra.lower(), bytes(propio))
    # Se vuelve a leer lo escrito: tiene que contener lo mismo que el paquete de partida
    prueba = os.path.join(SALIDA, 'prueba.tmp'); une = lambda l: gzip.decompress(b''.join(open(os.path.join(SALIDA, f), 'rb').read() for f in l))
    open(prueba, 'wb').write(cabeza + une(partes) + une(suyas)); assert leer(prueba)[1] == archivos; os.remove(prueba)
    pagina = pagina.replace(f'__{letra}__', f"{{ cabeza: '{base64.b64encode(cabeza).decode()}', partes: {[partes, suyas]}, total: {total + peso + motor} }}")
open(os.path.join(SALIDA, 'index.html'), 'w', encoding='utf-8').write(pagina)
