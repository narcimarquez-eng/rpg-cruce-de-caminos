class_name Onda
extends Node3D
## El anillo que corre por el suelo después de un puñetazo. Se salta, o se rueda a través.

const VEL := 8.5
const LEJOS := 17.0
var _presa: Jugador
var _dano := 0.0
var _t := 0.0
var _dado := false
var _mat: StandardMaterial3D
var _anillo: MeshInstance3D

func _init(presa: Jugador, dano: float, color: Color, tarda := 0.0) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_presa = presa
	_dano = dano
	_t = -tarda
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.vertex_color_use_as_albedo = true
	_mat.albedo_color = color
	_anillo = MeshInstance3D.new()
	_anillo.mesh = _pared()
	_anillo.material_override = _mat
	_anillo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_anillo.visible = false
	add_child(_anillo)

## Una pared baja de luz, de radio 1, que se apaga hacia arriba.
static func _pared() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 48:
		var a := Vector2.from_angle(TAU * i / 48)
		var b := Vector2.from_angle(TAU * (i + 1) / 48)
		for q in [[a, 0.0], [b, 0.0], [b, 0.9], [a, 0.0], [b, 0.9], [a, 0.9]]:
			st.set_color(Color(1, 1, 1, 0.0 if q[1] > 0.0 else 0.95))
			st.add_vertex(Vector3(q[0].x, q[1], q[0].y))
	return st.commit()

func _physics_process(d: float) -> void:
	_t += d
	if _t < 0.0:
		return
	var r := 1.5 + _t * VEL
	_anillo.visible = true
	_anillo.scale = Vector3(r, 1.0, r)
	_mat.albedo_color.a = 1.0 - smoothstep(LEJOS * 0.6, LEJOS, r)
	var a := _presa.global_position - global_position
	if not _dado and absf(Vector2(a.x, a.z).length() - r) < 0.45 and a.y < 0.55 and a.y > -1.5:
		_dado = true
		_presa.recibir(_dano, global_position)
	if r > LEJOS:
		queue_free()
