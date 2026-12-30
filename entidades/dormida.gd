class_name Dormida
extends Node3D
## Una dionea dormida. El ruido la despierta: correr, saltar o pelear cerca. Andando despacio no se entera.

signal despierta

const OYE := 7.5              ## metros
const CALLADO := 2.9          ## m/s hasta los que no se hace ruido
var objetivo: Jugador
var susto := 0.0               ## con 1 se despierta
var quieta := func() -> bool: return false
var _m: Node3D
var _ap: AnimationPlayer
var _sena := Label3D.new()
var _t := randf() * 6.0

func _init(quien: Jugador, giro: float) -> void:
	objetivo = quien
	_m = load("res://assets/modelos/entidades/dionea.glb").instantiate()
	_m.rotation = Vector3(0.22, giro, 0.0)
	_m.scale = Vector3(1.0, 0.86, 1.0)
	add_child(_m)
	_ap = _m.find_children("*", "AnimationPlayer", true, false)[0]
	_ap.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
	for mi: MeshInstance3D in _m.find_children("*", "MeshInstance3D", true, false):
		mi.visibility_range_end = 50.0
	_sena.font = load(Tema.TITULAR)
	_sena.font_size = 84
	_sena.pixel_size = 0.0045
	_sena.outline_size = 18
	_sena.outline_modulate = Tema.FONDO
	_sena.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sena.visibility_range_end = 26.0
	add_child(_sena)

func _ready() -> void:
	_ap.play("Idle", -1, 0.3)
	_ap.advance(_t)
	objetivo.hace.connect(_ruido)

## Un golpe, un salto o una voltereta suenan más que un paso.
func _ruido(que: String) -> void:
	if not que in ["paso", "carrera"] and _lejos() < OYE and not quieta.call():
		susto += 0.45

func _lejos() -> float:
	return global_position.distance_to(objetivo.global_position)

func _physics_process(d: float) -> void:
	_t += d
	if quieta.call():
		return
	var l := _lejos()
	var v := Vector2(objetivo.velocity.x, objetivo.velocity.z).length()
	if l < OYE and v > CALLADO:
		susto += d * remap(v, CALLADO, Jugador.CORRER, 0.25, 0.85) * remap(l, 0.0, OYE, 1.6, 0.7)
	elif l < 1.3:                    # tropezar con ella también cuenta
		susto += d * 1.2
	else:
		susto = maxf(susto - d * 0.4, 0.0)
	_sena.text = "?" if susto > 0.3 else "z".repeat(1 + int(_t) % 3)
	_sena.modulate = Tema.ORO if susto > 0.3 else Color(0.8, 0.9, 1.0, 0.8)
	_sena.position.y = 2.3 + 0.1 * sin(_t * 2.0)
	_m.rotation.z = sin(_t * 40.0) * 0.05 * smoothstep(0.3, 1.0, susto)
	if susto >= 1.0:
		set_physics_process(false)
		despierta.emit()
		queue_free()
