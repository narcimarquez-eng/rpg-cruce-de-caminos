class_name Jugador
extends CharacterBody3D
## Movimiento del protagonista: caminar, correr, saltar, esquivar y combatir.

signal caido
signal acierto(fuerte: bool, donde: Vector3)
signal herido
signal hace(que: String)      ## paso, carrera, salto, aterriza, esquiva, tajo: para sonido y polvo

enum Estado { SUELO, AIRE, ATERRIZA, ESQUIVA, ATACA, HERIDO, MUERTO }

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
const INTOCABLE := 0.52       ## durante la esquiva no recibe golpes
const LIMITE := 60.0
# Tajo y golpe fuerte encadenado: impacto = cuándo corta; enlace = desde cuándo se puede encadenar
const GOLPES := [
	{"anim": "normal_slash", "impacto": 0.27, "enlace": 0.50, "fin": 0.95, "dano": 14.0},
	{"anim": "normal_heavy", "impacto": 0.38, "enlace": 0.72, "fin": 1.05, "dano": 24.0},
]
const ALCANCE := 2.5
const BUSCA := 3.6            ## el golpe se orienta solo hacia un enemigo así de cerca

@export var modelo: Node3D
@export var animador: Animador
var mandos: Mandos
var camara: CamaraTercera
var estado := Estado.SUELO
var vida := Vida.new()
var filo := 1.0               ## multiplica el daño

var _t := 0.0
var _sin_suelo := 0.0
var _quiere_salto := 0.0
var _quiere_esquiva := 0.0
var _dir_esquiva := Vector3.FORWARD
var _quiere_ataque := 0.0
var _golpe := 0
var _corto := false
var _silbo := false
var _presa: Node3D
var _paz := 0.0               ## segundos sin combatir: entonces se recupera

func _ready() -> void:
	animador.preparar(modelo)
	animador.pisada.connect(func(corre: bool): hace.emit("carrera" if corre else "paso"))
	add_child(vida)

func conectar(m: Mandos, c: CamaraTercera) -> void:
	mandos = m
	camara = c
	m.saltar.connect(func(): _quiere_salto = MEMORIA)
	m.esquivar.connect(func(): _quiere_esquiva = MEMORIA)
	m.atacar.connect(func(): _quiere_ataque = 0.35)

func mirada() -> Vector3:
	return Vector3(sin(modelo.rotation.y), 0, cos(modelo.rotation.y))

func _physics_process(d: float) -> void:
	if mandos == null:
		return
	_t += d
	_quiere_salto -= d
	_quiere_esquiva -= d
	_quiere_ataque -= d
	_paz += d
	if _paz > 7.0 and vida.viva() and vida.actual < vida.tope:
		vida.curar(6.0 * d)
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
			elif _quiere_ataque > 0.0 and _sin_suelo < COYOTE:
				_atacar(0, deseo)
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
				hace.emit("aterriza")
				animador.accion("jump", 0.6, 1.3, 0.08)
		Estado.ESQUIVA:
			var v := ESQUIVA_VEL * (1.0 - smoothstep(ESQUIVA_RUEDA * 0.7, ESQUIVA_FIN, _t))
			velocity.x = _dir_esquiva.x * v
			velocity.z = _dir_esquiva.z * v
			_girar(_dir_esquiva, d * 2.0)
			if _t > ESQUIVA_FIN * 0.85 and _quiere_ataque > 0.0:
				_atacar(0, deseo)
			elif _t > ESQUIVA_FIN and (deseo.length() > 0.1 or _t > 1.1):
				_pasar(Estado.SUELO)
		Estado.ATACA:
			_golpear(deseo, d)
		Estado.HERIDO:
			_frenar(d)
			if _t > 0.42:
				_pasar(Estado.SUELO)
		Estado.MUERTO:
			_frenar(d)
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
	hace.emit("salto")

func _esquivar(deseo: Vector3) -> void:
	_quiere_esquiva = 0.0
	_dir_esquiva = deseo.normalized() if deseo.length() > 0.1 else mirada()
	_pasar(Estado.ESQUIVA)
	animador.accion("dodge", 0.0, 1.0, 0.06)
	hace.emit("esquiva")

