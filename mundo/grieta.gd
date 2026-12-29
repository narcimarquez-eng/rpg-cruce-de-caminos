class_name Grieta
extends Obra
## Una raja en el aire por la que se pasa: el velo de luz, las piedras que levanta y su resplandor.

@export var sitio := Vector2.ZERO
@export var giro := 0.0
@export var abierta := true
var _velo := ShaderMaterial.new()
var _luz := OmniLight3D.new()

func _ready() -> void:
	position = Vector3(sitio.x, terreno.altura(sitio.x, sitio.y), sitio.y)
	rotation.y = deg_to_rad(giro)
	var n: Node3D = load(Aldea.RUTA + "quicio.glb").instantiate()
	GestorMateriales.vestir(n, true)
	add_child(n)
	for x in [-2.0, 2.0]:
		var c := CollisionShape3D.new()
		c.shape = CylinderShape3D.new()
		c.shape.radius = 0.8
		c.shape.height = 3.0
		c.position = Vector3(x, 1.0, 0)
		var s := StaticBody3D.new()
		s.collision_layer = Aldea.CAPA_ESTORBO
		s.add_child(c)
		add_child(s)
	_velo.shader = load("res://materiales/grieta.gdshader")
	_velo.set_shader_parameter("ruido", load("res://assets/terreno/ruido.png"))
	_malla(raja(1.25, 2.75), _velo, Vector3(0, 2.6, 0))
	_luz.light_color = Color(0.68, 0.42, 1.0)
	_luz.position = Vector3(0, 2.2, 0.6)
	_luz.omni_range = 9.0
	add_child(_luz)
	_brillo(1.0)
	mostrar(abierta)

func mostrar(si: bool) -> void:
	visible = si
	for s: CollisionShape3D in find_children("*", "CollisionShape3D", true, false):
		s.set_deferred("disabled", not si)

## Se abre delante de todos.
func abrir() -> void:
	mostrar(true)
	scale = Vector3(0.05, 1, 0.05)
	create_tween().tween_property(self, "scale", Vector3.ONE, 1.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _brillo(f: float) -> void:
	_velo.set_shader_parameter("fuerza", f)
	_luz.light_energy = 2.0 * f

## Un huso de bordes rotos, de medio ancho a y medio alto b.
static func raja(a: float, b: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 28
	var borde: Array[Vector2] = []
	for i in n:
		var u := Vector2.from_angle(TAU * i / n)
		var k := 1.0 + (0.16 if i % 2 else -0.10) * sin(i * 2.7)
		borde.append(Vector2(u.x * (1.0 - 0.35 * absf(u.y)) * k, u.y))
	for i in n:
		var c := borde[i]
		var d := borde[(i + 1) % n]
		for q in [[Vector2.ZERO, 0.0], [d * 0.7, 0.7], [c * 0.7, 0.7], [d * 0.7, 0.7], [d, 1.0], [c, 1.0], [d * 0.7, 0.7], [c, 1.0], [c * 0.7, 0.7]]:
			var v := Vector2((q[0].x + 0.18 * sin(q[0].y * 5.0)) * a, q[0].y * b)
			st.set_uv(v)
			st.set_uv2(Vector2(q[1], 0))
			st.add_vertex(Vector3(v.x, v.y, 0))
	return st.commit()
