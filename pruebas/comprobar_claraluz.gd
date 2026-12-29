extends "res://pruebas/comprobar_altaguarda.gd"
## godot --headless --fixed-fps 60 -s pruebas/comprobar_claraluz.gd -- <héroe> [semilla] : el capítulo V entero y, si es Lyra, su prólogo.

## Cómo hay que dejar los espejos para cada vidriera
const SOLUCIONES := {"verde": {1: 1, 3: 1, 5: 1}, "ambar": {1: 0, 2: 0, 0: 1, 5: 0, 3: 0}, "azul": {1: 1, 3: 1, 5: 0, 0: 0, 4: 1}}

func _initialize() -> void:
	quien = OS.get_cmdline_user_args()[0]
	seed(int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 5)
	if quien == "lyra":
		await prologo()
	Juego.partida = Partida.nueva(quien, Mision.Paso.MAESTRIA, false)
	var q := Juego.partida
	q.grado = "C"
	q.capitulo = 4
	q.conocidos = Heroes.ORDEN.filter(func(h): return h != quien)
	q.aliado = q.conocidos[1 if quien != "zuri" else 2]
	q.reliquias = ["cuerno", "mirlo"]
	for r in Recados.TODOS:
		if Recados.TODOS[r].get("capitulo", 2) < 5: q.recados[r] = 3
	for i in 4: q.oficio.ascender()
	q.oficio.ganar(4300)
	q.oficio.puntos += 12
	gasta()
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	ver("el camino del oeste está cerrado", not j.cronica.abierta(j.cronica.puertas[3][0]) and j.cronica.esperan.size() == 2, "nivel %d" % q.oficio.nivel)
	await habla(j.maestro)
	ver("la carta abre el capítulo V", j.partida.capitulo == 5 and j.mision.paso == Mision.Paso.VEGA and j._meta() == j.cronica.puertas[3][1], j.interfaz._meta.text)
	await viaja(3)
	ver("llega a Claraluz andando", j.mapa == "claraluz" and j.mision.paso == Mision.Paso.VIOLANTE and p.is_on_floor() and j.interfaz.hablando(), str(p.position))
	await leer()
	var k: CapClaraluz = j.cronica.caps[3]
	var l := k.lago()
	ver("todo está pálido", k.colores.ahora == Vector3.ONE * 0.5, str(k.colores.ahora))
	for n in ["Águeda", "Casto", "Mencía", "Violante"]: await habla(j.vecino(n))
	ver("Violante pide los vidrios", j.mision.paso == Mision.Paso.CRISTALES and j._meta().nombre == "Vidrio", j.interfaz._meta.text)
	await vidrios(true, k)
	ver("salen del agua", j.mision.paso == Mision.Paso.ORILLA and j.cuadrilla.size() == 3, j.interfaz._meta.text)
	await pasos(110)
	ver("sin colores", k.colores.ahora.length() < 0.1, str(k.colores.ahora))
	await combate(Mision.Paso.PASARELA, "orilla")
	p.position = j._suelo(Vector2(-8, 13))
	await anda([Vector2(-8, 9), Vector2(-8, -12)])
	ver("la tabla levantada corta el paso", p.position.z > 2.3 and p.position.z < 3.2 and p.position.y > 0.4, str(p.position))
	var nuevo := j.cronica.quien_espera()
	ver("alguien espera en la pasarela", nuevo != null and j._meta() == nuevo and (quien == "lyra" or q.aliado == "lyra" or nuevo.get_meta("quien") == "lyra"), "")
	await habla(nuevo)
	ver("se une y se tiende", j.cronica.aliado == nuevo and j.mision.paso == Mision.Paso.ESPEJOS and nuevo.get_meta("quien") == j.partida.aliado, nuevo.nombre)
	await pasos(130)
	p.position = j._suelo(Vector2(-8, 13))
	await anda([Vector2(-8, 9), Vector2(-8, -12.5), Vector2(-17, -9.6), Vector2(-17, -13.0)])
	ver("se cruza a la ermita", p.position.distance_to(l.casilla(2, 0)) < 4.0 and p.position.y > 1.3, str(p.position))
	ver("la lente se puede mirar", j._meta().nombre == "La lente", j.interfaz._meta.text)
	await habla(j._meta(), 1.5)
	var orden := ["verde", "ambar", "azul"]
	orden.shuffle()
	for i in 3:
		var color: String = orden[i]
		for e in SOLUCIONES[color]:
			if l.estado[e] != SOLUCIONES[color][e]:
				await espejo(e, k)
		ver("la luz llega al %s" % color, color in l.encendidas and l.encendidas.size() == i + 1, str(l.estado))
		await pasos(170)
		ver("vuelve el %s" % color, k.colores.ahora[k.COLORES.find(color)] > 0.95, str(k.colores.ahora))
		if i < 2:
			ver("y acuden a la luz", j.cuadrilla.size() == Claraluz.ACUDEN[i]["quien"].size() and not k.sin_leer("Espejo").activo, j.cuadrilla[0].f["nombre"])
			p.vida.curar(999)
			var s := await pelear(func(): return k.sin_leer("Espejo").activo, true)
			ver("vence la oleada %d" % (i + 1), k.sin_leer("Espejo").activo, "en %.1f s, vida mínima %d de %d" % [s, _minima, p.vida.tope])
			await remata(func(): return not k.sin_leer("Espejo").activo)
	ver("Nerthul sale del lago", j.mision.paso == Mision.Paso.NERTHUL and absf(j.cronica.jefe.position.y - j._suelo(Vector2(-41, -13)).y) < 0.2, j.interfaz._meta.text)
	gasta()
	p.position = j._suelo(Vector2(-22, -15.4))
	await anda([Vector2(-28, -15.4), Vector2(-33, -13)])
	ver("se llega andando a la lengua de arena", p.position.x < -31.0, str(p.position))
	var m := j.cronica.jefe
	if j.cronica.puntos.back().activo:
		await habla(j.cronica.puntos.back(), 2.2)
	ver("Nerthul pelea al contestarle", m.estado != Enemigo.Estado.GUARDIA and m in j._rivales, "")
	await pasos(100)
	ver("y se bebe los colores", k.colores.ahora.length() < 0.1 and l.encendidas.is_empty(), "")
	await combate(Mision.Paso.ROSETON, "Nerthul", false)
	ver("movió su luz", j.cuadrilla.size() == 3, "")
	await habla(j._meta(), 1.6)
	ver("se enciende el rosetón", j.mision.paso == Mision.Paso.PRISMA and "rosa" in l.encendidas, j.interfaz._meta.text)
	await pasos(420)
	ver("se ven los Sellos", j.interfaz.hablando(), "")
	await leer()
	await pasos(400)
	ver("vuelven todos los colores", k.colores.ahora == Vector3.ONE, str(k.colores.ahora))
	await habla(j.vecino("Violante"))
	ver("gana el prisma", p.reliquias == ["cuerno", "mirlo", "prisma"] and j.mision.paso == Mision.Paso.DESPEDIDA, "")
	var e := j._enemigo("nutria", Vector2(p.position.x + 1.6, p.position.z), 0.0)
	await pasos(2)
	e.set_physics_process(false)
	var g := {"dano": 10.0}
	p._herir(e, g, e.centro())
	var suelto := e.vida.tope - e.vida.actual
	p._prisma = 3
	for i in 4: p._herir(e, g, e.centro())
	ver("tres golpes con luz", absf((e.vida.tope - e.vida.actual) / suelto - (1 + 3 * 1.35 + 1)) < 0.05, "%.2f" % ((e.vida.tope - e.vida.actual) / suelto))
	e.recibir(99999, p.position)
	await pasos(130)
	for n in ["Águeda", "Casto", "Mencía"]: await habla(j.vecino(n))
	ver("los recados salen", ["tinte", "popa", "canicas"].all(func(r): return j.partida.recados.get(r) == 1), "")
	await viaja()
	ver("vuelve al cruce y dos esperan", j.mapa == "cruce" and j.cronica.esperan.size() == 2, "")
	await habla(j.maestro)
	ver("capítulo V cerrado", j.mision.paso == Mision.Paso.MAESTRIA and "arco" in j.interfaz._meta.text, j.interfaz._meta.text)
	await viaja()
	await habla(j.vecino("Telmo"))
	await viaja()
	await viaja(2)
	for n in ["Maruxa", "Ivo"]: await habla(j.vecino(n))
	await viaja()
	j.partida.capitulo = Mision.ULTIMO_CAPITULO
	j.partida.oficio.rondas = 9
	await habla(j.maestro)
	ver("la ronda lleva a Claraluz", j.mision.paso == Mision.Paso.RONDA and j._meta() == j.cronica.puertas[3][1], j.interfaz._meta.text)
	await viaja(3)
	for n in ["Águeda", "Casto", "Mencía"]: await habla(j.vecino(n))
	ver("todos los recados", j.cronica.pendientes().is_empty() and j.partida.recados.values().all(func(v): return v == 3), "nivel %d" % j.partida.oficio.nivel)
	k = j.cronica.caps[3]
	ver("Claraluz sigue en color", k.colores.ahora == Vector3.ONE and k.lago().encendidas.size() == 4 and k.lago()._tope.disabled, "")
	await espejo(1, k)
	ver("los espejos siguen girando", k.lago().estado[1] == 1, "")
	await combate(Mision.Paso.MAESTRIA, "ronda")
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

