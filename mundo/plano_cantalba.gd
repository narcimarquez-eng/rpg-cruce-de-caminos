class_name PlanoCantalba
## Qué hay en Cantalba y dónde. Solo datos: lo colocan Aldea y ArbolMadre. El pueblo, en el centro; el Árbol Madre y su hondonada, al oeste.
## Al norte, la espesura y el corro de los músicos; al sudeste, el árbol de la urraca; al sur, la charca; al oeste, las jaulas colgadas.

## Aquí todo se techa con paja.
const CAMBIOS := {"cTeja0": "cTeja2", "cTeja1": "cTeja2"}
# modelo, x, z, giro en grados (0 = fachada al sur), cajas de choque propias [x, z, medio ancho, medio fondo, alto]
const CASAS := [
	["casa_paja", 41, -3, -28, []],
	["casa_en_ele", 45, 24, -140, []],
	["casa_paja", 31, 29, 176, []],
	["casa_entramado", 31.5, -5.5, -6, []],
	["cabana", 7.5, 21, 125, [[0, -0.6, 4.2, 3.2, 5.0]]],               # la de Aelis e Ivo, donde empieza el bosque
	# el arrabal, camino del cruce
	["casa_paja", 74, 1, 8, []],
	["casa_entramado", 80, 25, 172, []],
	["casa_paja", 93, 22, -160, []],
	["casa_en_ele", 91, -3, 20, []],
	["cabana", 34, 47, -100, [[0, -0.6, 4.2, 3.2, 5.0]]],
	["corro", 58, -62, 180, [[-1.75, -6.3, 0.45, 0.45, 3.0], [1.75, -6.3, 0.45, 0.45, 3.0]]],
	["nido", 65, 64, 0, [[0, 0, 0.7, 0.7, 3.0]]],
]
const PIEZAS := [
	["pajarera", 21, 2.4, 12, [[0, 0, 2.3, 2.3, 4.0]]],
	["pozo", 33.5, 17.5, 10, [[0, 0, 1.0, 1.0, 1.1]]],
	["carro", 41.0, 8.4, 70, [[0, 0, 0.9, 1.4, 1.2]]],
	["lena", 12.6, 25.0, 125, [[0, 0, 1.2, 0.4, 1.2]]],
	["abrevadero", 26.4, 21.4, 20, [[0, 0, 1.1, 0.45, 0.8]]],
	["barril", 36.2, 1.6, 0, [[0, 0, 0.4, 0.4, 0.9]]],
	["caja", 37.0, 2.2, 30, [[0, 0, 0.45, 0.4, 0.6]]],
	["farol", 24.6, 15.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 47.0, 9.2, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 12.4, 12.2, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["poste", 20.6, 13.6, 0, [[0, 0, 0.15, 0.15, 2.5]]],
	["jaula", 27.6, 1.4, 60, [[0, 0, 0.12, 0.12, 2.5]]],
	["jaula", 35.6, 22.4, 200, [[0, 0, 0.12, 0.12, 2.5]]],
	["jaula", 12.8, 16.8, -30, [[0, 0, 0.12, 0.12, 2.5]]],
	["jaula", 40.2, 18.6, 150, [[0, 0, 0.12, 0.12, 2.5]]],
	["jaula", 50.2, 7.6, 20, [[0, 0, 0.12, 0.12, 2.5]]],
	["pozo", 83, 14.5, 30, [[0, 0, 1.0, 1.0, 1.1]]],
	["carro", 98, 11, 60, [[0, 0, 0.9, 1.4, 1.2]]],
	["lena", 87.4, 21.6, -160, [[0, 0, 1.2, 0.4, 1.2]]],
	["abrevadero", 78, 7.0, 100, [[0, 0, 1.1, 0.45, 0.8]]],
	["farol", 70, 14.4, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 88, 9.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 106, 11.4, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 53.6, -8, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 52.0, 29, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", -42, 16.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["poste", 49.0, 15.4, 0, [[0, 0, 0.15, 0.15, 2.5]], [["El corro de los músicos", 2.35, 8], ["El árbol de la urraca", 2.0, 176], ["La plaza", 1.65, 268]]],
	["poste", 20.4, 28.4, 0, [[0, 0, 0.15, 0.15, 2.5]], [["La charca", 2.35, 165], ["La plaza", 2.0, 30]]],
	["jaula", 76.6, 16.4, 40, [[0, 0, 0.12, 0.12, 2.5]]],
	["jaula", 87.0, 4.6, 200, [[0, 0, 0.12, 0.12, 2.5]]],
	["tocon", 60.4, 62.4, 0, [[0, 0, 0.5, 0.5, 0.7]]],
	["tocon", 69.6, 60.8, 70, [[0, 0, 0.5, 0.5, 0.7]]],
	["tocon", 52.6, -57.6, 20, [[0, 0, 0.5, 0.5, 0.7]]],
	["tocon", 63.8, -57.0, 130, [[0, 0, 0.5, 0.5, 0.7]]],
]
const CERCAS := [
	["cerca", [[51, 18], [57, 17]]],
	["cerca", [[35, 33], [39, 35], [44, 33]]],
	["cerca", [[52, 4], [47.5, -4], [47, -10]]],
	["cerca", [[12, 1.8], [15, -5], [21, -8]]],
	["cerca", [[66, 18], [73, 20], [74, 28]]],
	["cerca", [[80, -4], [84, -8], [97, -9], [99, 0]]],
	["cerca", [[99, 18], [101, 26], [92, 30]]],
]
const RUMBOS := [["El cruce", 2.35, 92], ["Árbol Madre", 2.0, 235], ["Senda vieja", 1.65, 170]]

# --- Lo que pone ArbolMadre ---
const HONDO := Vector2(-17, -24)               ## centro de la hondonada
const RAICES := [Vector2(-7.6, -10.6), 0.62]   ## la puerta de raíces y su giro
## Campanas: sitio, giro, tamaño, color con el que responden
const CAMPANAS := [
	[Vector2(-7.4, 1.6), 1.2, 1.12, Color(1.0, 0.72, 0.30)],
	[Vector2(-0.2, -7.6), 0.35, 0.88, Color(0.35, 0.95, 0.75)],
	[Vector2(5.6, -4.8), -0.15, 0.66, Color(0.70, 0.62, 1.0)],
]
