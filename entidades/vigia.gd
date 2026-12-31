class_name Vigia
extends Node3D
## Quien vigila: va y viene por su ronda y enseña en el suelo hasta dónde alcanza a ver. No pelea; si te ve, avisa.

signal visto

const LARGO := 8.0
const ABRE := 0.52             ## medio ángulo de la vista, en radianes
const TARDA := 0.55            ## segundos en darse cuenta
var objetivo: Jugador
var terreno: Terreno
var ronda: Array = []          ## puntos por los que pasa, ida y vuelta
var _i := 0
var _paso := 1
var _para := 0.0
var _duda := 0.0
var _rumbo := 0.0
var _modelo: Node3D
var _ap: AnimationPlayer
var _luz := MeshInstance3D.new()
var _malla := ImmediateMesh.new()
var _tono := StandardMaterial3D.new()

func _init(por: Array, quien: Jugador, suelo: Terreno) -> void:
	ronda = por
	objetivo = quien
	terreno = suelo
	_modelo = load("res://assets/modelos/entidades/cobradora.glb").instantiate()
	Enemigo.vetas(_modelo, Bestiario.FICHAS["cobradora"]["vetas"])
	_modelo.scale = Vector3.ONE * Afueras.CUERPO
	add_child(_modelo)
	_ap = _modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for n in ["Sentada", "Vigila", "Walk"]:
		_ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_tono.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tono.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_tono.vertex_color_use_as_albedo = true
	_tono.cull_mode = BaseMaterial3D.CULL_DISABLED
	_luz.mesh = _malla
	_luz.top_level = true
	_luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_luz)

func _ready() -> void:
	position = _en(ronda[0])
	_rumbo = _hacia(ronda[1])
	_ap.play("Walk")

func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, maxf(terreno.altura(p.x, p.y), -0.15), p.y)

func _hacia(p: Vector2) -> float:
	return atan2(p.x - position.x, p.y - position.z)

func _physics_process(d: float) -> void:
	var meta: Vector2 = ronda[_i]
	var aqui := Vector2(position.x, position.z)
	if _duda > 0.0:                     # ha notado algo: se yergue de golpe
		_poner("Sentada")
	elif _para > 0.0:                   # al final de la ronda mira a los lados antes de volver
		_para -= d
		_rumbo += sin(_para * 2.6) * 0.9 * d
		_poner("Vigila")
	elif aqui.distance_to(meta) < 0.15:
		if (_i == 0 and _paso < 0) or (_i == ronda.size() - 1 and _paso > 0):
			_paso = -_paso
			_para = 2.2
		_i = clampi(_i + _paso, 0, ronda.size() - 1)
	else:
		_poner("Walk")
		position = _en(aqui.move_toward(meta, 1.25 * d))
		_rumbo = rotate_toward(_rumbo, _hacia(meta), 2.4 * d)
	_modelo.rotation.y = _rumbo
	_duda = clampf(_duda + (d if ve() else -d * 0.7), 0.0, TARDA)
	if _duda >= TARDA:
		_duda = 0.0
		visto.emit()
	_pintar()

func _poner(n: String) -> void:
	if _ap.assigned_animation != n:
		_ap.play(n, 0.25)

## Si tiene al jugador delante y nada los tapa.
func ve() -> bool:
	var a := objetivo.global_position - global_position
	var l := Vector2(a.x, a.z).length()
	if l > LARGO or (l > 1.3 and absf(angle_difference(_rumbo, atan2(a.x, a.z))) > ABRE):
		return false
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.7, objetivo.global_position + Vector3.UP * 0.7, Aldea.CAPA_MUNDO | Aldea.CAPA_ESTORBO)
	q.exclude = [objetivo.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func _pintar() -> void:
	_malla.clear_surfaces()
	if global_position.distance_to(objetivo.global_position) > 45.0:
		return
	var c := Color(1.0, 0.3, 0.06, 0.55).lerp(Color(1.0, 0.0, 0.02, 0.85), _duda / TARDA)
	var red: Array[Vector3] = []              # 11 radios por 9 pasos, pegados al suelo
	for k in 11:
		var g := _rumbo - ABRE + k * ABRE / 5.0
		for f in 9:
			var p := Vector2(global_position.x + sin(g) * LARGO * f / 8.0, global_position.z + cos(g) * LARGO * f / 8.0)
			red.append(Vector3(p.x, maxf(terreno.altura(p.x, p.y), 0.0) + 0.15, p.y))
	_malla.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _tono)
	for k in 10:
		for f in 8:
			for q: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
				_malla.surface_set_color(Color(c, c.a * (1.0 - 0.07 * (f + q.y))))
				_malla.surface_add_vertex(red[(k + q.x) * 9 + f + q.y])
	_malla.surface_end()
