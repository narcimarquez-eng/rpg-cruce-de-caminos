class_name PlanoValle
## Qué hay en el Valle Quieto y dónde. Solo datos: lo colocan Aldea y ValleQuieto. Al sur el arco; al oeste la poza; al este el bosque quemado; al norte la torre.

const CASAS := [["cabana", -10.5, 47.0, 118, [[0, -0.6, 4.2, 3.2, 5.0]]]]
const PIEZAS := [
	["olla", -7.6, 40.4, 20, [[0, 0, 0.8, 0.8, 1.6]]],
	["lena", -13.4, 41.2, 100, [[0, 0, 1.2, 0.4, 1.2]]],
	["barril", -7.4, 50.6, 0, [[0, 0, 0.4, 0.4, 0.9]]],
	["caja", -6.4, 50.2, 30, [[0, 0, 0.45, 0.4, 0.6]]],
	["farol", -4.0, 45.0, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["poste", 7.2, 22.6, 0, [[0, 0, 0.15, 0.15, 2.5]]],
]
const CERCAS := [["cerca", [[-14, 37], [-9, 35.6], [-4, 36.2]]], ["tapia", [[13.0, -28.5], [14.6, -36.0], [12.6, -44.0]]], ["tapia", [[-9.4, -29.5], [-11.0, -37.0], [-9.0, -44.6]]]]
const RUMBOS := [["La torre", 2.35, 350], ["La cascada", 2.0, 262], ["El bosque", 1.65, 98]]

# --- Lo que pone ValleQuieto ---
const ARCO := Vector2(1, 45)
const POZA := Vector2(-36, -4)
const RADIO := 18.4                            ## el del agua parada, que aguanta el peso
const SALTO := Vector2(-36, -21.4)             ## donde cae la cascada
const TORRE := Vector2(2, -48.5)
## Sitio y giro de los tres Sellos: el de la cascada, el del bosque y el de la torre
const SELLOS := [[Vector2(-19.8, 10.6), 0.7], [Vector2(38.6, 16.2), -2.5], [Vector2(2, -40.6), 0.0]]
## x, z, hacia dónde corre el agua al abrirla
const COMPUERTAS := [[19.3, 4.9, 1.0], [34.7, -5.2, -1.0], [47.3, 0.9, 1.0]]
## Piedras de la poza, en el orden en que hay que tocarlas
const PIEDRAS := [Vector2(-29.5, 8.2), Vector2(-44.5, 3.0), Vector2(-28.5, -6.5), Vector2(-41.0, -14.0)]
## Losas de la plaza: sitio, dibujo y quién nació allí
const LOSAS := [[Vector2(-1.8, -29.6), "ola", "zuri"], [Vector2(5.8, -29.6), "hoja", "aelis"], [Vector2(-1.8, -36.4), "vidriera", "lyra"], [Vector2(5.8, -36.4), "muralla", "darian"]]
const QUEMADO := Rect2(11, -23, 48, 48)        ## el bosque que arde
const CLARO := Vector2(35, 12.5)
