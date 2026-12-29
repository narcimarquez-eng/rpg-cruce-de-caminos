class_name PlanoClaraluz
## Qué hay en Claraluz y dónde. Solo datos: lo colocan Aldea y Lago. El pueblo al este; en el lago, la isla con la ermita del rosetón.

## Aquí las casas de entramado llevan teja.
const CAMBIOS := {"cTeja0": "teja", "cTeja1": "teja"}
# modelo, x, z, giro en grados (0 = fachada al sur), cajas de choque propias [x, z, medio ancho, medio fondo, alto]
const CASAS := [
	["casa_entramado", 42, -4, -22, []],
	["casa_buhardilla", 22.5, 1.0, 14, []],
	["casa_en_ele", 46, 24, -145, []],
	["casa_piedra", 30, 28, 178, []],
	["casa_entramado", 14.5, 27, 164, []],
]
const PIEZAS := [
	["horno", 32.0, 2.6, 0, [[0, 0, 1.9, 1.9, 3.0]]],
	["botellas", 36.2, 3.4, -18, [[0, 0, 1.2, 0.3, 1.8]]],
	["lena", 28.4, 1.4, 20, [[0, 0, 1.2, 0.4, 1.2]]],
	["telas", 28.5, -10.5, 24, [[-3.3, 0, 0.12, 0.12, 2.5], [0, 0, 0.12, 0.12, 2.5], [3.3, 0, 0.12, 0.12, 2.5]]],
	["telas", 34.5, -14.5, 38, [[-3.3, 0, 0.12, 0.12, 2.5], [0, 0, 0.12, 0.12, 2.5], [3.3, 0, 0.12, 0.12, 2.5]]],
	["pozo", 38.5, 17.5, 0, [[0, 0, 1.0, 1.0, 1.1]]],
	["carro", 25.0, 19.6, 100, [[0, 0, 0.9, 1.4, 1.2]]],
	["barril", 33.0, -8.0, 0, [[0, 0, 0.4, 0.4, 0.9]]],
	["barril", 33.8, -8.7, 40, [[0, 0, 0.4, 0.4, 0.9]]],
	["caja", 10.2, 21.6, 15, [[0, 0, 0.45, 0.4, 0.6]]],
	["caja", 11.2, 22.1, 60, [[0, 0, 0.45, 0.4, 0.6]]],
	["farol", 24.6, 11.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 46.4, 8.8, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 5.4, 14.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", -5.4, 10.8, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["poste", 20.0, 17.6, 0, [[0, 0, 0.15, 0.15, 2.5]]],
	["secadero", -28.0, 23.2, 80, [[0, 0, 1.8, 0.3, 1.8]]],
]
const CERCAS := [
	["cerca", [[6, 24], [2, 29], [8, 33]]],
	["cerca", [[52, 17], [57, 15]]],
	["tapia", [[38, 34], [44, 33]]],
]
const RUMBOS := [["El cruce", 2.35, 84], ["La ermita", 2.0, 262], ["Los juncos", 1.65, 235]]

# --- Lo que pone Lago ---
const PASARELA := [-8.0, 10.5, 5]              ## x, z de la orilla y cuántos tramos de 4 m hacia el norte
const TRAMO := 2                               ## el que está levantado
const NAVE := Vector2(-17, -21)                ## centro de la ermita
const FLOTAN := [[-12.0, 7.0, 30], [-30.5, 17.5, 110], [14.5, -9.0, 200], [-47.0, 4.0, 70]]
const PASO := 3.2                              ## metros de cada casilla de la nave
## Espejos por casillas [columna, fila], de oeste a este y de sur a norte, y cómo están al llegar: 0 es «\», 1 es «/»
const ESPEJOS := [[2, 0, 0], [0, 1, 0], [0, 0, 0], [0, 4, 0], [4, 0, 0], [2, 4, 0]]
const COLUMNAS := [[1, 1], [3, 1], [1, 3], [3, 3]]
const ENTRA := 1                               ## fila por la que entra el rayo, desde el oeste
const VENTANAS := {0: "ambar", 2: "verde", 4: "azul"}
