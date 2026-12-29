extends "res://pruebas/comprobar_altaguarda.gd"
## godot --headless --fixed-fps 60 -s pruebas/comprobar_valle.gd -- <héroe> [semilla] [1|2] : el capítulo VI, con los cuatro héroes. 1: hasta el segundo Sello; 2: desde la torre. Sin parte, entero.

var parte := 0

func _initialize() -> void:
	quien = OS.get_cmdline_user_args()[0]
	seed(int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 5)
	parte = int(OS.get_cmdline_user_args()[2]) if OS.get_cmdline_user_args().size() > 2 else 0
	Juego.partida = Partida.nueva(quien, Mision.Paso.MAESTRIA, false)
	var q := Juego.partida
	q.grado = "C"
	q.capitulo = 5
	q.conocidos = Heroes.ORDEN.filter(func(h): return h != quien)
	q.aliado = q.conocidos[1]
	q.reliquias = ["cuerno", "mirlo", "prisma"]
	for r in Recados.TODOS:
		if Recados.TODOS[r].get("capitulo", 2) < 6: q.recados[r] = 3
	for i in 4: q.oficio.ascender()
	q.oficio.ganar(7200)
	q.oficio.puntos += 16
	gasta()
	if parte == 2:
		q.capitulo = 6
		q.paso = Mision.Paso.TORRE
		q.mapa = "valle"
		q.juntos = ["lyra" if quien == "zuri" else "zuri", "lyra" if quien == "aelis" else "aelis"]
		q.oficio.ganar(2600)
		gasta()
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	if parte != 2: await primera()
	if parte != 1: await segunda()
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

func primera() -> void:
	var q := Juego.partida
	var arco: Dictionary = j.cronica.puertas[4][0]
	ver("el arco está dormido", not j.cronica.abierta(arco) and j.cronica.esperan.size() == 2, "nivel %d" % q.oficio.nivel)
	p.position = j._suelo(Vector2(-11, 5))
	await anda([Vector2(-12.4, 11), Vector2(-10.4, 18.8)])
	ver("y se llega por el quinto camino", p.position.distance_to(j.cronica.puertas[4][1].position) < 4.5 and j.mapa == "cruce", str(p.position))
	await habla(j.maestro)
	ver("se abre el capítulo VI", j.partida.capitulo == 6 and j.mision.paso == Mision.Paso.SENDA and j._meta() == j.cronica.puertas[4][1], j.interfaz._meta.text)
	await viaja(4)
	ver("llega al valle", j.mapa == "valle" and j.mision.paso == Mision.Paso.HILARIO and p.is_on_floor() and j.interfaz.hablando() and j.cronica.compania.is_empty(), str(p.position))
	await leer()
	var k: CapValle = j.cronica.caps[4]
	var v := k.quieto()
	await habla(j.vecino("Hilario"))
	ver("Hilario cuenta los Sellos", j.mision.paso == Mision.Paso.CASCADA, j.interfaz._meta.text)
	await habla(j.vecino("Hilario"))
	# El primer Sello
	p.position = j._suelo(Vector2(4, 28))
	await anda([Vector2(-6, 21), Vector2(-16, 16), Vector2(-22, 13.6)])
	ver("el camino llega a la poza", p.position.distance_to(j._meta().global_position) < 4.0, str(p.position))
	await uno(1)
	ver("salen los renos", j.mision.paso == Mision.Paso.RENOS and j.cuadrilla.size() == 3 and absf(j.cuadrilla[0].position.y) < 0.3, str(j.cuadrilla[0].position))
	p.position = j._suelo(Vector2(-27, 11))
	await anda([Vector2(-31, 6)])
	ver("se anda sobre el agua", absf(p.position.y) < 0.15 and p.is_on_floor(), str(p.position))
	await combate(Mision.Paso.ONDAS, "renos", false)
	await piedra(0)
	ver("la onda sale de la primera", k._toca == 1 and k._queda > 7.0, "")
	await pasos(480)
	ver("y si no se corre, muere", k._toca == 0, "")
	await piedra(0)
	for i in 3:
		var d: Vector2 = PlanoValle.PIEDRAS[i + 1]
		await anda([d + d.direction_to(Vector2(p.position.x, p.position.z)) * 2.0])
		var queda := k._queda
		j.mandos.hablar.emit()
		await pasos(3)
		ver("llega corriendo a la piedra %d" % (i + 2), k._toca == i + 2 or j.mision.paso == Mision.Paso.ONDAR, "le sobran %.1f s" % queda)
	await jefe(Mision.Paso.ONDAR, Mision.Paso.SELLO_1, "Ondar")
	await habla(j._meta())
	ver("cae la cascada", j.mision.paso == Mision.Paso.BOSQUE and v.corre and Terreno.mar == 0.0, j.interfaz._meta.text)
	await pasos(60)
	p.position = Vector3(-34, 0.1, 0)
	await pasos(120)
	ver("y el agua ya no aguanta", p.position.y > 0.2 and Vector2(p.position.x, p.position.z).distance_to(PlanoValle.POZA) > 14.0, str(p.position))
	# El segundo
	p.position = j._suelo(Vector2(5, 20))
	await anda([Vector2(12, 19.6), Vector2(16.6, 19.0)])
	ver("el camino llega al fuego", p.position.distance_to(j._meta().global_position) < 4.0, str(p.position))
	await uno(2)
	ver("tres compuertas", j.mision.paso == Mision.Paso.COMPUERTAS and j._meta().nombre == "Compuerta", j.interfaz._meta.text)
	p.vida.curar(999)
	p._pasar(Jugador.Estado.SUELO)
	var f: Array = v._fuegos[0]
	p.position = f[0] + Vector3.UP * 0.2
	await pasos(30)
	ver("las llamas paradas queman", p.vida.actual < p.vida.tope, "%d de %d" % [p.vida.actual, p.vida.tope])
	for i in 3:
		var n: Node3D = j._meta()
		await pasos(60)
		await toca(n)
		ver("compuerta %d" % (i + 1), v._hojas[n.get_meta("cual")].position.y > -0.45 and j.cuadrilla.size() == Valle.ACUDEN[i]["quien"].size(), j.cuadrilla[0].f["nombre"])
		p.vida.curar(999)
		var hecha := func(): return j.mision.paso == Mision.Paso.FRESNO or (i < 2 and j._meta() and j._meta() is Punto and j._meta().activo)
		var s := await pelear(hecha, true)
		ver("vence en la compuerta %d" % (i + 1), hecha.call(), "en %.1f s, vida mínima %d de %d" % [s, _minima, p.vida.tope])
		await remata(func(): return not hecha.call())
	gasta()
	p.position = j._suelo(Vector2(25, 16))
	await jefe(Mision.Paso.FRESNO, Mision.Paso.SELLO_2, "Fresno")
	await habla(j._meta())
	await pasos(620)
	ver("el fuego se apaga", j.mision.paso == Mision.Paso.TORRE and not v.arde and v._llamas.visible_instance_count == 0, j.interfaz._meta.text)

