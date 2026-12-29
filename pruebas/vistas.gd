extends SceneTree
## xvfb-run godot --rendering-driver opengl3 -s pruebas/vistas.gd -- <carpeta> <mapa> x,alto,z,giro,inclinación … : fotos fijas de un mapa, sin jugar.

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = false
	var m: Node3D = load("res://mundo/%s.tscn" % a[1]).instantiate()
	for q in a:
		if q.begins_with("giro="): m.get_node("Entorno").giro = float(q.trim_prefix("giro="))
	root.add_child(m)
	await process_frame
	var c := Camera3D.new()
	c.fov = 62
	c.far = 420
	root.add_child(c)
	c.make_current()
	if m.has_node("Costa") and "faro" in a: m.get_node("Costa").encender(true)
	if m.has_node("Lago") and "luz" in a:
		for v in ["ambar", "verde", "azul", "rosa"]: m.get_node("Lago").encender(v)
	if m.has_node("Quieto") and "luz" in a:
		m.get_node("Quieto").soltar_agua()
		m.get_node("Quieto").dar_hora()
		for i in 3: m.get_node("Quieto").abrir(i)
	for i in range(2, a.size()):
		if a[i] in ["faro", "luz"]: continue
		if a[i].begins_with("giro="):
			continue
		var v := Array(a[i].split(",")).map(func(s): return float(s))
		c.position = Vector3(v[0], maxf(m.get_node("Terreno").altura_mundo(v[0], v[2]), 0.0) + v[1], v[2])
		c.rotation_degrees = Vector3(v[4], v[3], 0)
		await process_frame
		RenderingServer.render_loop_enabled = true
		for k in 4: await process_frame
		root.get_texture().get_image().save_png("%s/v%d.png" % [a[0], i - 1])
		RenderingServer.render_loop_enabled = false
	quit()
