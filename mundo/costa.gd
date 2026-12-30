class_name Costa
extends Node3D
## La orilla de Calallave: mar, muelle, barcas a flote, palmeras, peñascos y la luz del faro.

@export var terreno: Terreno
var _haz := Node3D.new()
var _luz := OmniLight3D.new()
var _flotan: Array[Node3D] = []
var _t := 0.0

func _ready() -> void:
	_mar()
	_muelle()
	for b in PlanoCalallave.FLOTAN:
		var n := _pieza("barca")
		n.position = Vector3(b[0], -0.12, b[1])
		n.rotation.y = deg_to_rad(b[2])
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		_flotan.append(n)
	_palmeras()
	_penas()
	_faro()

func _mar() -> void:
	for lejano in [false, true]:
		var m := ShaderMaterial.new()
		m.shader = load("res://materiales/mar.gdshader")
		m.set_shader_parameter("agua", load("res://assets/materiales/agua.png"))
		m.set_shader_parameter("alturas", terreno.alturas)
		m.set_shader_parameter("alturas_lejos", terreno.alturas_lejos)
		m.set_shader_parameter("lejano", 1.0 if lejano else 0.0)
		m.set_shader_parameter("media", terreno.media)
		m.set_shader_parameter("cerca", Vector4(-terreno.media, 0, terreno.media, terreno.media))
		var p := PlaneMesh.new()
		p.size = Vector2(1000, 640) if lejano else Vector2(terreno.lado, terreno.media + 20.0)      # también las salinas, tierra adentro
		p.subdivide_width = 49 if lejano else 127
		p.subdivide_depth = 31 if lejano else 63
		p.material = m
		var o := MeshInstance3D.new()
		o.mesh = p
		o.position.z = 320.0 if lejano else terreno.media / 2.0 - 10.0
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(o)

func _pieza(nombre: String) -> Node3D:
	var n: Node3D = load(Aldea.RUTA + nombre + ".glb").instantiate()
	GestorMateriales.vestir(n, true)
	add_child(n)
	return n

func _muelle() -> void:
	var d: Array = PlanoCalallave.MUELLE
	var y := terreno.altura(d[0], d[1]) + 0.02
	for i in d[2]:
		_pieza("muelle").position = Vector3(d[0], y, d[1] + 2.0 + i * 4.0)
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = Vector3(2.7, 0.4, d[2] * 4.0)
	var s := StaticBody3D.new()
	s.position = Vector3(d[0], y - 0.2, d[1] + d[2] * 2.0)
	s.add_child(c)
	add_child(s)

func _palmeras() -> void:
	var esc: Node3D = load("res://assets/modelos/bosque/palmera.glb").instantiate()
	for mi: MeshInstance3D in esc.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var o: BaseMaterial3D = mi.mesh.surface_get_material(i)
			var hoja := "copa" in mi.name
			var m := ShaderMaterial.new()
			m.shader = load("res://materiales/%s.gdshader" % ("follaje" if hoja else "corteza"))
			m.set_shader_parameter("hojas" if hoja else "corteza", o.albedo_texture)
			mi.mesh.surface_set_material(i, m)
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_ESTORBO
	add_child(s)
	for p in PlanoCalallave.PALMERAS:
		var n: Node3D = esc.duplicate()
		n.position = Vector3(p[0], terreno.altura(p[0], p[1]) - 0.1, p[1])
		n.rotation.y = deg_to_rad(p[3])
		n.scale = Vector3.ONE * p[2] * 0.72
		add_child(n)
		var c := CollisionShape3D.new()
		c.shape = CylinderShape3D.new()
		c.shape.radius = 0.28
		c.shape.height = 4.0
		c.position = n.position + Vector3.UP * 1.8
		s.add_child(c)
	esc.free()

func _penas() -> void:
	var esc: Node = load("res://assets/modelos/bosque/rocas.glb").instantiate()
	var mallas := esc.find_children("*", "MeshInstance3D", true, false).map(func(m): return m.mesh)
	esc.free()
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var s := StaticBody3D.new()
	add_child(s)
	for p in PlanoCalallave.PENAS:
		var m: Mesh = mallas[r.randi() % mallas.size()]
		var o := MeshInstance3D.new()
		o.mesh = m
		var pie := INF                   # se asienta en lo más bajo de lo que pisa
		for k in 6:
			var b := Vector2(p[0], p[1]) + Vector2(0.7 * p[2], 0).rotated(k * TAU / 6.0)
			pie = minf(pie, terreno.altura(b.x, b.y))
		o.position = Vector3(p[0], pie - 0.05 * p[2], p[1])
		o.rotation = Vector3(r.randf_range(-0.25, 0.25), r.randf() * TAU, r.randf_range(-0.25, 0.25))
		o.scale = Vector3(p[2], p[2] * r.randf_range(1.0, 1.5), p[2])
		add_child(o)
		var c := CollisionShape3D.new()
		c.shape = m.create_convex_shape(true, true)
		c.transform = o.transform
		s.add_child(c)

func _faro() -> void:
	var f := PlanoCalallave.FARO
	_haz.position = Vector3(f.x, terreno.altura(f.x, f.y) + 12.6, f.y)
	_haz.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [1.0, -1.0]:
		for eje: Vector3 in [Vector3.UP, Vector3.RIGHT]:
			var q := [[eje * -0.5, Vector2(0, 0)], [eje * 0.5, Vector2(1, 0)], [eje * 5.0 + Vector3(0, 0, 70 * s), Vector2(1, 1)], [eje * -5.0 + Vector3(0, 0, 70 * s), Vector2(0, 1)]]
			for i in [0, 1, 2, 0, 2, 3]:
				st.set_uv(q[i][1])
				st.add_vertex(q[i][0])
	var o := MeshInstance3D.new()
	o.mesh = st.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://materiales/haz.gdshader")
	o.material_override = m
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_haz.add_child(o)
	_luz.light_color = Color(1.0, 0.84, 0.55)
	_luz.light_energy = 2.0
	_luz.omni_range = 11.0
	_haz.add_child(_luz)
	add_child(_haz)
	encender(false)

func encender(si: bool) -> void:
	_haz.visible = si
	(GestorMateriales.superficie("luz_faro", true) as StandardMaterial3D).emission_energy_multiplier = 3.0 if si else 0.0

func _process(d: float) -> void:
	_t += d
	_haz.rotation.y = _t * TAU / 15.0          # una vuelta cada quince segundos, como dice Telmo
	for i in _flotan.size():
		_flotan[i].position.y = -0.12 + 0.05 * sin(_t * 1.1 + i * 2.0)
		_flotan[i].rotation.z = 0.05 * sin(_t * 0.9 + i)
