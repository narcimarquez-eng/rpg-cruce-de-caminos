class_name Jugador
extends CharacterBody3D
## Movimiento del protagonista: caminar, correr, saltar, esquivar y combatir.

signal caido
signal acierto(fuerte: bool, donde: Vector3)
signal herido
signal lanza(p: Proyectil)
signal invoca(a: Arte)
signal hace(que: String)      ## paso, carrera, salto, aterriza, esquiva, tajo, tiro, magia, habilidad: para sonido y polvo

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
var modelo: Node3D
@export var animador: Animador
var mandos: Mandos
var camara: CamaraTercera
var estado := Estado.SUELO
var vida := Vida.new()
var filo := 1.0               ## multiplica el daño que hace
var coraza := 1.0             ## y el que recibe
var heroe: Dictionary          ## su ficha en Heroes
var arma: Dictionary
var oficio := Oficio.new()     ## su profesión: mejora vida, daño y habilidades
var habilidades: Array = []    ## vacía hasta que la esquirla despierta la primera
var reliquias: Array = []      ## las que lleva; ver Reliquias
var _prisma := 0               ## golpes que aún llevan la luz del prisma
var _calla := 0.0              ## segundos hasta que el cuerno pueda volver a sonar
var recargas := [0.0, 0.0, 0.0]        ## segundos que faltan para repetir cada una

var _t := 0.0
var _sin_suelo := 0.0
var _quiere_salto := 0.0
var _quiere_esquiva := 0.0
var _dir_esquiva := Vector3.FORWARD
var _quiere_ataque := 0.0
var _quiere_habilidad := 0.0
var _cual := 0                 ## qué habilidad ha pedido
var _grado := ""
var peso := 1.0                ## cuánto tira de él el suelo: en lo alto de la Escalera, poco
var _firme := Vector3.ZERO     ## último sitio donde hacía pie, por si acaba en el mar
var _golpe := 0
var _g: Dictionary              ## el golpe en curso
var _dados := 0                ## cuántos de sus impactos han salido ya
var _silbos := 0
var _presa: Enemigo
var _paz := 0.0               ## segundos sin combatir: entonces se recupera

func _ready() -> void:
	animador.pisada.connect(func(corre: bool): hace.emit("carrera" if corre else "paso"))
	add_child(vida)

## Pone el cuerpo y el arma de un héroe, con su ropa o con la armadura del grado que lleve.
func vestir(quien: String, grado := "") -> void:
	var giro := modelo.rotation.y if modelo else 0.0
	if modelo:
		modelo.free()
	heroe = Heroes.DATOS[quien]
	arma = Heroes.ARMAS[heroe["arma"]]
	modelo = load(Heroes.RUTA % (heroe[Heroes.CLAVES[grado]]["modelo"] if grado else quien)).instantiate()
	modelo.scale = Vector3.ONE * heroe["alto"]
	modelo.rotation.y = giro
	add_child(modelo)
	animador.preparar(modelo)
	_grado = grado
	mejorar()
	vida.curar(vida.tope)

## Aplica lo que dan la armadura y el oficio. La vida que gana el tope se la lleva puesta.
func mejorar() -> void:
	var antes := vida.tope
	vida.tope = heroe["vida"] + Heroes.GRADOS[_grado][0] + oficio.vida()
	vida.curar(maxf(vida.tope - antes, 0.0))
	filo = Heroes.GRADOS[_grado][1] * oficio.dano()
	coraza = Heroes.GRADOS[_grado][2] * oficio.aguante()

## Las habilidades que corresponden a su rango en el oficio.
func aprender() -> void:
	habilidades = Heroes.HABILIDADES[heroe["arma"]].slice(0, Oficio.HABILIDADES[oficio.rango])

func conectar(m: Mandos, c: CamaraTercera) -> void:
	mandos = m
	camara = c
	m.saltar.connect(func(): _quiere_salto = MEMORIA)
	m.esquivar.connect(func(): _quiere_esquiva = MEMORIA)
	m.atacar.connect(func(): _quiere_ataque = 0.35)
	for i in 3:
		m.connect(["habilidad", "habilidad2", "habilidad3"][i], func():
			_cual = i
			_quiere_habilidad = 0.9)

