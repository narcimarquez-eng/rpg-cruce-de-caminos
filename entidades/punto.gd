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

## Lo que tiene cuerpo no se atraviesa.
func estorbar() -> void:
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_ESTORBO
	var c := CollisionShape3D.new()
	c.shape = CylinderShape3D.new()
	c.shape.radius = 0.45
	c.shape.height = 1.6
	c.position.y = 0.8
	s.add_child(c)
	add_child(s)

func al_alcance() -> bool:
	return activo and objetivo != null and global_position.distance_to(objetivo.global_position) < CERCA
