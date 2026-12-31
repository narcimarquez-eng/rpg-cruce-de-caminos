class_name Hacha
extends Node3D
## El hacha que arroja un saqueador. Va recta y girando: se esquiva apartándose o rodando, y se clava donde da.

const VEL := 13.0
const VIDA := 1.3
const GIRO := 15.0
const CLAVADA := 2.5           ## segundos que se queda donde cayó
static var _piezas := {}       ## la malla del arma de cada modelo, ya suelta del esqueleto
var _rumbo: Vector3
var _dano := 0.0
var _t := 0.0
var _presa: Jugador
var _gira := Node3D.new()
var _estela: CPUParticles3D

func _init(presa: Jugador, rumbo: Vector3, dano: float, quien: Node3D) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_presa = presa
	_rumbo = rumbo.normalized()
	_dano = dano
	add_child(_gira)
	# El hueso lleva la X hacia el filo y la Y a lo largo del asta: el filo por delante, y gira por donde pesa
	var m := MeshInstance3D.new()
	var p: Array = _pieza(quien)
	m.mesh = p[0]
	m.transform = Transform3D(Basis(Vector3.UP, -PI / 2), Vector3.DOWN * 0.4) * p[1]
	_gira.add_child(m)
	_estela = Particulas.estela(0.22, Color(1.0, 0.35, 0.10, 0.7))
	_estela.position.y = 0.3
	_gira.add_child(_estela)

## La malla del hacha dentro del modelo (material «Hacha») y cómo se coloca respecto a su hueso.
static func _pieza(quien: Node3D) -> Array:
	var de := quien.scene_file_path
	if not de in _piezas:
		for mi: MeshInstance3D in quien.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(i)
				if mat.resource_name != "Hacha":
					continue
				var a := mi.mesh.surface_get_arrays(i)
				a[Mesh.ARRAY_BONES] = null
				a[Mesh.ARRAY_WEIGHTS] = null
				var suelta := ArrayMesh.new()
				suelta.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
				suelta.surface_set_material(0, mat)
				for b in mi.skin.get_bind_count():
					if mi.skin.get_bind_name(b) == "Hacha":
						_piezas[de] = [suelta, mi.skin.get_bind_pose(b)]
	return _piezas[de]

func _ready() -> void:
	look_at(global_position - _rumbo)       # el +Z, hacia donde vuela

func _process(d: float) -> void:
	_t += d
	if _rumbo == Vector3.ZERO:
		if _t > CLAVADA:
			queue_free()
		return
	_gira.rotation.x += GIRO * d
	var a := global_position
	var b := a + _rumbo * VEL * d
	var pecho := _presa.global_position + Vector3.UP * 1.0
	if Geometry3D.get_closest_point_to_segment(pecho, a, b).distance_to(pecho) < 0.65 and _presa.vida.viva():
		_presa.recibir(_dano, a - _rumbo)
		queue_free()
		return
	var toca := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, Aldea.CAPA_MUNDO))
	if toca:
		global_position = toca["position"]
		_gira.rotation.x = 1.9
		_estela.emitting = false
		_rumbo = Vector3.ZERO
		_t = 0.0
	elif _t > VIDA:
		queue_free()
	else:
		global_position = b
