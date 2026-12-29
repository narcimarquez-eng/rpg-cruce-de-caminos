class_name Mision
extends Node
## La aventura paso a paso: la llegada de cada héroe, su esquirla y el encargo del herrero.

signal objetivo(texto: String)

enum Paso { LLEGADA, ESQUIRLA, INICIO, CAZA, VUELVE, HECHA }

const HERRERO := {
	Paso.LLEGADA: ["¿Has oído eso? Lobos, y a pleno día. Desde que se abrió la grieta no hay camino seguro."],
	Paso.ESQUIRLA: ["Los lobos huían de algo que brilla. Mira bien donde han caído."],
	Paso.INICIO: ["¿Vienes sin ayuda por ese camino? Entonces sabes pelear. Eso que brilla en tu bolsa… no lo enseñes mucho.",
		"El camino del bosque lleva dos noches cerrado. Lo guarda Drogath, un orco de guerra que bajó de la grieta.",
		"Líbranos de él y tendrás algo mejor que esa ropa. Me dejaron un encargo a medio pagar.",
		"Un consejo: antes de golpear levanta el hacha. Ahí es cuando debes esquivar."],
	Paso.CAZA: ["Sigue el camino del norte, pasado el poste. El orco ronda entre los primeros abetos."],
	Paso.VUELVE: ["¿Ha caído Drogath? ¡Mañana volverán a pasar los carros!",
		"Lo prometido. Es una armadura del Gremio del %s, grado D. La encargó alguien que no volvió a por ella.",
		"Hay cuatro grados más, y nadie los regala: se ganan. Póntela. Creo que te estaba esperando."],
	Paso.HECHA: ["Te sienta bien. Dicen que por los otros caminos del cruce viene más gente con un cristal como el tuyo."],
}
const METAS := {
	Paso.LLEGADA: "Ábrete paso entre los lobos",
	Paso.ESQUIRLA: "Recoge lo que brilla en la hierba",
	Paso.INICIO: "Habla con el herrero en la plaza de la aldea",
	Paso.CAZA: "Derrota al orco del camino del bosque",
	Paso.VUELVE: "Vuelve con el herrero",
	Paso.HECHA: "Encargo cumplido. Explora el valle",
}
const TABERNERO := {
	false: ["Pasa, pasa. La sopa está caliente, aunque sin leña no sé cuánto durará.", "Si buscas trabajo, el herrero anda preguntando por alguien que sepa pelear."],
	true: ["¡Aquí está quien venció a Drogath! Hoy invita la casa."],
}
var paso := Paso.INICIO
var gremio := ""
var _cayo_antes := false

func lineas(quien: String) -> Array:
	if quien != "Herrero":
		return TABERNERO[paso >= Paso.VUELVE]
	return HERRERO[paso].map(func(t: String): return t % gremio if "%s" in t else t)

func orco_caido() -> void:
	_cayo_antes = true
	if paso == Paso.CAZA:
		poner(Paso.VUELVE)

## Al terminar de leer. Devuelve true si toca la recompensa.
func conversado() -> bool:
	match paso:
		Paso.INICIO:
			poner(Paso.VUELVE if _cayo_antes else Paso.CAZA)
		Paso.VUELVE:
			poner(Paso.HECHA)
			return true
	return false

func poner(p: Paso) -> void:
	paso = p
	objetivo.emit(METAS[p])