func mirada() -> Vector3:
	return Vector3(sin(modelo.rotation.y), 0, cos(modelo.rotation.y))

func _physics_process(d: float) -> void:
	if mandos == null:
		return
	_t += d
	_quiere_salto -= d
	_quiere_esquiva -= d
	_quiere_ataque -= d
	_quiere_habilidad -= d
	for i in 3:
		recargas[i] = maxf(recargas[i] - d, 0.0)
	_calla -= d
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
			elif _lista() and _sin_suelo < COYOTE:
				_usar(deseo)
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
	velocity.y = maxf(velocity.y - GRAVEDAD * peso * d, -30.0)
	move_and_slide()
	var limite := Terreno.actual.media - 4.0 if Terreno.actual else 60.0
	position.x = clampf(position.x, -limite, limite)
	position.z = clampf(position.z, -limite, limite)
	var abajo := Terreno.actual != null and Terreno.actual.hondo > -INF and position.y < _firme.y - (2.2 if is_on_floor() else 7.0)
	if position.y < Terreno.mar - 0.75 or abajo:        # el agua cubre, o es el vacío: vuelve a donde hacía pie
		position = _firme
		velocity = Vector3.ZERO
		reset_physics_interpolation()
		if Terreno.actual.hondo > -INF:
			vida.quitar(minf(18.0, vida.actual - 1.0))
	elif is_on_floor() and position.y > Terreno.mar - 0.65 and not Terreno.despena(position):
		_firme = position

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

func _lista() -> bool:
	return _quiere_habilidad > 0.0 and _cual < habilidades.size() and recargas[_cual] <= 0.0

func _usar(deseo: Vector3) -> void:
	var habilidad: Dictionary = habilidades[_cual]
	recargas[_cual] = habilidad["recarga"] * oficio.espera()
	_quiere_habilidad = 0.0
	_golpe = -1
	_empezar(habilidad, deseo, habilidad["busca"])
	if "prisma" in reliquias:
		_prisma = Reliquias.TODAS["prisma"]["golpes"]
	hace.emit("habilidad")
	if "sombra" in habilidad and _presa:
		_aparecer_detras()

func _atacar(n: int, deseo: Vector3) -> void:
	_quiere_ataque = 0.0
	_golpe = n % arma["golpes"].size()
	_empezar(arma["golpes"][_golpe], deseo, arma["busca"])

func _empezar(g: Dictionary, deseo: Vector3, busca: float) -> void:
	_g = g
	_dados = 0
	_silbos = 0
	_paz = 0.0
	_presa = _buscar(deseo, busca)
	_pasar(Estado.ATACA)
	animador.accion(g["clip"], g.get("desde", 0.0), g.get("ritmo", 1.0), 0.08)

## A la espalda del enemigo, si allí hay sitio.
func _aparecer_detras() -> void:
	var f := _presa.modelo.global_basis.z.normalized()
	var p := _presa.global_position - f * (float(_presa.f["radio"]) + 0.95) + Vector3.UP * 0.4
	var q := PhysicsRayQueryParameters3D.create(_presa.centro(), p + Vector3.UP * 0.6, collision_mask & ~8)
	if get_world_3d().direct_space_state.intersect_ray(q):
		return
	global_position = p
	modelo.rotation.y = atan2(f.x, f.z)
	velocity = Vector3.ZERO
	reset_physics_interpolation()
	hace.emit("sombra")

## El enemigo que mejor encaja con hacia dónde mira o empuja el jugador. De lejos manda la puntería; de cerca, la distancia.
func _buscar(deseo: Vector3, alcance: float) -> Enemigo:
	var hacia := deseo.normalized() if deseo.length() > 0.1 else mirada()
	if alcance > 6.0 and deseo.length() <= 0.1:
		hacia = Vector3(-camara.global_basis.z.x, 0, -camara.global_basis.z.z).normalized()
	var mejor: Enemigo = null
	var nota := INF
	for e: Enemigo in get_tree().get_nodes_in_group("enemigos"):
		var a := e.global_position - global_position
		a.y = 0
		var l := a.length()
		if l < alcance and (l < 3.0 or hacia.dot(a.normalized()) > (-0.2 if l < 5.0 else 0.6)):
			var k := l - hacia.dot(a.normalized()) * (1.0 if alcance < 6.0 else 8.0)
			if k < nota:
				nota = k
				mejor = e
	return mejor