func espejo(i: int, k: CapClaraluz) -> void:
	var antes := k.lago().estado[i]
	for n in j.cronica.puntos:
		if n.nombre == "Espejo" and n.get_meta("cual") == i:
			p.position = j._suelo(Vector2(n.position.x, n.position.z + 1.3))
			p.velocity = Vector3.ZERO
	await pasos(8)
	j.mandos.hablar.emit()
	await pasos(24)
	if k.lago().estado[i] == antes: ver("el espejo %d gira" % i, false, str(p.position))

func vidrios(andando: bool, k: CapClaraluz) -> void:
	for i in 3:
		var n: Punto = k.sin_leer("Vidrio")
		if i == 1 and andando:
			p.position = j._suelo(Vector2(-3, 17))
			await anda([Vector2(-11, 21.5)])
			ver("la senda de los juncos se anda", p.position.distance_to(n.position) < 5.5, str(p.position))
		if i == 2 and andando:
			await anda([Vector2(-18, 25.6), Vector2(-25, 28), Vector2(-38, 27), Vector2(-44, 23)])
			ver("y llega al final", p.position.distance_to(n.position) < 4.0, str(p.position))
		await habla(n, 1.5)
	await pasos(10)
	await leer()

func prologo() -> void:
	Juego.partida = Partida.comienzo("lyra", false)
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	ver("Lyra empieza en su pueblo", j.mapa == "claraluz" and j.mision.paso == Mision.Paso.LY_VIOLANTE and j.interfaz.hablando() and p.habilidades.is_empty(), "")
	await leer()
	await habla(j.vecino("Violante"))
	await vidrios(false, j.cronica.caps[3])
	ver("salen las ranas", j.mision.paso == Mision.Paso.LY_PELEA and j.cuadrilla.size() == 2, j.interfaz._meta.text)
	await combate(Mision.Paso.LY_SALIDA, "prólogo")
	await leer()
	ver("sale hacia el cruce", j.mision.paso == Mision.Paso.LY_SALIDA and j.cronica.abierta(j.cronica.puertas[0][0]), j.interfaz._meta.text)
	await viaja()
	ver("y llega como los demás", j.mapa == "cruce" and j.mision.paso == Mision.Paso.LLEGADA and j.lobos.size() == 2, str(p.position))
