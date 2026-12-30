extends SceneTree
## xvfb-run godot --rendering-driver opengl3 -s pruebas/arboles.gd -- <salida.png> <original.glb> <especie> <mapa> [metros] [copa]: el árbol original a la izquierda y el del juego a la derecha, con la luz de ese mapa.

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = false
	var m: Node3D = load("res://mundo/%s.tscn" % a[3]).instantiate()
	var lejos := float(a[4]) if a.size() > 4 else 24.0
	var reparto: String = m.get_node("Bosque").reparto if m.has_node("Bosque") else "cruce"
	root.add_child(m)
	await process_frame
	for n in m.get_children():
		if n is Node3D and n.name != "Entorno": n.visible = false
	var suelo := MeshInstance3D.new()
	suelo.mesh = PlaneMesh.new()
	suelo.mesh.size = Vector2(400, 400)
	suelo.mesh.material = StandardMaterial3D.new()
	suelo.mesh.material.albedo_color = Color(0.2, 0.26, 0.1)
	suelo.position.y = 100
	root.add_child(suelo)
	var d := GLTFDocument.new()
	var e := GLTFState.new()
	d.append_from_file(a[1], e)
	var o: Node3D = d.generate_scene(e)
	o.position = Vector3(-8.5, 100, 0)
	root.add_child(o)
	for g: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false):
		for i in g.mesh.get_surface_count(): (g.mesh.surface_get_material(i) as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	var b := Bosque.new()
	b.reparto = reparto
	b.solo = [a[2], Transform3D(Basis(), Vector3(8.5, 100, 0))]
	root.add_child(b)
	var c := Camera3D.new()
	c.fov = 50 if lejos < 40.0 else 50.0 * 24.0 / lejos
	c.position = Vector3(0, 102 if a.size() > 5 else 107, lejos)
	root.add_child(c)
	c.look_at(Vector3(0, 108, 0))
	c.make_current()
	for i in 4: await process_frame
	RenderingServer.render_loop_enabled = true
	for i in 6: await process_frame
	root.get_texture().get_image().save_png(a[0])
	print("gd: triangulos ", root.get_render_info(0, 1), " + ", root.get_render_info(1, 1))
	quit()
