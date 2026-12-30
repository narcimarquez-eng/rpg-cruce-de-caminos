extends "res://pruebas/comprobar_altaguarda.gd"
## godot --headless --fixed-fps 60 -s pruebas/comprobar_cantalba.gd -- <héroe> [semilla] : el capítulo IV entero y, si es Aelis, su prólogo.

func _initialize() -> void:
	quien = OS.get_cmdline_user_args()[0]
	seed(int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 5)
	var parte := int(OS.get_cmdline_user_args()[2]) if OS.get_cmdline_user_args().size() > 2 else 0      # 1: solo el prólogo; 2: solo el capítulo
	if quien == "aelis" and parte != 2:
		await prologo()
		if parte == 1:
			print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
			quit(mal)
			return
	Juego.partida = Partida.nueva(quien, Mision.Paso.MAESTRIA, false)
	var q := Juego.partida
	q.grado = "C"
	q.capitulo = 3
	q.conocidos = {"darian": ["zuri", "lyra"], "aelis": ["zuri", "darian"], "zuri": ["aelis", "darian"], "lyra": ["zuri", "darian"]}[quien]
	q.aliado = q.conocidos[1]
	q.reliquias = ["cuerno"]
	q.recados = {"sal": 3, "bisagra": 3, "lente": 3, "pan": 3, "abolladura": 3, "hermano": 3, "horno": 3}
	for i in 4: q.oficio.ascender()
	q.oficio.ganar(3150)
	q.oficio.puntos += 7
	gasta()
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	ver("el camino del bosque está cerrado", not j.cronica.abierta(j.cronica.puertas[2][0]) and j.cronica.esperan.size() == 1, "nivel %d" % q.oficio.nivel)
	await habla(j.maestro)
	ver("la carta abre el capítulo IV", j.partida.capitulo == 4 and j.mision.paso == Mision.Paso.UMBRIA and j._meta() == j.cronica.puertas[2][1], j.interfaz._meta.text)
	await viaja(2)
	ver("llega a Cantalba andando", j.mapa == "cantalba" and j.mision.paso == Mision.Paso.ORIANA and p.is_on_floor() and j.interfaz.hablando(), str(p.position))
	await leer()
	ver("el bosque está mudo", j.sonido.mudo and j.sonido._ambiente.stream.resource_path.ends_with("viento.ogg"), "")
	await habla(j.vecino("Breixo"))
	await habla(j.vecino("Maruxa"))
	await habla(j.vecino("Oriana"))
	var k: CapCantalba = j.cronica.caps[2]
	ver("Oriana manda a por los polluelos", j.mision.paso == Mision.Paso.POLLUELOS and k._pollos.size() == 3 and j._meta() in k._pollos, j.interfaz._meta.text)
	await polluelos(k)
	await leer()
	ver("salen los pájaros sin canto", j.mision.paso == Mision.Paso.BANDADA and j.cuadrilla.size() == 3, j.interfaz._meta.text)
	await combate(Mision.Paso.ESPESURA, "pájaros")
	ver("y se van volando", j.cuadrilla.all(func(e): return not is_instance_valid(e) or not e.vivo()), "")
	await leer()
	await espesura(k)
	await urraca(k)
	ver("la canción está entera", j.mision.paso == Mision.Paso.RAICES, j.interfaz._meta.text)
	# Las raíces cierran la hondonada, y no se entra trepando
	p.position = j._suelo(Vector2(-4, -5))
	await anda([Vector2(-7, -9.6), Vector2(-11, -15)])
	ver("las raíces cortan el paso", p.position.distance_to(j._suelo(Vector2(-7.6, -10.6))) < 4.0, str(p.position))
	for desde in [Vector2(5, -30), Vector2(-14, -1.5), Vector2(-24, -46)]:
		p.position = j._suelo(desde)
		await anda([PlanoCantalba.HONDO])
		ver("no se entra trepando", Vector2(p.position.x, p.position.z).distance_to(PlanoCantalba.HONDO) > 12.5, str(p.position))
	var nuevo := j.cronica.quien_espera()
	ver("alguien espera junto a las campanas", nuevo != null and j._meta() == nuevo, "")
	await habla(nuevo)
	ver("se une: ya son cuatro", j.cronica.aliado == nuevo and j.partida.conocidos.size() == 3 and j.mision.paso == Mision.Paso.CAMPANAS, nuevo.nombre)
	await campana(0)
	ver("sin escuchar no vale", k._van == 0 and k.pregunta.is_empty(), "")
	await habla(k._llamado("Las raíces"), 1.6)
	ver("el árbol pregunta", k.pregunta.size() == 3 and k._cantando, str(k.pregunta))
	await pasos(180)
	var era := k.pregunta.duplicate()
	await campana(era[0])
	await campana((era[1] + 1) % 3)
	ver("si se falla, la repite igual", k._cantando and k.pregunta == era, "")
	await pasos(300)
	for i in era: await campana(i)
	await pasos(80)
	ver("brota la maleza", k._ronda == 1 and j.cuadrilla.size() == 3, j.cuadrilla[0].f["nombre"])
	p.vida.curar(999)
	var s := await pelear(func(): return k._llamado("Las raíces").activo, true)
	ver("vence a la maleza", k._llamado("Las raíces").activo, "en %.1f s, vida mínima %d de %d" % [s, _minima, p.vida.tope])
	await remata(func(): return not k._llamado("Las raíces").activo)
	await habla(k._llamado("Las raíces"), 1.6)
	await pasos(220)
	ver("la segunda es más larga", k.pregunta.size() == 4, str(k.pregunta))
	for i in k.pregunta.duplicate(): await campana(i)
	ver("las raíces se abren", j.mision.paso == Mision.Paso.SILVAN, j.interfaz._meta.text)
	await pasos(230)
	gasta()
	p.position = j._suelo(Vector2(-4, -5))
	await anda([Vector2(-7, -9.6), Vector2(-11, -15)])
	ver("se baja a la hondonada", p.position.y < 0.0, str(p.position))
	var m := j.cronica.jefe
	await habla(j.cronica.puntos.back(), 2.2)
	ver("Silvan pelea al contestarle", m.estado != Enemigo.Estado.GUARDIA and m in j._rivales, "")
	await combate(Mision.Paso.FLAUTA, "Silvan", false)
	ver("tocó la flauta", j.cuadrilla.size() == 3, "")
	await habla(j._meta(), 1.6)
	await leer()
	await pasos(330)
	ver("vuelven los pájaros", j.mision.paso == Mision.Paso.MIRLO and j.mundo.get_node("ArbolMadre")._bandada != null and j.sonido._ambiente.stream.resource_path.ends_with("ambiente.ogg") and j.vecino("Ivo") != null, j.interfaz._meta.text)
	await habla(j.vecino("Oriana"))
	ver("gana el mirlo", p.reliquias == ["cuerno", "mirlo"] and j.mision.paso == Mision.Paso.RETORNO, "")
	var e := j._enemigo("cuervo", Vector2(p.position.x + 3, p.position.z), 0.0)
	await pasos(2)
	p.vida.actual = p.vida.tope * 0.5
	p.recargas = [5.0, 1.0, 0.0]
	e.recibir(99999, p.position)
	ver("y canta al vencer", absf(p.vida.actual - p.vida.tope * 0.57) < 1.0 and absf(p.recargas[0] - 3.0) < 0.1 and p.recargas[1] == 0.0, "%d de %d" % [p.vida.actual, p.vida.tope])
	await pasos(130)
	await habla(j.vecino("Ivo"))
	for n in ["Breixo", "Maruxa", "Oriana"]: await habla(j.vecino(n))
	ver("los recados salen", j.partida.recados["pico"] == 1 and j.partida.recados["queso"] == 1 and j.partida.recados["correo"] == 1, "")
	await viaja()
	ver("vuelve al cruce y dos esperan", j.mapa == "cruce" and j.cronica.esperan.size() == 2, "")
	await habla(j.maestro)
	ver("capítulo IV cerrado", j.mision.paso == Mision.Paso.MAESTRIA and "carta" in j.interfaz._meta.text, j.interfaz._meta.text)
	await viaja()
	await habla(j.vecino("Marina"))
	await habla(j.vecino("Telmo"))
	await viaja()
	await viaja(1)
	await habla(j.vecino("Justa"))
	await viaja()
	j.partida.capitulo = Mision.ULTIMO_CAPITULO
	j.partida.oficio.rondas = 8
	await habla(j.maestro)
	ver("la ronda lleva a Cantalba", j.mision.paso == Mision.Paso.RONDA and j._meta() == j.cronica.puertas[2][1], j.interfaz._meta.text)
	await viaja(2)
	for n in ["Breixo", "Maruxa", "Oriana"]: await habla(j.vecino(n))
	ver("todos los recados", j.cronica.pendientes().is_empty() and j.partida.recados.values().all(func(v): return v == 3), "nivel %d" % j.partida.oficio.nivel)
	ver("Cantalba sigue cantando", not j.sonido.mudo and j.mundo.get_node("ArbolMadre")._tope.disabled and j.vecino("Ivo") != null, "")
	await combate(Mision.Paso.MAESTRIA, "ronda")
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

