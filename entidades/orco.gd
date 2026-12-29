class_name Orco
extends CharacterBody3D
## Orco de guerra: guarda su sitio, persigue a quien se acerca y avisa antes de golpear.

signal cae
signal hace(que: String)      ## ve, amaga, tajo, paso, duele, muere: para sonido y polvo
signal provocado(si: bool)

enum Estado { GUARDIA, PERSIGUE, ATACA, HERIDO, VUELVE, MUERTO }

const VER := 11.0              ## metros a los que descubre al jugador
const CORREA := 21.0           ## no se aleja más de su sitio
const ALCANCE := 2.2
const VEL := 2.7
const PASO := 1.55             ## m/s a los que el pie no patina en "Walk"
const DANO := 18.0
const DESDE := 0.35            ## el ataque se salta la guardia inicial
const IMPACTO := 0.80          ## segundos desde que empieza el gesto hasta el golpe
const FIN := 1.65
const DESCANSO := 0.9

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

func _init() -> void:
	collision_layer = 8
	collision_mask = 7
	floor_max_angle = 0.87
	floor_snap_length = 0.45
	add_to_group("enemigos")
	vida.tope = 130.0
	add_child(vida)
	var c := CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.radius = 0.5
	c.shape.height = 2.3
	c.position.y = 1.15
	add_child(c)
	modelo = load("res://assets/modelos/entidades/orco.glb").instantiate()
	add_child(modelo)

func _ready() -> void:
	_casa = position
	_rumbo = modelo.rotation.y
	_ap = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for n in ["Idle", "Walk"]:
		_ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_ap.play("Idle")

func vivo() -> bool:
	return estado != Estado.MUERTO

func _physics_process(d: float) -> void:
	_t += d
	_espera -= d
	_entereza -= d
	var h := Vector3(velocity.x, 0, velocity.z)
	var meta := Vector3.ZERO
	var a := objetivo.global_position - global_position if objetivo else Vector3.INF
	a.y = 0
	var lejos := a.length()
	var presa := objetivo != null and objetivo.vida.viva()
	match estado:
		Estado.GUARDIA:
			_animar("Idle")
			if presa and lejos < VER:
				_pasar(Estado.PERSIGUE)
				provocado.emit(true)
				hace.emit("ve")
		Estado.PERSIGUE:
			if not presa or global_position.distance_to(_casa) > CORREA or lejos > VER * 1.6:
				_pasar(Estado.VUELVE)
				provocado.emit(false)
			elif lejos < ALCANCE:
				_mirar(a, d)
				_animar("Idle")
				if _espera <= 0.0 and _de_frente(a, 0.7):
					_pasar(Estado.ATACA)
					_pega = false
					_ap.speed_scale = 1.0
					_ap.play("Attack", 0.15)
					_ap.seek(DESDE)
					hace.emit("amaga")
			else:
				_mirar(a, d)
				meta = a.normalized() * VEL * (0.6 if lejos < ALCANCE + 0.8 else 1.0)
				_animar("Walk", meta.length() / PASO)
		Estado.ATACA:
			if _t < IMPACTO * 0.7:
				_mirar(a, d * 0.5)            # al final del gesto ya no corrige: ahí se esquiva
			elif _t < IMPACTO and lejos > 1.2:
				meta = _frente() * 2.2
			if not _pega and _t >= IMPACTO:
				_pega = true
				hace.emit("tajo")
				if presa and lejos < ALCANCE + 0.45 and _de_frente(a, 0.5):
					objetivo.recibir(DANO, global_position)
			if _t > FIN:
				_espera = DESCANSO * randf_range(0.7, 1.4)
				_pasar(Estado.PERSIGUE)
		Estado.HERIDO:
			meta = h.move_toward(Vector3.ZERO, 9.0 * d)
			if _t > 0.6:
				_espera = 0.35
				_pasar(Estado.PERSIGUE)
		Estado.VUELVE:
			var c := _casa - global_position
			c.y = 0
			if presa and lejos < VER * 0.7 and c.length() < CORREA * 0.6:
				_pasar(Estado.PERSIGUE)
				provocado.emit(true)
			elif c.length() < 0.6 or _t > 25.0:
				modelo.rotation.y = _rumbo
				vida.curar(vida.tope)
				_pasar(Estado.GUARDIA)
			else:
				_mirar(c, d)
				meta = c.normalized() * PASO
				_animar("Walk")
		Estado.MUERTO:
			if _t > 5.0:
				modelo.position.y -= 0.35 * d     # la tierra se lo lleva
				if _t > 9.0:
					queue_free()
			return
	h = meta if estado == Estado.HERIDO else h.move_toward(meta, 14.0 * d)
	velocity = Vector3(h.x, maxf(velocity.y - 18.0 * d, -30.0), h.z)
	move_and_slide()

func recibir(dano: float, desde: Vector3) -> void:
	if not vivo():
		return
	vida.quitar(dano)
	Destello.en(modelo)
	if not vida.viva():
		_pasar(Estado.MUERTO)
		collision_layer = 0
		_ap.speed_scale = 1.0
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
		_entereza = 2.2
		var e := global_position - desde
		e.y = 0
		velocity = e.normalized() * 3.0
		_pasar(Estado.HERIDO)
		_ap.speed_scale = 1.0
		_ap.play("Hit", 0.05)
		hace.emit("duele")
		_ap.seek(0.0)

func _pasar(n: Estado) -> void:
	estado = n
	_t = 0.0

func _animar(n: String, ritmo := 1.0) -> void:
	if _ap.assigned_animation != n:
		_ap.play(n, 0.2)
	_ap.speed_scale = ritmo
	if n == "Walk":
		var f := fposmod(_ap.current_animation_position / _ap.current_animation_length * 2.0, 1.0)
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
