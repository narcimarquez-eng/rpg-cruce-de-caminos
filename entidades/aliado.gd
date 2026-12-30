class_name Aliado
extends CharacterBody3D
## Otro héroe que acompaña: espera donde se le encuentra y, una vez unido, sigue al jugador y pelea a su lado.
## No cae ni estorba: los enemigos van a por el jugador.

const CERCA := 2.9
const LEJOS := 20.0            ## a esta distancia reaparece junto al jugador

signal hace(que: String)

var objetivo: Jugador
var nombre := ""
var hablando := false
var unido := false
var parte := 0.42              ## qué parte de su daño hace yendo de compañía
var lado := 0.0                ## por dónde sigue al jugador, si van varios
var espera := false            ## se queda donde está aunque el jugador se aleje
var plantado := Vector3.INF    ## dónde tiene que quedarse, si se le ha mandado a un sitio
var heroe: Dictionary
var arma: Dictionary
var modelo: Node3D
var _anima := Animador.new()
var _t := 0.0
var _espera := 0.0
var _g := {}                   ## el golpe en curso; vacío si no está golpeando
var _golpe := 0
var _dados := 0
var _presa: Enemigo

func _init(quien := "zuri") -> void:
	heroe = Heroes.DATOS[quien]
	arma = Heroes.ARMAS[heroe["arma"]]
	nombre = heroe["nombre"]
	add_to_group("aliados")
	collision_layer = 0
	collision_mask = 5
	floor_max_angle = 0.87
	floor_snap_length = 0.45
	var c := CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.radius = 0.32
	c.shape.height = 1.8
	c.position.y = 0.9
	add_child(c)
	modelo = load(Heroes.RUTA % heroe["armadura"]["modelo"]).instantiate()
	modelo.scale = Vector3.ONE * heroe["alto"]
	add_child(modelo)
	add_child(_anima)
	_anima.preparar(modelo)

func al_alcance() -> bool:
	return not unido and objetivo != null and global_position.distance_to(objetivo.global_position) < CERCA

func _physics_process(d: float) -> void:
	_t += d
	_espera -= d
	var a := _llano(objetivo.global_position)
	var meta := Vector3.ZERO
	if not unido:
		if a.length() < 6.0:
			_mirar(a, d)
	elif not espera and (a.length() > LEJOS or absf(objetivo.global_position.y - global_position.y) > 7.0):
		_reaparecer()
	elif plantado != Vector3.INF:
		var b := _llano(plantado)
		if b.length() > 0.15:
			_mirar(b, d)
			meta = b.normalized() * clampf(b.length() * 4.0, 0.6, 5.0)
		else:
			_mirar(a, d)
	elif not _g.is_empty():
		_golpear(d)
	else:
		meta = _decidir(a, d)
	meta += _hueco()
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(meta, 18.0 * d)
	if Terreno.al_vacio(global_position, h.normalized()):
		h = Vector3.ZERO
	velocity = Vector3(h.x, maxf(velocity.y - 18.0 * d, -30.0), h.z)
	var antes := position
	move_and_slide()
	if position.y < Terreno.mar - 0.6 and position.y < antes.y:
		position = antes
	if _g.is_empty():
		_anima.mover(Vector2(velocity.x, velocity.z).length())

## Ya está donde se le mandó.
func colocado() -> bool:
	return plantado != Vector3.INF and _llano(plantado).length() < 0.5

## Para no meterse dentro de otro compañero.
func _hueco() -> Vector3:
	var v := Vector3.ZERO
	if unido and plantado == Vector3.INF and _g.is_empty():
		for o in get_tree().get_nodes_in_group("aliados"):
			var b := _llano(o.global_position)
			if o != self and b.length() < 1.2:
				v -= (b.normalized() if b.length() > 0.05 else Vector3(sin(lado), 0, cos(lado))) * (1.2 - b.length()) * 2.5
	return v

func _llano(p: Vector3) -> Vector3:
	var a := p - global_position
	a.y = 0
	return a

## Si alguien pelea contra el jugador, va a por el más cercano; si no, le sigue de cerca.
func _decidir(a: Vector3, d: float) -> Vector3:
	_presa = null
	var cerca := 16.0
	for e: Enemigo in get_tree().get_nodes_in_group("enemigos"):
		var l := _llano(e.global_position).length()
		if e.estado in [Enemigo.Estado.PERSIGUE, Enemigo.Estado.ATACA, Enemigo.Estado.HERIDO] and l < cerca:
			cerca = l
			_presa = e
	if _presa:
		var b := _llano(_presa.global_position)
		var tiro: bool = arma["alcance"] > 6.0
		_mirar(b, d)
		if tiro and cerca < 5.0:
			return -b.normalized() * 3.2
		if cerca > (11.0 if tiro else 1.5 + float(_presa.f["radio"])):
			return b.normalized() * 5.2
		if _espera <= 0.0:
			_g = arma["golpes"][_golpe % arma["golpes"].size()]
			_golpe += 1
			_dados = 0
			_t = 0.0
			_anima.accion(_g["clip"], _g.get("desde", 0.0), _g.get("ritmo", 1.0), 0.1)
		return Vector3.ZERO
	if lado != 0.0:
		a = _llano(objetivo.global_position + objetivo.mirada().rotated(Vector3.UP, PI / 2) * lado)
	if a.length() > 2.8:
		_mirar(a, d)
		return a.normalized() * clampf((a.length() - 2.2) * 2.2, 1.2, 6.2)
	return Vector3.ZERO

func _golpear(d: float) -> void:
	var golpes: Array = _g["golpes"]
	var vale := is_instance_valid(_presa) and _presa.vivo()
	if vale:
		_mirar(_llano(_presa.global_position), d * 1.5)
	if _dados < golpes.size() and _t >= golpes[_dados]:
		_dados += 1
		var dano: float = _g["dano"] * parte * Heroes.GRADOS["D"][1] * (1.0 + 0.04 * objetivo.oficio.nivel)
		if "tiro" in _g:
			hace.emit("tiro")
			if vale:
				var desde := global_position + Vector3.UP * 1.35
				var p := Proyectil.new(_g["tiro"], heroe["color"], _presa.centro() - desde)
				p.position = desde
				p.da.connect(func(e: Enemigo, _p: Vector3): e.recibir(dano, global_position))
				get_parent().add_child(p)
		else:
			hace.emit("tajo")
			if vale and _llano(_presa.global_position).length() < arma["alcance"] + float(_presa.f["radio"]):
				_presa.recibir(dano, global_position)
	if _t > _g["fin"]:
		_g = {}
		_espera = randf_range(0.5, 1.1)

func _reaparecer() -> void:
	var m := objetivo.mirada()
	global_position = objetivo.global_position - m * 1.8 + m.rotated(Vector3.UP, PI / 2) * (lado if lado != 0.0 else 0.8) + Vector3.UP * 0.3
	velocity = Vector3.ZERO
	_g = {}
	reset_physics_interpolation()

func _mirar(a: Vector3, d: float) -> void:
	if a.length() > 0.1:
		modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(a.x, a.z), 1.0 - exp(-9.0 * d))
