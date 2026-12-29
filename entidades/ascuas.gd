class_name Ascuas
extends Node3D
## Un corro de fuego en el suelo: quema al jugador que lo pisa y se apaga solo.

const DURA := 6.0
const CERCA := 1.15
var _objetivo: Jugador
var _dano := 12.0
var _t := 0.0
var _golpe := 0.5
var _mm := MultiMesh.new()

func _init(quien: Jugador, dano := 12.0) -> void:
	_objetivo = quien
	_dano = dano
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func _ready() -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://materiales/llama.gdshader")
	m.set_shader_parameter("ruido", load("res://assets/terreno/ruido.png"))
	m.set_shader_parameter("anda", 1.0)
	var q := QuadMesh.new()
	q.center_offset = Vector3(0, 0.5, 0)
	q.material = m
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = q
	_mm.instance_count = 4
	for i in 4:
		var u := Vector2.from_angle(i * 1.7 + randf()) * (0.0 if i == 0 else 0.7)
		var k := 1.5 if i == 0 else randf_range(0.7, 1.1)
		_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(k * 0.85, k * 1.25, 1)), Vector3(u.x, -0.1, u.y)))
	_avivar(0.0)
	var o := MultiMeshInstance3D.new()
	o.multimesh = _mm
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)

func _avivar(f: float) -> void:
	for i in 4:
		_mm.set_instance_custom_data(i, Color(0.2 * i + 0.1, f, 0, 0))

func _physics_process(d: float) -> void:
	_t += d
	_golpe -= d
	_avivar(smoothstep(0.0, 0.4, _t) * (1.0 - smoothstep(DURA - 1.0, DURA, _t)))
	if _t > DURA:
		queue_free()
	elif _golpe <= 0.0 and _t < DURA - 0.7 and _objetivo and _objetivo.global_position.distance_to(global_position) < CERCA:
		_golpe = 1.2
		_objetivo.recibir(_dano, global_position)