func campana(i: int) -> void:
	for n in j.cronica.puntos:
		if n.nombre == "Campana" and n.get_meta("cual") == i:
			var c := Vector2(1.5, 3).normalized() * 1.7
			p.position = j._suelo(Vector2(n.position.x, n.position.z) + c)
			p.velocity = Vector3.ZERO
	await pasos(6)
	j.mandos.hablar.emit()
	await pasos(6)

## La fila de verdad: se los llama y se vuelve andando con ellos; si se corre, se quedan atrás.
func polluelos(k: CapCantalba) -> void:
	await palpa(k._pollos[0], 1.4)
	ver("el primero sigue", k._pollos[0].sigue == p and not k._pollos[0].activo, k._pollos[0].nombre)
	await anda([Vector2(18, 50), Vector2(6.4, 57)])
	ver("y no se pierde a buen paso", not k._pollos[0].espera, "a %.1f m" % k._pollos[0].position.distance_to(p.position))
	await toca_aqui(k._pollos[1])
	await anda([Vector2(-10, 53), Vector2(-12.2, 51.6)])
	await toca_aqui(k._pollos[2])
	ver("van en fila", k._pollos[2].sigue == k._pollos[1] and k._pollos[1].sigue == k._pollos[0], "")
	p.position = j._suelo(Vector2(20, 12))
	await pasos(4)
	ver("lejos se paran", k._pollos.all(func(o): return o.espera) and j._meta() in k._pollos, "")
	p.position = k._pollos[0].position + Vector3(0.8, 0.1, 0)
	await pasos(4)
	await anda([Vector2(-10, 53), Vector2(6, 56), Vector2(18, 50), Vector2(23, 38), Vector2(18, 26)], 0.72)
	ver("la fila aguanta la vuelta", k._pollos.all(func(o): return not o.espera), "")
	await anda([Vector2(24, 13), Vector2(21.6, 6.6)], 0.72)
	await pasos(260)
	ver("los tres en casa", k._pollos.all(func(o): return o.en_casa), "")

