class_name HojaGigante
extends AnimatableBody3D
## Un nenúfar gigante que aguanta un momento y se hunde. Al rato vuelve a subir.

const RADIO := 1.25
const AGUANTA := 0.9           ## segundos que tarda en empezar a hundirse
const BAJA := 0.75             ## m/s
var firme := false             ## ya no se hunde
var objetivo: Jugador
var pisada := false
var _t := 0.0
var _y := 0.0
var _vaiven := randf() * 6.0

func _init(quien: Jugador) -> void:
	objetivo = quien
	sync_to_physics = false
	collision_layer = Aldea.CAPA_MUNDO
	var c := CollisionShape3D.new()
	c.shape = CylinderShape3D.new()
	c.shape.radius = RADIO
	c.shape.height = 0.3
	c.position.y = -0.09
	add_child(c)
	var m: Node3D = load(Aldea.RUTA + "hoja_gigante.glb").instantiate()
	GestorMateriales.vestir(m, true)
	m.rotation.y = randf() * TAU
	add_child(m)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func _physics_process(d: float) -> void:
	_vaiven += d
	var a := objetivo.position - position
	pisada = Vector2(a.x, a.z).length() < RADIO + 0.2 and absf(a.y) < 0.6 and objetivo.is_on_floor()
	_t = _t + d if pisada else 0.0
	if pisada and not firme and _t > AGUANTA:
		_y -= BAJA * d
	else:
		_y = move_toward(_y, -0.05 if pisada else 0.0, (0.5 if _y < -0.1 else 0.25) * d)
	_y = maxf(_y, -1.3)
	position.y = _y + 0.015 * sin(_vaiven * 1.2)
	rotation.x = 0.02 * sin(_vaiven * 0.8) + (0.03 * sin(_vaiven * 14.0) if pisada and not firme and _t > AGUANTA * 0.45 else 0.0)      # tiembla antes de hundirse
