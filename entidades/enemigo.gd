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
var _enfado := 0.0             ## si le disparan de lejos, va a por quien sea

func _init(que := "orco") -> void:
	f = Bestiario.FICHAS[que]
	collision_layer = 8
	collision_mask = 7
	floor_max_angle = 0.87
	floor_snap_length = 0.45
	add_to_group("enemigos")
	vida.tope = f["vida"]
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

func _ready() -> void:
	_casa = position
	_rumbo = modelo.rotation.y
	_ap = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for n in [f["quieto"], f["anda"], f.get("corre", f["anda"])]:
		_ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_ap.play(f["quieto"])

## Punto del cuerpo al que se apunta.
func centro() -> Vector3:
	return global_position + Vector3.UP * f["alto"] * 0.6

func de_espaldas(a_quien: Vector3) -> bool:
	var a := a_quien - global_position
	return _frente().dot(Vector3(a.x, 0, a.z).normalized()) < -0.3

func helar(segundos: float) -> void:
	_frio = segundos
	_marcar(_ritmo)

func _marcar(ritmo: float) -> void:
	_ritmo = ritmo
	_ap.speed_scale = ritmo * (0.5 if _frio > 0.0 else 1.0)

## En grupo atacan por turnos.
func _me_toca() -> bool:
	for e in get_tree().get_nodes_in_group("enemigos"):
		if e != self and e.estado == Estado.ATACA and e.global_position.distance_to(global_position) < 7.0:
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
	_t += d
	_espera -= d
	_entereza -= d
	_enfado -= d
	var h := Vector3(velocity.x, 0, velocity.z)
	var meta := Vector3.ZERO
	var a := objetivo.global_position - global_position if objetivo else Vector3.INF
	a.y = 0
	var lejos := a.length()
	var presa := objetivo != null and objetivo.vida.viva()
	match estado:
		Estado.GUARDIA:
			_animar(f["quieto"])
			if presa and lejos < f["ver"]:
				_pasar(Estado.PERSIGUE)
				provocado.emit(true)
				hace.emit("ve")
		Estado.PERSIGUE:
			if not presa or global_position.distance_to(_casa) > f["correa"] or (lejos > f["ver"] * 1.6 and _enfado <= 0.0):
				_pasar(Estado.VUELVE)
				provocado.emit(false)
			elif lejos < f["alcance"]:
				_mirar(a, d)
				_animar(f["quieto"])
				if _espera <= 0.0 and _de_frente(a, 0.7) and _me_toca():
					_pasar(Estado.ATACA)
					_pega = false
					_marcar(1.0)
					_ap.play(f["ataca"], 0.15)
					_ap.seek(f["desde"])
					hace.emit("amaga")
			else:
				_mirar(a, d)
				meta = a.normalized() * f["vel"] * (0.6 if lejos < f["alcance"] + 0.8 else 1.0)
				_moverse(meta.length())
		Estado.ATACA:
			if _t < f["impacto"] * 0.7:
				_mirar(a, d * 0.5)            # al final del gesto ya no corrige: ahí se esquiva
			elif _t < f["impacto"] and lejos > 1.2:
				meta = _frente() * f["empuje"]
			if not _pega and _t >= f["impacto"]:
				_pega = true
				hace.emit("tajo")
				if presa and lejos < f["alcance"] + 0.45 and _de_frente(a, 0.5):
					objetivo.recibir(f["dano"], global_position)
			if _t > f["fin"]:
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
			if _t > 5.0:
				modelo.position.y -= 0.35 * d     # la tierra se lo lleva
				if _t > 9.0:
					queue_free()
			return
	if _frio > 0.0:
		meta *= 0.5
	h = meta if estado == Estado.HERIDO else h.move_toward(meta, 14.0 * d)
	velocity = Vector3(h.x, maxf(velocity.y - 18.0 * d, -30.0), h.z)
	move_and_slide()

func recibir(dano: float, desde: Vector3) -> void:
	if not vivo():
		return
	_enfado = 6.0
	vida.quitar(dano)
	Destello.en(modelo)
	if not vida.viva():
		_pasar(Estado.MUERTO)
		_frio = 0.0
		collision_layer = 0
		_marcar(1.0)
		_ap.play("Death", 0.1)
		hace.emit("muere")
		remove_from_group("enemigos")
		provocado.emit(false)
		cae.emit()
		return
	if estado in [Estado.GUARDIA, Estado.VUELVE]:
		provocado.emit(true)
		_pasar(Estado.PERSIGUE)
	if _entereza <= 0.0:
		_entereza = f["entereza"]
		var e := global_position - desde
		e.y = 0
		velocity = e.normalized() * 3.0
		_pasar(Estado.HERIDO)
		_marcar(1.0)
		_ap.play("Hit", 0.05)
		hace.emit("duele")
		_ap.seek(0.0)

func _pasar(n: Estado) -> void:
	estado = n
	_t = 0.0

func _moverse(v: float) -> void:
	if "corre" in f and v > 2.5:
		_animar(f["corre"], v / f["paso_corre"])
	else:
		_animar(f["anda"], v / f["paso"])

func _animar(n: String, ritmo := 1.0) -> void:
	if _ap.assigned_animation != n:
		_ap.play(n, 0.2)
	_marcar(ritmo)
	if n != f["quieto"]:
		var f := fposmod(_ap.current_animation_position / _ap.current_animation_length * f["pasos"], 1.0)
		if f < _fase:
			hace.emit("paso")
		_fase = f

func _frente() -> Vector3:
	return Vector3(sin(modelo.rotation.y), 0, cos(modelo.rotation.y))

func _de_frente(a: Vector3, coseno: float) -> bool:
	return a.length() < 0.5 or _frente().dot(a.normalized()) > coseno

func _mirar(a: Vector3, d: float) -> void:
	if a.length() > 0.05:
		modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(a.x, a.z), 1.0 - exp(-7.0 * d))
