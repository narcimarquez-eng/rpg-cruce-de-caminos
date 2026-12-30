class_name Mision
extends Node
## La aventura paso a paso: la llegada de cada héroe, su esquirla y el encargo del herrero.

signal objetivo(texto: String)

enum Paso { LLEGADA, ESQUIRLA, INICIO, CAZA, VUELVE, HECHA,
	TRABAJO_1, VUELTA_1, TRABAJO_2, VUELTA_2, TRABAJO_3, VUELTA_3, MAESTRIA, RONDA,
	# Capítulo II (Calallave) y prólogo de Zuri. Se guardan por su número: los nuevos, siempre al final
	VIAJE, MARINA, AVISOS, COBRADORAS, ALIADO, AHOGADOS, FIADOR, PRENDAS, VOZ, REGRESO,
	PRO_MADRE, PRO_AVISOS, PRO_PELEA, PRO_SALIDA,
	# Capítulo III (Altaguarda) y prólogo de Darian
	SUBIDA, PADRE, ESTELAS, GARGOLAS, PORTON, TORNOS, CAPITAN, LIBRO, CUERNO, VUELTA,
	DA_PADRE, DA_ESTELAS, DA_PELEA, DA_SALIDA,
	# Capítulo IV (Cantalba) y prólogo de Aelis
	UMBRIA, ORIANA, JAULAS, BANDADA, RAICES, CAMPANAS, SILVAN, FLAUTA, MIRLO, RETORNO,
	AE_ORIANA, AE_JAULAS, AE_PELEA, AE_SALIDA,
	# Capítulo V (Claraluz) y prólogo de Lyra
	VEGA, VIOLANTE, CRISTALES, ORILLA, PASARELA, ESPEJOS, NERTHUL, ROSETON, PRISMA, DESPEDIDA,
	LY_VIOLANTE, LY_CRISTALES, LY_PELEA, LY_SALIDA,
	# Capítulo VI (el Valle Quieto): los tres Sellos
	SENDA, HILARIO, CASCADA, RENOS, ONDAS, ONDAR, SELLO_1, BOSQUE, COMPUERTAS, FRESNO, SELLO_2,
	TORRE, LOSAS, UMBRAS, VALDEMAR, SELLO_3, SOPA, FRAGUA, CIERRE,
	# Capítulo VII (la Escalera, dentro de la grieta)
	ABISMO, VELADOR, ECOS, DOCE, ARCAS, CANTO, COLOR, HORAS, RELEVO, CERROJO, ARMERIA, VHAREK, JURAMENTO, BAJADA,
	# Capítulo VIII (La Cumbre)
	PROMESAS, FORJA, SUBE, GUARDAS, BALANZA, COLOSO, SOLTAR, CASA,
	# Calallave ampliada: lo nuevo del prólogo de Zuri y del capítulo II. AVISOS, PRO_AVISOS y PRO_PELEA solo quedan para las partidas viejas
	PRO_PAGA, PRO_PECIO, PRO_TORRE, PRO_MAPAS, PRO_ADIOS, HUELLAS, TALLER,
	# Altaguarda ampliada: lo mismo con el prólogo de Darian y el capítulo III. ESTELAS solo queda para las partidas viejas
	DA_ESPADA, DA_BARRERA, SONAMBULOS, LLAMA, ORDEN,
	# Cantalba ampliada: lo mismo con el prólogo de Aelis y el capítulo IV. JAULAS solo queda para las partidas viejas
	AE_REDES, AE_ADIOS, POLLUELOS, ESPESURA, URRACA,
	# Claraluz ampliada: lo mismo con el prólogo de Lyra y el capítulo V. CRISTALES y LY_CRISTALES solo quedan para las partidas viejas
	LY_HORNO, LY_LUCES, LY_CEBO, LY_ADIOS, TINTES, BARCA, NENUFARES,
	# El Valle Quieto ampliado
	VECINOS, PUENTE, SOMBRAS,
	# La Escalera ampliada
	PISADAS, GIROS, PESO,
	# La Cumbre ampliada
	ALIENTO, VENTANAS, COSER,
	# El cruce ampliado: antes de Drogath, del chamán y de Aldric
	REBANO, TOTEMS, GUARDIA }

