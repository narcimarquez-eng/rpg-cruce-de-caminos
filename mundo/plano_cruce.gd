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
	# las afueras: la granja de Casilda, el molino y la casa del camino del sur
	["casa_paja", 30.5, 9.5, 82, []],
	["casa_piedra", 29, 77, -78, []],
	["molino", 48, 58, -40, [[0, 0, 2.4, 2.4, 6.0], [0, 0, 1.6, 2.9, 6.0], [0, 0, 2.9, 1.6, 6.0]]],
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
	["poste", 37.2, -12.2, 0, [[0, 0, 0.15, 0.15, 2.5]], [["Granja de Casilda", 2.35, 165], ["Altaguarda", 2.0, 95], ["Al cruce", 1.65, 262]]],
	["poste", 21.6, 57.4, 0, [[0, 0, 0.15, 0.15, 2.5]], [["El molino", 2.35, 78], ["Calallave", 2.0, 172], ["Al cruce", 1.65, 330]]],
	# la granja
	["almiar", 33.5, 18.5, 20, [[0, 0, 1.3, 1.3, 2.4]]],
	["almiar", 37.0, 20.5, 140, [[0, 0, 1.3, 1.3, 2.4]]],
	["espantapajaros", 57.5, 7.5, 60, [[0, 0, 0.2, 0.2, 2.0]]],
	["carro", 34.6, 1.2, 65, [[0, 0, 0.9, 1.4, 1.2]]],
	["abrevadero", 47.4, 3.0, 90, [[0, 0, 0.45, 1.1, 0.8]]],
	["lena", 32.4, 3.4, 172, [[0, 0, 1.2, 0.4, 1.2]]],
	["farol", 43.2, 12.4, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["barril", 45.6, 55.6, 0, [[0, 0, 0.4, 0.4, 0.9]]],
	["caja", 45.0, 56.6, 30, [[0, 0, 0.45, 0.4, 0.6]]],
	["farol", 23.0, 73.0, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	# donde acampa Drogath
	["tienda", -48.0, -85.0, 78, [[0, 0, 1.6, 1.6, 2.0]]],
	["tienda", -33.0, -91.0, -28, [[0, 0, 1.6, 1.6, 2.0]]],
	["mesa_mapa", -31.6, -83.6, -60, [[0, 0, 0.8, 0.8, 0.9]]],
	["hoguera", -45.0, -77.4, 0, [[0, 0, 1.1, 1.1, 1.5]]],
	["caja", -29.6, -86.6, 20, [[0, 0, 0.45, 0.4, 0.6]]],
	["barril", -29.0, -85.4, 0, [[0, 0, 0.4, 0.4, 0.9]]],
]
# Cercas: modelo y recorrido. Se reparten en tramos de unos 4 m que siguen la cuesta.
const CERCAS := [
	["cerca", [[49.5, -19.5], [54, -23], [54.5, -31], [50.5, -32.5]]],
	["cerca", [[13.5, -20], [14.5, -29], [19, -30]]],
	["cerca", [[13.5, -20], [18, -16.5]]],
	["tapia", [[30, -20.5], [27, -18.2]]],
	["tapia", [[37.2, -20.5], [41, -20.8], [44, -19.4]]],
	["cerca", [[5.5, -9.5], [7, -12.0], [15, -13.0], [23, -14]]],
	# el redil, con la entrada al sur
	["cerca", [[REDIL.x - 1.25, REDIL.y], [45, 10], [45, 1], [54, 1], [54, 10], [REDIL.x + 1.25, REDIL.y]]],
	["tapia", [[36, 24], [44, 21.5]]],
	["cerca", [[81, -44], [91, -37]]],          # la subida vieja a la fortaleza, cortada
	["cerca", [[-5.5, -10], [-8.5, -4.5], [-14, -1.5]]],
]
const REDIL := Vector2(51, 10)               ## el hueco de la cerca
const PRADO := Vector2(68, 28)
const OVEJAS := [Vector2(62, 21), Vector2(76, 22), Vector2(76, 32), Vector2(66, 38), Vector2(56, 30)]
const MOLINO := Vector3(48, 58, -40)         ## y su giro
const CARRETA := [Vector2(18.6, 63), Vector2(19, 56), Vector2(14.6, 46.2), Vector2(10, 38), Vector2(10.4, 29.6), Vector2(11, 22), Vector2(7.2, 15.6), Vector2(3, 10), Vector2(1.2, 4.9), Vector2(2.6, -0.8),
	Vector2(9, -5), Vector2(14.2, -5.8), Vector2(20, -7), Vector2(26.6, -11), Vector2(34, -15), Vector2(38.2, -15.3), Vector2(41.2, -13.0)]
const TOTEMS := [Vector2(-73, -14), Vector2(-68, 56), Vector2(-94, 27)]
const TRONCOS := Vector2(-36.2, -63.2)       ## la pila; ruedan hacia HACIA y cruzan el camino
const HACIA := Vector2(0.85, -0.53)
const CUERDA := Vector2(-29.0, -59.4)
const GARITA := Vector3(-25.2, -40.0, 88)
const ALDRIC := Vector2(-22.2, -38.6)
const GUARDIA := [Vector2(-38, -80), Vector2(-30.2, -66.9), Vector2(-23, -56), Vector2(-21.8, -45.4), Vector2(-21, -36), Vector2(-15.6, -28.6), Vector2(-10, -22), Vector2(-7.6, -13)]
const RUMBOS := [["Aldea", 2.35, 72], ["Camino real", 2.0, 165], ["Las lomas", 1.65, 262], ["Bosque", 1.3, 340]]
