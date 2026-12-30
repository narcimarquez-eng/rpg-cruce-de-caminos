class_name PlanoValle
## Qué hay en el Valle Quieto y dónde. Solo datos: lo colocan Aldea y ValleQuieto. Al sur el arco; al oeste, pasado el tajo, la poza; al este el bosque quemado y la aldea parada; al norte la torre.

const CASAS := [
	["cabana", -10.5, 47.0, 118, [[0, -0.6, 4.2, 3.2, 5.0]]],
	["casa_paja", 48, 72, 150, []],
	["casa_piedra", 60, 77, 176, []],
	["casa_entramado", 73, 71, -140, []],
	["casa_paja", 71, 54, -50, []],
	["casa_buhardilla", 55, 50, 8, []],
]
const PIEZAS := [
	["olla", -7.6, 40.4, 20, [[0, 0, 0.8, 0.8, 1.6]]],
	["lena", -13.4, 41.2, 100, [[0, 0, 1.2, 0.4, 1.2]]],
	["barril", -7.4, 50.6, 0, [[0, 0, 0.4, 0.4, 0.9]]],
	["caja", -6.4, 50.2, 30, [[0, 0, 0.45, 0.4, 0.6]]],
	["farol", -4.0, 45.0, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["poste", 7.2, 22.6, 0, [[0, 0, 0.15, 0.15, 2.5]]],
	["poste", 5.6, 60.0, 0, [[0, 0, 0.15, 0.15, 2.5]], [["La aldea", 2.35, 96], ["El ermitaño", 2.0, 350], ["El arco", 1.65, 182]]],
	["pozo", 60.5, 62.5, 20, [[0, 0, 1.0, 1.0, 1.1]]],
	["carro", 67, 64, 60, [[0, 0, 0.9, 1.4, 1.2]]],
	["barril", 50.6, 66.6, 0, [[0, 0, 0.4, 0.4, 0.9]]],
	["lena", 65.4, 74.6, 80, [[0, 0, 0.4, 1.2, 1.2]]],
	["caja", 54, 56.6, 20, [[0, 0, 0.45, 0.4, 0.6]]],
	["farol", 38, 64, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 7.0, 82, 0, [[0, 0, 0.4, 0.4, 2.0]]],
]
const CERCAS := [["cerca", [[-14, 37], [-9, 35.6], [-4, 36.2]]], ["tapia", [[13.0, -74.5], [14.6, -82.0], [12.6, -90.0]]], ["tapia", [[-9.4, -75.5], [-11.0, -83.0], [-9.0, -90.6]]], ["cerca", [[42, 58], [46, 50], [48, 46]]], ["cerca", [[80, 74], [82, 64], [79, 56]]]]
const RUMBOS := [["La torre", 2.35, 350], ["La cascada", 2.0, 262], ["El bosque", 1.65, 98]]

# --- Lo que pone ValleQuieto ---
const ARCO := Vector2(2, 104)
const POZA := Vector2(-76, -4)
const RADIO := 18.4                            ## el del agua parada, que aguanta el peso
const SALTO := Vector2(-76, -21.4)             ## donde cae la cascada
const TORRE := Vector2(2, -94.5)
## Sitio y giro de los tres Sellos: el de la cascada, el del bosque y el de la torre
const SELLOS := [[Vector2(-59.8, 10.6), 0.7], [Vector2(38.6, 16.2), -2.5], [Vector2(2, -86.6), 0.0]]
## x, z, hacia dónde corre el agua al abrirla
const COMPUERTAS := [[19.3, 4.9, 1.0], [34.7, -5.2, -1.0], [47.3, 0.9, 1.0]]
## Piedras de la poza, en el orden en que hay que tocarlas
const PIEDRAS := [Vector2(-69.5, 8.2), Vector2(-84.5, 3.0), Vector2(-68.5, -6.5), Vector2(-81.0, -14.0)]
## Losas de la plaza: sitio, dibujo y quién nació allí
const LOSAS := [[Vector2(-1.8, -75.6), "ola", "zuri"], [Vector2(5.8, -75.6), "hoja", "aelis"], [Vector2(-1.8, -82.4), "vidriera", "lyra"], [Vector2(5.8, -82.4), "muralla", "darian"]]
const QUEMADO := Rect2(11, -23, 48, 48)        ## el bosque que arde
const PUENTE := Vector2(-28.2, 17)             ## donde arranca, en la orilla de este lado; va hacia el oeste
const LARGO := 10.8
const RUEDA := Vector2(-25.2, 13.4)            ## la de la hora
## Los faroles del camino de la torre, y de dónde salen las sombras
const FAROLES := [Vector2(10.6, -33), Vector2(3.4, -47), Vector2(-5.6, -61)]
const SOMBRAS := [Vector2(-10, -28), Vector2(24, -40), Vector2(-16, -52), Vector2(12, -62)]
const CLARO := Vector2(35, 12.5)
