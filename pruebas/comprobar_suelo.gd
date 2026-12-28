extends SceneTree
## godot --headless -s pruebas/comprobar_suelo.gd : la colisión debe coincidir con Terreno.altura()
func _initialize() -> void:
	var t := Terreno.new()
	root.add_child(t)
	for i in 3:
		await physics_frame
	var peor := 0.0
	var fallos := 0
	for i in 400:
		var x := randf_range(-60, 60)
		var z := randf_range(-60, 60)
		var r := root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 80, z), Vector3(x, -40, z)))
		if r.is_empty():
			fallos += 1
		else:
			peor = maxf(peor, absf(r.position.y - t.altura(x, z)))
	print("rayos sin suelo: %d · diferencia máxima: %.3f m" % [fallos, peor])
	quit(1 if fallos > 0 or peor > 0.1 else 0)