# El tercer Sello y lo que viene después
func segunda() -> void:
	var v: ValleQuieto = j.mundo.get_node("Quieto")
	p.position = j._suelo(Vector2(5.4, 8))
	await anda([Vector2(6, 2), Vector2(6, -6), Vector2(5, -14), Vector2(1.5, -22), Vector2(0.2, -26)])
	ver("se cruza el vado y se sube a la torre", p.position.distance_to(j._meta().global_position) < 4.0 and p.position.y > 6.0, str(p.position))
	await uno(3)
	ver("van los cuatro", j.partida.juntos.size() == 3 and j.cronica.compania.all(func(a): return a.unido and a.parte < 0.25), str(j.partida.juntos))
	await losa(0, PlanoValle.LOSAS[1][2] if PlanoValle.LOSAS[1][2] != quien else PlanoValle.LOSAS[2][2])
	ver("obedecen", j.cronica.compania.any(func(a): return a.plantado != Vector3.INF), "")
	for i in 4: await vacia(i)
	for i in 4:
		if PlanoValle.LOSAS[i][2] != quien: await losa(i, PlanoValle.LOSAS[i][2])
	for i in 4:
		if PlanoValle.LOSAS[i][2] == quien: p.position = j._suelo(PlanoValle.LOSAS[i][0])
	await pasos(300)
	ver("las cuatro losas se encienden", j.mision.paso == Mision.Paso.UMBRAS and j.cuadrilla.size() == 3, j.interfaz._meta.text)
	await combate(Mision.Paso.VALDEMAR, "umbras")
	gasta()
	p.position = j._suelo(Vector2(2, -24))
	await jefe(Mision.Paso.VALDEMAR, Mision.Paso.SELLO_3, "Valdemar")
	await habla(j._meta())
	await pasos(400)
	ver("se ve la grieta", j.interfaz.hablando() and v._grieta.visible and j.mision.paso == Mision.Paso.SOPA, "")
	await leer()
	await habla(j.vecino("Hilario"))
	ver("los tres regalos", j.mision.paso == Mision.Paso.FRAGUA and j._meta() == j.cronica.puertas[0][1], j.interfaz._meta.text)
	for i in 3: await habla(j.vecino("Hilario"))
	ver("salen los recados", ["semillas", "reloj", "hermana"].all(func(r): return j.partida.recados.get(r) == 1), "")
	await viaja()
	ver("en el cruce están todos", j.mapa == "cruce" and j.cronica.compania.size() == 1 and j.cronica.esperan.size() == 2 and j._meta() == j.herrero, j.interfaz._meta.text)
	var filo := p.filo
	await habla(j.herrero)
	ver("armadura de grado B", j.partida.grado == "B" and p.filo > filo and p.modelo.scene_file_path.get_file() == p.heroe["armadura_b"]["modelo"] + ".glb" and j.mision.paso == Mision.Paso.CIERRE, p.heroe["armadura_b"]["nombre"])
	await habla(j.maestro)
	ver("capítulo VI cerrado", j.mision.paso == Mision.Paso.MAESTRIA and "grieta" in j.interfaz._meta.text, j.interfaz._meta.text)
	j.partida.capitulo = Mision.ULTIMO_CAPITULO
	await viaja(0)
	await habla(j.vecino("Marina"))
	await viaja()
	await viaja(2)
	await habla(j.vecino("Oriana"))
	await viaja()
	await viaja(3)
	await habla(j.vecino("Violante"))
	await viaja()
	j.partida.oficio.rondas = 11
	await habla(j.maestro)
	ver("la ronda lleva al valle", j.mision.paso == Mision.Paso.RONDA and j._meta() == j.cronica.puertas[4][1], j.interfaz._meta.text)
	await viaja(4)
	ver("vuelve al valle", j.mapa == "valle", "%s %s" % [j.mapa, p.position])
	for i in 3: await habla(j.vecino("Hilario"))
	ver("todos los recados", j.cronica.pendientes().is_empty() and j.partida.recados.values().all(func(x): return x == 3), "nivel %d" % j.partida.oficio.nivel)
	v = j.mundo.get_node("Quieto")
	ver("el valle sigue en marcha", v.corre and not v.arde and v._grieta.visible and j.cronica.compania.size() == 1, "")
	await combate(Mision.Paso.MAESTRIA, "ronda en el claro")

