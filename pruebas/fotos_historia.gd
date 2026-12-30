extends SceneTree
## xvfb-run godot --rendering-driver opengl3 --fixed-fps 60 -s pruebas/fotos_historia.gd -- <carpeta> <qué> <PASO> <capítulo> <héroe> <x,z,giro> : cómo se ve la historia: «cine0», «cine1»… (la escena del paso), «intro3», «mision» o «juego».

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = false              # necesita --fixed-fps
	Muestra.quien = a[4]
	Juego.partida = Muestra.montar({"1": "granja", "3": "altaguarda", "4": "cantalba", "5": "claraluz", "6": "fuego", "7": "escalera", "8": "almacen"}.get(a[3], "calallave"))
	Juego.partida.paso = Mision.Paso[a[2]]
	Juego.partida.capitulo = 1 if a[2].substr(0, 3) in ["AE_", "DA_", "LY_", "PRO"] else int(a[3])
	Muestra.donde = Vector2(float(a[5].split(",")[0]), float(a[5].split(",")[1]))
	Juego.directo = true
	Cine.apagado = true
	change_scene_to_file("res://nucleo/juego.tscn")
	for i in 90: await physics_frame
	var j: Juego = current_scene
	while j.interfaz.hablando():
		j.interfaz._siguiente()
		await process_frame
	Cine.apagado = false
	if a[1].begins_with("cine"):
		j.rodar([j.cronica.caps[int(a[3]) - 2 if int(a[3]) > 1 else 0].escena(Mision.Paso[a[2]])[int(a[1])]] if a[1].is_valid_int() else [j.cronica.caps[int(a[3]) - 2 if int(a[3]) > 1 else 0].escena(Mision.Paso[a[2]])[int(a[1].right(1))]])
	elif a[1].left(-1) in ["llegada", "campamento", "relevo"]:      # las del cruce
		j.rodar([(Cruce as Script).get_script_constant_map()[a[1].left(-1).to_upper()][int(a[1].right(1))]])
	elif a[1].begins_with("intro"):
		j.rodar([Historia.INTRO[int(a[1].right(1))]])
	elif a[1] == "mision":
		j._ver_mision()
	else:
		var g := deg_to_rad(float(a[5].split(",")[2]))
		j.jugador.modelo.rotation.y = g + PI
		j.camara.giro = g
		j.camara.distancia = 6.0
	for i in (150 if a[1] != "juego" else 80): await process_frame
	RenderingServer.render_loop_enabled = true
	for i in 5: await process_frame
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [a[0], a[1], a[2]])
	quit()