func toca_aqui(n: Punto) -> void:
	await pasos(4)
	ver("alcanza a " + n.nombre, j._cercano() == n, "a %.1f m" % p.position.distance_to(n.position))
	j.mandos.hablar.emit()
	await pasos(4)

const SENDA := [Vector2(52, -10), Vector2(54, -16), Vector2(54.4, -22), Vector2(52.6, -28), Vector2(51.2, -34), Vector2(52, -40), Vector2(54, -46), Vector2(56, -52), Vector2(58, -58), Vector2(58, -61.6)]
func espesura(k: CapCantalba) -> void:
	ver("nueve plantas duermen", k._duermen.size() == 9 and j._meta().nombre == "El atril", j.interfaz._meta.text)
	for a in j.cronica.compania: a.set_physics_process(false)
	p.position = j._suelo(Vector2(51, -4))
	await anda(SENDA, 0.5)
	ver("despacio se cruza sin despertar a nadie", k._duermen.size() == 9 and p.position.distance_to(j._suelo(Cantalba.ATRIL)) < 4.0, "%d dormidas, %s" % [k._duermen.size(), p.position])
	p.position = j._suelo(Vector2(51, -4))
	await anda(SENDA.slice(0, 4))
	ver("corriendo se despiertan", k._duermen.size() < 9 and not j._rivales.is_empty(), "%d dormidas" % k._duermen.size())
	for e in j._rivales.duplicate(): e.recibir(99999, p.position)
	await pasos(130)
	for a in j.cronica.compania: a.set_physics_process(true)
	await habla(k._llamado("El atril"), 1.6)
	ver("falta media hoja", j.mision.paso == Mision.Paso.URRACA and k._duermen.is_empty(), j.interfaz._meta.text)

