extends "res://pruebas/comprobar_umbral.gd"
## godot --headless --fixed-fps 60 -s pruebas/comprobar_cumbre.gd -- <héroe> [semilla] [1|2|3] : el capítulo VIII. 1: los cuatro pueblos y la fragua; 2: La Cumbre; 3: el final y lo que viene después. Sin parte, entero.

const PUERTA := {"calallave": 0, "altaguarda": 1, "cantalba": 2, "claraluz": 3}

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	quien = a[0]
	seed(int(a[1]) if a.size() > 1 else 5)
	parte = int(a[2]) if a.size() > 2 else 0
	Juego.partida = Partida.nueva(quien, Mision.Paso.MAESTRIA, false)
	var q := Juego.partida
	q.grado = "A"
	q.capitulo = 7
	q.conocidos = Heroes.ORDEN.filter(func(h): return h != quien)
	q.juntos = q.conocidos.duplicate()
	q.aliado = q.conocidos[1]
	q.reliquias = Reliquias.TODAS.keys()
	for r in Recados.TODOS:
		if Recados.TODOS[r].get("capitulo", 2) < 8: q.recados[r] = 3
	for i in 4: q.oficio.ascender()
	q.oficio.ganar(15000)
	q.oficio.puntos += 21
	gasta()
	if parte >= 2:
		q.capitulo = 8
		q.paso = Mision.Paso.SUBE
		q.grado = "SR"
		q.promesas = Guardado.PUEBLOS.keys()
		q.oficio.ganar(2800)
		gasta()
	if parte == 3:
		q.paso = Mision.Paso.CASA
		q.mapa = "cumbre"
		q.oficio.ganar(3500)
		gasta()
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	if parte in [0, 1]: await primera()
	if parte in [0, 2]: await segunda()
	if parte in [0, 3]: await tercera()
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

func primera() -> void:
	var q := Juego.partida
	await habla(j.maestro)
	ver("se abre el capítulo VIII", q.capitulo == 8 and j.mision.paso == Mision.Paso.PROMESAS and j._meta() == j.cronica.puertas[0][1], j.interfaz._meta.text)
	for m in ["cantalba", "calallave", "claraluz", "altaguarda"]:
		await viaja(PUERTA[m])
		var t: Dictionary = Guardado.PUEBLOS[m]
		ver("%s: hay algo que echar" % m, j.mapa == m and vivos() == t["tropa"].size(), j.interfaz._meta.text)
		var van := q.promesas.size()
		await habla(j.vecino(t["quien"]))
		ver("%s: antes, nada" % m, q.promesas.size() == van, "")
		var en := j.cuadrilla[0].global_position
		p.position = j._suelo(Vector2(en.x, en.z) + Vector2(en.x, en.z).direction_to(Vector2(2, -10)) * 6.0)
		await limpia()
		ver("%s: limpio" % m, vivos() == 0 and j._meta() == j.vecino(t["quien"]), j.interfaz._meta.text)
		await habla(j.vecino(t["quien"]))
		ver("%s: promesa" % m, q.promesas.size() == van + 1, j.interfaz._meta.text)
		gasta()
		await viaja()
		if van < 3: ver("se sigue con otro", j.mision.paso == Mision.Paso.PROMESAS and j._meta() != null, j.interfaz._meta.text)
	ver("a la fragua", j.mision.paso == Mision.Paso.FORJA and j._meta() == j.herrero, j.interfaz._meta.text)
	var filo := p.filo
	await habla(j.herrero)
	ver("armadura SR", q.grado == "SR" and p.filo > filo and p.modelo.scene_file_path.get_file() == p.heroe["armadura_sr"]["modelo"] + ".glb" and j.mision.paso == Mision.Paso.SUBE, "%s, nivel %d" % [p.heroe["armadura_sr"]["nombre"], q.oficio.nivel])


