extends "res://pruebas/comprobar_calallave.gd"
## godot --headless --fixed-fps 60 -s pruebas/comprobar_altaguarda.gd -- <héroe> [semilla] : el capítulo III entero y, si es Darian, su prólogo.

func _initialize() -> void:
	quien = OS.get_cmdline_user_args()[0]
	seed(int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 5)
	if quien == "darian":
		await prologo()
	Juego.partida = Partida.nueva(quien, Mision.Paso.MAESTRIA, false)
	var q := Juego.partida
	q.grado = "C"
	q.capitulo = 2
	q.aliado = "aelis" if quien == "zuri" else "zuri"
	q.conocidos = [q.aliado]
	q.recados = {"sal": 3, "bisagra": 3, "lente": 3, "pan": 3}
	for i in 4: q.oficio.ascender()
	q.oficio.ganar(2350)
	q.oficio.puntos += 3
	gasta()
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	ver("el camino del este está cerrado", not j.cronica.abierta(j.cronica.puertas[1][0]) and j.cronica.abierta(j.cronica.puertas[0][0]), "nivel %d" % q.oficio.nivel)
	await habla(j.maestro)
	ver("la carta abre el capítulo III", j.partida.capitulo == 3 and j.mision.paso == Mision.Paso.SUBIDA and j._meta() == j.cronica.puertas[1][1], j.interfaz._meta.text)
	await habla(j.vecino("Tabernero"))
	await viaja(1)
	ver("llega a Altaguarda andando", j.mapa == "altaguarda" and j.mision.paso == Mision.Paso.PADRE and p.is_on_floor() and j.interfaz.hablando(), str(p.position))
	await leer()
	await habla(j.vecino("Rodrigo"))
	ver("Rodrigo señala las estelas", j.mision.paso == Mision.Paso.ESTELAS, j.interfaz._meta.text)
	await habla(j.vecino("Sancho"))
	await estelas()
	ver("suena el cuerno y bajan a la plaza", j.mision.paso == Mision.Paso.GARGOLAS and j.cuadrilla.size() == 3, j.interfaz._meta.text)
	await combate(Mision.Paso.PORTON, "gárgolas")
	# La cuesta se sube andando, y el portón no deja pasar
	p.position = j._suelo(Vector2(0, 42))
	await anda([Vector2(9, 36), Vector2(17.6, 29), Vector2(16, 20.6), Vector2(4.5, 17), Vector2(0, 11), Vector2(0, 0)])
	ver("el portón corta el paso", p.position.z > 1.4 and p.position.z < 4.0 and p.position.y > 9.5, str(p.position))
	var nuevo := j.cronica.quien_espera()
	ver("alguien espera ante el portón", nuevo != null and j._meta() == nuevo, "")
	var antes := j.cronica.aliado
	await habla(nuevo)
	ver("se une y se abre", j.cronica.aliado == nuevo and not antes.unido and j.partida.conocidos.size() == 2 and j.mision.paso == Mision.Paso.TORNOS, nuevo.nombre)
	await pasos(170)
	p.position = j._suelo(Vector2(0, 5))
	await anda([Vector2(0, -8)])
	ver("se entra en el patio", p.position.z < -7.0, str(p.position))
	var tornos: Array = j.cronica.puntos.filter(func(n): return n.nombre == "Torno")
	tornos.shuffle()                 # en cualquier orden
	for i in 3:
		await habla(tornos[i], 1.5)
		ver("torno %d: salta su guardia" % (i + 1), j.cuadrilla.size() >= 2 and not tornos[(i + 1) % 3].activo, j.cuadrilla[0].f["nombre"])
		p.vida.curar(999)
		var hasta := i + 1
		var s := await pelear(func(): return j.cronica.caps[1]._sueltos >= hasta, true)
		ver("vence en el torno %d" % (i + 1), j.cronica.caps[1]._sueltos == hasta, "en %.1f s, vida mínima %d de %d" % [s, _minima, p.vida.tope])
		await remata(func(): return j.cronica.caps[1]._sueltos < hasta)
		await pasos(20)
	ver("la torre queda libre", j.mision.paso == Mision.Paso.CAPITAN, j.interfaz._meta.text)
	gasta()
	var m := j.cronica.jefe
	if j.cronica.puntos.back().activo:
		await habla(j.cronica.puntos.back(), 2.2)
	else:                            # quien le pega antes de hablar se queda sin charla
		ver("un disparo perdido lo despertó", m.vida.actual < m.vida.tope, "vida %d de %d" % [m.vida.actual, m.vida.tope])
	ver("Malrec pelea al contestarle", m.estado != Enemigo.Estado.GUARDIA and m in j._rivales, "")
	await combate(Mision.Paso.LIBRO, "Malrec", false)
	ver("llamó a su guardia", j.cuadrilla.size() == 3, "")
	await habla(j._meta(), 1.5)
	await pasos(200)
	ver("firma y se apagan las luces", j.mision.paso == Mision.Paso.CUERNO and j.mundo.get_node("Guarda")._brillos[0].emission_energy_multiplier < 0.05, j.interfaz._meta.text)
	await habla(j.vecino("Rodrigo"))
	ver("gana el cuerno", j.partida.reliquias == ["cuerno"] and p.reliquias == ["cuerno"] and j.mision.paso == Mision.Paso.VUELTA, "")
	# El cuerno suena solo cuando va mal, y no dos veces seguidas
	var e := j._enemigo("can", Vector2(p.position.x + 3, p.position.z), 0.0)
	await pasos(2)
	e.set_physics_process(false)
	p.vida.curar(999)
	p._pasar(Jugador.Estado.SUELO)
	p.recibir(p.vida.tope * 0.72 / p.coraza, e.position)
	ver("y suena cuando hace falta", p.vida.actual > p.vida.tope * 0.6 and e._frio > 3.0, "%d de %d" % [p.vida.actual, p.vida.tope])
	p._pasar(Jugador.Estado.SUELO)
	p.recibir(p.vida.tope * 0.45 / p.coraza, e.position)
	ver("pero descansa después", p.vida.actual < p.vida.tope * 0.3, "")
	e.recibir(99999, p.position)
	for n in ["Sancho", "Justa", "Justa"]: await habla(j.vecino(n))
	ver("los recados se cruzan", j.partida.recados["hermano"] == 2 and j.partida.recados["abolladura"] == 1 and j.partida.recados["horno"] == 1, "")
	await pasos(120)
	await viaja()
	ver("vuelve al cruce y el otro espera", j.mapa == "cruce" and j.cronica.aliado.get_meta("quien") == j.partida.aliado and j.cronica.esperan.size() == 1, j.cronica.esperan[0].nombre)
	await habla(j.maestro)
	ver("capítulo III cerrado", j.mision.paso == Mision.Paso.MAESTRIA, j.interfaz._meta.text)
	var otro: Aliado = j.cronica.esperan[0]
	await habla(otro)
	ver("se cambia de compañía", j.cronica.aliado == otro and j.partida.aliado == otro.get_meta("quien") and j.cronica.esperan.size() == 1, otro.nombre)
	for n in ["Tabernero", "Herrero"]: await habla(j.vecino(n))
	await viaja()
	await habla(j.vecino("Rocío"))
	ver("el pan llega a la costa", j.mapa == "calallave" and j.partida.recados["horno"] == 2, "")
	await viaja()
	j.partida.capitulo = Mision.ULTIMO_CAPITULO
	j.partida.oficio.rondas = 6
	await habla(j.maestro)
	ver("la ronda lleva a Altaguarda", j.mision.paso == Mision.Paso.RONDA and j._meta() == j.cronica.puertas[1][1], j.interfaz._meta.text)
	await viaja(1)
	for n in ["Sancho", "Justa"]: await habla(j.vecino(n))
	ver("todos los recados", j.cronica.pendientes().is_empty() and j.partida.recados.values().all(func(v): return v == 3), "nivel %d" % j.partida.oficio.nivel)
	ver("la Guarda sigue relevada", j.mundo.get_node("Guarda")._tope.disabled and j.mundo.get_node("Guarda")._brillos[0].emission_energy_multiplier < 0.05, "")
	await combate(Mision.Paso.MAESTRIA, "ronda en el patio")
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

