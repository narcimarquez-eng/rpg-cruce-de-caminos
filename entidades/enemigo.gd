class_name Enemigo
extends CharacterBody3D
## Enemigo cuerpo a cuerpo: guarda su sitio, persigue a quien se acerca y avisa antes de golpear.
## Los números de cada uno están en Bestiario.

signal cae
signal hace(que: String)      ## ve, amaga, tajo, paso, duele, muere: para sonido y polvo
signal provocado(si: bool)

enum Estado { GUARDIA, PERSIGUE, ATACA, HERIDO, VUELVE, MUERTO }

var f: Dictionary              ## su ficha del Bestiario
var objetivo: Jugador
var estado := Estado.GUARDIA
var vida := Vida.new()
var modelo: Node3D

var _ap: AnimationPlayer
var _t := 0.0
var _pega := false
var _espera := 0.0
var _entereza := 0.0           ## tras tambalearse aguanta un rato sin interrumpirse
var _casa := Vector3.ZERO
var _rumbo := 0.0
var _fase := 0.0
var _frio := 0.0               ## segundos que le quedan helado
var _ritmo := 1.0
var _a: Dictionary             ## el ataque en curso: el suyo o, cada tantos, `otro`
var _cuantos := 0
var _fuego := 0.0              ## segundos que le quedan ardiendo
var _quema := 0.0
var _aviso: MeshInstance3D     ## círculo que avisa de un golpe en área
var _fuerza := 1.0             ## los de los prólogos pegan menos: quien empieza no lleva armadura
var vela := 1.0               ## qué parte del daño le entra: baja mientras algo le protege
var _enfado := 0.0             ## si le disparan de lejos, va a por quien sea
var _saluda := 0.0             ## lo que le queda del saludo: ni anda ni ataca
var _saludado := false
var _ido := false
var _recarga := randf_range(0.5, 2.5)    ## lo que falta para poder volver a arrojar el arma

func _init(que := "orco", dureza := 1.0) -> void:
	f = Bestiario.FICHAS[que]
	collision_layer = 8
	collision_mask = 7
	floor_max_angle = 0.87
	floor_snap_length = 0.45
	add_to_group("enemigos")
	vida.tope = f["vida"] * dureza
	if dureza < 0.3:
		_fuerza = 0.6
	add_child(vida)
	var c := CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.radius = f["radio"]
	c.shape.height = f["alto"]
	c.position.y = f["alto"] / 2.0
	add_child(c)
	modelo = load("res://assets/modelos/entidades/%s.glb" % f["modelo"]).instantiate()
	modelo.scale = Vector3.ONE * f["escala"]
	add_child(modelo)
	if "vetas" in f:
		vetas(modelo, f["vetas"])
	if "empuna" in f:
		_empunar(f["empuna"])
	if "otro" in f:
		_aviso = MeshInstance3D.new()
		_aviso.material_override = Arte.circulo(f.get("aviso", Color(1.0, 0.25, 0.10)))
		_aviso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_aviso.visible = false
		add_child(_aviso)

## Las bestias de piel agrietada llevan el dibujo de lo que brilla en su segundo juego de UV.
static func vetas(m3: Node3D, tono: Color) -> void:
	for mi: MeshInstance3D in m3.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m: BaseMaterial3D = mi.mesh.surface_get_material(i)
			if m.emission_enabled:
				m.emission_on_uv2 = true
				m.emission = tono
				m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
				m.emission_energy_multiplier = 1.5

func _empunar(d: Dictionary) -> void:
	var s: Skeleton3D = modelo.find_children("*", "Skeleton3D", true, false)[0]
	var h := BoneAttachment3D.new()
	h.bone_name = d["hueso"]
	s.add_child(h)
	var m: Node3D = load("res://assets/modelos/entidades/%s.glb" % d["modelo"]).instantiate()
	m.position = d["en"]
	m.rotation_degrees = d["giro"]
	m.scale = Vector3.ONE * d["escala"]
	h.add_child(m)

func _ready() -> void:
	_casa = position
	_rumbo = modelo.rotation.y
	_ap = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for n in [f["quieto"], f["anda"], f.get("corre", f["anda"]), f.get("espera", f["quieto"])]:
		_ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_ap.play(f.get("espera", f["quieto"]))

## Punto del cuerpo al que se apunta.
func centro() -> Vector3:
	return global_position + Vector3.UP * f["alto"] * 0.6

