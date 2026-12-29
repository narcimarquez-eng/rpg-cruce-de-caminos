class_name Arco
extends Node3D
## El arco del quinto camino: apagado son piedras viejas; encendido lleva al Valle Quieto.

@export var terreno: Terreno
@export var sitio := Vector2.ZERO
@export var giro := 0.0
@export var abierto := false
var _runas: Array[StandardMaterial3D] = []
var _velo := ShaderMaterial.new()
var _luz := OmniLight3D.new()

func _ready() -> void:
	position = Vector3(sitio.x, terreno.altura(sitio.x, sitio.y) - 0.12, sitio.y)
	rotation.y = deg_to_rad(giro)
	var n: Node3D = load(Aldea.RUTA + "arco.glb").instantiate()
	GestorMateriales.vestir(n, true)
	add_child(n)
	_runas = runas(n)
	var s := StaticBody3D.new()
	for x in [-1.98, 1.98]:
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		c.shape.size = Vector3(1.0, 5.0, 1.1)
		c.position = Vector3(x, 1.5, 0)
		s.add_child(c)
	var losa := CollisionShape3D.new()          # el escalón, en rampa
	var f := ConvexPolygonShape3D.new()
	var v := PackedVector3Array()
	for i in 16:
		var u := Vector2.from_angle(TAU * i / 16)
		v.append(Vector3(u.x * 4.6, -0.5, u.y * 4.6))
		v.append(Vector3(u.x * 2.4, 0.27, u.y * 2.4))
	f.points = v
	losa.shape = f
	s.add_child(losa)
	add_child(s)
	_velo.shader = load("res://materiales/umbral.gdshader")
	_velo.set_shader_parameter("ruido", load("res://assets/terreno/ruido.png"))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var borde: Array[Vector2] = [Vector2(-1.58, 0.25), Vector2(1.58, 0.25)]
	for i in 17:
		borde.append(Vector2(cos(PI * i / 16), sin(PI * i / 16)) * 1.62 + Vector2(0, 2.12))
	for i in borde.size():
		for q: Vector2 in [Vector2(0, 2.0), borde[(i + 1) % borde.size()], borde[i]]:
			st.set_uv(Vector2(q.x / 3.3 + 0.5, 0.5 - (q.y - 2.0) / 3.6))
			st.add_vertex(Vector3(q.x, q.y, 0))
	var o := MeshInstance3D.new()
	o.mesh = st.commit()
	o.material_override = _velo
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
	_luz.light_color = Color(0.68, 0.42, 1.0)
	_luz.position = Vector3(0, 2.0, 0)
	_luz.omni_range = 8.0
	add_child(_luz)
	_brillo(1.0 if abierto else 0.0)

func encender(segundos := 0.0) -> void:
	if segundos > 0.0:
		create_tween().tween_method(_brillo, 0.0, 1.0, segundos)
	else:
		_brillo(1.0)

func _brillo(f: float) -> void:
	_velo.set_shader_parameter("fuerza", f)
	_luz.visible = f > 0.0
	_luz.light_energy = 1.8 * f
	for m in _runas:
		m.emission_energy_multiplier = 0.25 + 1.1 * f

## Copia propia de las letras grabadas de una pieza, para encenderlas sin encender las demás.
static func runas(n: Node3D) -> Array[StandardMaterial3D]:
	var l: Array[StandardMaterial3D] = []
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i).resource_name == "runa":
				var m: StandardMaterial3D = mi.get_surface_override_material(i).duplicate()
				mi.set_surface_override_material(i, m)
				l.append(m)
	return l