func segunda() -> void:
	var q := Juego.partida
	ver("la meta es la grieta", j._meta() == j.cronica.puertas[5][1], j.interfaz._meta.text)
	await viaja(5)
	ver("el broche deja arriba", j.mapa == "umbral" and p.position.z < -40.0 and p.position.y > 13.0 and p.is_on_floor(), str(p.position))
	ver("y la cima lleva a La Cumbre", j._meta() == j.cronica.puertas[2][1] and j.cronica.puertas[2][1].visible, "")
	await viaja(2)
	ver("La Cumbre", j.mapa == "cumbre" and j.interfaz.hablando() and j.cronica.compania.size() == 3 and p.is_on_floor(), str(p.position))
	await leer()
	await pasos(10)
	ver("hay guardas", j.mision.paso == Mision.Paso.GUARDAS and vivos() == 4, j.interfaz._meta.text)
	p.position = j._suelo(Vector2(0, 42))
	await anda([Vector2(0, 38), Vector2(0, 28)])
	ver("se suben los peldaños", p.position.y > 3.8 and p.position.z < 29.0, str(p.position))
	await combate(Mision.Paso.BALANZA, "los guardas", false)
	gasta()
	var k: CapCumbre = j.cronica.caps[6]
	p.position = j._suelo(Vector2(0, 8))
	await anda([Vector2(0, 3), Vector2(0, -4)])
	ver("sin puente no se pasa", p.position.z > -1.0 and p.position.y > 3.0, str(p.position))
	p.position = j._suelo(Vector2(-12, 15))
	await anda([Vector2(-16, 15), Vector2(-28, 15)])
	ver("se sube al balcón de la costa", p.position.y > 5.6 and p.position.x < -26.0, str(p.position))
	p.position = j._suelo(Vector2(12, 15))
	await anda([Vector2(16, 15), Vector2(28, 15)])
	ver("y al del monte", p.position.y > 5.6 and p.position.x > 26.0, str(p.position))
	await toca(j.cronica.puntos.filter(func(n): return n.nombre == "Balanza")[0])
	for i in [4, 0]: await toca(pesa(i))
	ver("ocho y dos no son doce", j.mision.paso == Mision.Paso.BALANZA and k._en_plato == [4, 0], "")
	await toca(pesa(4))
	await toca(pesa(1))
	ver("se puede quitar", k._en_plato == [0, 1], "")
	await toca(pesa(3))
	ver("doce", j.mision.paso == Mision.Paso.COLOSO, j.interfaz._meta.text)
	await pasos(220)
	p.position = j._suelo(Vector2(0, 7))
	await anda([Vector2(0, 2), Vector2(0, -6), Vector2(0, -15)])
	ver("se cruza el puente", p.position.z < -14.0 and p.position.y > 7.6, str(p.position))
	p.recibir(99999, p.position + Vector3.UP)
	await pasos(400)
	ver("caer aquí no es volver al principio", p.vida.viva() and p.position.z < -11.0, str(p.position))
	await coloso(k)
	await habla2(j._meta() as Punto)
	await pasos(200)
	ver("lo suelta todo", j.mision.paso == Mision.Paso.CASA and j.mundo.get_node("Salida").visible, j.interfaz._meta.text)
	gasta()

func tercera() -> void:
	var q := Juego.partida
	ver("ha amanecido", (j.mundo.get_node("Salida") as Node3D).visible and j._meta() == j.cronica.puertas[1][1], j.interfaz._meta.text)
	p.position = j._suelo(Vector2(8, -26))
	await anda([Vector2(8, -40), Vector2(0, -44)])
	await viaja(1)
	ver("se vuelve a casa", j.mapa == "cruce" and j._meta() == j.maestro, j.interfaz._meta.text)
	var rango := q.oficio.rango
	await habla(j.maestro)
	ver("quinto ascenso", q.oficio.rango == rango + 1 and q.oficio.es_guardian() and j.mision.paso == Mision.Paso.MAESTRIA, q.oficio.titulo())
	for i in 600:
		if paused: break
		await process_frame
	ver("sale el final", paused and j.menu.visible, "")
	j.menu.continuar.emit()
	await pasos(20)
	ver("y se puede seguir", not paused and not j.menu.visible, "")
	await despues()

