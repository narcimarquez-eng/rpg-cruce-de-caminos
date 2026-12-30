class_name Antorcha
extends Node3D
## La llama que se lleva en la mano: se gasta con el viento, y antes si te golpean. Solo se vuelve a coger del fuego.

signal muerta

const DURA := 34.0             ## segundos
const GOLPE := 4.0             ## los que se pierden con cada golpe
var queda := DURA
var _quien: Jugador
var _s: Skeleton3D
var _mano := -1
var _fuego: MultiMeshInstance3D
var _luz := OmniLight3D.new()
var quieta := func() -> bool: return false      ## mientras se habla no se gasta

func _init(quien: Jugador) -> void:
	_quien = quien
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var m: Node3D = load(Aldea.RUTA + "antorcha.glb").instantiate()
	GestorMateriales.vestir(m, true)
	add_child(m)
	_fuego = Aldea.llamas([Vector3.ZERO], 0.62)
	_fuego.position.y = 0.40
	add_child(_fuego)
	_luz.light_color = Color(1.0, 0.6, 0.26)
	_luz.omni_range = 9.0
	_luz.position.y = 0.8
	add_child(_luz)

func _ready() -> void:
	_quien.herido.connect(_golpe)
	_process(0.0)

func _golpe() -> void:
	queda -= GOLPE

func avivar() -> void:
	queda = DURA

func _process(d: float) -> void:
	if not is_instance_valid(_s):       # la armadura cambia el modelo, y con él los huesos
		_s = _quien.modelo.find_children("*", "Skeleton3D", true, false)[0]
		_mano = _s.find_bone("LeftHand")
	global_position = (_s.global_transform * _s.get_bone_global_pose(_mano)).origin if _mano >= 0 else _quien.global_position + Vector3.UP * 1.1
	if not quieta.call():
		queda -= d
	var k := clampf(queda / DURA, 0.0, 1.0)
	_fuego.scale = Vector3.ONE * (0.35 + 0.85 * k)
	_luz.light_energy = 0.5 + 2.2 * k
	if queda <= 0.0:
		muerta.emit()
		queue_free()
