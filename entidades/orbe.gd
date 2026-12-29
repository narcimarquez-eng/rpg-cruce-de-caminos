class_name Orbe
extends Node3D
## Fuego frío que lanza un enemigo. Va recto: se esquiva apartándose o rodando.

const VEL := 11.0
const VIDA := 1.7
var _rumbo: Vector3
var _dano := 0.0
var _t := 0.0
var _presa: Jugador

func _init(presa: Jugador, rumbo: Vector3, dano: float, color: Color) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_presa = presa
	_rumbo = rumbo.normalized()
	_dano = dano
	var s := SphereMesh.new()
	s.radius = 0.17
	s.height = 0.34
	s.radial_segments = 12
	s.rings = 6
	var g := MeshInstance3D.new()
	g.mesh = s
	g.material_override = StandardMaterial3D.new()
	g.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	g.material_override.albedo_color = color.lightened(0.5)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)
	add_child(Particulas.estela(0.5, Color(color, 0.9)))

func _process(d: float) -> void:
	_t += d
	var a := global_position
	var b := a + _rumbo * VEL * d
	var pecho := _presa.global_position + Vector3.UP * 1.0
	if Geometry3D.get_closest_point_to_segment(pecho, a, b).distance_to(pecho) < 0.62 and _presa.vida.viva():
		_presa.recibir(_dano, a - _rumbo)
		queue_free()
		return
	var q := PhysicsRayQueryParameters3D.create(a, b, Aldea.CAPA_MUNDO)
	if _t > VIDA or get_world_3d().direct_space_state.intersect_ray(q):
		queue_free()
		return
	global_position = b