const ULTIMO_CAPITULO := 8

const HERRERO := {
	Paso.LLEGADA: ["¿Has oído eso? Lobos, y a pleno día. Desde que se abrió la grieta no hay camino seguro."],
	Paso.ESQUIRLA: ["Los lobos huían de algo que brilla. Mira bien donde han caído."],
	Paso.INICIO: ["¿Vienes sin ayuda por ese camino? Entonces sabes pelear. Eso que brilla en tu bolsa… no lo enseñes mucho.",
		"El camino del bosque lleva dos noches cerrado. Lo guarda Drogath, un orco de guerra que bajó de la grieta.",
		"Líbranos de él y tendrás algo mejor que esa ropa. Me dejaron un encargo a medio pagar.",
		"Pero no vayas todavía. Habla con Casilda, la pastora, en la granja del este. Ella sabe cómo tumbarlo."],
	Paso.REBANO: ["Casilda vive al este, donde los almiares. Antes de pastora fue leñadora, y conoce ese bosque árbol por árbol."],
	Paso.CAZA: ["Sigue el camino del norte hasta el fondo del bosque. Allí ha acampado Drogath.", "Un consejo: antes de golpear levanta el hacha. Ahí es cuando debes esquivar."],
	Paso.VUELVE: ["¿Ha caído Drogath? ¡Mañana volverán a pasar los carros!",
		"Lo prometido. Es una armadura del Gremio del %s, grado D. La encargó alguien que no volvió a por ella.",
		"Hay cuatro grados más, y nadie los regala: se ganan. Póntela. Creo que te estaba esperando."],
	Paso.HECHA: ["Te sienta bien. Y alguien del gremio la ha reconocido: te espera junto al pozo."],
}
const METAS := {
	Paso.LLEGADA: "Ábrete paso entre los lobos",
	Paso.ESQUIRLA: "Recoge lo que brilla en la hierba",
	Paso.INICIO: "Habla con el herrero en la plaza de la aldea",
	Paso.REBANO: "Ve a ver a Casilda, la pastora, a su granja",
	Paso.CAZA: "Vence a Drogath en el camino del bosque. Llévalo hasta los troncos de Casilda",
	Paso.TOTEMS: "Arranca los tres tótems del camino del oeste",
	Paso.GUARDIA: "Habla con Aldric en su garita del bosque",
	Paso.VUELVE: "Vuelve con el herrero",
	Paso.HECHA: "Habla con %s, junto al pozo",
	Paso.MAESTRIA: "Pide trabajo en tu gremio, haz recados o viaja por el reino",
}
const TABERNERO := {
	false: ["Pasa, pasa. La sopa está caliente, aunque sin leña no sé cuánto durará.", "Si buscas trabajo, el herrero anda preguntando por alguien que sepa pelear."],
	true: ["¡Aquí está quien venció a Drogath! Hoy invita la casa."],
}
var paso := Paso.INICIO
var gremio := ""
var capitulo := 1
var ronda := ""                ## qué pide el trabajo que se repite
const SIGUE := ["He oído lo tuyo con el gremio. Los Doce compraban aquí los clavos, ¿sabes?"]
var _cayo_antes := false

## Si Drogath ya ha caído. Los pasos nuevos van al final de la lista, aunque pasen antes.
static func tras_drogath(p: int) -> bool:
	return p >= Paso.VUELVE and p != Paso.REBANO

