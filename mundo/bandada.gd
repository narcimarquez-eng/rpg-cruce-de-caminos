class_name Bandada
extends MultiMeshInstance3D
## Pájaros que dan vueltas. El vuelo entero lo calcula el sombreador: una sola orden de dibujo.

var _m := ShaderMaterial.new()

func _init(cuantos: int, radio: float, alto: float, tamano := 1.0, tono := Color(0.08, 0.07, 0.08)) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var r := RandomNumberGenerator.new()
	r.seed = 14
	_m.shader = load("res://materiales/bandada.gdshader")
	_m.set_shader_parameter("radio", radio)
	_m.set_shader_parameter("alto", alto)
	_m.set_shader_parameter("tono", tono)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = _pajaro(tamano)
	multimesh.instance_count = cuantos
	for i in cuantos:
		multimesh.set_instance_transform(i, Transform3D.IDENTITY)
		multimesh.set_instance_custom_data(i, Color(r.randf(), (i + r.randf() * 0.7) / cuantos, r.randf(), r.randf()))
	material_override = _m
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-radio, -3, -radio), Vector3(radio * 2, alto + 6, radio * 2))

## Salen todos del mismo sitio y se reparten por el cielo.
func soltar(dura: float) -> Tween:
	_m.set_shader_parameter("suelta", 0.0)
	var t := create_tween()
	t.tween_method(func(k: float): _m.set_shader_parameter("suelta", k), 0.0, 1.0, dura)
	return t

## Unos pocos que escapan hacia arriba y se pierden de vista.
static func escapa(en: Node, donde: Vector3) -> void:
	var b := Bandada.new(5, 3.5, 3.0, 0.8, Color(0.16, 0.13, 0.12))
	b.position = donde
	en.add_child(b)
	b.soltar(1.4)
	var t := b.create_tween()
	t.tween_property(b, "position:y", donde.y + 26.0, 4.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(b.queue_free)

## Cuerpo de huso, cola y dos alas de dos tramos.
func _pajaro(k: float) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p := [Vector3(0, 0, 0.20), Vector3(0.045, 0, 0.03), Vector3(-0.045, 0, 0.03), Vector3(0, 0, -0.16), Vector3(0.05, 0, -0.27), Vector3(-0.05, 0, -0.27)]
	for t in [[0, 1, 2], [1, 3, 2], [3, 4, 5]]:
		for i in t:
			s.add_vertex(p[i] * k)
	for l in [-1.0, 1.0]:
		var a := [Vector3(0.02 * l, 0, 0.09), Vector3(0.02 * l, 0, -0.07), Vector3(0.19 * l, 0, 0.12), Vector3(0.20 * l, 0, -0.05), Vector3(0.42 * l, 0, -0.04)]
		for t in [[0, 1, 2], [1, 3, 2], [2, 3, 4]]:
			for i in t:
				s.add_vertex(a[i] * k)
	return s.commit()
