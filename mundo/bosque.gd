class_name Bosque
extends Node3D
## Siembra árboles y rocas. Cada especie se dibuja con pocas órdenes: el árbol entero de cerca, dos versiones cada
## vez más ligeras y una silueta a lo lejos; otro grupo, invisible, solo da sombra. Los que quedan a la espalda de la
## cámara no se mandan a dibujar. Los modelos salen de herramientas/blender/arboles.py.

const RUTA := "res://assets/modelos/bosque/"
const ESPECIES := {
	"abeto": {"tamano": Vector2(11.3, 19.12), "tinte": Color(0.96, 1.0, 0.86), "fuste": 0.42},
	"liquidambar": {"tamano": Vector2(11.94, 17.42), "tinte": Color(1, 1, 1), "fuste": 0.36},
	"pino": {"tamano": Vector2(16.75, 13.42), "tinte": Color(1.3, 1.42, 1.2), "fuste": 0.36},
}
const REPARTO := {"cruce": ["liquidambar", "abeto"], "costa": ["pino", "pino"], "sierra": ["abeto", "abeto"], "umbria": ["abeto", "liquidambar"], "vega": ["liquidambar", "abeto"], "valle": ["liquidambar", "liquidambar"]}      ## [en los bordes, dentro]
const TINTES := {"umbria": {"liquidambar": Color(0.40, 0.84, 0.40)}, "vega": {"liquidambar": Color(1.25, 1.95, 0.30)}, "valle": {"liquidambar": Color(1.02, 1.20, 0.34)}}      ## donde aún no es otoño
const CERCA := Vector2(11, 14)       ## metros en que se funde un nivel con el siguiente
const MEDIO := Vector2(24, 28)
const LEJOS := Vector2(44, 52)
const SOMBRA := 60.0
const MARGEN := 1.5
const CASILLA := 16.0             ## los árboles se reparten por casillas: se descartan de golpe las que no se ven
const COPA := 11.0                ## lo que un árbol sobresale de su sitio, con su altura

@export var terreno: Terreno
@export_enum("cruce", "costa", "sierra", "umbria", "vega", "valle") var reparto := "cruce"
var solo := []                 ## para mirar un árbol suelto: [especie, sitio]
var _grupos := []
var _ultima := Vector3.INF
var _mira := Vector2.ZERO

func _ready() -> void:
	# Los árboles cambian de puesto en la lista al repartirse: interpolar mezclaría el sitio de uno con el de otro
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if solo:
		_especie(solo[0], [[solo[1], Color.WHITE]])
		return
	var r := RandomNumberGenerator.new()
	r.seed = 20
	var sitios := {}
	for e in REPARTO[reparto]:
		sitios[e] = []
	_sembrar(r, sitios, 4.7, 0.0, 62.0)
	_sembrar(r, sitios, 5.4 if terreno.lado > 128.0 else 6.2, 62.0, 124.0)
	for e in sitios:
		_especie(e, sitios[e])
	_troncos(sitios)
	_rocas(r)

func _sembrar(r: RandomNumberGenerator, sitios: Dictionary, paso: float, desde: float, hasta: float) -> void:
	var n := int(hasta / paso)
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var x := (i + r.randf_range(-0.38, 0.38)) * paso
			var z := (j + r.randf_range(-0.38, 0.38)) * paso
			var azar := r.randf()
			var esc := r.randf_range(0.72, 1.08)
			var giro := r.randf() * TAU
			var otono := r.randf()
			var claro := r.randf_range(0.82, 1.12)
			var lado := maxf(absf(x), absf(z))
			if lado < desde or lado >= hasta:
				continue
			var c := terreno.zona(x, z)
			# Bosque cerrado donde manda la máscara; fuera, algún árbol suelto
			var densidad := smoothstep(0.35, 0.7, c.b) * 0.72 + (0.03 if lado < terreno.media - 2.0 else 0.09)
			if azar > densidad or c.r * 6.0 < 3.4 or c.a > 0.12 or c.g > 0.5:
				continue
			var borde := c.b < 0.75
			if terreno.arena and (terreno.altura_mundo(x, z) < 1.0 or Vector2(x, z).distance_to(Vector2(2, -13)) < 23.0):
				continue
			var e: String = REPARTO[reparto][0 if otono < (0.4 if borde else 0.1) else 1]
			var b := Basis(Vector3.UP, giro).scaled(Vector3(esc, esc * r.randf_range(0.92, 1.1), esc))
			sitios[e].append([Transform3D(b, Vector3(x, terreno.altura_mundo(x, z) - 0.12, z)), Color(claro, claro, claro * r.randf_range(0.85, 1.0))])

