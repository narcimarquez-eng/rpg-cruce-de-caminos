class_name Mision
extends Node
## Encargo del herrero: une al vecino, el camino del bosque y el combate.

signal objetivo(texto: String)

enum Paso { INICIO, CAZA, VUELVE, HECHA }

const LINEAS := {
	Paso.INICIO: ["¡Alto, forastero! Si buscas el camino del bosque, hoy no lo tomaría.",
		"Desde hace dos noches lo guarda Drogath, un orco de guerra. Mis carros de leña ya no pasan.",
		"Llevas espada y escudo. Líbranos de él y tendrás un amigo en la fragua.",
		"Un consejo: antes de golpear levanta el hacha. Ahí es cuando debes esquivar."],
	Paso.CAZA: ["Sigue el camino del norte, pasado el poste. El orco ronda entre los primeros abetos."],
	Paso.VUELVE: ["¿Ha caído Drogath? ¡Bendita sea tu espada!",
		"Mañana volverán a pasar los carros. Deja que te repase el filo: cortará mejor.",
		"Vuelve cuando quieras. En esta aldea ya no eres forastero."],
	Paso.HECHA: ["El bosque está tranquilo. Disfruta del paseo, amigo."],
}
const METAS := {
	Paso.INICIO: "Habla con el herrero en la plaza de la aldea",
	Paso.CAZA: "Derrota al orco del camino del bosque",
	Paso.VUELVE: "Vuelve con el herrero",
	Paso.HECHA: "Encargo cumplido",
}
const TABERNERO := {
	false: ["Pasa, pasa. La sopa está caliente, aunque sin leña no sé cuánto durará.", "Si buscas trabajo, el herrero anda preguntando por alguien con buena espada."],
	true: ["¡Aquí está quien venció a Drogath! Hoy invita la casa."],
}
var paso := Paso.INICIO
var _cayo_antes := false

func lineas(quien: String) -> Array:
	return LINEAS[paso] if quien == "Herrero" else TABERNERO[paso >= Paso.VUELVE]

func enemigo_caido() -> void:
	_cayo_antes = true
	if paso == Paso.CAZA:
		_poner(Paso.VUELVE)

## Al terminar de leer. Devuelve true si toca la recompensa.
func conversado() -> bool:
	match paso:
		Paso.INICIO:
			_poner(Paso.VUELVE if _cayo_antes else Paso.CAZA)
		Paso.VUELVE:
			_poner(Paso.HECHA)
			return true
	return false

func _poner(p: Paso) -> void:
	paso = p
	objetivo.emit(METAS[p])
