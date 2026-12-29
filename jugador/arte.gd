class_name Arte
extends Node3D
## Magia que cae en un sitio: una columna de luz, una lluvia de proyectiles o un estallido alrededor de quien la lanza.

signal da(e: Enemigo, donde: Vector3)
signal choca(donde: Vector3, fuerte: bool, color: Color)

const CAIDA := 0.32            ## segundos que tarda en llegar al suelo cada impacto
const ALTO := 9.0
const FORMAS := ["columna", "lluvia", "nova"]
var _g: Dictionary
var _color: Color
var _t := 0.0
var _caen: Array = []          ## [cuándo toca suelo, dónde, malla, color]
var _disco: MeshInstance3D
var _brillo: MeshInstance3D
var _fin := 1.0

func _init(g: Dictionary, color: Color) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_g = g
	_color = color

func _ready() -> void:
	_disco = _malla(tender(get_world_3d(), global_position, _g["radio"]), circulo(_color))
	match _g["zona"]:
		"columna":
			_caer(0.0, Vector3.ZERO, _hoja(3.6, 0.55), _color)
		"lluvia":
			var n: int = _g["impactos"]
			for i in n:
				var a := i * 2.4                         # espiral: reparte los impactos sin amontonarlos
				var r := float(_g["radio"]) * sqrt(float(i) / n)
				var c: Array = _g["colores"]
				_caer(float(_g["durante"]) * i / n, Vector3(cos(a) * r, 0, sin(a) * r), _hoja(1.3, 0.16), c[i % c.size()])
		"nova":
			var s := SphereMesh.new()
			s.radial_segments = 32
			s.rings = 16
			var m := ShaderMaterial.new()
			m.shader = _halo()
			m.set_shader_parameter("color", _color)
			_brillo = _malla(s, m)
			_golpear(global_position, _g["radio"], _color)

func _process(d: float) -> void:
	_t += d
	for q in _caen.duplicate():
		var falta: float = q[0] - _t
		q[2].visible = falta < CAIDA
		q[2].position = q[1] + Vector3.UP * maxf(falta, 0.0) / CAIDA * ALTO
		if falta <= 0.0:
			_caen.erase(q)
			_golpear(global_position + q[1], _g.get("alcanza", _g["radio"]), q[3])
			if _g["zona"] == "columna":
				_brillo = q[2]                       # la espada se queda clavada un momento
			else:
				q[2].queue_free()
			_fin = _t + 0.55
	var apaga := clampf((_fin - _t) / 0.5, 0.0, 1.0) if _caen.is_empty() else 1.0
	if _g["zona"] == "nova":
		var k := 1.0 - pow(1.0 - clampf(_t / 0.4, 0.0, 1.0), 3.0)
		apaga = 1.0 - clampf(_t / 0.6, 0.0, 1.0)
		_disco.scale = Vector3(maxf(k, 0.02), 1.0, maxf(k, 0.02))
		_brillo.scale = Vector3.ONE * maxf(float(_g["radio"]) * 1.4 * k, 0.1)
	for m in [_disco, _brillo]:
		if m:
			if m.material_override is ShaderMaterial:
				m.material_override.set_shader_parameter("fuerza", apaga)
			else:
				m.material_override.albedo_color.a = apaga * 0.8
	if apaga <= 0.0:
		queue_free()

func _caer(cuando: float, donde: Vector3, m: MeshInstance3D, color: Color) -> void:
	m.material_override = _luz(color)
	m.visible = false
	_caen.append([cuando + CAIDA, donde, m, color])

func _golpear(donde: Vector3, radio: float, color: Color) -> void:
	choca.emit(donde, radio > 3.0, color)
	for e: Enemigo in get_tree().get_nodes_in_group("enemigos"):
		var a := e.global_position - donde
		if absf(a.y) < 3.0 and Vector2(a.x, a.z).length() < radio + float(e.f["radio"]):
			da.emit(e, e.centro())

static var _borde_luz: Shader
## Esfera que solo se ve por el borde: no tapa lo que hay dentro.
static func _halo() -> Shader:
	if _borde_luz == null:
		_borde_luz = Shader.new()
		_borde_luz.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_back, shadows_disabled;
uniform vec3 color : source_color = vec3(1.0);
uniform float fuerza = 1.0;
void fragment() {
	ALBEDO = color;
	ALPHA = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6) * fuerza;
}"""
	return _borde_luz

static func _luz(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(color, 0.8)
	return m

func _malla(m: Mesh, mat: Material) -> MeshInstance3D:
	var g := MeshInstance3D.new()
	g.mesh = m
	g.material_override = mat
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)
	return g

## Hoja de luz con la punta hacia abajo, apoyada en su origen.
func _hoja(largo: float, ancho: float) -> MeshInstance3D:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for giro in [0.0, PI / 2]:
		var x := Vector3(cos(giro), 0, sin(giro)) * ancho / 2.0
		var alto := Vector3.UP * largo
		for v in [Vector3.ZERO, x + alto * 0.18, -x + alto * 0.18, -x + alto * 0.18, x + alto * 0.18, x * 0.7 + alto, -x + alto * 0.18, x * 0.7 + alto, -x * 0.7 + alto]:
			s.add_vertex(v)
	return _malla(s.commit(), _luz(_color))

static var _borde: GradientTexture2D
## Círculo tendido en el suelo, más vivo en el borde. También avisa de los golpes en área del enemigo.
static func circulo(color: Color) -> StandardMaterial3D:
	if _borde == null:
		_borde = Particulas._textura([Color(1, 1, 1, 0.10), Color(1, 1, 1, 0.28), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		_borde.gradient.offsets = [0.0, 0.75, 0.93, 1.0]
	var m := _luz(color)
	m.albedo_texture = _borde
	m.no_depth_test = false
	return m

## Círculo de `radio` metros que se ciñe a las cuestas: en llano se hundiría en ellas.
static func tender(mundo: World3D, centro: Vector3, radio: float) -> ArrayMesh:
	const ANILLOS := 5
	const GAJOS := 28
	var v := PackedVector3Array([Vector3(0, 0.14, 0)])
	var uv := PackedVector2Array([Vector2(0.5, 0.5)])
	var n := PackedInt32Array()
	for a in range(1, ANILLOS + 1):
		for g in GAJOS:
			var u := Vector2.from_angle(TAU * g / GAJOS) * a / ANILLOS
			var p := centro + Vector3(u.x, 0, u.y) * radio
			var q := mundo.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 3.0, p + Vector3.DOWN * 4.0, Aldea.CAPA_MUNDO))
			var y: float = clampf(q["position"].y - centro.y, -2.5, 2.5) if q else 0.0
			v.append(Vector3(u.x * radio, y + 0.14, u.y * radio))
			uv.append(u * 0.5 + Vector2(0.5, 0.5))
			var s := (g + 1) % GAJOS
			var i := 1 + (a - 1) * GAJOS
			if a == 1:
				n.append_array([0, i + g, i + s])
			else:
				n.append_array([i + g - GAJOS, i + g, i + s, i + g - GAJOS, i + s, i + s - GAJOS])
	var d := []
	d.resize(Mesh.ARRAY_MAX)
	d[Mesh.ARRAY_VERTEX] = v
	d[Mesh.ARRAY_TEX_UV] = uv
	d[Mesh.ARRAY_INDEX] = n
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d)
	return m
