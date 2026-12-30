class_name Gestos
## Animaciones hechas por código para los vecinos cuyo modelo trae huesos pero no movimientos.

## Cuelga un AnimationPlayer con reposo, charla y espera. Los ángulos van en grados: x adelanta el hueso, z lo abre.
static func crear(modelo: Node3D) -> AnimationPlayer:
	var s: Skeleton3D = modelo.find_children("*", "Skeleton3D", true, false)[0]
	var l := AnimationLibrary.new()
	l.add_animation("idle", _anima(s, modelo, 4.8, {
		"Cuerpo": [[0, 0, -0.6], [0, 0, 0.8], [0, 0, -0.6]], "Cabeza": [[1, -7, 0], [3, 8, 1], [1, -7, 0]],
		"BrazoD": [[-3, 0, 2], [2, 0, 4], [-3, 0, 2]], "BrazoI": [[2, 0, -4], [-3, 0, -2], [2, 0, -4]],
		"AntebrazoD": [[-14, 0, 0], [-19, 0, 0], [-14, 0, 0]], "AntebrazoI": [[-18, 0, 0], [-13, 0, 0], [-18, 0, 0]]}))
	l.add_animation("talk", _anima(s, modelo, 2.6, {
		"Cuerpo": [[0, -3, 0], [0, 3, 0], [0, -3, 0]], "Cabeza": [[2, -5, 2], [-4, 4, -3], [3, 6, 1], [2, -5, 2]],
		"BrazoD": [[-16, 0, 6], [-34, 0, 10], [-20, 0, 8], [-16, 0, 6]], "BrazoI": [[-8, 0, -6], [-14, 0, -8], [-28, 0, -10], [-8, 0, -6]],
		"AntebrazoD": [[-62, 0, 0], [-88, 0, 14], [-54, 0, 0], [-62, 0, 0]], "AntebrazoI": [[-30, 0, 0], [-42, 0, 0], [-80, 0, -12], [-30, 0, 0]]}))
	l.add_animation("arms_crossed", _anima(s, modelo, 5.0, {
		"Cuerpo": [[2, 5, 1], [2, -5, -1], [2, 5, 1]], "Cabeza": [[-4, 24, 0], [-4, -22, 0], [-4, 24, 0]],
		"BrazoD": [[-20, 0, -4], [-22, 0, -4], [-20, 0, -4]], "BrazoI": [[-20, 0, 4], [-22, 0, 4], [-20, 0, 4]],
		"AntebrazoD": [[-58, 0, -34], [-60, 0, -34], [-58, 0, -34]], "AntebrazoI": [[-58, 0, 34], [-60, 0, 34], [-58, 0, 34]]}))
	var a := AnimationPlayer.new()
	a.add_animation_library("", l)
	modelo.add_child(a)
	return a

## Andar dormido, con los brazos por delante; o dormir de pie.
static func dormido(modelo: Node3D, anda := true) -> Animation:
	var s: Skeleton3D = modelo.find_children("*", "Skeleton3D", true, false)[0]
	var p := {"Cuerpo": [[3, 0, -2], [3, 0, 2], [3, 0, -2]], "Cabeza": [[18, 0, 6], [20, 0, -4], [18, 0, 6]]}
	if anda:
		p.merge({"BrazoD": [[-66, 0, 2], [-72, 0, 2], [-66, 0, 2]], "BrazoI": [[-72, 0, -2], [-66, 0, -2], [-72, 0, -2]], "AntebrazoD": [[-14, 0, 0], [-10, 0, 0], [-14, 0, 0]], "AntebrazoI": [[-10, 0, 0], [-14, 0, 0], [-10, 0, 0]],
			"MusloD": [[-22, 0, 0], [18, 0, 0], [-22, 0, 0]], "MusloI": [[18, 0, 0], [-22, 0, 0], [18, 0, 0]], "PantorrillaD": [[8, 0, 0], [14, 0, 0], [34, 0, 0], [8, 0, 0]], "PantorrillaI": [[14, 0, 0], [34, 0, 0], [8, 0, 0], [14, 0, 0]]})
	return _anima(s, modelo, 1.25 if anda else 4.0, p)

static func _anima(s: Skeleton3D, modelo: Node, dura: float, poses: Dictionary) -> Animation:
	var a := Animation.new()
	a.length = dura
	var ruta := str(modelo.get_path_to(s))
	for hueso in poses:
		var b := s.find_bone(hueso)
		if b < 0:
			continue
		var base := s.get_bone_rest(b).basis.get_rotation_quaternion()
		var t := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(t, ruta + ":" + hueso)
		a.track_set_interpolation_type(t, Animation.INTERPOLATION_CUBIC)
		var k: Array = poses[hueso]
		for i in k.size():
			var g := Vector3(k[i][0], k[i][1], k[i][2]) * PI / 180.0
			a.rotation_track_insert_key(t, dura * i / (k.size() - 1), base * Quaternion.from_euler(g))
	return a
