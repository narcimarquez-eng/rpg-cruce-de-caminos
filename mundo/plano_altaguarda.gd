class_name PlanoAltaguarda
## Qué hay en Altaguarda y dónde. Solo datos: lo colocan Aldea y Guarda. El pueblo, abajo al sur; la fortaleza, arriba.

# modelo, x, z, giro en grados (0 = fachada al sur), cajas de choque propias [x, z, medio ancho, medio fondo, alto]
const CASAS := [
	["casa_piedra", -13, 53, 132, []],
	["casa_buhardilla", 15, 51, -122, []],
	["casa_en_ele", -13.5, 28.5, 45, []],
	["casa_piedra", 31, 40, -98, []],
	["casa_buhardilla", -28, 51, 152, []],
	["casa_entramado", 4, 27.5, 8, []],
	["casa_paja", -43, 33, 75, []],               # la de los Vharek, en las afueras
]
const PIEZAS := [
	["pozo", -4.6, 44.5, 10, [[0, 0, 1.0, 1.0, 1.1]]],
	["carro", 17.2, 42.6, 100, [[0, 0, 0.9, 1.4, 1.2]]],
	["abrevadero", -7.5, 37.0, 60, [[0, 0, 1.1, 0.45, 0.8]]],
	["lena", -38.2, 29.2, 75, [[0, 0, 1.2, 0.4, 1.2]]],
	["lena", 24.6, 44.5, -98, [[0, 0, 1.2, 0.4, 1.2]]],
	["barril", -20.6, 0.5, 0, [[0, 0, 0.4, 0.4, 0.9]]],
	["barril", -20.2, -0.4, 60, [[0, 0, 0.4, 0.4, 0.9]]],
	["caja", 17.5, -4.2, 20, [[0, 0, 0.45, 0.4, 0.6]]],
	["farol", 4.4, 38.4, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", -4.2, 50.4, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", -36.6, 38.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["poste", 3.6, 43.0, 0, [[0, 0, 0.15, 0.15, 2.5]]],
	["brasero", -5.6, 8.4, 0, [[0, 0, 0.4, 0.4, 1.2]]],
	["brasero", 5.6, 8.4, 40, [[0, 0, 0.4, 0.4, 1.2]]],
	["brasero", -8, -30, 0, [[0, 0, 0.4, 0.4, 1.2]]],
	["brasero", 12, -34, 80, [[0, 0, 0.4, 0.4, 1.2]]],
]
const CERCAS := [
	["tapia", [[20.5, 31.5], [21.5, 23], [17, 16.8], [9, 14]]],
	["tapia", [[-8, 47], [-9.5, 43.5]]],
	["cerca", [[-48, 41], [-41, 43.5], [-33, 42]]],
	["cerca", [[7.5, 55], [8, 60]]],
]
const RUMBOS := [["La Guarda", 2.35, 30], ["El cruce", 2.0, 176], ["Los Vharek", 1.65, 266]]

# --- Lo que pone Guarda ---
const FORTALEZA := [0.0, -22.0, 0.72]          ## x, z, escala
const PORTON := [3.4, 1.55]                    ## medio ancho y z del vano