func _frenar(d: float) -> void:
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(Vector3.ZERO, FRENA * 0.6 * d)
	velocity.x = h.x
	velocity.z = h.z

func _atacar(n: int, deseo: Vector3) -> void:
	_quiere_ataque = 0.0
	_golpe = n
	_corto = false
	_silbo = false
	_paz = 0.0
	_presa = _buscar(deseo)
	_pasar(Estado.ATACA)
	animador.accion(GOLPES[n]["anim"], 0.0, 1.0, 0.08)

## El enemigo cercano que mejor encaja con hacia dónde mira o empuja el jugador.
func _buscar(deseo: Vector3) -> Node3D:
	var hacia := deseo.normalized() if deseo.length() > 0.1 else mirada()
	var mejor: Node3D = null
	var nota := INF
	for e: Node3D in get_tree().get_nodes_in_group("enemigos"):
		var a := e.global_position - global_position
		a.y = 0
		if a.length() < BUSCA and (a.length() < 1.6 or hacia.dot(a.normalized()) > -0.2):
			var k := a.length() - hacia.dot(a.normalized())
			if k < nota:
				nota = k
				mejor = e
	return mejor

func _golpear(deseo: Vector3, d: float) -> void:
	var g: Dictionary = GOLPES[_golpe]
	var paso := Vector3.ZERO
	if _t < g["impacto"]:
		var hacia := deseo
		paso = mirada() * 1.6
		if is_instance_valid(_presa):
			hacia = _presa.global_position - global_position
			hacia.y = 0
			paso = mirada() * clampf((hacia.length() - 1.55) * 6.0, 0.0, 6.0)      # zancada justa para llegar
		if hacia.length() > 0.1:
			_girar(hacia, d * 1.6)
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(paso, 40.0 * d)
	velocity.x = h.x
	velocity.z = h.z
	if not _silbo and _t >= g["impacto"] - 0.09:
		_silbo = true
		hace.emit("tajo")
	if not _corto and _t >= g["impacto"]:
		_corto = true
		for e: Node3D in get_tree().get_nodes_in_group("enemigos"):
			var a := e.global_position - global_position
			if absf(a.y) < 1.5 and Vector2(a.x, a.z).length() < ALCANCE and mirada().dot(Vector3(a.x, 0, a.z).normalized()) > 0.35:
				e.recibir(g["dano"] * filo, global_position)
				acierto.emit(_golpe == 1, e.global_position + Vector3.UP * 1.25 - Vector3(a.x, 0, a.z).normalized() * 0.45)
	if _t >= g["enlace"]:
		if _quiere_esquiva > 0.0:
			_esquivar(deseo)
		elif _quiere_ataque > 0.0:
			_atacar((_golpe + 1) % GOLPES.size(), deseo)
		elif _t >= g["fin"] or (deseo.length() > 0.1 and _t > g["enlace"] + 0.12):
			_pasar(Estado.SUELO)

func recibir(dano: float, desde: Vector3) -> void:
	if not vida.viva() or (estado == Estado.ESQUIVA and _t < INTOCABLE):
		return
	_paz = 0.0
	vida.quitar(dano)
	herido.emit()
	Destello.en(modelo, Color(1.0, 0.25, 0.15))
	var e := global_position - desde
	e.y = 0
	velocity = e.normalized() * 3.5
	if vida.viva():
		_pasar(Estado.HERIDO)
		animador.accion("hit", 0.0, 1.2, 0.05)
	else:
		_pasar(Estado.MUERTO)
		animador.accion("death", 0.0, 1.0, 0.1)
		caido.emit()

func revivir(donde: Vector3) -> void:
	position = donde
	velocity = Vector3.ZERO
	reset_physics_interpolation()
	vida.curar(vida.tope)
	_pasar(Estado.SUELO)

func _pasar(nuevo: Estado) -> void:
	estado = nuevo
	_t = 0.0
