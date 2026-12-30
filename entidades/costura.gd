class_name Costura
extends Node3D
## El dibujo con el que se cose la grieta: cinco piedras y ocho hilos. Se anda de piedra en piedra sin repetir hilo.

signal une(van: int)
signal repite                          ## por ahí ya se ha pasado
signal suelta                          ## no queda por dónde seguir: a empezar
signal cosida

const PISA := 1.5
const APAGADO := Color(0.62, 0.45, 0.95)
const DORADO := Color(1.0, 0.74, 0.34)

var jugador: Jugador
var activa := false
var hechos: Array[int] = []            ## los hilos ya cosidos, en orden
var en := -1                           ## la piedra en la que está la aguja
var _sitios: Array[Vector3] = []
var _hilos: Array[MeshInstance3D] = []
var _suelto: MeshInstance3D            ## el cabo que lleva el jugador
var _encima := -1

func poner(terreno: Terreno) -> void:
	for p: Vector2 in PlanoCumbre.NUDOS:
		_sitios.append(Vector3(p.x, terreno.altura(p.x, p.y), p.y))
		var n: Node3D = load(Aldea.RUTA + "nudo.glb").instantiate()
		GestorMateriales.vestir(n, true)
		n.position = _sitios[-1]
		add_child(n)
	for h in PlanoCumbre.HILOS:
		_hilos.append(_cinta())
		_tender(_hilos[-1], _sitios[h[0]], _sitios[h[1]], 0.16, 1.2)
	_suelto = _cinta()
	_pintar()

func _cinta() -> MeshInstance3D:
	var o := MeshInstance3D.new()
	o.mesh = BoxMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	o.material_override = m
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
	return o

func _tender(o: MeshInstance3D, a: Vector3, b: Vector3, ancho: float, deja: float) -> void:
	var l := a.distance_to(b)
	o.visible = l > 0.3
	if o.visible:
		(o.mesh as BoxMesh).size = Vector3(ancho, 0.05, maxf(l - 2.0 * deja, 0.1))
		o.transform = Transform3D(Basis.looking_at((b - a) / l, Vector3.UP), (a + b) / 2.0 + Vector3.UP * 0.07)

func _pintar() -> void:
	for i in _hilos.size():
		var si := i in hechos
		(_hilos[i].material_override as StandardMaterial3D).albedo_color = DORADO if si else APAGADO * 0.7
		_hilos[i].scale.x = 2.2 if si else 1.0
	(_suelto.material_override as StandardMaterial3D).albedo_color = DORADO
	_suelto.visible = false

func acabar() -> void:
	hechos.assign(range(_hilos.size()))
	activa = false
	_pintar()

func _hilo(a: int, b: int) -> int:
	for i in PlanoCumbre.HILOS.size():
		if a in PlanoCumbre.HILOS[i] and b in PlanoCumbre.HILOS[i]:
			return i
	return -1

func _atascada() -> bool:
	for i in PlanoCumbre.HILOS.size():
		if en in PlanoCumbre.HILOS[i] and not i in hechos:
			return false
	return true

func empezar() -> void:
	en = -1
	hechos.clear()
	_pintar()

func pisar(k: int) -> void:
	if en < 0:
		en = k
		une.emit(0)
		return
	if k == en:
		return
	var h := _hilo(en, k)
	if h < 0 or h in hechos:
		repite.emit()
		return
	hechos.append(h)
	en = k
	_pintar()
	une.emit(hechos.size())
	if hechos.size() == _hilos.size():
		activa = false
		cosida.emit()
	elif _atascada():
		empezar()
		suelta.emit()

func _process(_d: float) -> void:
	if not activa or jugador == null:
		return
	var p := jugador.global_position
	var sobre := -1
	for i in _sitios.size():
		if Vector2(p.x - _sitios[i].x, p.z - _sitios[i].z).length() < PISA:
			sobre = i
	if sobre != _encima:
		_encima = sobre
		if sobre >= 0:
			pisar(sobre)
	if activa and en >= 0:
		_tender(_suelto, _sitios[en], Vector3(p.x, _sitios[en].y, p.z), 0.14, 0.0)
	else:
		_suelto.visible = false
