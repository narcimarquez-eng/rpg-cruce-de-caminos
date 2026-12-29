extends SceneTree
## godot --fixed-fps 60 -s pruebas/capturas_combate.gd -- <carpeta> <portada|ajustes|creditos|pausa|charla|tabernero|amenaza|tajo|muerte> : escenas del encargo con la interfaz puesta.
var j: Juego

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var menu := a[1] in ["portada", "ajustes", "creditos"] or a[1].begins_with("elige")
	var quien: String = a[2] if a.size() > 2 else "darian"
	Juego.partida = Partida.nueva(quien, 0 if a[1] in ["lobos", "esquirla", "llegada"] else Mision.Paso.INICIO, false)
	Juego.directo = not menu
	j = load("res://nucleo/juego.tscn").instantiate()
	root.add_child(j)
	RenderingServer.render_loop_enabled = false
	await pasos(80)
	j.tactil.visible = true
	var p := j.jugador
	match a[1]:
		"elige", "elige_gala":
			j._elegir()
			j.eleccion._gala = a[1] == "elige_gala"
			j.eleccion.mostrar(quien)
			await pasos(20)
		"llegada": await pasos(80)
		"lobos", "esquirla":
			while j.interfaz.hablando():
				j.interfaz._siguiente()
				await pasos(2)
			junto(j.lobos[0], 5.0, 0.5)
			if a[1] == "esquirla":
				for l in j.lobos: l.recibir(99, p.position)
				junto(j.esquirla, 2.4, 0.4)
				await pasos(100)
			else:
				await pasos(28)
		"tiro", "poder":
			var arma: Dictionary = p.arma["golpes"][0] if a[1] == "tiro" else p.habilidad
			junto(j.orco, 6.5 if "tiro" in arma else 3.0, 0.8)
			j.camara.distancia = 4.6
			await pasos(3)
			(j.mandos.atacar if a[1] == "tiro" else j.mandos.habilidad).emit()
			await pasos(int((arma["golpes"][0] + 0.12) * 60))
		"gala":
			junto(j.herrero, 2.2, 2.6)
			j.mision.paso = Mision.Paso.VUELVE
			j._con = j.herrero
			j._despedida()
			await pasos(50)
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
			while j.orco.estado != Enemigo.Estado.ATACA or j.orco._t < 0.45: await pasos(1)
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
	for i in (8 if a[1] in ["humo", "hojas", "tajo", "tiro", "poder", "esquirla"] else 4): await process_frame
	root.get_texture().get_image().save_png("%s/%s%s.png" % [a[0], a[1], "_" + a[2] if a.size() > 2 else ""])
	quit()

func junto(quien: Node3D, dist: float, lado: float) -> void:
	var f: Vector3 = quien.global_basis.z if quien is Aldeano or quien is Esquirla else quien.modelo.global_basis.z
	var q := quien.global_position + f * dist
	j.jugador.position = Vector3(q.x, j.terreno.altura(q.x, q.z) + 0.05, q.z)
	j.jugador.modelo.rotation.y = atan2(-f.x, -f.z)
	j.jugador.reset_physics_interpolation()
	j.camara.giro = atan2(f.x, f.z) + lado
	j.camara.inclinacion = -0.2
	j.camara.distancia = 3.4

func pasos(n: int) -> void:
	for i in n: await physics_frame
