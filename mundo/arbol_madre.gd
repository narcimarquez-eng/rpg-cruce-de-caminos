class_name ArbolMadre
extends Node3D
## El Árbol Madre de Cantalba: tronco, copa, la hondonada cerrada por sus raíces, las campanas y los pájaros.

@export var terreno: Terreno
var campanas: Array[Node3D] = []
var _puerta := Node3D.new()
var _tope := CollisionShape3D.new()
var _luces: Array[OmniLight3D] = []
var _brillos: Array[StandardMaterial3D] = []
var _bandada: Bandada

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var a: Node3D = load(Bosque.RUTA + "arbol_madre.glb").instantiate()
	GestorMateriales.vestir(a, true)
	add_child(a)
	for m: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
		m.create_trimesh_collision()
	_copa()
	_cerrar()
	_borde()
	for c in PlanoCantalba.CAMPANAS:
		_campana(c)

## La copa se hace con las copas del liquidámbar, tupidas y más verdes.
func _copa() -> void:
	var esc: Node = load(Bosque.RUTA + "liquidambar.glb").instantiate()
	var malla: ArrayMesh = (esc.find_child("lejos", true, false) as MeshInstance3D).mesh
	var mayor := 0                 # las hojas son la superficie más tupida
	for i in malla.get_surface_count():
		if malla.surface_get_array_index_len(i) > malla.surface_get_array_index_len(mayor):
			mayor = i
	var hojas := ArrayMesh.new()
	hojas.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, malla.surface_get_arrays(mayor))
	var m := ShaderMaterial.new()
	m.shader = load("res://materiales/follaje.gdshader")
	m.set_shader_parameter("hojas", load(Bosque.RUTA + "liquidambar_hojas.png"))
	m.set_shader_parameter("tinte", Color(0.50, 0.95, 0.42))
	hojas.surface_set_material(0, m)
	esc.free()
	var sitios: Array = JSON.parse_string(FileAccess.get_file_as_string(Bosque.RUTA + "arbol_madre.json"))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = hojas
	mm.instance_count = sitios.size()
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for i in sitios.size():
		var s: Array = sitios[i]
		var k: float = s[3] / 6.2
		var b := Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(k, k * 0.62, k))
		mm.set_instance_transform(i, Transform3D(b, Vector3(s[0], s[1] - 10.0 * k * 0.62, s[2])))      # el centro de la copa, en la punta de la rama
		var t := r.randf_range(0.8, 1.1)
		mm.set_instance_color(i, Color(t, t, t * 0.95))
	var o := MultiMeshInstance3D.new()
	o.multimesh = mm
	add_child(o)

func _suelo(p: Vector2) -> Vector3:
	return Vector3(p.x, terreno.altura(p.x, p.y), p.y)

## Raíces trenzadas que tapan la bajada.
func _cerrar() -> void:
	var d: Array = PlanoCantalba.RAICES
	add_child(_puerta)
	_puerta.position = _suelo(d[0])
	_puerta.rotation.y = d[1]
	var m: Node3D = load(Bosque.RUTA + "raices_puerta.glb").instantiate()
	GestorMateriales.vestir(m, true)
	_puerta.add_child(m)
	var s := StaticBody3D.new()
	_tope.shape = BoxShape3D.new()
	_tope.shape.size = Vector3(10.5, 9.0, 0.9)
	s.position = _puerta.position + Vector3.UP * 3.0
	s.rotation.y = d[1]
	s.add_child(_tope)
	add_child(s)

## Se hunden en la tierra.
func abrir(despacio := false) -> void:
	_tope.set_deferred("disabled", true)
	if despacio:
		var t := create_tween().set_parallel()
		t.tween_property(_puerta, "position:y", _puerta.position.y - 7.0, 3.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t.chain().tween_callback(_puerta.hide)
	else:
		_puerta.visible = false

## Nadie entra ni sale de la hondonada trepando por el borde: solo por la puerta.
func _borde() -> void:
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_ESTORBO
	add_child(s)
	var h: Vector2 = PlanoCantalba.HONDO
	var hueco := (PlanoCantalba.RAICES[0] as Vector2 - h).angle()
	for i in 24:
		var a := i * TAU / 24
		if absf(angle_difference(a, hueco)) < 0.30:
			continue
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		c.shape.size = Vector3(4.3, 14.0, 0.6)
		c.position = _suelo(h + Vector2.from_angle(a) * 15.6)
		c.rotation.y = -a + PI / 2
		s.add_child(c)

# --- Campanas ---

func _campana(d: Array) -> void:
	var n: Node3D = load(Aldea.RUTA + "campana.glb").instantiate()
	GestorMateriales.vestir(n, true)
	n.position = _suelo(d[0])
	n.rotation.y = d[1]
	n.scale = Vector3.ONE * d[2]
	add_child(n)
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i).resource_name == "bronce":
				var m: StandardMaterial3D = mi.get_surface_override_material(i).duplicate()
				m.emission_enabled = true
				m.emission = d[3]
				m.emission_energy_multiplier = 0.0
				mi.set_surface_override_material(i, m)
				_brillos.append(m)
	var l := OmniLight3D.new()
	l.position.y = 1.9
	l.light_color = d[3]
	l.light_energy = 0.0
	l.omni_range = 7.0
	n.add_child(l)
	_luces.append(l)
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_ESTORBO
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = Vector3(2.8, 3.0, 0.8) * d[2]
	c.position.y = 1.5 * d[2]
	s.add_child(c)
	s.position = n.position
	s.rotation.y = d[1]
	add_child(s)
	campanas.append(n)

## Se enciende con su color y se apaga despacio, a la vez que el sonido.
func destello(i: int) -> void:
	var t := create_tween().set_parallel()
	t.tween_property(_brillos[i], "emission_energy_multiplier", 0.0, 0.9).from(1.8)
	t.tween_property(_luces[i], "light_energy", 0.0, 0.9).from(3.0)
	t.tween_property(campanas[i], "rotation:x", 0.0, 0.9).from(0.05).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

# --- Los pájaros ---

func pajaros(despacio := false) -> void:
	if _bandada:
		return
	_bandada = Bandada.new(70, 34.0, 16.0)
	var h: Vector2 = PlanoCantalba.HONDO
	_bandada.position = Vector3(h.x + 6.0, 9.0, h.y + 8.0)
	add_child(_bandada)
	if despacio:
		_bandada.position.y = 0.0
		_bandada.create_tween().tween_property(_bandada, "position:y", 9.0, 5.0).set_trans(Tween.TRANS_SINE)
		_bandada.soltar(6.0)
