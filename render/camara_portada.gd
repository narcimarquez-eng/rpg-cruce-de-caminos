class_name CamaraPortada
extends Camera3D
## Plano lento del valle mientras se ve la portada.

const SITIO := Vector2(6.5, 9.0)
var _t := 0.0
var _y := 0.0

func situar(terreno: Terreno) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	fov = 50
	far = 420
	_y = terreno.altura(SITIO.x, SITIO.y) + 2.3
	_process(0.0)

func _process(d: float) -> void:
	_t += d
	position = Vector3(SITIO.x + sin(_t * 0.06) * 1.6, _y + sin(_t * 0.09) * 0.15, SITIO.y)
	rotation = Vector3(0.07, -0.42 + sin(_t * 0.05) * 0.10, 0)
