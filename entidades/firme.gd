class_name Firme
extends Node3D
## Guardia de piedra: solo se mueve cuando se le da la espalda. Si alcanza a quien ha entrado, lo echa.

signal toca

const CORRE := 2.3
const ALCANZA := 1.25
const MIRA := 1.2            ## medio ángulo de lo que se mira, en radianes
var objetivo: Jugador
var sala: Rect2                ## de donde no sale, y donde hay que estar para que se mueva
var terreno: Terreno
var quieto := func() -> bool: return false
var descansa := false
var anda := false
var _casa: Vector2
var _modelo: Node3D
var _ap: AnimationPlayer

func _init(en: Vector2, quien: Jugador, suelo: Terreno, donde: Rect2) -> void:
	_casa = en
	objetivo = quien
	terreno = suelo
	sala = donde
	_modelo = load("res://assets/modelos/entidades/guardia_firme.glb").instantiate()
	_modelo.scale = Vector3.ONE * 0.98
	add_child(_modelo)
	_ap = _modelo.find_children("*", "AnimationPlayer", true, false)[0]
	_ap.get_animation("Walk").loop_mode = Animation.LOOP_LINEAR
	for mi: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		mi.visibility_range_end = 60.0
		mi.material_override = GestorMateriales.superficie("pena")

func _ready() -> void:
	_ap.play("Walk")
	volver()

func volver() -> void:
	position = Vector3(_casa.x, terreno.altura(_casa.x, _casa.y), _casa.y)
	_modelo.rotation.y = 0.0
	_ap.seek(randf() * 0.8, true)
	_parar()
	reset_physics_interpolation()

func _parar() -> void:
	anda = false
	_ap.speed_scale = 0.0

## Si lo tiene delante quien ha entrado, mirando hacia donde mira la cámara.
func visto() -> bool:
	var a := global_position - objetivo.global_position
	var m := -get_viewport().get_camera_3d().global_basis.z
	return absf(angle_difference(atan2(a.x, a.z), atan2(m.x, m.z))) < MIRA

func _physics_process(d: float) -> void:
	var p := Vector2(objetivo.global_position.x, objetivo.global_position.z)
	if descansa or not sala.has_point(p) or quieto.call() or visto():
		_parar()
		return
	var a := Vector2(position.x, position.z)
	anda = true
	_ap.speed_scale = 1.9
	a = a.move_toward(p, CORRE * d).clamp(sala.position, sala.end)
	position = Vector3(a.x, terreno.altura(a.x, a.y), a.y)
	_modelo.rotation.y = atan2(p.x - a.x, p.y - a.y)
	if a.distance_to(p) < ALCANZA:
		_parar()
		toca.emit()