func uno(cuantos: int) -> void:
	var a := j.cronica.quien_espera()
	ver("alguien espera", a != null and a.get_meta("quien") != quien, a.nombre if a else "")
	await habla(a)
	ver("se une: van %d" % cuantos, a in j.cronica.compania and j.cronica.compania.size() == cuantos, a.nombre)

func piedra(i: int) -> void:
	for n in j.cronica.puntos:
		if n.nombre == "Piedra" and n.get_meta("cual") == i: await toca(n)

func toca(n: Punto) -> void:
	p.position = j._suelo(Vector2(n.position.x, n.position.z + 1.3))
	p.velocity = Vector3.ZERO
	await pasos(8)
	j.mandos.hablar.emit()
	await pasos(4)
	await leer()

func losa(i: int, a_quien: String) -> void:
	for n in j.cronica.puntos:
		if n.nombre == "Losa" and n.get_meta("cual") == i:
			for g in 5:
				if j.cronica.caps[4]._en_losa[i] == a_quien: return
				await toca(n)
	ver("la losa %d admite a %s" % [i, a_quien], j.cronica.caps[4]._en_losa[i] == a_quien, "")

func vacia(i: int) -> void:
	await losa(i, "")

func jefe(p1: int, luego: int, nombre: String) -> void:
	ver("%s espera" % nombre, j.mision.paso == p1 and (j.cronica.jefe.estado == Enemigo.Estado.GUARDIA or j.cronica.jefe.vida.actual < j.cronica.jefe.vida.tope), j.interfaz._meta.text)
	var m := j.cronica.jefe
	if j.cronica.puntos.back().activo:
		await habla(j.cronica.puntos.back(), 2.4)
	ver("%s pelea al contestarle" % nombre, m.estado != Enemigo.Estado.GUARDIA and m in j._rivales, "")
	await combate(luego, nombre, false)
	ver("%s pidió ayuda" % nombre, j.cuadrilla.size() == 3, "")
