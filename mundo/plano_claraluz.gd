class_name PlanoClaraluz
## Qué hay en Claraluz y dónde. Solo datos: lo colocan Aldea y Lago. El pueblo, en el centro; en el lago, la isla con la ermita del rosetón y el islote del fanal.
## Al noreste, la tintorería; al sur, la laguna de los nenúfares; al este, el arrabal, camino del cruce.

## Aquí las casas de entramado llevan teja.
const CAMBIOS := {"cTeja0": "teja", "cTeja1": "teja"}
# modelo, x, z, giro en grados (0 = fachada al sur), cajas de choque propias [x, z, medio ancho, medio fondo, alto]
const CASAS := [
	["casa_entramado", 42, -4, -22, []],
	["casa_buhardilla", 22.5, 1.0, 14, []],
	["casa_en_ele", 46, 24, -145, []],
	["casa_piedra", 30, 28, 178, []],
	["casa_entramado", 14.5, 27, 164, []],
	# el arrabal
	["casa_piedra", 75, -2, 6, []],
	["casa_entramado", 82, 24, 176, []],
	["casa_buhardilla", 94, 21, -164, []],
	["casa_en_ele", 93, -6, 14, []],
	["cobertizo", 78, -41, 0, [[-3.8, 2.1, 0.2, 0.2, 3.0], [0, 2.1, 0.2, 0.2, 3.0], [3.8, 2.1, 0.2, 0.2, 3.0], [0, -1.8, 3.9, 0.45, 2.4]]],
	["fanal", -47, -68, 20, [[0, 0, 1.35, 1.35, 5.0]]],
]
const PIEZAS := [
	["horno", 32.0, 2.6, 0, [[0, 0, 1.9, 1.9, 3.0]]],
	["botellas", 36.2, 3.4, -18, [[0, 0, 1.2, 0.3, 1.8]]],
	["lena", 32.2, -0.6, 4, [[0, 0, 1.2, 0.4, 1.2]]],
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
	["cana_vidrio", 36.6, 7.2, 0, [[0, 0, 1.0, 0.45, 1.2]]],
	["telas", 85.5, -34, 78, [[-3.3, 0, 0.12, 0.12, 2.5], [0, 0, 0.12, 0.12, 2.5], [3.3, 0, 0.12, 0.12, 2.5]]],
	["telas", 66.5, -39, -62, [[-3.3, 0, 0.12, 0.12, 2.5], [0, 0, 0.12, 0.12, 2.5], [3.3, 0, 0.12, 0.12, 2.5]]],
	["pozo", 68.5, -30, 0, [[0, 0, 1.0, 1.0, 1.1]]],
	["barril", 83.4, -39.4, 20, [[0, 0, 0.4, 0.4, 0.9]]],
	["barril", 84.2, -40.0, 70, [[0, 0, 0.4, 0.4, 0.9]]],
	["lena", 72.0, -41.6, 90, [[0, 0, 0.4, 1.2, 1.2]]],
	["farol", 71.0, -27, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 65.6, -5, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 88, 13, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 104, 3, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 40.4, 32, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 40.4, 47, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 35.0, -17.8, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["secadero", 34.6, -23.4, 60, [[0, 0, 1.8, 0.3, 1.8]]],
	["caja", 32.4, -22.6, 25, [[0, 0, 0.45, 0.4, 0.6]]],
	["carro", 100, 12.5, 70, [[0, 0, 0.9, 1.4, 1.2]]],
	["pozo", 86, 3.2, 40, [[0, 0, 1.0, 1.0, 1.1]]],
	["poste", 34.4, 15.6, 0, [[0, 0, 0.15, 0.15, 2.5]], [["La laguna", 2.35, 172], ["El embarcadero", 2.0, 10], ["La ermita", 1.65, 262]]],
	["poste", 60.0, 5.6, 0, [[0, 0, 0.15, 0.15, 2.5]], [["La tintorería", 2.35, 22], ["La plaza", 2.0, 268], ["El cruce", 1.65, 92]]],
]
const CERCAS := [
	["cerca", [[6, 24], [2, 29], [8, 33]]],
	["cerca", [[52, 17], [57, 15]]],
	["tapia", [[42, 34], [48, 33]]],
	["cerca", [[68, 16], [74, 18], [75, 27]]],
	["cerca", [[80, -8], [86, -12], [98, -13], [100, -4]]],
	["cerca", [[88, -29], [91, -37], [86, -46]]],
]
const RUMBOS := [["El cruce", 2.35, 84], ["La ermita", 2.0, 262], ["Los juncos", 1.65, 235]]

# --- Lo que pone Lago ---
const PASARELA := [-8.0, 10.5, 5]              ## x, z de la orilla y cuántos tramos de 4 m hacia el norte
const EMBARCADERO := [30.6, -20.0, 3]          ## x, z de la orilla y cuántos tramos de 4 m hacia el oeste
const BARCA := Vector2(15.6, -20.0)            ## donde amarra
const ISLOTE := Vector2(-46, -66)
const BOYAS := [Vector2(8, -38), Vector2(-4, -54), Vector2(-20, -50), Vector2(-32, -64)]
const LAGUNA := Vector2(38, 71)                ## y el islote de en medio
## El paso de hojas, de la orilla del norte al islote.
const HOJAS := [Vector2(38.0, 54.0), Vector2(40.6, 56.0), Vector2(38.6, 58.7), Vector2(35.6, 60.3), Vector2(36.6, 63.5), Vector2(39.6, 64.9)]
const TRAMO := 2                               ## el que está levantado
const NAVE := Vector2(-17, -21)                ## centro de la ermita
const FLOTAN := [[-12.0, 7.0, 30], [-30.5, 17.5, 110], [-47.0, 4.0, 70]]
const PASO := 3.2                              ## metros de cada casilla de la nave
## Espejos por casillas [columna, fila], de oeste a este y de sur a norte, y cómo están al llegar: 0 es «\», 1 es «/»
const ESPEJOS := [[2, 0, 0], [0, 1, 0], [0, 0, 0], [0, 4, 0], [4, 0, 0], [2, 4, 0]]
const COLUMNAS := [[1, 1], [3, 1], [1, 3], [3, 3]]
const ENTRA := 1                               ## fila por la que entra el rayo, desde el oeste
const VENTANAS := {0: "ambar", 2: "verde", 4: "azul"}