func _golpear(deseo: Vector3, d: float) -> void:
	var golpes: Array = _g["golpes"]
	var paso := Vector3.ZERO
	if _dados < golpes.size():
		var hacia := deseo
		if not "tiro" in _g and not "zona" in _g:
			paso = mirada() * float(_g.get("embiste", 3.2)) * 0.5
		if is_instance_valid(_presa) and _presa.vivo():
			hacia = _presa.global_position - global_position
			hacia.y = 0
			if not "tiro" in _g and not "zona" in _g:
				paso = mirada() * clampf((hacia.length() - 1.05 - float(_presa.f["radio"])) * 6.0, 0.0, _g.get("embiste", 6.0))      # zancada justa para llegar
		if hacia.length() > 0.1:
			_girar(hacia, d * (3.0 if "tiro" in _g else 1.6))
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(paso, 40.0 * d)
	velocity.x = h.x
	velocity.z = h.z
	if _silbos < golpes.size() and _t >= golpes[_silbos] - (0.0 if "tiro" in _g else 0.09):
		_silbos += 1
		hace.emit(("tiro" if heroe["arma"] == "arco" else "magia") if "tiro" in _g or "zona" in _g else "tajo")
	if _dados < golpes.size() and _t >= golpes[_dados]:
		_dados += 1
		if "tiro" in _g:
			for i in _g.get("abanico", 1):
				_disparar((i - (int(_g.get("abanico", 1)) - 1) / 2.0) * 0.105)
		elif "zona" in _g:
			_invocar()
		elif "zigzag" in _g:
			_al_siguiente()
			_cortar()
		else:
			_cortar()
	if _t >= _g["enlace"]:
		if _quiere_esquiva > 0.0:
			_esquivar(deseo)
		elif _lista():
			_usar(deseo)
		elif _quiere_ataque > 0.0:
			_atacar(_golpe + 1, deseo)
		elif _t >= _g["fin"] or (deseo.length() > 0.1 and _t > _g["enlace"] + 0.12):
			_pasar(Estado.SUELO)

## Magia sobre el enemigo elegido o, si no hay, delante; la nova, alrededor.
func _invocar() -> void:
	var donde := global_position
	if _g["zona"] != "nova":
		donde = _presa.global_position if is_instance_valid(_presa) and _presa.vivo() else donde + mirada() * float(_g["delante"])
	var q := PhysicsRayQueryParameters3D.create(donde + Vector3.UP * 6.0, donde + Vector3.DOWN * 12.0, Aldea.CAPA_MUNDO)
	var piso := get_world_3d().direct_space_state.intersect_ray(q)
	var a := Arte.new(_g, _g.get("color", heroe["color"]))
	a.position = piso["position"] if piso and _g["zona"] != "nova" else donde
	var g := _g
	a.da.connect(func(e: Enemigo, p: Vector3): _herir(e, g, p))
	invoca.emit(a)
	get_parent().add_child(a)

## Salta junto a otro enemigo cercano; si solo queda uno, le pasa al otro lado.
func _al_siguiente() -> void:
	var otros := get_tree().get_nodes_in_group("enemigos").filter(func(e: Enemigo): return e.global_position.distance_to(global_position) < float(_g["busca"]))
	if otros.is_empty():
		return
	otros.sort_custom(func(a, b): return a.get_instance_id() < b.get_instance_id())
	_presa = otros[(_dados - 1) % otros.size()]
	var a := _presa.global_position - global_position
	a.y = 0
	var lado := (a.normalized() if a.length() > 0.1 else mirada()).rotated(Vector3.UP, 0.5)
	var p := _presa.global_position + lado * (float(_presa.f["radio"]) + 0.95) + Vector3.UP * 0.4
	var q := PhysicsRayQueryParameters3D.create(_presa.centro(), p + Vector3.UP * 0.6, collision_mask & ~8)
	if not get_world_3d().direct_space_state.intersect_ray(q):
		global_position = p
		reset_physics_interpolation()
	modelo.rotation.y = atan2(-lado.x, -lado.z)
	hace.emit("sombra")

