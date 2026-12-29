class_name Punto
extends Node3D
## Algo que se puede mirar de cerca: un aviso clavado, un arca, alguien que aún no pelea.

const CERCA := 2.9
var nombre := ""
var objetivo: Jugador
var hablando := false
var activo := true

func _init(como := "", quien: Jugador = null) -> void:
	nombre = como
	objetivo = quien

func al_alcance() -> bool:
	return activo and objetivo != null and global_position.distance_to(objetivo.global_position) < CERCA