func despues() -> void:
	await habla(j.vecino("Tabernero"))
	await viaja(4)
	await habla(j.vecino("Hilario"))
	await viaja()
	await habla(j.vecino("Tabernero"))
	ver("la sopa", j.partida.recados.get("sopa") == 3, "")
	await viaja(0)
	await habla(j.vecino("Marina"))
	await viaja()
	await viaja(1)
	await habla(j.vecino("Sancho"))
	await viaja()
	await viaja(3)
	await habla(j.vecino("Águeda"))
	ver("las etiquetas", j.partida.recados.get("etiquetas") == 3, "")
	await viaja()
	await viaja(5)
	await viaja(2)
	await habla2(j.cronica.puntos.back())
	ver("el Coloso pide algo", j.partida.recados.get("colgar") == 1, "")
	await viaja(1)
	await viaja(3)
	await habla(j.vecino("Mencía"))
	await viaja()
	await viaja(5)
	await viaja(2)
	await habla2(j.cronica.puntos.back())
	ver("todos los recados", j.cronica.pendientes().is_empty() and j.partida.recados.values().all(func(x): return x == 3), "nivel %d" % j.partida.oficio.nivel)
	await viaja(1)
	for i in 2:
		j.partida.oficio.rondas = Gremios.RONDAS.size() - 2 + i
		await habla(j.maestro)
		ver("ronda en La Cumbre", j.mision.paso == Mision.Paso.RONDA and j._meta() == j.cronica.puertas[5][1], j.interfaz._meta.text)
		await viaja(5)
		await viaja(2)
		if i == 0:
			await combate(Mision.Paso.MAESTRIA, "los ecos")
		else:
			p.position = j._suelo(Vector2(0, -28.5))
			await limpia(Mision.Paso.MAESTRIA)
			ver("entrenar con el Coloso", j.mision.paso == Mision.Paso.MAESTRIA, "")
		await viaja(1)

func pesa(i: int) -> Punto:
	return j.cronica.puntos.filter(func(n): return n.nombre == "Pesa" and n.get_meta("cual") == i)[0]

func coloso(k: CapCumbre) -> void:
	var m := j.cronica.jefe as Coloso
	ver("el Coloso duerme", m.acto == "duerme" and j._meta() in [m, j.cronica.puntos.back()], "%s %s" % [m.acto, j._meta()])
	await habla2(j.cronica.puntos.back())
	ver("despierta con el juramento", m.acto == "despierta" and m in j._rivales, m.acto)
	p.vida.curar(999)
	var veces := [0]
	m.hinca.connect(func(si): veces[0] += int(si))
	var t := 0.0
	var peor := p.vida.tope
	var encerro := false
	while m.vivo() and t < 400.0 and p.vida.viva():
		if not k._presos.is_empty():
			if not encerro: ver("encierra a los tres", k._presos.size() == 3 and m.vela < 0.1, "a los %d s" % t)
			encerro = true
			for i in k._presos.keys():
				var n: Punto = j.cronica.puntos.filter(func(x): return x.nombre == "Prisión" and x.get_meta("cual") == i)[0]
				await toca(n)
			ver("se los suelta y cae", k._presos.is_empty() and m.acto == "hincado", m.acto)
		t += await pelear(func(): return not m.vivo() or not k._presos.is_empty() or j.interfaz.hablando(), true)
		peor = minf(peor, _minima)
		if j.interfaz.hablando(): break
	await leer()
	ver("vence: el Coloso", not m.vivo() and j.mision.paso == Mision.Paso.SOLTAR and encerro, "en %d s, %d veces de rodillas, vida mínima %d de %d" % [t, veces[0], peor, p.vida.tope])
	if m.vivo():
		m.fase = 3
		for i in k._presos.keys(): k._soltar(i)
		m.recibir(9999999, p.position)
	if not p.vida.viva(): p.revivir(p.position)
	await pasos(330)
	ver("se rinde, no se hunde", is_instance_valid(m) and m._ap.current_animation == "Rendido", m._ap.current_animation)
