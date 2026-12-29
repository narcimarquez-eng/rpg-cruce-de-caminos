class_name Esquirla
extends Node3D
## Trozo del Sello Mayor: flota, gira y se recoge al acercarse.

signal cogida

const CERCA := 1.7
var quien: Node3D
var _t := 0.0
var _cristal := MeshInstance3D.new()

func _init(color: Color, por: Node3D) -> void:
	quien = por
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = 0.2
	m.roughness = 0.08
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = 0.9
	_cristal.mesh = _tallar()
	_cristal.material_override = m
	add_child(_cristal)
	var e := Particulas.estela(0.22, Color(color, 0.6))
	e.lifetime = 1.6
	e.amount = 16
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	e.emission_sphere_radius = 0.32
	e.direction = Vector3.UP
	e.initial_velocity_min = 0.2
	e.initial_velocity_max = 0.6
	e.position.y = 0.9
	add_child(e)

func _process(d: float) -> void:
	_t += d
	_cristal.position.y = 0.95 + sin(_t * 1.8) * 0.09
	_cristal.rotation = Vector3(0.25, _t * 0.9, 0.12)
	if quien.global_position.distance_to(global_position) < CERCA:
		set_process(false)
		cogida.emit()
		queue_free()

## Cristal alargado de seis caras, roto por un lado, con las aristas vivas.
func _tallar() -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_smooth_group(-1)
	var aros := []
	for a in [[-0.20, 0.055], [0.10, 0.085]]:
		var l := []
		for i in 6:
			var g := i * TAU / 6 + (0.3 if i % 2 else 0.0)
			l.append(Vector3(cos(g) * a[1], a[0] + (0.04 if i in [1, 2] else 0.0), sin(g) * a[1] * 0.75))
		aros.append(l)
	var punta := Vector3(0.02, 0.32, 0.0)
	var pie := Vector3(-0.015, -0.27, 0.01)
	for i in 6:
		var j := (i + 1) % 6
		var b: Array = aros[0]
		var c: Array = aros[1]
		for v: Vector3 in [b[i], c[i], b[j], b[j], c[i], c[j], c[i], punta, c[j], b[i], b[j], pie]:
			s.add_vertex(v)
	s.generate_normals()
	return s.commit()
