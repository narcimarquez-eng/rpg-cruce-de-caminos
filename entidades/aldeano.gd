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
var _clips := {"idle": "idle", "talk": "talk", "arms_crossed": "arms_crossed"}
var _ap: AnimationPlayer
var _rumbo := 0.0
var parado := false:           ## el tiempo no pasa para él: ni se mueve ni se vuelve
	set(v):
		parado = v
		set_process(not v)
		if v:
			_ap.play(_clips["talk"])
			_ap.seek(_en, true)
			_ap.pause()
		else:
			_animar("idle")
var _en := 0.6                 ## en qué gesto se quedó
var _ocio := 4.0
var _fuga := []                ## adónde se va, por qué terreno y a qué velocidad

func _init(modelo := "herrero", como := "Herrero", clips := {}, escala := 1.0) -> void:
	nombre = como
	_clips.merge(clips, true)
	collision_layer = Aldea.CAPA_ESTORBO
	var c := CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.radius = 0.34
	c.shape.height = 1.8
	c.position.y = 0.9
	add_child(c)
	var m: Node3D = load("res://assets/modelos/entidades/%s.glb" % modelo).instantiate()
	m.scale = Vector3.ONE * escala
	add_child(m)
	for g: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		g.visibility_range_end = VISIBLE
	var ap := m.find_children("*", "AnimationPlayer", true, false)
	_ap = ap[0] if ap else Gestos.crear(m)
	for n in ["idle", "talk"]:
		_ap.get_animation(_clips[n]).loop_mode = Animation.LOOP_LINEAR

func _ready() -> void:
	_rumbo = rotation.y
	if not parado:
		_ap.play(_clips["idle"])

func al_alcance() -> bool:
	return objetivo != null and global_position.distance_to(objetivo.global_position) < CERCA

## Se marcha corriendo hasta `donde` y desaparece al llegar.
func marcharse(donde: Vector2, terreno: Terreno, clip: String, v: float) -> void:
	_fuga = [donde, terreno, v]
	collision_layer = 0
	_ap.active = true
	_ap.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_ap.play(clip, 0.3)

func _correr(d: float) -> void:
	var aqui := Vector2(position.x, position.z)
	var a: Vector2 = _fuga[0] - aqui
	if a.length() < 0.3:
		queue_free()
		return
	rotation.y = rotate_toward(rotation.y, atan2(a.x, a.y), 7.0 * d)
	aqui += Vector2(sin(rotation.y), cos(rotation.y)).lerp(a.normalized(), 0.5) * minf(_fuga[2] * d, a.length())
	position = Vector3(aqui.x, _fuga[1].altura(aqui.x, aqui.y), aqui.y)

func _process(d: float) -> void:
	if _fuga:
		_correr(d)
		return
	var a := objetivo.global_position - global_position
	var lejos := a.length()
	_ap.active = lejos < VISIBLE
	if not _ap.active:
		return
	rotation.y = lerp_angle(rotation.y, atan2(a.x, a.z) if lejos < 4.5 else _rumbo, 1.0 - exp(-3.0 * d))
	_ocio -= d
	if _ocio < 0.0 and not hablando:      # de vez en cuando se cruza de brazos
		var cruzado: bool = _ap.assigned_animation == _clips["arms_crossed"]
		_animar("idle" if cruzado else "arms_crossed")
		_ocio = randf_range(5.0, 9.0) if cruzado else _clips.get("rato", 2.5)

func _animar(n: String) -> void:
	if parado:
		return
	_ap.play(_clips[n], 0.35)
