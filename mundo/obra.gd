class_name Obra
extends Node3D
## Lo que comparten los sitios que tienen piezas propias y cosas que se mueven.

@export var terreno: Terreno

func _pieza(nombre: String, donde: Vector2, baja := 0.0) -> Node3D:
	var n: Node3D = load(Aldea.RUTA + nombre + ".glb").instantiate()
	GestorMateriales.vestir(n, true)
	n.position = Vector3(donde.x, terreno.altura(donde.x, donde.y) - baja, donde.y)
	add_child(n)
	return n

func _poste(donde: Vector3, radio: float, alto: float, capa := Aldea.CAPA_ESTORBO) -> CollisionShape3D:
	var c := CollisionShape3D.new()
	c.shape = CylinderShape3D.new()
	c.shape.radius = radio
	c.shape.height = alto
	var s := StaticBody3D.new()
	s.collision_layer = capa
	s.position = donde + Vector3.UP * alto / 2.0
	s.add_child(c)
	add_child(s)
	return c

func _malla(m: Mesh, mat: Material, donde := Vector3.ZERO) -> MeshInstance3D:
	var o := MeshInstance3D.new()
	o.mesh = m
	o.material_override = mat
	o.position = donde
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
	return o

## Vaho que sube: el de la cascada y el del bosque al apagarse.
func _nube(cuantas: int, dura: float, lado: float, caja: Vector3, tono: Color, alfa: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.preprocess = dura                # las partículas que aún no han nacido se pintan negras en el centro
	p.amount = cuantas
	p.lifetime = dura
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = caja
	p.direction = Vector3.UP
	p.spread = 35.0
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.5
	p.gravity = Vector3(0.1, 0.05, 0.1)
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.6
	p.color = tono
	var g := Gradient.new()
	g.offsets = [0.0, 0.25, 1.0]
	g.colors = [Color(1, 1, 1, 0), Color(1, 1, 1, alfa), Color(1, 1, 1, 0)]
	p.color_ramp = g
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var q := QuadMesh.new()
	q.size = Vector2.ONE * lado
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = Particulas._textura([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	q.material = m
	p.mesh = q
	add_child(p)
	return p

## Enciende una nube poco a poco.
func _echar(p: CPUParticles3D) -> void:
	var m: StandardMaterial3D = p.mesh.material
	m.albedo_color.a = 0.0
	p.emitting = true
	create_tween().tween_property(m, "albedo_color:a", 1.0, 1.8)

## Muchas copias de una pieza en un solo dibujo.
func _repetir(nombre: String, sitios: Array, alcance := 0.0) -> MultiMeshInstance3D:
	var esc: Node = load(Aldea.RUTA + nombre + ".glb").instantiate()
	GestorMateriales.vestir(esc, true)
	var mi: MeshInstance3D = esc.find_children("*", "MeshInstance3D", true, false)[0]
	var malla: Mesh = mi.mesh.duplicate()
	for i in malla.get_surface_count():
		malla.surface_set_material(i, mi.get_surface_override_material(i))
	esc.free()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malla
	mm.instance_count = sitios.size()
	for i in sitios.size():
		mm.set_instance_transform(i, sitios[i])
	var o := MultiMeshInstance3D.new()
	o.multimesh = mm
	o.visibility_range_end = alcance
	add_child(o)
	return o
