class_name Caida
extends Node3D
## Algo de lo guardado que cae del cielo: primero la sombra en el suelo y, un segundo después, el golpe.

const AVISA := 1.15
const RADIO := 2.1
const COSAS := ["pesa", "columna_rota", "jaula", "silla"]
var sigue := false
var _presa: Jugador
var _dano := 0.0
var _color: Color
var _t := 0.0
var _disco: MeshInstance3D
var _cosa: Node3D

func _init(presa: Jugador, dano: float, color: Color, tarda := 0.0) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_presa = presa
	_dano = dano
	_color = color
	_t = -tarda

func _empezar() -> void:
	if sigue:
		position = _presa.global_position
	var q := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 5.0, global_position + Vector3.DOWN * 5.0, Aldea.CAPA_MUNDO))
	if q.is_empty():
		queue_free()
		return
	position = q["position"]
	_disco = MeshInstance3D.new()
	_disco.mesh = Arte.tender(get_world_3d(), global_position, RADIO)
	_disco.material_override = Arte.circulo(_color)
	_disco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_disco)
	var n: String = COSAS[randi() % COSAS.size()]
	_cosa = load(Aldea.RUTA + n + ".glb").instantiate()
	GestorMateriales.vestir(_cosa, true)
	_cosa.scale = Vector3.ONE * (1.9 if n in ["pesa", "jaula"] else 0.9)
	_cosa.rotation = Vector3(randf() - 0.5, randf() * TAU, randf() - 0.5)
	_cosa.position.y = 26.0
	add_child(_cosa)

func _physics_process(d: float) -> void:
	_t += d
	if _t < 0.0:
		return
	if _disco == null:
		_empezar()
		return
	_disco.material_override.albedo_color.a = clampf(_t / AVISA, 0.25, 1.0)
	if _t < AVISA:
		_cosa.position.y = 26.0 * pow(1.0 - _t / AVISA, 1.0) - 0.2
	elif _disco.visible:
		_disco.visible = false
		var j := get_tree().current_scene as Juego
		if j:
			j.particulas.polvo(global_position, 1.8)
			j.sonido.en("golpe", global_position, -3.0, 0.7)
			j.camara.sacudir(0.05)
		var a := _presa.global_position - global_position
		if Vector2(a.x, a.z).length() < RADIO and absf(a.y) < 2.5:
			_presa.recibir(_dano, global_position)
	elif _t > AVISA + 0.8:
		_cosa.position.y -= 1.6 * d
		if _t > AVISA + 2.2:
			queue_free()
