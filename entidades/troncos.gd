class_name Troncos
extends Node3D
## La pila de Casilda: al soltar la cuerda, los troncos ruedan y cruzan el camino. Al rato vuelve a estar atada.

signal para(acierta: bool)
signal lista

const CUANTOS := 6
const VEL := 8.5
const RECORRE := 17.0
const LARGO := 2.6                     ## medio tronco, y algo del que se encuentra
const RADIO := 0.34
const HIERE := 0.42                    ## qué parte de la vida se lleva
const TARDA := 35.0

var terreno: Terreno
var jugador: Jugador
var atados := true
var _pila: Node3D
var _cuerda: MeshInstance3D
var _ruedan: Array = []                ## [tronco, lo que ha rodado, a quién ha dado, retraso]
var _dado := false
var _t := 0.0

func _init(suelo: Terreno, quien: Jugador) -> void:
	terreno = suelo
	jugador = quien

func _en(p: Vector2, alto := 0.0) -> Vector3:
	return Vector3(p.x, terreno.altura(p.x, p.y) + alto, p.y)

static func _pieza(nombre: String) -> Node3D:
	var n: Node3D = load(Aldea.RUTA + nombre + ".glb").instantiate()
	GestorMateriales.vestir(n, true)
	return n

func _ready() -> void:
	var u := PlanoCruce.HACIA
	_pila = _pieza("troncos")
	_pila.position = _en(PlanoCruce.TRONCOS)
	_pila.rotation.y = atan2(u.x, u.y)
	add_child(_pila)
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = Vector3(4.8, 1.6, 3.4)
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_ESTORBO
	s.position.y = 0.8
	s.add_child(c)
	_pila.add_child(s)
	# La cuerda, de la pila a una estaca junto al camino
	var a := _en(PlanoCruce.TRONCOS, 1.0) + Vector3(0.53, 0, 0.85) * 2.0 + Vector3(u.x, 0, u.y) * 1.3
	var b := _en(PlanoCruce.CUERDA, 0.75)
	var m := CylinderMesh.new()
	m.top_radius = 0.022
	m.bottom_radius = 0.022
	m.height = a.distance_to(b)
	m.radial_segments = 6
	_cuerda = MeshInstance3D.new()
	_cuerda.mesh = m
	_cuerda.material_override = GestorMateriales.superficie("mimbre", true)
	_cuerda.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))
	_cuerda.position = (a + b) / 2.0
	add_child(_cuerda)
	var e := MeshInstance3D.new()
	var p := CylinderMesh.new()
	p.top_radius = 0.06
	p.bottom_radius = 0.08
	p.height = 1.6
	p.radial_segments = 9
	e.mesh = p
	e.material_override = GestorMateriales.superficie("madera", true)
	e.position = _en(PlanoCruce.CUERDA, 0.4)
	add_child(e)

func soltar() -> void:
	if not atados:
		return
	atados = false
	_dado = false
	_t = 0.0
	_pila.hide()
	_pila.process_mode = Node.PROCESS_MODE_DISABLED
	_cuerda.hide()
	for i in CUANTOS:
		var n := _pieza("tronco")
		add_child(n)
		_ruedan.append([n, -0.9 + 0.6 * (i % 3), [], 0.16 * i, randf_range(-0.35, 0.35)])
		n.position = _pila.position + Vector3.UP * (0.4 + 0.5 * (i / 3))
		n.rotation.y = _pila.rotation.y

func _physics_process(d: float) -> void:
	if atados:
		return
	_t += d
	var u := PlanoCruce.HACIA
	var v := Vector2(u.y, -u.x)
	var parados := true
	for q in _ruedan:
		if _t < q[3] or q[1] >= RECORRE - float(q[3]) * 4.0:
			parados = parados and _t >= q[3]
			continue
		parados = false
		var frena := smoothstep(0.0, 5.0, RECORRE + 0.4 - float(q[3]) * 4.0 - q[1])
		var ds := VEL * maxf(frena, 0.06) * minf(1.0, (_t - q[3]) * 2.5 + 0.2) * d
		q[1] += ds
		var p: Vector2 = PlanoCruce.TRONCOS + u * q[1] + v * q[4]
		var n: Node3D = q[0]
		var bota := absf(sin(q[1] * 1.7 + q[3] * 9.0)) * 0.22 * frena
		n.position = _en(p, RADIO + bota)
		n.basis = Basis(Vector3(cos(_pila.rotation.y), 0, -sin(_pila.rotation.y)), ds / RADIO) * n.basis
		if frena < 0.35:
			continue
		for e: Enemigo in get_tree().get_nodes_in_group("enemigos"):
			if e in q[2] or not _pilla(e.global_position, p, u, v, float(e.f["radio"])):
				continue
			q[2].append(e)
			if not e.has_meta("tronco"):
				e.set_meta("tronco", true)
				_dado = true
				e.recibir(e.vida.tope * HIERE, _en(p - u))
				e.helar(4.5)
				para.emit(true)
		if not jugador in q[2] and _pilla(jugador.position, p, u, v, 0.35):
			q[2].append(jugador)
			jugador.recibir(6.0, _en(p - u))
	if parados and not _dado and not has_meta("dicho"):
		set_meta("dicho", true)
		para.emit(false)
	if _t > TARDA:
		for q in _ruedan:
			q[0].queue_free()
		_ruedan.clear()
		remove_meta("dicho")
		atados = true
		_pila.show()
		_pila.process_mode = Node.PROCESS_MODE_INHERIT
		_cuerda.show()
		for e in get_tree().get_nodes_in_group("enemigos"):
			e.remove_meta("tronco")
		lista.emit()

func _pilla(quien: Vector3, p: Vector2, u: Vector2, v: Vector2, ancho: float) -> bool:
	var a := Vector2(quien.x, quien.z) - p
	return absf(a.dot(v)) < LARGO and absf(a.dot(u)) < RADIO + ancho + 0.15 and quien.y - terreno.altura(p.x, p.y) < 0.9