func de_espaldas(a_quien: Vector3) -> bool:
	var a := a_quien - global_position
	return _frente().dot(Vector3(a.x, 0, a.z).normalized()) < -0.3

func helar(segundos: float) -> void:
	_frio = segundos
	_marcar(_ritmo)

## Quema poco a poco, sin hacerle tambalear.
func arder(segundos: float, cada: float) -> void:
	_fuego = segundos
	_quema = cada

func _quemarse(d: float) -> void:
	var antes := ceili(_fuego * 2.0)
	_fuego -= d
	if ceili(_fuego * 2.0) < antes:
		vida.quitar(_quema)
		Destello.en(modelo, Color(1.0, 0.45, 0.10))
		if not vida.viva():
			_morir()

func _marcar(ritmo: float) -> void:
	_ritmo = ritmo
	_ap.speed_scale = ritmo * (0.5 if _frio > 0.0 else 1.0)

## En grupo atacan por turnos.
func _me_toca() -> bool:
	for e in get_tree().get_nodes_in_group("enemigos"):
		if e != self and not "tiro" in e.f and e.estado == Estado.ATACA and e.global_position.distance_to(global_position) < 7.0:
			return false
	return true

func vivo() -> bool:
	return estado != Estado.MUERTO

func _physics_process(d: float) -> void:
	if _frio > 0.0:
		_frio -= d
		d *= 0.5
		if _frio <= 0.0:
			_marcar(_ritmo)
	if _fuego > 0.0 and vivo():
		_quemarse(d)
	_t += d
	_espera -= d
	_entereza -= d
	_enfado -= d
	_recarga -= d
	var h := Vector3(velocity.x, 0, velocity.z)
	var meta := Vector3.ZERO
	var a := objetivo.global_position - global_position if objetivo else Vector3.INF
	a.y = 0
	var lejos := a.length()
	var presa := objetivo != null and objetivo.vida.viva()
	match estado:
		Estado.GUARDIA:
			_animar(f.get("espera", f["quieto"]))
			if presa and lejos < f["ver"]:
				_alzarse()
				hace.emit("ve")
		Estado.PERSIGUE:
			if _saluda > 0.0:
				_saluda -= d
				_mirar(a, d)
			elif not presa or global_position.distance_to(_casa) > f["correa"] or (lejos > f["ver"] * 1.6 and _enfado <= 0.0):
				_pasar(Estado.VUELVE)
				provocado.emit(false)
			elif lejos < f["alcance"]:
				_mirar(a, d)
				if "tiro" in f and lejos < f["huye"]:
					meta = -a.normalized() * f["vuelve"]
					_moverse(-meta.length())
				else:
					_animar(f["quieto"])
				if _espera <= 0.0 and _de_frente(a, 0.7) and ("tiro" in f or _me_toca()):
					_pasar(Estado.ATACA)
					_pega = false
					_cuantos += 1
					_a = f["otro"] if "otro" in f and _cuantos % (3 if vida.actual > vida.tope * 0.5 else 2) == 0 else f
					_marcar(_a.get("ritmo", 1.0))
					_ap.play(_a["ataca"], 0.15)
					_ap.seek(_a["desde"])
					if "area" in _a:
						_aviso.mesh = Arte.tender(get_world_3d(), global_position, _a["area"])
					hace.emit("amaga")
			elif "arroja" in f and _recarga <= 0.0 and lejos > f["arroja"]["cerca"] and lejos < f["arroja"]["lejos"] and _de_frente(a, 0.95) and _me_toca() and _a_tiro():
				_a = f["arroja"]
				_recarga = _a["cada"] * randf_range(0.8, 1.4)
				for e in get_tree().get_nodes_in_group("enemigos"):       # de uno en uno: nunca una lluvia de hachas
					if e != self and "arroja" in e.f:
						e._recarga = maxf(e._recarga, 3.0)
				_pasar(Estado.ATACA)
				_pega = false
				_marcar(1.0)
				_ap.play(_a["ataca"], 0.15)
				_ap.seek(_a["desde"])
				hace.emit("amaga")
			else:
				_mirar(a, d)
				meta = a.normalized() * f["vel"] * (0.6 if lejos < f["alcance"] + 0.8 else 1.0)
				_moverse(meta.length())
		Estado.ATACA:
			if "area" in _a:
				_aviso.visible = not _pega
				_aviso.material_override.albedo_color.a = clampf(_t / float(_a["impacto"]) * 1.2, 0.25, 1.0)
			elif _t < _a["impacto"] * (0.95 if "tiro" in _a else 0.7):
				_mirar(a, d * 0.5)            # al final del gesto ya no corrige: ahí se esquiva
			elif _t < _a["impacto"] and lejos > 1.2:
				meta = _frente() * _a["empuje"]
			if not _pega and _t >= _a["impacto"]:
				_pega = true
				hace.emit("arroja" if "cada" in _a else "lanza" if "tiro" in _a else "arrasa" if "area" in _a else "tajo")
				if "area" in _a and "ascuas" in f:
					_prender()
				if "cada" in _a:
					_arrojar()
				elif "tiro" in _a:
					_lanzar()
				elif presa and (lejos < _a["area"] if "area" in _a else lejos < f["alcance"] + 0.45 and _de_frente(a, 0.5)):
					objetivo.recibir(_a["dano"] * _fuerza, global_position)
			if _t > _a["fin"]:
				_espera = f["descanso"] * randf_range(0.7, 1.4)
				_pasar(Estado.PERSIGUE)
		Estado.HERIDO:
			meta = h.move_toward(Vector3.ZERO, 9.0 * d)
			if _t > 0.6:
				_espera = 0.35
				_pasar(Estado.PERSIGUE)
		Estado.VUELVE:
			var c := _casa - global_position
			c.y = 0
			if presa and lejos < f["ver"] * 0.7 and c.length() < f["correa"] * 0.6:
				_pasar(Estado.PERSIGUE)
				provocado.emit(true)
			elif c.length() < 0.6 or _t > 25.0:
				modelo.rotation.y = _rumbo
				vida.curar(vida.tope)
				_pasar(Estado.GUARDIA)
			else:
				_mirar(c, d)
				meta = c.normalized() * f["vuelve"]
				_moverse(f["vuelve"])
		Estado.MUERTO:
			if "niebla" in f:
				if _t > 90.0:                     # por si nadie le despide
					irse()
				return
			if _t > 5.0:
				modelo.position.y -= 0.35 * d     # la tierra se lo lleva
				if _t > 9.0:
					queue_free()
			return
	if _frio > 0.0:
		meta *= 0.5
	h = meta if estado == Estado.HERIDO else h.move_toward(meta, 14.0 * d)
	if Terreno.al_vacio(global_position, h.normalized()):
		h = Vector3.ZERO
	velocity = Vector3(h.x, maxf(velocity.y - 18.0 * d, -30.0), h.z)
	if position.y < Terreno.mar and Terreno.actual.hondo > -INF:       # lo empujaron abajo: vuelve a donde estaba
		position = _casa
		reset_physics_interpolation()
	var antes := position
	move_and_slide()
	if position.y < Terreno.mar - 0.7 and position.y < antes.y:       # no se mete donde cubre
		position = antes