func urraca(k: CapCantalba) -> void:
	p.position = j._suelo(Vector2(47, 28))
	await anda([Vector2(55, 42), Vector2(61, 52), Vector2(62, 55.4)])
	ver("al árbol de la urraca se llega andando", p.position.distance_to(k._urraca.position) < 9.0, str(p.position))
	await habla(k._urraca, 1.6)
	var hasta := func():
		for i in 900:
			if k._cestas[0].activo: break
			await pasos(1)
	await hasta.call()
	ver("las cestas se paran en su sitio", k._cestas.all(func(q): return Cantalba.CESTAS.any(func(s): return Vector2(q.position.x, q.position.z).distance_to(s) < 0.05)), "")
	await palpa(k._cestas[(k._hoja + 1) % 3], 1.0)
	ver("si se falla, se repite", k._jugada == 0 and not k._cestas[0].activo, "")
	for i in 3:
		await hasta.call()
		await palpa(k._cestas[k._hoja], 1.0)
		ver("ronda %d ganada" % (i + 1), k._jugada == i + 1, "")
	await pasos(140)
	await leer()

func jaulas(andando: bool) -> void:
	for i in 3:
		var n: Punto = j.cronica._de_aqui().sin_leer("Jaula")
		if i == 1 and andando:
			p.position = j._suelo(Vector2(4.6, 33.4))
			await anda([Vector2(-6, 36), Vector2(-18, 36.4), Vector2(-24, 33.6)])
			ver("la senda se anda", p.position.distance_to(n.position) < 4.0, str(p.position))
		await habla(n, 1.5)
	await pasos(10)

func prologo() -> void:
	Juego.partida = Partida.comienzo("aelis", false)
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	ver("Aelis empieza en su pueblo", j.mapa == "cantalba" and j.mision.paso == Mision.Paso.AE_ORIANA and j.interfaz.hablando() and p.habilidades.is_empty(), "")
	await leer()
	await habla(j.vecino("Oriana"))
	await jaulas(false)
	await leer()
	ver("la atacan", j.mision.paso == Mision.Paso.AE_PELEA and j.cuadrilla.size() == 2, j.interfaz._meta.text)
	await combate(Mision.Paso.AE_REDES, "prólogo")
	await leer()
	var k: CapCantalba = j.cronica.caps[2]
	p.position = j._suelo(Vector2(-38, 14))
	await anda([Vector2(-52, 14), Vector2(-64, 9), Vector2(-72, 8)])
	ver("a las jaulas colgadas se llega andando", p.position.x < -70.0, str(p.position))
	p.modelo.rotation.y = 0.0
	p.position = j._suelo(Vector2(-73, 9))
	j.camara.giro = 0.0
	for i in 3:
		var g: Colgada = k._cuelgan[i]
		var a := g.blanco() - p.position
		if i == 0:
			p.modelo.rotation.y = atan2(a.x, a.z) + PI
			await pasos(3)
			j.mandos.atacar.emit()
			await pasos(110)
			ver("de espaldas no se acierta", not k._cuelgan.all(func(o): return o.suelta) and not g.suelta, "")
		for w in 3:
			if g.suelta: break
			p.modelo.rotation.y = atan2(a.x, a.z)
			await pasos(3)
			j.mandos.atacar.emit()
			await pasos(110)
		ver("la flecha corta la cuerda %d" % (i + 1), g.suelta, "a %.1f m" % a.length())
	await pasos(130)
	await leer()
	ver("los mirlos van con ella", j.mision.paso == Mision.Paso.AE_ADIOS and j._meta() == j.vecino("Oriana"), j.interfaz._meta.text)
	await habla(j.vecino("Oriana"))
	ver("sale hacia el cruce", j.mision.paso == Mision.Paso.AE_SALIDA and j.cronica.abierta(j.cronica.puertas[0][0]), j.interfaz._meta.text)
	await viaja()
	ver("y llega como los demás", j.mapa == "cruce" and j.mision.paso == Mision.Paso.LLEGADA and j.lobos.size() == 2, str(p.position))
