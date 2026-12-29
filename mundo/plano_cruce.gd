class_name PlanoCruce
## Qué hay en el cruce y dónde. Solo datos: lo coloca Aldea.

# modelo, x, z, giro en grados (0 = fachada al sur), cajas de choque propias [x, z, medio ancho, medio fondo, alto]
const CASAS := [
	["taberna", 33, -48.5, 0, [[0, 0, 4.15, 4.95, 9.0]]],
	["casa_entramado", 46.5, -39, -90, []],
	["casa_buhardilla", 20.5, -36, 90, []],
	["casa_en_ele", 22.5, -23.5, 130, []],
	["casa_paja", 45.5, -25, -122, []],
	["casa_piedra", 20, -49, 42, []],
	["cabana", 0, -36.5, -28, [[0, -0.6, 4.2, 3.2, 5.0]]],
]
# Referencia en el horizonte: queda fuera de la zona jugable, sin choque ni sombra propia
const LEJOS := [["fortaleza", 100, -140, -20, []]]
const PIEZAS := [
	["pozo", 33, -35.5, 20, [[0, 0, 1.0, 1.0, 1.1]]],
	["carro", 27.3, -42.0, 150, [[0, 0, 0.9, 1.4, 1.2]]],
	["abrevadero", 39.2, -31.0, -35, [[0, 0, 1.1, 0.45, 0.8]]],
	["lena", 6.6, -34.0, -28, [[0, 0, 1.2, 0.4, 1.2]]],
	["barril", 37.6, -43.0, 0, [[0, 0, 0.4, 0.4, 0.9]]],
	["barril", 38.4, -42.7, 70, [[0, 0, 0.4, 0.4, 0.9]]],
	["barril", 37.9, -42.2, 200, []],
	["caja", 28.7, -43.4, 12, []],
	["caja", 28.9, -42.9, 80, []],
	["farol", 29.9, -23.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 38.6, -37.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", -4.6, -30.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["poste", -2.3, -2.6, 0, [[0, 0, 0.15, 0.15, 2.5]]],
]
# Cercas: modelo y recorrido. Se reparten en tramos de unos 4 m que siguen la cuesta.
const CERCAS := [
	["cerca", [[49.5, -19.5], [54, -23], [54.5, -31], [50.5, -32.5]]],
	["cerca", [[13.5, -20], [14.5, -29], [19, -30]]],
	["cerca", [[13.5, -20], [18, -16.5]]],
	["tapia", [[30, -20.5], [27, -18.2]]],
	["tapia", [[37.2, -20.5], [41, -20.8], [44, -19.4]]],
	["cerca", [[7, -5.0], [7, -10.5], [15, -12.5], [23, -14]]],
	["cerca", [[-5.5, -10], [-8.5, -4.5], [-14, -1.5]]],
]
const RUMBOS := [["Aldea", 2.35, 72], ["Camino real", 2.0, 165], ["Las lomas", 1.65, 262], ["Bosque", 1.3, 340]]