func _lanzar() -> void:
	var desde := global_position + Vector3.UP * 1.5 + _frente() * 0.8
	var s: Skeleton3D = modelo.find_children("*", "Skeleton3D", true, false)[0]
	var cristal := s.find_bone("Cristal")          # el del bastón, si lo lleva y no tiene a su presa encima
	if cristal >= 0 and global_position.distance_to(objetivo.global_position) > 2.5:
		desde = s.global_transform * s.get_bone_global_pose(cristal).origin
	var o := Orbe.new(objetivo, objetivo.global_position + Vector3.UP - desde, f["dano"], f["tiro"])
	o.position = desde
	get_parent().add_child(o)

## ¿Le ve sin una pared ni una loma de por medio?
func _a_tiro() -> bool:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.7, objetivo.global_position + Vector3.UP * 1.1, Aldea.CAPA_MUNDO)).is_empty()

## El arma sale de la mano. El propio clip la esconde y saca otra de la espalda.
func _arrojar() -> void:
	var s: Skeleton3D = modelo.find_children("*", "Skeleton3D", true, false)[0]
	var desde := s.global_transform * s.get_bone_global_pose(s.find_bone("RightHand")).origin
	var o := Hacha.new(objetivo, objetivo.global_position + Vector3.UP * 1.1 - desde, _a["dano"] * _fuerza, modelo)
	o.position = desde
	o.scale = modelo.scale
	get_parent().add_child(o)

## Deja un corro de fuegos alrededor: hay que buscar los huecos.
func _prender() -> void:
	var gira := randf() * TAU
	for i in 6:
		var o := Ascuas.new(objetivo)
		var u := Vector2.from_angle(gira + TAU * i / 6.0) * (3.4 if i % 2 else 5.4)
		var p := global_position + Vector3(u.x, 0, u.y)
		var q := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 3.0, p + Vector3.DOWN * 4.0, Aldea.CAPA_MUNDO))
		o.position = q["position"] if q else p
		get_parent().add_child(o)

