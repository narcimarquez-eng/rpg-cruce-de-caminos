class_name PlanoCantalba
## Qué hay en Cantalba y dónde. Solo datos: lo colocan Aldea y ArbolMadre. El pueblo al este; el Árbol Madre y su hondonada, al oeste.

## Aquí todo se techa con paja.
const CAMBIOS := {"cTeja0": "cTeja2", "cTeja1": "cTeja2"}
# modelo, x, z, giro en grados (0 = fachada al sur), cajas de choque propias [x, z, medio ancho, medio fondo, alto]
const CASAS := [
	["casa_paja", 41, -3, -28, []],
	["casa_en_ele", 45, 24, -140, []],
	["casa_paja", 31, 29, 176, []],
	["casa_entramado", 31.5, -5.5, -6, []],
	["cabana", 7.5, 21, 125, [[0, -0.6, 4.2, 3.2, 5.0]]],               # la de Aelis e Ivo, donde empieza el bosque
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
]
const CERCAS := [
	["cerca", [[51, 18], [57, 17]]],
	["cerca", [[36, 33], [42, 35], [50, 32]]],
	["cerca", [[52, 4], [47.5, -4], [47, -10]]],
	["cerca", [[12, 1.8], [15, -5], [21, -8]]],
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
