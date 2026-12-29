extends "res://pruebas/comprobar_heroes.gd"
## godot --headless --fixed-fps 60 -s pruebas/comprobar_calallave.gd -- <héroe> [semilla] : el capítulo II entero, viajando de un mapa a otro, y el prólogo si es Zuri.

func _initialize() -> void:
	quien = OS.get_cmdline_user_args()[0]
	seed(int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 5)
	if quien == "zuri":
		await prologo()
	Juego.partida = Partida.nueva(quien, Mision.Paso.MAESTRIA, false)
	Juego.partida.grado = "D"
	var o := Juego.partida.oficio
	for i in 4: o.ascender()
	o.ganar(620)
	while o.puntos > 0 and ["fuerza", "vigor", "temple", "ingenio"].any(func(d): return o.mejorar(d)): pass
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	ver("en el cruce, nivel %d" % o.nivel, j.mapa == "cruce" and j.vecinos.size() == 3, j.interfaz._meta.text)
	ver("sin carta el camino está cerrado", not j.cronica.abierta(j.cronica.puertas[0][0]), "")
	await habla(j.maestro)
	ver("la carta abre el capítulo II", j.partida.capitulo == 2 and j.mision.paso == Mision.Paso.VIAJE and j._meta() == j.cronica.puertas[0][1], j.interfaz._meta.text)
	for n in ["Tabernero", "Herrero"]: await habla(j.vecino(n))
	ver("dos recados para la costa", j.partida.recados == {"sal": 1, "bisagra": 1} and j.cronica.pendientes().size() == 2, j.interfaz._recados.text.replace("\n", " "))
	await viaja()
	ver("llega a Calallave andando", j.mapa == "calallave" and j.mision.paso == Mision.Paso.MARINA and p.is_on_floor(), str(p.position))
	ver("y lo cuenta", j.interfaz.hablando(), "")
	await leer()
	await habla(j.vecino("Marina"))
	ver("Marina señala los avisos", j.mision.paso == Mision.Paso.AVISOS, j.interfaz._meta.text)
	await avisos()
	ver("leídos los tres", j.mision.paso == Mision.Paso.COBRADORAS and j.cuadrilla.size() == 3, j.interfaz._meta.text)
	await combate(Mision.Paso.ALIADO, "cobradoras")
	ver("alguien espera", j.cronica.quien_espera() != null and j._meta() == j.cronica.quien_espera(), "")
	await habla(j.cronica.quien_espera())
	ver("y se une", j.cronica.aliado.unido and j.partida.aliado == ("aelis" if quien == "zuri" else "zuri") and j.mision.paso == Mision.Paso.AHOGADOS, j.cronica.aliado.nombre)
	p.position = j._suelo(Vector2(14, 12))
	await pasos(200)
	ver("sigue al jugador", j.cronica.aliado.global_position.distance_to(p.position) < 5.0, "%.1f m" % j.cronica.aliado.global_position.distance_to(p.position))
	await combate(Mision.Paso.FIADOR, "ahogados")
	var varn := j.cronica.jefe
	p.position = j._suelo(Vector2(varn.position.x + 6, varn.position.z - 6))
	await pasos(60)
	ver("Varn espera respuesta", varn.estado == Enemigo.Estado.GUARDIA and j._rivales.is_empty(), "")
	await habla(j.cronica.puntos.back(), 2.2)
	ver("y entonces pelea", varn.estado != Enemigo.Estado.GUARDIA and varn in j._rivales, "")
	await combate(Mision.Paso.PRENDAS, "Varn", false)
	ver("llamó a los suyos", j.cuadrilla.size() == 3, "")
	ver("el faro sigue apagado", not j.mundo.get_node("Costa")._haz.visible, "")
	await habla(j.cronica.puntos.back(), 1.6)
	ver("el arca enciende el faro", j.mision.paso == Mision.Paso.VOZ and j.mundo.get_node("Costa")._haz.visible, j.interfaz._meta.text)
	var filo := p.filo
	await habla(j.vecino("Marina"))
	ver("armadura de grado C", j.partida.grado == "C" and p.filo > filo and p.modelo.scene_file_path.get_file() == p.heroe["armadura_c"]["modelo"] + ".glb" and j.mision.paso == Mision.Paso.REGRESO, p.heroe["armadura_c"]["nombre"])
	for n in ["Marina", "Ginés", "Telmo", "Rocío"]: await habla(j.vecino(n))
	ver("los recados se cruzan", j.partida.recados == {"sal": 2, "bisagra": 2, "lente": 1, "pan": 1}, "")
	# El agua: no se entra más allá de donde cubre
	p.position = j._suelo(Vector2(18, 25))
	j.camara.giro = PI
	j.mandos.tactil = Vector2(0, -1)
	await pasos(420)
	j.mandos.tactil = Vector2.ZERO
	ver("el mar no se cruza", p.position.y > -0.8 and p.position.z < 45.0, str(p.position))
	p.position = j._suelo(Vector2(8, 14.6))
	j.mandos.tactil = Vector2(0, -1)
	await pasos(300)
	j.mandos.tactil = Vector2.ZERO
	ver("suena el mar", j.sonido._olas.playing and j.sonido._olas.volume_db > -8.0, "%.0f dB" % j.sonido._olas.volume_db)
	ver("se anda por el muelle", p.position.y > 0.4 and p.position.z > 26.0, str(p.position))
	await viaja()
	ver("vuelve al cruce acompañado", j.mapa == "cruce" and j.cronica.aliado != null and j.cronica.aliado.unido and j.partida.grado == "C", "")
	await habla(j.maestro)
	ver("capítulo II cerrado", j.mision.paso == Mision.Paso.MAESTRIA, j.interfaz._meta.text)
	j.partida.capitulo = Mision.ULTIMO_CAPITULO          # con el siguiente ya abierto hay trabajos que se repiten
	for v in [j.maestro, j.vecino("Tabernero"), j.vecino("Tabernero"), j.vecino("Herrero")]: await habla(v)
	ver("recados cumplidos", j.partida.recados == {"sal": 3, "bisagra": 3, "lente": 2, "pan": 2}, "")
	j.partida.oficio.rondas = 3
	await habla(j.maestro)
	ver("la ronda lleva a la costa", j.mision.paso == Mision.Paso.RONDA and j.cuadrilla.is_empty() and j._meta() == j.cronica.puertas[0][1], j.interfaz._meta.text)
	# Guardar y volver a leer (la partida de quien prueba se conserva)
	var previa := FileAccess.get_file_as_bytes(Partida.ARCHIVO) if FileAccess.file_exists(Partida.ARCHIVO) else PackedByteArray()
	j.partida.guarda = true
	j.partida.escribir()
	j.partida.guarda = false
	var q := Partida.leer()
	ver("se guarda todo", q.mapa == "cruce" and q.capitulo == Mision.ULTIMO_CAPITULO and q.conocidos == j.partida.conocidos and q.aliado == j.partida.aliado and q.grado == "C" and q.recados == j.partida.recados and q.paso == j.mision.paso, "")
	if previa.is_empty(): DirAccess.remove_absolute(Partida.ARCHIVO)
	else: FileAccess.open(Partida.ARCHIVO, FileAccess.WRITE).store_buffer(previa)
	await viaja()
	ver("el pueblo sigue salvado", j.mundo.get_node("Costa")._haz.visible and j.cuadrilla.size() == 4, "")
	for n in ["Telmo", "Rocío"]: await habla(j.vecino(n))
	ver("todos los recados", j.cronica.pendientes().is_empty() and j.partida.recados == {"sal": 3, "bisagra": 3, "lente": 3, "pan": 3}, "nivel %d" % j.partida.oficio.nivel)
	await combate(Mision.Paso.MAESTRIA, "ronda en la costa")
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

