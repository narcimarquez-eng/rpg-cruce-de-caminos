class_name Aldeano
extends StaticBody3D
## Vecino con quien se habla: reposa, se vuelve hacia quien llega y gesticula al conversar.

const CERCA := 2.7
const VISIBLE := 48.0
var objetivo: Jugador
var nombre := ""
var hablando := false:
	set(v):
		hablando = v
		_animar("talk" if v else "idle")
var _ap: AnimationPlayer
var _rumbo := 0.0
var _ocio := 4.0

func _init(modelo := "herrero", como := "Herrero") -> void:
	nombre = como
	collision_layer = Aldea.CAPA_ESTORBO
	var c := CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.radius = 0.34
	c.shape.height = 1.8
	c.position.y = 0.9
	add_child(c)
	var m: Node3D = load("res://assets/modelos/entidades/%s.glb" % modelo).instantiate()
	add_child(m)
	for g: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		g.visibility_range_end = VISIBLE
	_ap = m.find_children("*", "AnimationPlayer", true, false)[0]
	for n in ["idle", "talk"]:
		_ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR

func _ready() -> void:
	_rumbo = rotation.y
	_ap.play("idle")

func al_alcance() -> bool:
	return objetivo != null and global_position.distance_to(objetivo.global_position) < CERCA

func _process(d: float) -> void:
	var a := objetivo.global_position - global_position
	var lejos := a.length()
	_ap.active = lejos < VISIBLE
	if not _ap.active:
		return
	rotation.y = lerp_angle(rotation.y, atan2(a.x, a.z) if lejos < 4.5 else _rumbo, 1.0 - exp(-3.0 * d))
	_ocio -= d
	if _ocio < 0.0 and not hablando:      # de vez en cuando se cruza de brazos
		var cruzado := _ap.current_animation == "arms_crossed"
		_animar("idle" if cruzado else "arms_crossed")
		_ocio = randf_range(5.0, 9.0) if cruzado else 2.5

func _animar(n: String) -> void:
	_ap.play(n, 0.35)
