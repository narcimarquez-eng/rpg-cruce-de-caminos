class_name PlanoUmbral
## Qué hay en la Escalera y dónde. Solo datos: lo colocan Aldea y Escalera. Al sur la entrada; en medio la sala de los Doce; a los lados, dos salas por ala; al norte la puerta y la cima.

const CASAS := []
const PIEZAS := [
	["brasero", -4.6, 40.4, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", 4.6, 40.4, 0, [[0, 0, 0.5, 0.5, 1.2]]],
	["brasero", -4.4, 7.4, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", 4.4, 7.4, 0, [[0, 0, 0.5, 0.5, 1.2]]],
	["brasero", -5.2, -20.4, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", 5.2, -20.4, 0, [[0, 0, 0.5, 0.5, 1.2]]],
	["brasero", -6.6, -43.6, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", 6.6, -43.6, 0, [[0, 0, 0.5, 0.5, 1.2]]],
	# Calallave
	["barca", -39.4, 20.6, 40, [[0, 0, 1.0, 2.0, 0.8]]], ["secadero", -34.0, 24.0, 8, [[0, 0, 1.8, 0.4, 2.0]]], ["barril", -28.0, 22.6, 0, [[0, 0, 0.4, 0.4, 0.9]]], ["caja", -28.9, 23.2, 25, [[0, 0, 0.45, 0.4, 0.6]]], ["brasero", -25.8, 10.6, 0, [[0, 0, 0.5, 0.5, 1.2]]],
	# Cantalba
	["pajarera", -38.6, -21.4, 30, [[0, 0, 0.6, 0.6, 2.0]]], ["jaula", -34.4, -23.8, 0, [[0, 0, 0.5, 0.5, 1.4]]], ["jaula", -30.6, -23.4, 50, [[0, 0, 0.5, 0.5, 1.4]]], ["brasero", -26.4, -21.6, 0, [[0, 0, 0.5, 0.5, 1.2]]],
	# Claraluz
	["espejo", 39.8, -20.2, 230, [[0, 0, 0.7, 0.5, 1.6]]], ["botellas", 33.8, -24.0, 0, [[0, 0, 0.8, 0.5, 1.0]]], ["lente", 28.4, -23.0, 20, [[0, 0, 0.6, 0.6, 1.4]]],
	# Altaguarda
	["brasero", 26.0, 22.0, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["brasero", 40.0, 22.0, 0, [[0, 0, 0.5, 0.5, 1.2]]], ["libro", 33.0, 23.6, 180, [[0, 0, 0.5, 0.4, 1.2]]], ["estela", 38.0, 24.0, 200, [[0, 0, 0.4, 0.3, 1.6]]],
]
const CERCAS := []
const RUMBOS := []

# --- Lo que pone Escalera ---
## Cada sala: centro, radio y altura. Las mismas que en herramientas/generar_umbral.py.
const SALAS := {
	"entrada": [Vector2(0, 47), 8.0, 0.0], "doce": [Vector2(0, 17), 12.0, 4.0],
	"deuda": [Vector2(-33, 16), 10.0, 6.0], "canto": [Vector2(-33, -16), 10.0, 8.0],
	"puerta": [Vector2(0, -16), 8.0, 10.0], "color": [Vector2(33, -16), 10.0, 8.0], "hora": [Vector2(33, 16), 10.0, 6.0],
	"armeria": [Vector2(0, -27.5), 4.0, 10.0], "cima": [Vector2(0, -49), 10.5, 14.0],
}
## Cómo se cierra cada sala: con muros altos hacia fuera, con estantes, sin columnas o con ellas rotas.
const ALTAS := ["deuda", "canto", "color", "hora"]
const ESTANTES := []
const SIN_COLUMNAS := ["armeria"]
const ROTAS := ["cima"]
const EJES := [17.0, -16.0]                    ## por dónde va el eje de los pasos que cruzan, al sur y al norte
## Por dónde se abre cada sala: hacia qué punto y con cuánto hueco.
const HUECOS := {
	"entrada": [[Vector2(0, 30), 3.4], [Vector2(0, 60), 2.6]], "doce": [[Vector2(0, 40), 3.4], [Vector2(0, -10), 3.4], [Vector2(-30, 17), 3.4], [Vector2(30, 17), 3.4]],
	"deuda": [[Vector2(-10, 16.6), 3.4], [Vector2(-43, 9), 3.0]], "canto": [[Vector2(-10, -16), 3.4], [Vector2(-46, -17), 3.0]],
	"puerta": [[Vector2(0, 0), 3.4], [Vector2(-20, -16), 3.4], [Vector2(20, -16), 3.4], [Vector2(0, -30), 3.4]],
	"color": [[Vector2(10, -16), 3.4], [Vector2(33, 0), 2.0]], "hora": [[Vector2(10, 16.6), 3.4], [Vector2(33, 0), 2.0]],
	"armeria": [[Vector2(0, -10), 3.4], [Vector2(0, -40), 3.4]], "cima": [[Vector2(0, -30), 3.4], [Vector2(0, -70), 2.8]],
}
## Tramos de escalones de 4 m: dónde empieza cada uno, hacia dónde sube y cuántos.
const TRAMOS := [[Vector2(0, 38), Vector2(0, -1), 2], [Vector2(-14, 17), Vector2(-1, 0), 1], [Vector2(14, 17), Vector2(1, 0), 1], [Vector2(0, 4), Vector2(0, -1), 3], [Vector2(-14, -16), Vector2(1, 0), 1], [Vector2(14, -16), Vector2(-1, 0), 1], [Vector2(0, -31), Vector2(0, -1), 2]]
## Antepechos de los pasos entre salas: de punto a punto.
const PASOS := [[Vector2(-3.3, 38.6), Vector2(-3.3, 29.4)], [Vector2(3.3, 38.6), Vector2(3.3, 29.4)], [Vector2(-3.3, 4.4), Vector2(-3.3, -8.4)], [Vector2(3.3, 4.4), Vector2(3.3, -8.4)],
	[Vector2(-12.4, 13.7), Vector2(-22.8, 13.7)], [Vector2(-12.4, 20.3), Vector2(-22.8, 20.3)], [Vector2(12.4, 13.7), Vector2(22.8, 13.7)], [Vector2(12.4, 20.3), Vector2(22.8, 20.3)],
	[Vector2(-22.8, -12.7), Vector2(-8.0, -12.7)], [Vector2(-22.8, -19.3), Vector2(-8.0, -19.3)], [Vector2(22.8, -12.7), Vector2(8.0, -12.7)], [Vector2(22.8, -19.3), Vector2(8.0, -19.3)],
	[Vector2(-3.3, -31.4), Vector2(-3.3, -39.0)], [Vector2(3.3, -31.4), Vector2(3.3, -39.0)]]
const SILLAS := 8.9                            ## a cuánto del centro están las doce
const PUERTA := Vector2(0, -23.6)
const PEANA := Vector2(0, -28.0)
const ARCAS := [[Vector2(-38.0, 12.4), "ola"], [Vector2(-40.0, 17.0), "hoja"], [Vector2(-35.8, 21.6), "muralla"], [Vector2(-30.4, 21.0), "vidriera"]]
const LAPIDA := Vector2(-34.0, 9.4)
const VUELO := [Vector2(-39.0, 11.4), Vector2(-46.0, 8.6), Vector2(-52.0, 1.5), Vector2(-52.5, -7.0), Vector2(-48.0, -14.0), Vector2(-41.0, -17.0), Vector2(-33.0, -16.0)]
const PRISMAS := [Vector2(27.4, -11.0), Vector2(39.0, -11.4), Vector2(38.2, -21.8), Vector2(26.8, -20.6)]
const LOSAS := [Vector2(33, -4.35), Vector2(33, -1.45), Vector2(33, 1.45), Vector2(33, 4.35)]
## Trozos de los cuatro pueblos que se llevó la grieta: sitio, giro, tamaño, qué isla, qué hay encima y a qué tamaño.
const ISLAS := [[Vector3(-84, 4, 30), 20.0, 1.5, 1, "faro", 1.0], [Vector3(-96, 14, -46), 80.0, 1.6, 1, "casa_cal_2", 1.1], [Vector3(88, 10, -40), 200.0, 1.5, 2, "ermita", 1.0], [Vector3(92, -2, 34), 120.0, 1.6, 1, "torre", 0.8],
	[Vector3(-46, 26, -92), 10.0, 1.4, 2, "casa_entramado", 1.0], [Vector3(54, 32, -98), 300.0, 1.2, 2, "columna", 1.6], [Vector3(-62, -6, 72), 0.0, 1.2, 2, "arco", 1.3], [Vector3(66, 2, 78), 40.0, 1.2, 1, "columna_rota", 1.8], [Vector3(22, 40, -128), 90.0, 1.7, 1, "", 1.0]]
