extends SceneTree
## xvfb-run godot --rendering-driver opengl3 --fixed-fps 60 -s pruebas/fotos_intro.gd -- <salida.png> <sitio de Muestra> <héroe> <lejos,alto,giro,mira alto> [jefe|heroe|x,z] [mapa] : una foto del juego sin interfaz. La cámara mira a lo que se diga.

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = false              # necesita --fixed-fps
	Cine.apagado = true
	Muestra.quien = a[2]
	var s := a[1].split("!")                                  # sitio[!paso!capítulo[!enemigo]]
	Juego.partida = Muestra.montar(s[0])
	if s.size() > 2:
		Juego.partida.paso = Mision.Paso[s[1]]
		Juego.partida.capitulo = int(s[2])
	if a.size() > 5 and a[5] == "cerca": Muestra.donde = Vector2(float(a[4].split(",")[0]) + 3.0, float(a[4].split(",")[1]) - 14.0)   # el jugador, por allí
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	for i in 200: await physics_frame
	var j: Juego = current_scene
	while j.interfaz.hablando():
		j.interfaz._siguiente()
		await process_frame
	for i in 40: await physics_frame
	var que: String = a[4] if a.size() > 4 else "heroe"
	j.interfaz.visible = false
	for e in j.cuadrilla: e.visible = que == "jefe"
	var v := Array(a[3].split(",")).map(func(s): return float(s))
	var p := j.jugador.position
	if que == "jefe": p = j.cronica.jefe.position
	elif que == "esquirla": p = j.esquirla.position
	elif "," in que: p = j._suelo(Vector2(float(que.split(",")[0]), float(que.split(",")[1])))
	if que == "jefe" or a.size() > 5:
		j.jugador.visible = false
		for c in j.cronica.compania + j.cronica.esperan: c.visible = false
	for l in j.find_children("*", "Label3D", true, false): l.visible = false
	if j.cronica.aliado and que == "heroe":           # los cuatro en fila
		j.jugador.modelo.rotation.y = deg_to_rad(v[2])
		var g := j.jugador.modelo.global_basis
		for i in j.cronica.compania.size():
			var c := j.cronica.compania[i]
			c.set_physics_process(false)
			c.position = j._suelo(Vector2(p.x, p.z) + Vector2(g.x.x, g.x.z).normalized() * [1.25, -1.25, 2.4][i] - Vector2(g.z.x, g.z.z).normalized() * [0.25, 0.25, 0.6][i])
			c.modelo.rotation.y = deg_to_rad(v[2]) + [-0.15, 0.15, -0.3][i]
			c.reset_physics_interpolation()
	if s.size() > 3:                                         # tres enemigos delante de lo que se mira
		j._reunir({"donde": Vector2(p.x, p.z) + Vector2(sin(deg_to_rad(v[2])), cos(deg_to_rad(v[2]))) * 3.6, "quien": [[s[3], 0.0, 1.6], [s[3], 3.0, 0.0], [s[3], -3.0, -0.4]]}, 1.0, func(_t): pass)
		for e in j.cuadrilla: e.modelo.rotation.y = deg_to_rad(v[2])
	var cam := Camera3D.new()
	cam.fov = 45
	cam.far = 420
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	j.add_child(cam)
	var d: Vector3 = Vector3(sin(deg_to_rad(v[2])), 0, cos(deg_to_rad(v[2]))) * v[0]
	cam.look_at_from_position(Vector3(p.x + d.x, p.y + v[1], p.z + d.z), p + Vector3.UP * v[3])
	cam.make_current()
	for i in 30: await physics_frame
	RenderingServer.render_loop_enabled = true
	for i in 5: await process_frame
	root.get_texture().get_image().save_png(a[0])
	quit()
