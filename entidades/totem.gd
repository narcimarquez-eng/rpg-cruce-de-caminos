class_name Totem
extends Node3D
## Un tótem del chamán. De él salen llamas que dan vueltas a ras de suelo: se saltan. Al arrancarlo se apagan.

signal quema

const LARGO := 8.0
const DENTRO := 0.9
const ALTO := 0.5                      ## por encima de esto, la llama pasa por debajo
const DANO := 9.0

var brazos := 1
var vel := 1.3                         ## radianes por segundo
var jugador: Jugador
var vivo := true
var _giro := 0.0
var _haz: Array[MeshInstance3D] = []
var _espera := 0.0
var _toca := 0.0
var _m: Node3D
var _terreno: Terreno
var suena := func(_que: String, _db: float) -> void: pass

func _init(quien: Jugador, suelo: Terreno, cuantos: int, ritmo: float) -> void:
	jugador = quien
	_terreno = suelo
	brazos = cuantos
	vel = ritmo
	_m = Troncos._pieza("totem")
	add_child(_m)
	for mi: MeshInstance3D in _m.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i).resource_name == "runa":
				var m := StandardMaterial3D.new()
				m.albedo_color = Color(0.5, 0.2, 1.0)
				m.emission_enabled = true
				m.emission = Color(0.55, 0.22, 1.0)
				m.emission_energy_multiplier = 2.6
				mi.set_surface_override_material(i, m)
	var c := CollisionShape3D.new()
	c.shape = CylinderShape3D.new()
	c.shape.radius = 0.6
	c.shape.height = 3.0
	c.position.y = 1.5
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_ESTORBO
	s.add_child(c)
	add_child(s)
	# Una tira de llamas por brazo: el mismo fuego de los braseros, en violeta y en fila
	for i in brazos:
		var q := QuadMesh.new()
		q.size = Vector2(LARGO - DENTRO, 0.95)
		q.center_offset = Vector3((LARGO + DENTRO) / 2.0, 0.42, 0)
		var m := ShaderMaterial.new()
		m.shader = load("res://materiales/llama_rasa.gdshader")
		m.set_shader_parameter("ruido", load("res://assets/terreno/ruido.png"))
		q.material = m
		var o := MeshInstance3D.new()
		o.mesh = q
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o.extra_cull_margin = 4.0
		add_child(o)
		_haz.append(o)
		# y su resplandor en el suelo, para verla venir desde arriba
		var p := PlaneMesh.new()
		p.size = Vector2(LARGO - DENTRO, 1.5)
		p.center_offset = Vector3((LARGO + DENTRO) / 2.0, 0.10, 0)
		var n := ShaderMaterial.new()
		n.shader = load("res://materiales/llama_suelo.gdshader")
		p.material = n
		var e := MeshInstance3D.new()
		e.mesh = p
		e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o.add_child(e)

func arrancar() -> void:
	vivo = false
	for h in _haz:
		h.hide()
	var t := create_tween()
	t.tween_property(_m, "position:y", 0.5, 0.35).set_trans(Tween.TRANS_BACK)
	t.tween_property(_m, "rotation:x", 1.45, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_m, "position:y", 0.35, 0.7)

func _physics_process(d: float) -> void:
	if not vivo:
		return
	_giro = fposmod(_giro + vel * d, TAU)
	_espera -= d
	_toca -= d
	var a := jugador.position - position
	var l := Vector2(a.x, a.z).length()
	if _toca < 0.0 and l < 40.0:
		_toca = 0.75
		suena.call("tambor", -4.0)
	for i in brazos:
		var g := _giro + TAU * i / brazos
		var u := Vector3(cos(g), 0, -sin(g))
		var p := position + u * LARGO * 0.6
		_haz[i].basis = Basis(Vector3.UP, g) * Basis(Vector3.BACK, atan2(_terreno.altura(p.x, p.z) - position.y, LARGO * 0.6))
		if _espera > 0.0 or l < DENTRO or l > LARGO or not jugador.vida.viva():
			continue
		var fuera := absf(a.x * u.z - a.z * u.x)
		if a.x * u.x + a.z * u.z > 0.0 and fuera < 0.30 and jugador.position.y - _terreno.altura(jugador.position.x, jugador.position.z) < ALTO:
			_espera = 1.0
			jugador.recibir(DANO, position)
			quema.emit()
