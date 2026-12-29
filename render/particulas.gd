class_name Particulas
extends Node3D
## Polvo, chispas, hojas que caen y humo. Los emisores se reutilizan por turnos.

const HOJAS := [Color(0.72, 0.34, 0.12), Color(0.80, 0.52, 0.16), Color(0.55, 0.20, 0.10)]
const CHIMENEAS: Array[Vector3] = [Vector3(29.2, 8.4, -47.7), Vector3(49.0, 8.1, -37.4), Vector3(18.9, 8.7, -51.1), Vector3(3.4, 7.5, -37.4)]

var _polvo: Array[CPUParticles3D] = []
var _chispas: Array[CPUParticles3D] = []
var _turno := 0
var _hojas: CPUParticles3D

func _ready() -> void:
	var suave := _textura([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	for i in 6:
		var p := _emisor(14, 0.9, suave, 0.34)
		p.direction = Vector3.UP
		p.spread = 75.0
		p.initial_velocity_min = 0.4
		p.initial_velocity_max = 1.5
		p.gravity = Vector3(0, -0.4, 0)
		p.damping_min = 1.0
		p.damping_max = 2.0
		p.scale_amount_curve = _curva(0.4, 1.6)
		p.color_ramp = _rampa(0.42)
		_polvo.append(p)
	for i in 3:
		var p := _emisor(22, 0.42, suave, 0.055, true)
		p.spread = 65.0
		p.initial_velocity_min = 2.0
		p.initial_velocity_max = 6.5
		p.gravity = Vector3(0, -11, 0)
		p.color = Color(1.0, 0.72, 0.35)
		p.scale_amount_curve = _curva(1.0, 0.2)
		_chispas.append(p)
	_hojas = _emisor(26, 7.0, _hoja(), 0.17)
	_hojas.one_shot = false
	_hojas.explosiveness = 0.0
	_hojas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_hojas.emission_box_extents = Vector3(9, 0.6, 9)
	_hojas.direction = Vector3(1, -0.4, 0.4)
	_hojas.spread = 30.0
	_hojas.initial_velocity_min = 0.3
	_hojas.initial_velocity_max = 0.9
	_hojas.gravity = Vector3(0.06, -0.16, 0.03)
	_hojas.preprocess = 6.0
	_hojas.angle_max = 360.0
	_hojas.angular_velocity_min = -120.0
	_hojas.angular_velocity_max = 120.0
	var g := Gradient.new()
	g.colors = HOJAS
	g.offsets = [0.0, 0.5, 1.0]
	_hojas.color_initial_ramp = g
	for c in CHIMENEAS:
		_humo(c, suave)

## `fuerza` 1 = pisotón o caída; menos, un paso.
func polvo(donde: Vector3, fuerza := 1.0, tinte := Color(0.62, 0.52, 0.40)) -> void:
	var p := _polvo[_turno % _polvo.size()]
	_turno += 1
	p.position = donde + Vector3.UP * 0.08
	p.amount = maxi(3, int(14 * fuerza))
	p.color = tinte
	p.scale_amount_min = 0.5 + 0.5 * fuerza
	p.scale_amount_max = 0.9 + 0.9 * fuerza
	p.restart()

func chispas(donde: Vector3, hacia: Vector3, fuerte: bool) -> void:
	var p := _chispas[_turno % _chispas.size()]
	_turno += 1
	p.position = donde
	p.direction = (hacia + Vector3.UP * 0.5).normalized()
	p.color = Color(1.0, 0.72, 0.35)
	p.scale_amount_min = 1.2 if fuerte else 0.7
	p.scale_amount_max = 2.0 if fuerte else 1.3
	p.restart()

## Estallido de luz de color, donde acaba una magia.
func fulgor(donde: Vector3, color: Color, fuerte: bool) -> void:
	chispas(donde, Vector3.UP, fuerte)
	_chispas[(_turno - 1) % _chispas.size()].color = color

## Estela que deja un proyectil.
static func estela(lado: float, color: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 26
	p.lifetime = 0.32
	p.local_coords = false
	p.direction = Vector3.ZERO
	p.gravity = Vector3.ZERO
	p.initial_velocity_max = 0.0
	p.color = color
	var g := Gradient.new()
	g.colors = [Color.WHITE, Color(1, 1, 1, 0)]
	p.color_ramp = g
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.mesh = QuadMesh.new()
	p.mesh.size = Vector2.ONE * lado
	p.mesh.material = _material_luz()
	return p

static var _luz: StandardMaterial3D
static func _material_luz() -> StandardMaterial3D:
	if _luz == null:
		_luz = StandardMaterial3D.new()
		_luz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_luz.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_luz.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_luz.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_luz.vertex_color_use_as_albedo = true
		_luz.albedo_texture = _textura([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	return _luz

## Las hojas acompañan al jugador y solo caen bajo los árboles.
func hojas(centro: Vector3, bosque: float) -> void:
	_hojas.position = centro + Vector3.UP * 4.5
	_hojas.emitting = bosque > 0.3

func _emisor(n: int, dura: float, t: Texture2D, lado: float, luz := false) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = n
	p.lifetime = dura
	p.local_coords = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = t
	if luz:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var q := QuadMesh.new()
	q.size = Vector2.ONE * lado
	q.material = m
	p.mesh = q
	add_child(p)
	return p

func _humo(donde: Vector3, t: Texture2D) -> void:
	var p := _emisor(24, 6.0, t, 0.75)
	p.one_shot = false
	p.explosiveness = 0.0
	p.position = donde
	p.direction = Vector3(0.35, 1, 0.1)
	p.spread = 8.0
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 0.8
	p.gravity = Vector3(0.09, 0.02, 0.02)
	p.color = Color(0.78, 0.78, 0.80)
	p.color_ramp = _rampa(0.5)
	p.scale_amount_curve = _curva(0.5, 3.2)
	p.preprocess = 5.0
	p.visibility_range_end = 90.0
	p.emitting = true

static func _textura(c: Array) -> GradientTexture2D:
	var t := GradientTexture2D.new()
	t.gradient = Gradient.new()
	t.gradient.colors = c
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	return t

func _hoja() -> ImageTexture:
	var i := Image.create(32, 32, true, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var v := (y - 15.5) / 15.5
			var ancho := 0.52 * (1.0 - v * v) * (1.0 - 0.35 * v)
			var u := absf(x - 15.5) / 15.5
			var nervio := 0.75 if u < 0.07 else 1.0
			i.set_pixel(x, y, Color(nervio, nervio, nervio, clampf((ancho - u) * 9.0, 0, 1)))
	i.generate_mipmaps()
	return ImageTexture.create_from_image(i)

func _curva(a: float, b: float) -> Curve:
	var c := Curve.new()
	c.max_value = 4.0
	c.add_point(Vector2(0, a))
	c.add_point(Vector2(1, b))
	return c

func _rampa(alfa: float) -> Gradient:
	var g := Gradient.new()
	g.offsets = [0.0, 0.15, 1.0]
	g.colors = [Color(1, 1, 1, 0), Color(1, 1, 1, alfa), Color(1, 1, 1, 0)]
	return g
