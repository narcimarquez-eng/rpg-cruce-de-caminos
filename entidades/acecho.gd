class_name Acecho
extends Node3D
## Una umbra que solo se mueve cuando nadie la mira. Si alcanza a quien persigue, avisa.

signal toca

const VEL := 2.9
const ALCANZA := 1.15
var objetivo: Jugador
var terreno: Terreno
var quieta := func() -> bool: return true      ## mientras no hay nada que perseguir
var vista := true
var _casa := Vector3.ZERO
var _ap: AnimationPlayer
var _espera := 0.0

func _init(quien: Jugador, suelo: Terreno, donde: Vector2) -> void:
	objetivo = quien
	terreno = suelo
	_casa = Vector3(donde.x, suelo.altura(donde.x, donde.y), donde.y)
	position = _casa
	var m: Node3D = load("res://assets/modelos/entidades/umbra.glb").instantiate()
	add_child(m)
	_ap = m.find_children("*", "AnimationPlayer", true, false)[0]
	_ap.get_animation("Walk").loop_mode = Animation.LOOP_LINEAR
	var h := Lucero.halo(Color(0.55, 0.25, 1.0), 1.7)
	h.position.y = 1.1
	add_child(h)

func _ready() -> void:
	_ap.play("Walk", -1, 1.5)
	_ap.pause()

func volver() -> void:
	position = _casa
	_espera = 1.2

func _vista() -> bool:
	var c := objetivo.camara
	var frente := -c.global_basis.z
	frente.y = 0.0
	if (position - objetivo.position).dot(frente.normalized()) < -0.6:
		return false                    # ya se ha colado por detrás, entre la cámara y quien persigue
	return c.is_position_in_frustum(position + Vector3.UP * 1.2) or c.is_position_in_frustum(position + Vector3.UP * 0.2)

func _physics_process(d: float) -> void:
	_espera -= d
	var a := objetivo.position - position
	a.y = 0.0
	vista = _vista()
	if vista or _espera > 0.0 or quieta.call() or a.length() > 45.0:
		if _ap.is_playing():
			_ap.pause()
		return
	if not _ap.is_playing():
		_ap.play()
	position += a.normalized() * minf(VEL * d, a.length())
	position.y = terreno.altura(position.x, position.z)
	rotation.y = atan2(a.x, a.z)
	if a.length() < ALCANZA:
		toca.emit()