func gasta() -> void:
	var o := Juego.partida.oficio
	while o.puntos > 0 and ["fuerza", "vigor", "temple", "ingenio"].any(func(d): return o.mejorar(d)): pass

func remata(falta: Callable) -> void:
	if falta.call():
		for e in j.cuadrilla.duplicate():
			if is_instance_valid(e) and e.vivo(): e.recibir(99999, p.position)
	if not p.vida.viva(): p.revivir(p.position)
	await pasos(130)

func estelas() -> void:
	for n in j.cronica.puntos.duplicate():
		if n.nombre == "Estela": await habla(n, 1.5)
	await pasos(10)
	await leer()

func anda(ruta: Array) -> void:
	for q: Vector2 in ruta:
		for i in 420:
			var v := q - Vector2(p.position.x, p.position.z)
			if v.length() < 0.8: break
			j.mandos.tactil = v.normalized().rotated(j.camara.giro)
			await pasos(1)
	j.mandos.tactil = Vector2.ZERO
	await pasos(10)

func prologo() -> void:
	Juego.partida = Partida.comienzo("darian", false)
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	ver("Darian empieza en su pueblo", j.mapa == "altaguarda" and j.mision.paso == Mision.Paso.DA_PADRE and j.interfaz.hablando() and p.habilidades.is_empty(), "")
	await leer()
	await habla(j.vecino("Rodrigo"))
	await estelas()
	ver("bajan las gárgolas", j.mision.paso == Mision.Paso.DA_PELEA and j.cuadrilla.size() == 2, j.interfaz._meta.text)
	await combate(Mision.Paso.DA_SALIDA, "prólogo")
	await leer()
	ver("sale hacia el cruce", j.mision.paso == Mision.Paso.DA_SALIDA and j.cronica.abierta(j.cronica.puertas[0][0]), j.interfaz._meta.text)
	await viaja()
	ver("y llega como los demás", j.mapa == "cruce" and j.mision.paso == Mision.Paso.LLEGADA and j.lobos.size() == 2, str(p.position))
