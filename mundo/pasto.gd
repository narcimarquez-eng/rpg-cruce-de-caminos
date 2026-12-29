class_name Pasto
extends Node3D
## Detalle pequeño del suelo: hierba, flores y guijarros en tres órdenes de dibujo.

# casillas por lado, metros por casilla
const CAPAS := {"hierba": [0, 90, 0.36], "flores": [1, 30, 0.8], "guijarros": [2, 40, 0.5]}

@export var terreno: Terreno
var pisa: Node3D                     ## quien aplasta la hierba al pasar
var _capas := []

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var mallas := {"hierba": _mata(), "flores": _flores(), "guijarros": _guijarro()}
	for n in CAPAS:
		var d: Array = CAPAS[n]
		var m := ShaderMaterial.new()
		m.shader = load("res://materiales/pasto.gdshader")
		m.set_shader_parameter("tipo", d[0])
		m.set_shader_parameter("casillas", d[1])
		m.set_shader_parameter("paso", d[2])
		m.set_shader_parameter("alturas", terreno.alturas)
		m.set_shader_parameter("arena", 1.0 if terreno.arena else 0.0)
		m.set_shader_parameter("control", load(terreno.carpeta + "/control.png"))
		for t in ["ruido", "color_altura"]:
			m.set_shader_parameter(t, load(GestorMateriales.RUTA + t + ".png"))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mallas[n]
		mm.instance_count = d[1] * d[1]
		var o := MultiMeshInstance3D.new()
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D.IDENTITY)
		o.multimesh = mm
		o.material_override = m
		o.custom_aabb = AABB(Vector3(-64, -10, -64), Vector3(128, 40, 128))
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(o)
		_capas.append([mm, m, d[1] * d[2]])

## Cantidad de matas, de 0 a 1.
func cantidad(k: float) -> void:
	for c in _capas:
		c[0].visible_instance_count = int(c[0].instance_count * k)

func _process(_d: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var p := cam.global_position
	var f := -cam.global_basis.z
	var u := Vector2(f.x, f.z)
	for c in _capas:
		c[1].set_shader_parameter("centro", Vector2(p.x, p.z) + u * c[2] * 0.38)
		c[1].set_shader_parameter("pie", pisa.global_position if pisa else Vector3(0, -99, 0))

# --- Mallas ----------------------------------------------------------------

func _brizna(s: SurfaceTool, r: RandomNumberGenerator, base: Vector3, alto: float, ancho: float, caida: float) -> Vector3:
	var a := r.randf() * TAU
	var u := Vector3(cos(a), 0, sin(a))
	var lado := Vector3(-u.z, 0, u.x) * ancho * 0.5
	var g := r.randf()
	var medio := base + Vector3.UP * alto * 0.55 + u * caida * 0.3
	var fin := base + Vector3.UP * alto + u * caida
	var k := alto / 0.4
	var p := [base - lado, base + lado, medio - lado * 0.75, medio + lado * 0.75, fin]
	var c := [0.0, 0.0, 0.55 * k, 0.55 * k, k]
	for i in [0, 1, 2, 2, 1, 3, 2, 3, 4]:
		s.set_color(Color(minf(c[i], 1.0), g, 0))
		s.add_vertex(p[i])
	return fin

func _mata() -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var a := r.randf() * TAU
		var b := Vector3(cos(a), 0, sin(a)) * 0.24 * sqrt(r.randf())
		_brizna(s, r, b, r.randf_range(0.12, 0.30), r.randf_range(0.015, 0.025), r.randf_range(0.04, 0.16))
	return s.commit()

func _flores() -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = 8
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var a := i * TAU / 4 + r.randf()
		var b := Vector3(cos(a), 0, sin(a)) * r.randf_range(0.05, 0.28)
		var fin := _brizna(s, r, b, r.randf_range(0.26, 0.40), 0.014, r.randf_range(0.02, 0.07))
		var tam := r.randf_range(0.030, 0.045)
		var eje := Vector3(r.randf_range(-0.5, 0.5), 1, r.randf_range(-0.5, 0.5)).normalized()
		var x := eje.cross(Vector3.FORWARD).normalized()
		var z := x.cross(eje)
		for k in 5:
			var q := k * TAU / 5
			var u := x * cos(q) + z * sin(q)
			var v := x * -sin(q) + z * cos(q)
			var pts := [fin, fin + u * tam * 0.75 + v * tam * 0.42 + eje * tam * 0.2, fin + u * tam * 1.15 + eje * tam * 0.1,
					fin, fin + u * tam * 1.15 + eje * tam * 0.1, fin + u * tam * 0.75 - v * tam * 0.42 + eje * tam * 0.2]
			for j in 6:
				s.set_color(Color(1, 0.0 if j % 3 == 0 else 1.0, 1))
				s.add_vertex(pts[j])
	return s.commit()

## Esfera de pocos lados, aplastada y abollada.
func _guijarro() -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var e := SphereMesh.new()
	e.radial_segments = 6
	e.rings = 2
	e.radius = 0.055
	e.height = 0.11
	var a := e.get_mesh_arrays()
	var bollo := {}
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c := PackedColorArray()
	for i in v.size():
		var k := v[i].snapped(Vector3.ONE * 0.001)
		if not bollo.has(k):
			bollo[k] = r.randf_range(0.7, 1.3)
		v[i] = v[i] * bollo[k] * Vector3(1.25, 0.65, 0.95) + Vector3(0, 0.008, 0)
		c.append(Color(clampf(v[i].y / 0.05, 0, 1), 0, 0))
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_COLOR] = c
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m