## Si el héroe todavía no tiene su esquirla.
static func sin_esquirla(p: int) -> bool:
	return p <= Paso.ESQUIRLA or p in [Paso.DA_ESPADA, Paso.DA_BARRERA, Paso.AE_REDES, Paso.AE_ADIOS, Paso.LY_HORNO, Paso.LY_LUCES, Paso.LY_CEBO, Paso.LY_ADIOS] or (p >= Paso.PRO_PAGA and p <= Paso.PRO_ADIOS) or (p >= Paso.PRO_MADRE and p <= Paso.PRO_SALIDA) or (p >= Paso.DA_PADRE and p <= Paso.DA_SALIDA) or (p >= Paso.AE_ORIANA and p <= Paso.AE_SALIDA) or (p >= Paso.LY_VIOLANTE and p <= Paso.LY_SALIDA)

## Con quién hay que hablar para seguir la historia del cruce, si es con alguien.
func espera_a() -> String:
	if paso in [Paso.INICIO, Paso.VUELVE]:
		return "Herrero"
	if paso in [Paso.HECHA, Paso.VUELTA_1, Paso.VUELTA_2, Paso.VUELTA_3]:
		return Gremios.MAESTROS[gremio]["nombre"]
	return ""

## Qué trabajo del gremio toca: 0, 1 o 2; -1 si ninguno.
func trabajo() -> int:
	return (paso - Paso.TRABAJO_1) / 2 if paso >= Paso.TRABAJO_1 and paso <= Paso.VUELTA_3 else -1

func en_trabajo() -> bool:
	return paso in [Paso.TRABAJO_1, Paso.TRABAJO_2, Paso.TRABAJO_3]

func _maestro() -> Array:
	var m: Dictionary = Gremios.MAESTROS[gremio]
	match paso:
		Paso.HECHA:
			return m["saluda"] + Gremios.TRABAJOS[0]["pide"]
		Paso.VUELTA_1, Paso.VUELTA_2:
			return m["asciende"][trabajo()] + Gremios.TRABAJOS[trabajo() + 1]["pide"]
		Paso.VUELTA_3:
			return m["asciende"][2]
		Paso.MAESTRIA:
			return Gremios.LIBRE
	return Gremios.ESPERA

func lineas(quien: String) -> Array:
	if quien == Gremios.MAESTROS[gremio]["nombre"]:
		return _maestro()
	if quien != "Herrero":
		return TABERNERO[tras_drogath(paso)]
	return HERRERO.get(paso, SIGUE).map(func(t: String): return t % gremio if "%s" in t else t)

## Cuando Casilda ya ha contado lo de los troncos.
func a_por_drogath() -> void:
	poner(Paso.VUELVE if _cayo_antes else Paso.CAZA)

func orco_caido() -> void:
	_cayo_antes = true
	if paso == Paso.CAZA:
		poner(Paso.VUELVE)

## Al terminar de leer. Devuelve true si toca la recompensa.
func conversado() -> bool:
	match paso:
		Paso.INICIO:
			poner(Paso.REBANO)
		Paso.VUELVE:
			poner(Paso.HECHA)
			return true
	return false

func poner(p: Paso) -> void:
	paso = p
	var t: String = METAS.get(p, Calallave.METAS.get(p, Altaguarda.METAS.get(p, Cantalba.METAS.get(p, Claraluz.METAS.get(p, Valle.METAS.get(p, Umbral.METAS.get(p, Guardado.METAS.get(p, "Vuelve con tu gremio, junto al pozo"))))))))
	if p == Paso.RONDA:
		t = ronda
	elif en_trabajo():
		t = Gremios.TRABAJOS[trabajo()]["meta"]
	elif p == Paso.MAESTRIA and capitulo < ULTIMO_CAPITULO:
		t = {5: "El arco del prado se ha encendido: habla con tu gremio", 6: "La grieta ha bajado hasta el prado: habla con tu gremio", 7: "En el pueblo las cosas se caen hacia arriba: habla con tu gremio"}.get(capitulo, "Ha llegado una carta: habla con tu gremio")
	elif p == Paso.HECHA:
		t = t % Gremios.MAESTROS[gremio]["nombre"].get_slice(",", 0)
	objetivo.emit(t)
