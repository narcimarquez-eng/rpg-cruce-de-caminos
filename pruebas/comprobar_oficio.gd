extends "res://pruebas/comprobar_heroes.gd"
## godot --headless --fixed-fps 60 -s pruebas/comprobar_oficio.gd -- <héroe> : del ingreso en el gremio a maestro, y un trabajo de los que se repiten.

func _initialize() -> void:
	quien = OS.get_cmdline_user_args()[0]
	seed(int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 7)
	Juego.partida = Partida.nueva(quien, Mision.Paso.HECHA, false)
	Juego.partida.grado = "D"
	Juego.partida.oficio.ganar(90)
	Juego.partida.capitulo = Mision.ULTIMO_CAPITULO
	Juego.directo = true
	j = load("res://nucleo/juego.tscn").instantiate()
	root.add_child(j)
	await pasos(60)
	p = j.jugador
	var o := j.partida.oficio
	ver("sin gremio no pasa del nivel 2", o.nivel == 2 and o.en_tope() and o.puntos == 1, "")
	ver("el maestro espera junto al pozo", j.maestro != null and j._meta() == j.maestro, j.interfaz._meta.text)
	await hablar()
	ver("entra en el gremio", o.rango == 1 and j.mision.paso == Mision.Paso.TRABAJO_1, o.titulo())
	# Gastar puntos en la hoja
	j.mandos.oficio.emit()
	ver("la hoja se abre y pausa", j.hoja.visible and paused and not j.interfaz.visible, "")
	var antes := [p.vida.tope, p.filo, p.coraza, o.puntos]
	for d in ["vigor", "fuerza"]:
		(j.hoja._hoja.find_children(d, "Button", true, false)[0] as Button).pressed.emit()
		await process_frame
	ver("los puntos mejoran al héroe", p.vida.tope == antes[0] + 10.0 and p.filo > antes[1] and o.puntos == antes[3] - 2, "vida %d, daño ×%.2f" % [p.vida.tope, p.filo])
	j.mandos.pausar.emit()
	ver("y se cierra", not j.hoja.visible and not paused and j.interfaz.visible, "")
	for i in 3:
		var t: Dictionary = Gremios.TRABAJOS[i].duplicate()          # lo de antes de cada pelea se prueba en comprobar_cruce
		if i == 0:
			t.merge({"donde": Vector2(10.4, 37), "quien": [["saqueador", -1.8, 0.4], ["saqueador", 1.8, -0.6], ["saqueador", 0.2, -3.0]]}, true)
			j._reunir(t)
		else:
			j.mision.poner(Mision.Paso.TRABAJO_1 + i * 2)
			j._al_trabajo()
		await acercarse(t["donde"])
		var s := await pelear(func(): return j.mision.paso != Mision.Paso.TRABAJO_1 + i * 2, true)
		ver("trabajo %d: %s" % [i + 1, t["nombre"]], j.mision.paso == Mision.Paso.VUELTA_1 + i * 2, "en %.1f s, vida mínima %d de %d, nivel %d" % [s, _minima, p.vida.tope, o.nivel])
		if j.mision.paso != Mision.Paso.VUELTA_1 + i * 2:      # para seguir probando lo demás
			for e in j.cuadrilla:
				if is_instance_valid(e): e.recibir(9999, p.position)
		if not p.vida.viva(): p.revivir(p.position)
		await hablar()
		ver("asciende", o.rango == i + 2 and p.habilidades.size() == [2, 2, 3][i], "%s, nivel %d, %d puntos" % [o.titulo(), o.nivel, o.puntos])
		while o.puntos > 0 and ["fuerza", "vigor", "temple", "ingenio"].any(func(d): return o.mejorar(d)): pass
	# Cada habilidad, sobre un blanco que aguanta
	for l in root.get_tree().get_nodes_in_group("enemigos"): l.queue_free()
	p.position = j._suelo(Juego.SALIDA)
	await pasos(90)
	for i in 3:
		var e := j._enemigo("orco", Juego.SALIDA + Vector2(0, -5), 0.0, 20.0)
		e.set_physics_process(false)
		await pasos(2)
		p.position = j._suelo(Juego.SALIDA)
		p.modelo.rotation.y = PI
		j.camara.giro = 0.0
		await pasos(12)              # que la cámara llegue: de lejos se apunta con ella
		p.recargas = [0.0, 0.0, 0.0]
		var v := e.vida.actual
		j.mandos.emit_signal(["habilidad", "habilidad2", "habilidad3"][i])
		await pasos(8)
		var a_salvo := true
		if "esquiva" in p._g:
			var mia := p.vida.actual
			p.recibir(5.0, e.position)
			a_salvo = p.vida.actual == mia
		await pasos(230)
		ver(p.habilidades[i]["nombre"], v - e.vida.actual > 20.0 and p.recargas[i] > 0.0 and a_salvo, "%d de daño, estado %d, recarga %.1f, a %.1f m" % [v - e.vida.actual, p.estado, p.recargas[i], p.position.distance_to(e.position)])
		e.queue_free()
	await hablar()
	ver("hay más trabajo siendo maestro", j.mision.paso == Mision.Paso.RONDA and j.cuadrilla.size() == 3, "")
	await acercarse(Gremios.RONDAS[0]["donde"])
	var s := await pelear(func(): return j.mision.paso == Mision.Paso.MAESTRIA, true)
	for e in j.cuadrilla:
		if is_instance_valid(e) and e.vivo(): print("queda uno a ", e.global_position.distance_to(p.position), " vida ", e.vida.actual, " estado ", e.estado, " yo ", p.position, " vida ", p.vida.actual)
	ver("y se repite", j.mision.paso == Mision.Paso.MAESTRIA and o.rondas == 1, "en %.1f s, vida mínima %d, nivel %d" % [s, _minima, o.nivel])
	# Guardar y leer
	var c := ConfigFile.new()
	o.guardar(c)
	var q := Oficio.new()
	q.leer(c)
	ver("se guarda", q.nivel == o.nivel and q.rango == o.rango and q.dotes == o.dotes and q.experiencia == o.experiencia, "")
	c.set_value("oficio", "nivel", "x")
	c.set_value("dotes", "fuerza", 900)
	q = Oficio.new()
	q.leer(c)
	ver("un archivo estropeado no rompe nada", q.nivel == 1 and q.dotes["fuerza"] == Oficio.TOPE_DOTE, "")
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

func hablar() -> void:
	var d := j.maestro.global_position + j.maestro.global_basis.z * 1.7
	p.position = j._suelo(Vector2(d.x, d.z))
	await pasos(15)
	j.mandos.hablar.emit()
	await pasos(5)
	await leer()

func acercarse(donde: Vector2) -> void:
	p.position = j._suelo(donde + donde.direction_to(Vector2.ZERO) * 13.0)
	p.vida.curar(999)
	await pasos(3)
	var n := 0
	while j._rivales.is_empty() and n < 600:
		var v := donde - Vector2(p.position.x, p.position.z)
		j.mandos.tactil = v.normalized().rotated(j.camara.giro)
		await pasos(1)
		n += 1
