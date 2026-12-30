class_name Lucero
extends Node3D
## Una luz de color que se ha soltado de las cosas. Da saltos para que no la cojan, hasta que se cansa.

signal cogida

const HUYE := 2.9              ## a qué distancia se escapa
const COGE := 1.35
const SALTOS := 4              ## los que da antes de cansarse
var color := Color.WHITE
var objetivo: Jugador
var terreno: Terreno
var casa: Vector2              ## no se aleja mucho de aquí
var cansada := false
var quieta := func() -> bool: return false
var _van := 0
var _t := randf() * 6.0
var _de := Vector2.ZERO
var _a := Vector2.ZERO
var _vuela := 1.0
var _bola := MeshInstance3D.new()

func _init(c: Color, quien: Jugador, suelo: Terreno, donde: Vector2) -> void:
	color = c
	objetivo = quien
	terreno = suelo
	casa = donde
	_de = donde
	_a = donde
	var e := SphereMesh.new()
	e.radius = 0.16
	e.height = 0.32
	e.radial_segments = 16
	e.rings = 8
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c.lerp(Color.WHITE, 0.45)
	e.material = m
	_bola.mesh = e
	add_child(_bola)
	_bola.add_child(Lucero.halo(c, 1.9))
	var g := Particulas.estela(0.12, c)
	_bola.add_child(g)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_poner()

## Un resplandor redondo que siempre mira a la cámara; tumbado, si se pide, para verlo bajo el agua.
static func halo(c: Color, lado: float, tumbado := false) -> MeshInstance3D:
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.colors = PackedColorArray([Color(c, 0.85), Color(c, 0.22), Color(c, 0.0)])
	g.gradient.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.width = 64
	g.height = 64
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = g
	m.disable_fog = true
	if not tumbado:
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var o := MeshInstance3D.new()
	var q: PrimitiveMesh = PlaneMesh.new() if tumbado else QuadMesh.new()
	q.size = Vector2.ONE * lado
	q.material = m
	o.mesh = q
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o

func _poner() -> void:
	var p := _de.lerp(_a, smoothstep(0.0, 1.0, _vuela))
	position = Vector3(p.x, terreno.altura(p.x, p.y) + 0.95 + sin(_vuela * PI) * 1.1 + 0.12 * sin(_t * 2.3), p.y)

func _physics_process(d: float) -> void:
	_t += d
	_vuela = minf(_vuela + d * 1.7, 1.0)
	_poner()
	_bola.scale = Vector3.ONE * (1.0 + 0.12 * sin(_t * (9.0 if cansada else 4.0)))
	var a := Vector2(position.x - objetivo.position.x, position.z - objetivo.position.z)
	if _vuela < 1.0 or quieta.call():
		return
	if a.length() < COGE:
		set_physics_process(false)
		cogida.emit()
	elif a.length() < HUYE and not cansada:
		_van += 1
		cansada = _van >= SALTOS
		_de = _a
		_vuela = 0.0
		_a = _sitio(a.normalized())

## A unos pasos, lejos de quien la persigue y sin salirse de su prado.
func _sitio(huye: Vector2) -> Vector2:
	var mejor := casa
	var nota := -INF
	for i in 12:
		var q := _de + huye.rotated(randf_range(-1.6, 1.6)) * randf_range(3.6, 5.2)
		var h := terreno.altura(q.x, q.y)
		if h < 0.45 or absf(h - terreno.altura(_de.x, _de.y)) > 1.5:
			continue
		var v := (q - _de).normalized().dot(huye) * 2.0 - maxf(q.distance_to(casa) - 5.0, 0.0)
		if v > nota:
			nota = v
			mejor = q
	return mejor
