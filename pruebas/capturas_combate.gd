extends SceneTree
## godot --fixed-fps 60 -s pruebas/capturas_combate.gd -- <carpeta> <portada|ajustes|creditos|pausa|charla|tabernero|amenaza|tajo|muerte> : escenas del encargo con la interfaz puesta.
var j: Juego

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var menu := a[1] in ["portada", "ajustes", "creditos"]
	Juego.directo = not menu
	j = load("res://nucleo/juego.tscn").instantiate()
	root.add_child(j)
	RenderingServer.render_loop_enabled = false
	await pasos(80)
	j.tactil.visible = true
	var p := j.jugador
	match a[1]:
		"ajustes": j.menu._ajustes()
		"creditos": j.menu._creditos()
		"pausa": j._pausar()
		"humo", "hojas":
			var h := a[1] == "humo"
			j.jugador.position = j._suelo(Vector2(38, -30) if h else Vector2(-20, -40))
			j.camara.giro = 0.55 if h else 0.4
			j.camara.inclinacion = 0.12 if h else -0.05
			await pasos(20)
			j.particulas._hojas.speed_scale = 25.0      # se reparten en pocos fotogramas
		"charla", "tabernero":
			junto(j.herrero if a[1] == "charla" else j.tabernero, 1.9, -0.6 if a[1] == "charla" else 0.6)
			await pasos(60)
			j.mandos.hablar.emit()
			await pasos(120)
		"amenaza":
			junto(j.orco, 5.0, 0.5)
			while j.orco.estado != Orco.Estado.ATACA or j.orco._t < 0.45: await pasos(1)
		"tajo":
			junto(j.orco, 2.0, 0.9)
			await pasos(3)
			j.mandos.atacar.emit()
			await pasos(18)
		"muerte":
			junto(j.orco, 2.0, 0.9)
			j.orco.recibir(999, p.position)
			await pasos(110)
	RenderingServer.render_loop_enabled = true
	for i in (8 if a[1] in ["humo", "hojas", "tajo"] else 4): await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [a[0], a[1]])
	quit()

func junto(quien: Node3D, dist: float, lado: float) -> void:
	var f: Vector3 = quien.global_basis.z if quien is Aldeano else quien.modelo.global_basis.z
	var q := quien.global_position + f * dist
	j.jugador.position = Vector3(q.x, j.terreno.altura(q.x, q.z) + 0.05, q.z)
	j.jugador.modelo.rotation.y = atan2(-f.x, -f.z)
	j.jugador.reset_physics_interpolation()
	j.camara.giro = atan2(f.x, f.z) + lado
	j.camara.inclinacion = -0.2
	j.camara.distancia = 3.4

func pasos(n: int) -> void:
	for i in n: await physics_frame