func prologo() -> void:
	Juego.partida = Partida.comienzo("zuri", false)
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	ver("Zuri empieza en su pueblo", j.mapa == "calallave" and j.mision.paso == Mision.Paso.PRO_MADRE and j.interfaz.hablando() and p.habilidades.is_empty(), "")
	await leer()
	await habla(j.vecino("Marina"))
	await avisos()
	ver("las cobradoras la ven", j.mision.paso == Mision.Paso.PRO_PELEA and j.cuadrilla.size() == 2, j.interfaz._meta.text)
	await combate(Mision.Paso.PRO_SALIDA, "prólogo")
	await leer()
	ver("sale hacia el cruce", j.mision.paso == Mision.Paso.PRO_SALIDA and j.cronica.abierta(j.cronica.puertas[0][0]), j.interfaz._meta.text)
	await viaja()
	ver("y llega como los demás", j.mapa == "cruce" and j.mision.paso == Mision.Paso.LLEGADA and j.lobos.size() == 2, str(p.position))

func coge() -> void:
	j = current_scene
	p = j.jugador

func avisos() -> void:
	for n in j.cronica.puntos.duplicate():
		if n.nombre == "Aviso": await habla(n, 1.5)
	await pasos(10)
	await leer()

func habla(v: Node3D, dist := 1.7) -> void:
	var f: Vector3 = v.modelo.global_basis.z if v is Aliado else v.global_basis.z
	p.position = j._suelo(Vector2(v.global_position.x + f.x * dist, v.global_position.z + f.z * dist))
	p.velocity = Vector3.ZERO
	await pasos(15)
	if j._cercano() != v: ver("alcanza a " + v.nombre, false, "%s a %.1f m" % [p.position, p.position.distance_to(v.global_position)])
	j.mandos.hablar.emit()
	await pasos(5)
	if not j.interfaz.hablando(): ver("responde " + v.nombre, false, "")
	await leer()

func combate(hasta: int, que: String, colocar := true) -> void:
	if colocar:
		var c := j.cuadrilla[0].global_position
		p.position = j._suelo(Vector2(c.x, c.z) + Vector2(c.x, c.z).direction_to(Vector2(2, -10)) * 8.0)
	p.vida.curar(999)
	await pasos(3)
	var s := await pelear(func(): return j.mision.paso == hasta or j.interfaz.hablando(), true)
	await leer()
	ver("vence: " + que, j.mision.paso == hasta, "en %.1f s, vida mínima %d de %d" % [s, _minima, p.vida.tope])
	if j.mision.paso != hasta:
		for e in j.cuadrilla:
			if is_instance_valid(e) and e.vivo(): print("queda ", e.f["nombre"], " en ", e.position, " vida ", e.vida.actual, " estado ", e.estado, " yo ", p.position, " presa a ", e.global_position.distance_to(p.position))
		for e in j.cuadrilla:
			if is_instance_valid(e) and e.vivo(): e.recibir(99999, p.position)
	if not p.vida.viva(): p.revivir(p.position)
	await pasos(130)

func viaja(puerta := 0) -> void:
	var antes := j
	var f: Dictionary = j.cronica.puertas[puerta][0]
	p.position = j._suelo(f["llega"])
	await pasos(5)
	var n := 0
	while current_scene == antes and n < 600:
		var v: Vector2 = f["en"] - Vector2(p.position.x, p.position.z)
		if not j.cronica._viajando: j.mandos.tactil = v.normalized().rotated(j.camara.giro)
		await process_frame
		n += 1
		if not is_instance_valid(antes) or current_scene == null: break
	await pasos(90)
	coge()
