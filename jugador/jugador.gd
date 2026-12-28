class_name Jugador
extends CharacterBody3D
## Movimiento del protagonista: caminar, correr, saltar y esquivar.

enum Estado { SUELO, AIRE, ATERRIZA, ESQUIVA }

const CORRER := 4.9
const ACELERA := 16.0
const FRENA := 22.0
const GIRO := 11.0
const GRAVEDAD := 18.0
const SALTO := 5.2
const COYOTE := 0.12          ## margen para saltar justo después de un borde
const MEMORIA := 0.15         ## un botón pulsado un poco antes también cuenta
const ESQUIVA_VEL := 6.4
const ESQUIVA_RUEDA := 0.60   ## segundos de avance
const ESQUIVA_FIN := 0.80
const LIMITE := 60.0

@export var modelo: Node3D
@export var animador: Animador
var mandos: Mandos
var camara: CamaraTercera
var estado := Estado.SUELO

var _t := 0.0
var _sin_suelo := 0.0
var _quiere_salto := 0.0
var _quiere_esquiva := 0.0
var _dir_esquiva := Vector3.FORWARD

func _ready() -> void:
	animador.preparar(modelo)

func conectar(m: Mandos, c: CamaraTercera) -> void:
	mandos = m
	camara = c
	m.saltar.connect(func(): _quiere_salto = MEMORIA)
	m.esquivar.connect(func(): _quiere_esquiva = MEMORIA)

func mirada() -> Vector3:
	return Vector3(sin(modelo.rotation.y), 0, cos(modelo.rotation.y))

func _physics_process(d: float) -> void:
	if mandos == null:
		return
	_t += d
	_quiere_salto -= d
	_quiere_esquiva -= d
	_sin_suelo = 0.0 if is_on_floor() else _sin_suelo + d
	var e := mandos.direccion()
	var deseo := Vector3(e.x, 0, e.y).rotated(Vector3.UP, camara.giro)
	match estado:
		Estado.SUELO, Estado.ATERRIZA:
			_andar(deseo, d, 1.0)
			if estado == Estado.ATERRIZA and (deseo.length() > 0.1 or _t > 0.55):
				_pasar(Estado.SUELO)
			if _quiere_esquiva > 0.0 and _sin_suelo < COYOTE:
				_esquivar(deseo)
			elif _quiere_salto > 0.0 and _sin_suelo < COYOTE:
				_saltar()
			elif _sin_suelo > 0.25:
				_pasar(Estado.AIRE)
				animador.accion("jump", 0.3, 1.0, 0.2)
			elif estado == Estado.SUELO:
				animador.mover(Vector2(velocity.x, velocity.z).length())
		Estado.AIRE:
			_andar(deseo, d, 0.35)
			animador.aire(0.45)
			if is_on_floor() and _t > 0.1:
				_pasar(Estado.ATERRIZA)
				animador.accion("jump", 0.6, 1.3, 0.08)
		Estado.ESQUIVA:
			var v := ESQUIVA_VEL * (1.0 - smoothstep(ESQUIVA_RUEDA * 0.7, ESQUIVA_FIN, _t))
			velocity.x = _dir_esquiva.x * v
			velocity.z = _dir_esquiva.z * v
			_girar(_dir_esquiva, d * 2.0)
			if _t > ESQUIVA_FIN and (deseo.length() > 0.1 or _t > 1.1):
				_pasar(Estado.SUELO)
	velocity.y = maxf(velocity.y - GRAVEDAD * d, -30.0)
	move_and_slide()
	position.x = clampf(position.x, -LIMITE, LIMITE)
	position.z = clampf(position.z, -LIMITE, LIMITE)

func _andar(deseo: Vector3, d: float, control: float) -> void:
	var fuerza := deseo.length()
	# Media palanca es un paso tranquilo; a fondo, carrera
	var meta := deseo.normalized() * (fuerza * CORRER if fuerza > 0.1 else 0.0)
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(meta, (ACELERA if fuerza > 0.1 else FRENA) * control * d)
	velocity.x = h.x
	velocity.z = h.z
	if fuerza > 0.1:
		_girar(deseo, d * control)

func _girar(hacia: Vector3, d: float) -> void:
	modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(hacia.x, hacia.z), 1.0 - exp(-GIRO * d))

func _saltar() -> void:
	_quiere_salto = 0.0
	velocity.y = SALTO
	_pasar(Estado.AIRE)
	animador.accion("jump", 0.08, 1.0, 0.06)

func _esquivar(deseo: Vector3) -> void:
	_quiere_esquiva = 0.0
	_dir_esquiva = deseo.normalized() if deseo.length() > 0.1 else mirada()
	_pasar(Estado.ESQUIVA)
	animador.accion("dodge", 0.0, 1.0, 0.06)

func _pasar(nuevo: Estado) -> void:
	estado = nuevo
	_t = 0.0
