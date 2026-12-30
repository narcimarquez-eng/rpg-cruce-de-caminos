extends SceneTree
## xvfb-run godot --rendering-driver opengl3 --fixed-fps 60 -s pruebas/fotos_lago.gd -- <salida.png> <barca|luces|salto> : lo que solo se ve jugando en Claraluz.

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = false              # necesita --fixed-fps
	Cine.apagado = true
	Muestra.quien = "lyra"
	Juego.partida = Muestra.montar("claraluz")
	Juego.partida.paso = {"barca": Mision.Paso.BARCA, "luces": Mision.Paso.LY_LUCES, "salto": Mision.Paso.NENUFARES}[a[1]]
	Juego.partida.capitulo = 1 if a[1] == "luces" else 5
	Muestra.donde = {"barca": Vector2(29, -14), "luces": Vector2(30, 47.5), "salto": Vector2(38, 50.5)}[a[1]]
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	for i in 90: await physics_frame
	var j: Juego = current_scene
	while j.interfaz.hablando():
		j.interfaz._siguiente()
		await process_frame
	var k: CapClaraluz = j.cronica.caps[3]
	j.camara.giro = {"barca": 1.35, "luces": 0.0, "salto": PI}[a[1]]
	j.camara.inclinacion = -0.3
	if a[1] == "barca":
		k._embarcar()
		j.camara.distancia = 6.5
		j.mandos.tactil = Vector2(0.1, -1)
		for i in 200: await physics_frame
	elif a[1] == "salto":
		j.mandos.tactil = Vector2(0, -1)
		for i in 32: await physics_frame
		j.mandos.saltar.emit()
		for i in 16: await physics_frame
	RenderingServer.render_loop_enabled = true
	for i in 5: await process_frame
	root.get_texture().get_image().save_png(a[0])
	quit()
