class_name Huellas
extends Obra
## Un suelo de losas sobre la niebla: solo aguantan las que pisó Vharek. Su sombra enseña el camino; las que ya se han pisado bien se quedan encendidas.

signal cae
signal pisa(bien: bool)

const ANCHO := 5
const LARGO := 7
const LADO := 2.8
const TARDA := 0.4                 ## lo que aguanta una losa falsa
const ORO := Color(1.0, 0.72, 0.32)
var camino: Array[Vector2i] = []
var hecho := false
var _losas := {}                   ## casilla → [su número en el dibujo, colisión, luz, encendida, segundos hasta caer o INF]
var _dibujo: MultiMeshInstance3D
var _sombra: Node3D
var _ap: AnimationPlayer
var _va := -1.0
var _ultima := Vector2i(-1, -1)

func _init(semilla: int) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var r := RandomNumberGenerator.new()
	r.seed = semilla
	var x := r.randi_range(1, 3)
	for z in LARGO:
		camino.append(Vector2i(x, z))
		if z % 2 == 0 and z < LARGO - 1:              # en una fila sí y otra no, se tuerce
			var a := x
			while a == x or absi(a - x) > 2:
				a = r.randi_range(1, 3) if z == LARGO - 3 else r.randi_range(0, 4)
			while x != a:
				x += signi(a - x)
				camino.append(Vector2i(x, z))
	var sitios := []
	for z in LARGO:
		for q in ANCHO:
			var p := sitio(Vector2i(q, z))
			sitios.append(Transform3D(Basis.IDENTITY, p))
			var c := CollisionShape3D.new()
			c.shape = BoxShape3D.new()
			c.shape.size = Vector3(LADO, 0.5, LADO)
			var s := StaticBody3D.new()
			s.collision_layer = Aldea.CAPA_MUNDO
			s.position = p + Vector3.DOWN * 0.25
			s.add_child(c)
			add_child(s)
			var l := Lucero.halo(ORO, 3.0, true)
			l.position = p + Vector3.UP * 0.06
			l.visible = false
			add_child(l)
			_losas[Vector2i(q, z)] = [sitios.size() - 1, c, l, false, INF]
	_dibujo = _repetir("huella_losa", sitios)
	_sombra = load("res://assets/modelos/entidades/vharek.glb").instantiate()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(0.75, 0.48, 0.22, 0.5)
	for g: MeshInstance3D in _sombra.find_children("*", "MeshInstance3D", true, false):
		g.material_override = m
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sombra.visible = false
	add_child(_sombra)
	_ap = _sombra.find_children("*", "AnimationPlayer", true, false)[0]

func sitio(c: Vector2i) -> Vector3:
	return Vector3((c.x - (ANCHO - 1) / 2.0) * LADO, 0, -(c.y + 0.5) * LADO)

## La sombra vuelve a hacer el camino.
func ensenar() -> void:
	if _va < 0.0:
		_va = 0.0
		_sombra.visible = true
		for n in ["Walk", "walk", "Idle"]:
			if _ap.has_animation(n):
				_ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
				_ap.play(n)
				break

func ensena() -> bool:
	return _va >= 0.0

func encendidas() -> int:
	return _losas.values().filter(func(l): return l[3]).size()

func acabar() -> void:
	hecho = true
	_va = -1.0
	_sombra.visible = false
	for k in _losas:
		var l: Array = _losas[k]
		l[4] = INF
		_mover(k, Vector3.ZERO)
		l[1].set_deferred("disabled", false)
		l[2].visible = k in camino

func _physics_process(d: float) -> void:
	if hecho:
		return
	if _va >= 0.0:
		_andar(d)
	for k in _losas:
		var l: Array = _losas[k]
		if l[4] == INF:
			continue
		l[4] -= d
		if l[4] > 0.0:                          # tiembla
			_mover(k, Vector3(0.03 * sin(l[4] * 70.0), 0, 0))
		elif l[4] > -3.0:
			l[1].disabled = true
			_mover(k, Vector3.DOWN * 9.0 * minf(l[4] * l[4], 4.0))
		else:                                   # y al rato vuelve
			l[4] = INF
			_mover(k, Vector3.ZERO)
			l[1].disabled = false

func _mover(k: Vector2i, fuera: Vector3) -> void:
	_dibujo.multimesh.set_instance_transform(_losas[k][0], Transform3D(Basis.IDENTITY, sitio(k) + fuera))

func _andar(d: float) -> void:
	_va += d * 1.45
	var i := int(_va)
	if i >= camino.size() - 1:
		_va = -1.0
		_sombra.visible = false
		for k in camino:
			_losas[k][2].visible = _losas[k][3]
		return
	var a := sitio(camino[i])
	var b := sitio(camino[i + 1])
	_sombra.position = a.lerp(b, _va - i)
	_sombra.rotation.y = lerp_angle(_sombra.rotation.y, atan2(b.x - a.x, b.z - a.z), 1.0 - exp(-10.0 * d))
	for q in camino.size():                     # deja luz un momento en cada una
		_losas[camino[q]][2].visible = _losas[camino[q]][3] or (q <= i and q > i - 3)

## Quien está de pie en `p` (en el mundo): si la losa es buena se enciende, y si no se cae.
func pisar(p: Vector3) -> void:
	var q := p - global_position
	var k := Vector2i(floori(q.x / LADO + ANCHO / 2.0), floori(-q.z / LADO))
	if hecho or not k in _losas or absf(q.y) > 0.5:
		_ultima = Vector2i(-1, -1)
		return
	if k == _ultima:
		return
	_ultima = k
	var l: Array = _losas[k]
	if k in camino:
		if not l[3]:
			l[3] = true
			l[2].visible = true
			pisa.emit(true)
	elif l[4] == INF:
		l[4] = TARDA
		pisa.emit(false)
		cae.emit()