func _cortar() -> void:
	for e: Enemigo in get_tree().get_nodes_in_group("enemigos"):
		var a := e.global_position - global_position
		var llano := Vector3(a.x, 0, a.z)
		if absf(a.y) < 1.5 and llano.length() < float(_g.get("alcance", arma["alcance"])) + float(e.f["radio"]) - 0.5 and mirada().dot(llano.normalized()) > float(_g.get("arco", 0.35)) - 0.01:
			_herir(e, _g, e.centro() - llano.normalized() * float(e.f["radio"]))

func _herir(e: Enemigo, g: Dictionary, donde: Vector3) -> void:
	var fuerte: bool = g.get("fuerte", false)
	var dano: float = g["dano"] * filo * (oficio.poder() if "recarga" in g else 1.0)
	if "espalda" in arma and e.de_espaldas(global_position):
		dano *= arma["espalda"]
		fuerte = true
	if _prisma > 0 and not "recarga" in g:
		_prisma -= 1
		dano *= 1.0 + Reliquias.TODAS["prisma"]["suma"]
		fuerte = true
		hace.emit("prisma")
	e.recibir(dano, global_position)
	if "quema" in g:
		e.arder(g["quema"], dano * 0.12)
	acierto.emit(fuerte, donde)

func _disparar(desvio := 0.0) -> void:
	var desde := global_position + Vector3.UP * 1.35 + mirada() * 0.55
	var rumbo := mirada()
	if is_instance_valid(_presa) and _presa.vivo():
		rumbo = _presa.centro() - desde
	var p := Proyectil.new(_g["tiro"], _g.get("color", heroe["color"]), rumbo.rotated(Vector3.UP, desvio))
	p.position = desde
	var g := _g
	p.da.connect(func(e: Enemigo, donde: Vector3): _herir(e, g, donde))
	get_parent().add_child(p)
	lanza.emit(p)

func recibir(dano: float, desde: Vector3) -> void:
	if not vida.viva() or (estado == Estado.ESQUIVA and _t < INTOCABLE) or (estado == Estado.ATACA and "esquiva" in _g and _t < _g["golpes"][-1] + 0.1):
		return
	_paz = 0.0
	vida.quitar(dano * coraza)
	herido.emit()
	Destello.en(modelo, Color(1.0, 0.25, 0.15))
	var e := global_position - desde
	e.y = 0
	velocity = e.normalized() * 3.5
	_cuerno()
	if vida.viva():
		_pasar(Estado.HERIDO)
		animador.accion("Hit", 0.0, 1.2, 0.05)
	else:
		_pasar(Estado.MUERTO)
		animador.accion("Death", 0.0, 1.0, 0.1)
		caido.emit()

## El mirlo canta al vencer.
func mirlo() -> void:
	if not "mirlo" in reliquias or not vida.viva():
		return
	var r: Dictionary = Reliquias.TODAS["mirlo"]
	vida.curar(vida.tope * r["cura"])
	for i in recargas.size():
		recargas[i] = maxf(recargas[i] - r["adelanta"], 0.0)
	hace.emit("mirlo")

func _cuerno() -> void:
	var r: Dictionary = Reliquias.TODAS["cuerno"]
	if not "cuerno" in reliquias or _calla > 0.0 or not vida.viva() or vida.actual > vida.tope * r["umbral"]:
		return
	_calla = r["recarga"]
	vida.curar(vida.tope * r["cura"])
	for e: Enemigo in get_tree().get_nodes_in_group("enemigos"):
		if e.global_position.distance_to(global_position) < r["alcance"]:
			e.helar(r["hiela"])
	hace.emit("cuerno")

func revivir(donde: Vector3) -> void:
	position = donde
	velocity = Vector3.ZERO
	_firme = donde
	reset_physics_interpolation()
	vida.curar(vida.tope)
	_pasar(Estado.SUELO)

func _pasar(nuevo: Estado) -> void:
	estado = nuevo
	_t = 0.0
