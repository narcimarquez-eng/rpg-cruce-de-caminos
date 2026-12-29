extends SceneTree
## godot --fixed-fps 60 -s pruebas/capturas_combate.gd -- <carpeta> <portada|ajustes|creditos|pausa|charla|tabernero|amenaza|tajo|muerte> : escenas del encargo con la interfaz puesta.
var j: Juego

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var menu := a[1] in ["portada", "ajustes", "creditos"] or a[1].begins_with("elige")
	var quien: String = a[2] if a.size() > 2 else "darian"
	Juego.partida = Partida.nueva(quien, 0 if a[1] in ["lobos", "esquirla", "llegada"] else Mision.Paso.INICIO, false)
	if a[1] in ["maestro", "hoja", "saqueadores", "chaman", "aldric", "arrasa", "poder2", "poder3"]:
		Juego.partida.paso = {"maestro": Mision.Paso.HECHA, "chaman": Mision.Paso.TRABAJO_2, "aldric": Mision.Paso.TRABAJO_3, "arrasa": Mision.Paso.TRABAJO_3}.get(a[1], Mision.Paso.TRABAJO_1)
		Juego.partida.grado = "D"
		var o := Juego.partida.oficio
		o.ganar(120)
		for i in (3 if a[1] == "hoja" else 4): o.ascender()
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
			var arma: Dictionary = p.arma["golpes"][0] if a[1] == "tiro" else p.habilidades[0]
			junto(j.orco, 6.5 if "tiro" in arma else 3.0, 0.8)
			j.camara.distancia = 4.6
			await pasos(3)
			(j.mandos.atacar if a[1] == "tiro" else j.mandos.habilidad).emit()
			await pasos(int((arma["golpes"][0] + 0.12) * 60))
		"hoja":
			j.partida.oficio.mejorar("fuerza")
			j.partida.oficio.mejorar("vigor")
			j._ver_oficio()
			await pasos(3)
		"maestro":
			junto(j.maestro, 2.0, -0.7)
			await pasos(60)
			j.mandos.hablar.emit()
			await pasos(130)
		"saqueadores", "chaman", "aldric", "arrasa":
			var e := j.cuadrilla[0]
			junto(e, 5.0 if a[1] != "chaman" else 7.0, 0.5)
			j.camara.distancia = 4.4
			while e.estado != Enemigo.Estado.ATACA or e._t < e._a["impacto"] * 0.9 or (a[1] == "arrasa") != ("area" in e._a):
				p.vida.curar(99)
				await pasos(1)
			if a[1] == "chaman": await pasos(14)
		"poder2", "poder3":
			var i := 1 if a[1] == "poder2" else 2
			junto(j.cuadrilla[0], 4.5, 0.6)
			j.camara.distancia = 5.5
			await pasos(3)
			j.mandos.emit_signal(["habilidad2", "habilidad3"][i - 1])
			var h: Dictionary = p.habilidades[i]
			await pasos(int((h["golpes"][-1 if "zona" in h else 1 if h["golpes"].size() > 1 else 0] + {"columna": 0.36, "lluvia": 0.75, "nova": 0.16}.get(h.get("zona", ""), 0.1)) * 60))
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
	for i in (8 if a[1] in ["poder2", "poder3", "chaman", "humo", "hojas", "tajo", "tiro", "poder", "esquirla"] else 4): await process_frame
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
