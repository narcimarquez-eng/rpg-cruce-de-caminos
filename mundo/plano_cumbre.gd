class_name PlanoCumbre
## Qué hay en La Cumbre y dónde. Solo datos: lo colocan Aldea y Cumbre. Al sur la llegada y la calzada donde sopla el Coloso; en medio el almacén, con un balcón a cada lado y, detrás de cada balcón, una galería con ventanas; al norte, pasado el puente, el sitio donde duerme el Coloso.

const CASAS := []
const PIEZAS := [
	["brasero", -4.6, 103.4, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", 4.6, 103.4, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", -33.0, -20.0, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", 33.0, -20.0, 0, [[0, 0, 0.5, 0.5, 1.2]]],
	["brasero", -4.6, 41.4, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", 4.6, 41.4, 0, [[0, 0, 0.5, 0.5, 1.2]]],
	["brasero", -4.6, 2.8, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", 4.6, 2.8, 0, [[0, 0, 0.5, 0.5, 1.2]]],
	["brasero", -5.6, -12.6, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", 5.6, -12.6, 0, [[0, 0, 0.5, 0.5, 1.2]]],
	# Lo que se llevó de cada pueblo: a un lado la costa y el lago, al otro el bosque y la fortaleza
	["barca", -36.0, 10.0, 40, [[0, 0, 1.0, 2.0, 0.8]]], ["secadero", -33.0, 19.6, 200, [[0, 0, 1.8, 0.4, 2.0]]], ["barril", -28.6, 19.8, 0, [[0, 0, 0.4, 0.4, 0.9]]], ["espejo", -30.0, 7.6, 20, [[0, 0, 0.7, 0.5, 1.6]]], ["botellas", -26.4, 9.0, -30, [[0, 0, 0.8, 0.5, 1.0]]],
	["pajarera", 36.0, 10.0, 30, [[0, 0, 0.6, 0.6, 2.0]]], ["jaula", 33.0, 19.8, 0, [[0, 0, 0.5, 0.5, 1.4]]], ["jaula", 29.8, 20.2, 50, [[0, 0, 0.5, 0.5, 1.4]]], ["libro", 30.4, 7.8, 0, [[0, 0, 0.5, 0.4, 1.2]]], ["estela", 26.6, 8.8, 30, [[0, 0, 0.4, 0.3, 1.6]]],
	["campana", 8.4, 24.0, 20, [[0, 0, 0.8, 0.5, 2.0]]], ["lente", -8.4, 24.0, -20, [[0, 0, 0.6, 0.6, 1.4]]],
]
const CERCAS := []
const RUMBOS := []

# --- Lo que pone Cumbre ---
## Cada sala: centro, radio y altura. Las mismas que en herramientas/generar_cumbre.py.
const SALAS := {"entrada": [Vector2(0, 108), 8.0, 0.0], "abrigo": [Vector2(0, 47), 8.0, 0.0], "oeste": [Vector2(-33, -14), 8.0, 7.0], "este": [Vector2(33, -14), 8.0, 7.0], "almacen": [Vector2(0, 14), 15.0, 4.0], "costa": [Vector2(-31, 14), 8.0, 6.0], "monte": [Vector2(31, 14), 8.0, 6.0], "regazo": [Vector2(0, -30), 20.0, 8.0]}
const HUECOS := {
	"entrada": [[Vector2(0, 90), 3.4], [Vector2(0, 124), 2.6]], "abrigo": [[Vector2(0, 30), 3.4], [Vector2(0, 60), 3.4]], "oeste": [[Vector2(-32, 8), 2.9]], "este": [[Vector2(32, 8), 2.9]], "almacen": [[Vector2(0, 40), 3.4], [Vector2(0, -10), 3.4], [Vector2(-30, 15), 3.4], [Vector2(30, 15), 3.4]],
	"costa": [[Vector2(-10, 15), 3.4], [Vector2(-32, -8), 2.9]], "monte": [[Vector2(10, 15), 3.4], [Vector2(32, -8), 2.9]], "regazo": [[Vector2(0, 0), 3.4], [Vector2(0, -60), 2.8]],
}
const ALTAS := []
const ESTANTES := ["almacen"]
const SIN_COLUMNAS := ["almacen"]
const ROTAS := ["regazo"]
const EJES := [15.0, 0.0]
const LADO := 32.0                             ## los pasos de las galerías van de norte a sur por aquí
const TRAMOS := [[Vector2(0, 38), Vector2(0, -1), 2], [Vector2(-17, 15), Vector2(-1, 0), 1], [Vector2(17, 15), Vector2(1, 0), 1]]
const PASOS := [[Vector2(-3.4, 100.4), Vector2(-3.4, 54.6)], [Vector2(3.4, 100.4), Vector2(3.4, 54.6)],
	[Vector2(-34.9, 5.6), Vector2(-34.9, -6.0)], [Vector2(-29.1, 5.6), Vector2(-29.1, -6.0)], [Vector2(34.9, 5.6), Vector2(34.9, -6.0)], [Vector2(29.1, 5.6), Vector2(29.1, -6.0)],
	[Vector2(-3.3, 38.6), Vector2(-3.3, 29.4)], [Vector2(3.3, 38.6), Vector2(3.3, 29.4)],
	[Vector2(-15.8, 11.7), Vector2(-23.0, 11.7)], [Vector2(-15.8, 18.3), Vector2(-23.0, 18.3)], [Vector2(15.8, 11.7), Vector2(23.0, 11.7)], [Vector2(15.8, 18.3), Vector2(23.0, 18.3)]]
const PUENTE := [Vector3(0, 4.0, -0.3), Vector3(0, 8.02, -9.5)]          ## de punta a punta
const BALANZA := Vector2(0, 11.0)
## Lo que se puede pesar: qué es, cuánto pesa, dónde está y qué se lee al tocarlo.
const PESAS := [["La risa de Rocío", 2, Vector2(-34.6, 14.6)], ["El canto de un mirlo", 3, Vector2(35.4, 14.8)], ["Una guardia de cien años", 6, Vector2(29.2, 16.8)], ["El granate de un delantal", 7, Vector2(-28.8, 16.6)], ["Una tarde entera", 8, Vector2(8.6, 11.0)]]
## La calzada donde se nota su respiración: de dónde a dónde, y las losas tras las que resguardarse.
const VIENTO := [99.0, 56.5]
const ABRIGOS := [Vector2(1.3, 90.0), Vector2(-1.3, 79.5), Vector2(1.3, 69.0), Vector2(-1.0, 59.5)]
## Las ventanas: a qué pueblo dan y dónde están. Y las cosas que hay que devolver: pieza, tamaño, sitio y de dónde es.
const VENTANAS := [["altaguarda", Vector2(-37.4, -18.2)], ["claraluz", Vector2(-29.0, -18.8)], ["calallave", Vector2(29.0, -18.8)], ["cantalba", Vector2(37.4, -18.2)]]
const COSAS := [["Hogaza", "hogaza", 1.7, Vector2(-31.4, 11.0), "altaguarda"], ["Pincel", "pincel", 1.0, Vector2(31.4, 11.0), "claraluz"], ["Caracola", "caracola", 0.65, Vector2(37.6, -11.0), "calallave"], ["Nido pequeño", "nidito", 1.0, Vector2(-37.6, -11.0), "cantalba"]]
## Por dónde se cose la grieta: las cinco piedras y los ocho hilos. Es una casa, y solo sale empezando por abajo.
const NUDOS := [Vector2(-5.6, -15.4), Vector2(5.6, -15.4), Vector2(-5.6, -23.6), Vector2(5.6, -23.6), Vector2(0, -29.0)]
const HILOS := [[0, 1], [0, 2], [1, 3], [2, 3], [0, 3], [1, 2], [2, 4], [3, 4]]
const LECHO := Vector2(0, -36.0)                ## donde duerme
const PRISIONES := [Vector2(-12.5, -26.0), Vector2(12.5, -26.0), Vector2(0, -45.0)]
const MONTONES := [[Vector2(-15.4, -36.5), 40.0, 1.5], [Vector2(15.6, -36.0), 200.0, 1.6], [Vector2(-9.5, -44.6), 100.0, 1.3], [Vector2(9.6, -44.4), 290.0, 1.4], [Vector2(-16.6, -23.0), 160.0, 1.1], [Vector2(16.8, -22.4), 20.0, 1.2], [Vector2(10.2, 19.6), 70.0, 0.8], [Vector2(-10.4, 19.4), 250.0, 0.8]]
const ARO := Vector3(0, 16.0, -66.0)            ## centro del aro de los doce sellos
const ISLAS := [[Vector3(-78, 8, 22), 20.0, 1.5, 1, "faro", 1.0], [Vector3(-88, 20, -40), 80.0, 1.6, 1, "casa_cal_2", 1.1], [Vector3(84, 16, -34), 200.0, 1.5, 2, "ermita", 1.0], [Vector3(86, 2, 30), 120.0, 1.6, 1, "torre", 0.8],
	[Vector3(-54, 34, -92), 10.0, 1.4, 2, "casa_entramado", 1.0], [Vector3(58, 38, -96), 300.0, 1.2, 2, "arco", 1.4], [Vector3(-58, 0, 72), 0.0, 1.2, 2, "columna_rota", 1.6], [Vector3(62, 6, 76), 40.0, 1.2, 1, "", 1.0]]