func _especie(nombre: String, lista: Array) -> void:
	var d: Dictionary = ESPECIES[nombre]
	var tinte: Color = TINTES.get(reparto, {}).get(nombre, d["tinte"])
	var esc: Node = load(RUTA + nombre + ".glb").instantiate()
	var g := {"casillas": {}, "mm": {}}
	for s in lista:
		var t: Transform3D = s[0]
		var q := Vector2i((Vector2(t.origin.x, t.origin.z) / CASILLA).floor())
		if not q in g["casillas"]:
			g["casillas"][q] = {"pos": PackedVector2Array(), "dato": [], "todo": PackedFloat32Array()}
		var k: Dictionary = g["casillas"][q]
		var dato := PackedFloat32Array([
			t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x, t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y,
			t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z, s[1].r, s[1].g, s[1].b, 1.0])
		k["pos"].append(Vector2(t.origin.x, t.origin.z))
		k["dato"].append(dato)
		k["todo"].append_array(dato)
	var tramos := {"cerca": Vector4(0, 0, CERCA.x, CERCA.y), "medio": Vector4(CERCA.x, CERCA.y, MEDIO.x, MEDIO.y), "lejos": Vector4(MEDIO.x, MEDIO.y, LEJOS.x, LEJOS.y), "sombra": Vector4(0, 0, 9000, 9001)}
	for nivel in tramos:
		var malla: Mesh = (esc.find_child(nivel, true, false) as MeshInstance3D).mesh.duplicate()
		for i in malla.get_surface_count():
			var orig: BaseMaterial3D = malla.surface_get_material(i)
			var hoja := orig.resource_name == "hojas"
			var m := ShaderMaterial.new()
			m.shader = load("res://materiales/follaje.gdshader" if hoja else "res://materiales/corteza.gdshader")
			m.set_shader_parameter("hojas" if hoja else "corteza", orig.albedo_texture)
			m.set_shader_parameter("tramo", tramos[nivel])
			if hoja:
				m.set_shader_parameter("tinte", tinte)
			malla.surface_set_material(i, m)
		g["mm"][nivel] = _grupo(malla, lista.size(), nivel == "sombra")
	var q := QuadMesh.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://materiales/arbol_lejano.gdshader")
	m.set_shader_parameter("silueta", load(RUTA + nombre + "_lejano.png"))
	m.set_shader_parameter("tamano", d["tamano"])
	m.set_shader_parameter("tinte", tinte)
	m.set_shader_parameter("tramo", Vector4(LEJOS.x, LEJOS.y, 9000, 9001))
	q.material = m
	g["mm"]["silueta"] = _grupo(q, lista.size(), false)
	esc.free()
	_grupos.append(g)

