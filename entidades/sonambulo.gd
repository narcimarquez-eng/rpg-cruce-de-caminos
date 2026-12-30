class_name Sonambulo
extends Punto
## Un vecino dormido que sube hacia el portón. Al tocarlo despierta y vuelve por donde vino. Sin ruta, duerme de pie.

signal llega

const SUBE := 1.3
const BAJA := 2.3
var ruta: Array = []
var terreno: Terreno
var despierto := false
var quieto := func() -> bool: return false
var _i := 0
var _modelo: Node3D
var _ap: AnimationPlayer

func _init(como: String, modelo: String, por: Array, quien: Jugador, suelo: Terreno) -> void:
	super(como, quien)
	ruta = por
	terreno = suelo
	_modelo = load("res://assets/modelos/entidades/%s.glb" % modelo).instantiate()
	add_child(_modelo)
	for mi: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		mi.visibility_range_end = 70.0 if por.size() > 1 else 40.0
	_ap = Gestos.crear(_modelo)
	_ap.get_animation_library("").add_animation("anda", Gestos.dormido(_modelo))
	_ap.get_animation_library("").add_animation("duerme", Gestos.dormido(_modelo, false))
	for n in ["idle", "anda", "duerme"]:
		_ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR

func _ready() -> void:
	_poner_en(ruta[0])
	_ap.play("anda" if ruta.size() > 1 else "duerme")
	_ap.advance(randf() * 2.0)

func _poner_en(p: Vector2) -> void:
	position = Vector3(p.x, terreno.altura(p.x, p.y), p.y)

func otra_vez() -> void:
	_i = 0
	_poner_en(ruta[0])
	reset_physics_interpolation()

func despertar() -> void:
	despierto = true
	activo = false
	_ap.play("idle", 0.3)
	await get_tree().create_timer(1.2).timeout
	_ap.play("anda", 0.3)
	_ap.speed_scale = 1.7

func _physics_process(d: float) -> void:
	if ruta.size() < 2 or quieto.call() or (despierto and _ap.assigned_animation == "idle"):
		return
	var meta: Vector2 = ruta[_i]
	var a := Vector2(position.x, position.z)
	if a.distance_to(meta) < 0.2:
		_i += -1 if despierto else 1
		if _i < 0:
			hide()
			set_physics_process(false)
		elif _i == ruta.size():
			_i = 0
			llega.emit()
		_i = maxi(_i, 0)
		return
	_poner_en(a.move_toward(meta, (BAJA if despierto else SUBE) * d))
	rotation.y = rotate_toward(rotation.y, atan2(meta.x - a.x, meta.y - a.y), 3.0 * d)