func recibir(dano: float, desde: Vector3) -> void:
	if not vivo():
		return
	_enfado = 6.0
	var para: bool = "escudo" in f and estado in [Estado.GUARDIA, Estado.PERSIGUE, Estado.VUELVE] and not de_espaldas(desde)
	if para:
		dano *= f["escudo"]
		hace.emit("para")
	vida.quitar(dano * vela)
	Destello.en(modelo, Color(0.55, 0.30, 1.0) if vela < 0.6 else Color.WHITE)
	if not vida.viva():
		_morir()
		return
	if estado in [Estado.GUARDIA, Estado.VUELVE]:
		_alzarse()
	if _entereza <= 0.0 and not para:
		_entereza = f["entereza"]
		var e := global_position - desde
		e.y = 0
		velocity = e.normalized() * 3.0
		_pasar(Estado.HERIDO)
		_saluda = 0.0
		_marcar(1.0)
		_ap.play("Hit", 0.05)
		hace.emit("duele")
		_ap.seek(0.0)

## Empieza a pelear y avisa a los suyos.
func _alzarse() -> void:
	_pasar(Estado.PERSIGUE)
	_enfado = maxf(_enfado, 4.0)
	if "saluda" in f and not _saludado:
		_saludado = true
		_saluda = f["saluda"]
		_marcar(1.0)
		_ap.play("Saluda", 0.25)
	provocado.emit(true)
	for e: Enemigo in get_tree().get_nodes_in_group("enemigos"):
		if e.estado == Estado.GUARDIA and e.global_position.distance_to(global_position) < 9.0:
			e._alzarse()

func _morir() -> void:
	_pasar(Estado.MUERTO)
	_frio = 0.0
	_fuego = 0.0
	collision_layer = 0
	_marcar(1.0)
	_ap.play("Death", 0.1)
	hace.emit("muere")
	remove_from_group("enemigos")
	provocado.emit(false)
	cae.emit()

## Se va como se va la niebla: se deshace grano a grano y no deja cuerpo.
func irse() -> void:
	if _ido:
		return
	_ido = true
	hace.emit("niebla")
	var t := create_tween().set_parallel()
	for mi: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mi.mesh.get_surface_count():
			var m: BaseMaterial3D = mi.get_active_material(i).duplicate()
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
			mi.set_surface_override_material(i, m)
			t.tween_property(m, "albedo_color:a", 0.0, 2.6)
	t.chain().tween_callback(queue_free)

## El cuerpo encantado se encoge y desaparece.
func deshacer() -> void:
	var t := create_tween()
	t.tween_property(modelo, "scale", Vector3.ONE * 0.02, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(queue_free)

func _pasar(n: Estado) -> void:
	if _aviso:
		_aviso.visible = false
	if estado == Estado.ATACA and "cada" in _a:      # si le cortan el lanzamiento, que no se quede sin arma
		var s: Skeleton3D = modelo.find_children("*", "Skeleton3D", true, false)[0]
		s.set_bone_pose_scale(s.find_bone("Hacha"), Vector3.ONE)
	estado = n
	_t = 0.0

## Con `v` negativa anda de espaldas.
func _moverse(v: float) -> void:
	if "corre" in f and v > 2.5:
		_animar(f["corre"], v / f["paso_corre"])
	else:
		_animar(f["anda"], v / f["paso"])

func _animar(n: String, ritmo := 1.0) -> void:
	if _ap.assigned_animation != n:
		_ap.play(n, 0.2)
	_marcar(ritmo)
	if n != f["quieto"] and n != f.get("espera"):
		var f := fposmod(_ap.current_animation_position / _ap.current_animation_length * f["pasos"], 1.0)
		if absf(f - _fase) > 0.5:
			hace.emit("paso")
		_fase = f

func _frente() -> Vector3:
	return Vector3(sin(modelo.rotation.y), 0, cos(modelo.rotation.y))

func _de_frente(a: Vector3, coseno: float) -> bool:
	return a.length() < 0.5 or _frente().dot(a.normalized()) > coseno

func _mirar(a: Vector3, d: float) -> void:
	if a.length() > 0.05:
		modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(a.x, a.z), 1.0 - exp(-7.0 * d))
