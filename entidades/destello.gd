class_name Destello
## Fogonazo breve sobre un modelo cuando recibe un golpe.

static var _brillo: StandardMaterial3D

static func en(modelo: Node3D, color := Color(1.0, 0.85, 0.65)) -> void:
	if _brillo == null:
		_brillo = StandardMaterial3D.new()
		_brillo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_brillo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_brillo.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_brillo.albedo_color = Color(color, 0.17)
	var mallas := modelo.find_children("*", "MeshInstance3D", true, false)
	for m: MeshInstance3D in mallas:
		m.material_overlay = _brillo
	await modelo.get_tree().create_timer(0.09).timeout
	for m in mallas:
		if is_instance_valid(m):
			m.material_overlay = null
