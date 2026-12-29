class_name Guarda
extends Node3D
## La fortaleza de Altaguarda: se entra por su portón y tiene patio. Sus luces se apagan cuando llega el relevo.

@export var terreno: Terreno
var _hojas: Array[Node3D] = []
var _tope: CollisionShape3D
var _brillos: Array = []

func _ready() -> void:
	var d: Array = PlanoAltaguarda.FORTALEZA
	var y := terreno.altura(d[0], d[1])
	var f: Node3D = load(Aldea.RUTA + "fortaleza.glb").instantiate()
	GestorMateriales.vestir(f)
	f.scale = Vector3.ONE * d[2]
	f.position = Vector3(d[0], y, d[1])
	add_child(f)
	for mi: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
		mi.create_trimesh_collision()
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i).resource_name == "brillo":
				var m: StandardMaterial3D = mi.get_surface_override_material(i).duplicate()
				mi.set_surface_override_material(i, m)
				_brillos.append(m)
	_porton(y)

func _porton(y: float) -> void:
	var p: Array = PlanoAltaguarda.PORTON
	for s in [-1.0, 1.0]:
		var h: Node3D = load(Aldea.RUTA + "porton.glb").instantiate()
		GestorMateriales.vestir(h, true)
		h.position = Vector3(s * p[0], y - 0.05, p[1])
		h.rotation.y = 0.0 if s < 0.0 else PI
		h.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(h)
		_hojas.append(h)
	var b := StaticBody3D.new()
	_tope = CollisionShape3D.new()
	_tope.shape = BoxShape3D.new()
	_tope.shape.size = Vector3(p[0] * 2.0, 6.0, 0.4)
	b.position = Vector3(0, y + 3.0, p[1])
	b.add_child(_tope)
	add_child(b)

func abrir(despacio := false) -> void:
	_tope.set_deferred("disabled", true)
	for i in 2:
		var g := (1.75 if i == 0 else PI - 1.75)
		if despacio:
			create_tween().tween_property(_hojas[i], "rotation:y", g, 2.6).set_trans(Tween.TRANS_SINE)
		else:
			_hojas[i].rotation.y = g

func luces(si: bool, despacio := false) -> void:
	for m: StandardMaterial3D in _brillos:
		var e := 1.6 if si else 0.0
		m.emission_enabled = true
		m.emission = Color(1.0, 0.62, 0.25)
		if despacio:
			create_tween().tween_property(m, "emission_energy_multiplier", e, 3.0)
		else:
			m.emission_energy_multiplier = e
		m.albedo_color = Color(0.9, 0.7, 0.4) if si else Color(0.10, 0.11, 0.13)