func _grupo(malla: Mesh, n: int, sombra: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = malla
	mm.instance_count = n
	mm.visible_instance_count = 0
	var o := MultiMeshInstance3D.new()
	o.multimesh = mm
	o.custom_aabb = AABB(Vector3(-130, -20, -130), Vector3(260, 90 if solo.is_empty() else 200, 260))
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
	return mm

func _process(_d: float) -> void:
	var c := get_viewport().get_camera_3d()
	if c == null:
		return
	var mira := Vector2(-c.global_basis.z.x, -c.global_basis.z.z).normalized()
	if c.global_position.distance_to(_ultima) > 1.0 or absf(mira.angle_to(_mira)) > 0.10:
		_ultima = c.global_position
		_mira = mira
		var v := get_viewport().get_visible_rect().size
		var medio := atan(tan(deg_to_rad(c.fov) / 2.0) * maxf(v.x / v.y, 1.0)) + 0.14      # media vista, con lo que puede girar hasta el próximo reparto
		_repartir(PI if absf(c.global_basis.z.y) > 0.6 else medio)

## Decide qué árboles van en cada nivel según la distancia a la cámara, y cuáles quedan fuera de la vista.
func _repartir(medio := PI) -> void:
	var aqui := Vector2(_ultima.x, _ultima.z)
	for g in _grupos:
		var cerca := PackedFloat32Array()
		var mediano := PackedFloat32Array()
		var lejos := PackedFloat32Array()
		var sombra := PackedFloat32Array()
		var silueta := PackedFloat32Array()
		for q: Vector2i in g["casillas"]:
			var a := (Vector2(q) + Vector2(0.5, 0.5)) * CASILLA - aqui
			var dc := a.length()
			var r := CASILLA * 0.71
			var ve := dc < r + COPA or absf(_mira.angle_to(a)) < medio + asin(minf((r + COPA) / dc, 1.0))
			if not ve and dc - r > SOMBRA:
				continue
			var k: Dictionary = g["casillas"][q]
			if dc - r > SOMBRA:
				silueta.append_array(k["todo"])
				continue
			var pos: PackedVector2Array = k["pos"]
			var dato: Array = k["dato"]
			for i in pos.size():
				var d := pos[i].distance_to(aqui)
				var f: PackedFloat32Array = dato[i]
				if d < SOMBRA:
					sombra.append_array(f)
				if not ve:
					continue
				if d < CERCA.y + MARGEN:
					cerca.append_array(f)
				if d > CERCA.x - MARGEN and d < MEDIO.y + MARGEN:
					mediano.append_array(f)
				if d > MEDIO.x - MARGEN and d < LEJOS.y + MARGEN:
					lejos.append_array(f)
				if d > LEJOS.x - MARGEN:
					silueta.append_array(f)
		_mandar(g["mm"]["cerca"], cerca)
		_mandar(g["mm"]["medio"], mediano)
		_mandar(g["mm"]["lejos"], lejos)
		_mandar(g["mm"]["sombra"], sombra)
		_mandar(g["mm"]["silueta"], silueta)

func _mandar(mm: MultiMesh, datos: PackedFloat32Array) -> void:
	mm.visible_instance_count = datos.size() / 16
	datos.resize(mm.instance_count * 16)
	mm.buffer = datos

func _troncos(sitios: Dictionary) -> void:
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_ESTORBO
	add_child(s)
	for e in sitios:
		for a in sitios[e]:
			var t: Transform3D = a[0]
			if maxf(absf(t.origin.x), absf(t.origin.z)) > terreno.media - 2.0:
				continue
			var f := CylinderShape3D.new()
			f.radius = ESPECIES[e]["fuste"] * t.basis.x.length()
			f.height = 4.0
			var c := CollisionShape3D.new()
			c.shape = f
			c.position = t.origin + Vector3.UP * 1.8
			s.add_child(c)

func _rocas(r: RandomNumberGenerator) -> void:
	var esc: Node = load(RUTA + "rocas.glb").instantiate()
	var mallas := []
	for mi: MeshInstance3D in esc.find_children("*", "MeshInstance3D", true, false):
		mallas.append([mi.mesh, mi.mesh.create_convex_shape(true, true)])
	esc.free()
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_ESTORBO
	add_child(s)
	var puestas := 0
	var grande := terreno.lado / 128.0
	var m_ := 61.0 * grande
	for intento in int(3000 * grande * grande):
		if puestas >= 70 * grande * grande * 0.8 + 14:
			break
		var x := r.randf_range(-m_, m_)
		var z := r.randf_range(-m_, m_)
		var c := terreno.zona(x, z)
		# Cerca de los afloramientos, en el bosque y al borde de los caminos
		var orilla := c.r * 6.0 > 2.9 and c.r * 6.0 < 4.2
		if c.a > 0.1 or c.r * 6.0 < 2.9 or r.randf() > 0.06 + 0.7 * float(c.g > 0.15) + 0.2 * c.b + 0.22 * float(orilla):
			continue
		if terreno.arena and absf(terreno.altura(x + 1.0, z) - terreno.altura(x - 1.0, z)) + absf(terreno.altura(x, z + 1.0) - terreno.altura(x, z - 1.0)) > 1.0:
			continue               # en los cortados no se sostienen
		var k := r.randf_range(0.3, 0.75) if orilla else r.randf_range(0.5, 1.5)
		var m: Array = mallas[r.randi() % mallas.size()]
		var o := MeshInstance3D.new()
		o.mesh = m[0]
		o.position = Vector3(x, terreno.altura(x, z) - 0.05 * k, z)
		o.rotation = Vector3(r.randf_range(-0.15, 0.15), r.randf() * TAU, r.randf_range(-0.15, 0.15))
		o.scale = Vector3.ONE * k
		o.visibility_range_end = 45.0 + 35.0 * k
		add_child(o)
		var f := CollisionShape3D.new()
		f.shape = m[1]
		f.transform = o.transform
		s.add_child(f)
		puestas += 1
