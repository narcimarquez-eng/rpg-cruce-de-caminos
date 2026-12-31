extends "res://pruebas/comprobar_heroes.gd"
## godot --headless --fixed-fps 60 -s pruebas/comprobar_cruce.gd -- <héroe> <semilla> <parte> : lo ampliado del cruce. 1: rebaño y troncos. 2: carreta. 3: tótems y guardia de Aldric.
var k: CapCruce

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	quien = a[0]
	seed(int(a[1]))
	var parte := int(a[2])
	Juego.partida = Partida.nueva(quien, [0, Mision.Paso.INICIO, Mision.Paso.HECHA, Mision.Paso.VUELTA_1][parte], false)
	if parte > 1:
		Juego.partida.grado = "D"
		Juego.partida.oficio.ganar(90)
	if parte == 3: Juego.partida.oficio.ascender()
	Juego.directo = true
	j = load("res://nucleo/juego.tscn").instantiate()
	root.add_child(j)
	await pasos(60)
	p = j.jugador
	k = j.cronica._de_aqui()
	var ruta: Array[String] = []
	for f in j.cronica.puertas: if maxf(absf(f[1].position.x), absf(f[1].position.z)) > 100.0: ruta.append(f[0]["a"])
	ver("los cuatro caminos salen por los bordes", ruta.size() == 4, str(ruta))
	await [_rebano, _carreta, _totems][parte - 1].call()
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

func con(v: Node3D) -> void:
	var d := v.global_position + v.global_basis.z * 1.6
	p.position = j._suelo(Vector2(d.x, d.z))
	p.velocity = Vector3.ZERO
	await pasos(8)
	j.mandos.hablar.emit()
	await pasos(4)
	await leer()

func hacia(v: Vector2) -> void:
	j.mandos.tactil = v.limit_length(1.0).rotated(j.camara.giro)

func _rebano() -> void:
	await con(j.herrero)
	ver("el herrero manda a ver a Casilda", j.mision.paso == Mision.Paso.REBANO and j._meta() == k.casilda(), j.interfaz._meta.text)
	ver("Casilda también lo sabe", not Historia.porque(j.mision.paso, k.porque(j.mision.paso), 1).is_empty(), "")
	await con(k.casilda())
	ver("las ovejas están por el prado", k._fuera() == 5 and j._meta() is Oveja, j.interfaz._meta.text)
	await con(k.casilda())
	ver("sin ellas no cuenta nada", j.mision.paso == Mision.Paso.REBANO, "")
	# Un pastor corriente: se pone detrás de la más cercana y anda
	p.position = j._suelo(Vector2(56, 18))
	var previo := Vector2.ZERO
	var n := 0
	while k._fuera() > 0 and n < 60 * 150:
		if not j._rivales.is_empty():
			await pelear(func(): return j._rivales.is_empty(), true)
		p.vida.curar(5)
		var o: Oveja = k.meta_aqui(Mision.Paso.REBANO) as Oveja
		var yo := Vector2(p.position.x, p.position.z)
		if o == null:
			j.mandos.tactil = Vector2.ZERO
		else:
			var q := Vector2(o.position.x, o.position.z)
			var u := PlanoCruce.REDIL.direction_to(q)
			var r := yo - q
			var giro := u.angle_to(r)
			if absf(giro) < 0.35: hacia(yo.direction_to(q + u * 3.0) * clampf(yo.distance_to(q + u * 3.0), 0.0, 1.0))
			else: hacia(yo.direction_to(q + r.normalized().rotated(-signf(giro) * 0.5) * 7.0))
		await pasos(1)
		n += 1
		if n % 40 == 0:                          # atascado en una piedra: la rodea
			if j.mandos.tactil.length() > 0.5 and yo.distance_to(previo) < 0.4:
				j.mandos.tactil = j.mandos.tactil.rotated(1.9)
				await pasos(50)
			previo = yo
	j.mandos.tactil = Vector2.ZERO
	ver("se pueden recoger las cinco", k._fuera() == 0, "en %.0f s" % (n / 60.0))
	ver("a mitad vuelven los lobos", k._lobos, "")
	if not k._sin_enemigos(): await pelear(func(): return k._sin_enemigos(), true)
	await con(k.casilda())
	ver("Casilda cuenta lo de los troncos", j.mision.paso == Mision.Paso.CAZA and k._cuerda.activo, j.interfaz._meta.text)
	# Drogath sigue al jugador hasta la cuerda
	var o := j.orco
	p.vida.curar(999)
	p.position = j._suelo(Vector2(-30.5, -67.0))
	n = 0
	while o.estado == Enemigo.Estado.GUARDIA and n < 600:
		var v := o.position - p.position
		hacia(Vector2(v.x, v.z).normalized())
		await pasos(1)
		n += 1
	ver("Drogath lo ve", o.estado == Enemigo.Estado.PERSIGUE, "")
	var u := PlanoCruce.HACIA
	var eje := Vector2(u.y, -u.x)
	n = 0
	while k._troncos.atados and n < 1500:
		var yo := Vector2(p.position.x, p.position.z)
		hacia(PlanoCruce.CUERDA - yo if yo.distance_to(PlanoCruce.CUERDA) > 1.6 else Vector2.ZERO)
		var a := Vector2(o.position.x, o.position.z) - PlanoCruce.TRONCOS
		if absf(a.dot(eje)) < 3.2 and yo.distance_to(PlanoCruce.CUERDA) < 2.4: j.mandos.hablar.emit()
		await pasos(1)
		n += 1
	j.mandos.tactil = Vector2.ZERO
	ver("tira de la cuerda", not k._troncos.atados, "Drogath a %.1f m" % o.position.distance_to(p.position))
	var antes := o.vida.actual
	await pasos(150)
	ver("los troncos le dan", is_equal_approx(antes - o.vida.actual, 180.0 * Troncos.HIERE) and o._frio > 0.0, "%.0f de daño" % (antes - o.vida.actual))
	await pelear(func(): return not o.vivo(), true)
	ver("y cae", j.mision.paso == Mision.Paso.VUELVE and j._meta() == j.herrero, "vida mínima %d" % _minima)
	await pasos(int(Troncos.TARDA * 60))
	ver("Casilda vuelve a atarlos", k._troncos.atados, "")

func _carreta() -> void:
	await con(j.maestro)
	ver("el primer trabajo es la carreta", j.mision.paso == Mision.Paso.TRABAJO_1 and k._carreta and j.cuadrilla.is_empty() and j._meta() == k.blas(), j.interfaz._meta.text)
	await pasos(60)
	ver("sin hablar no se mueve", k._carreta.hecho == 0.0, "")
	var b := k._carreta
	p.position = j._suelo(Vector2(b.position.x + 2.3, b.position.z))
	await pasos(10)
	j.mandos.hablar.emit()
	await pasos(4)
	await leer()
	ver("Fabián echa a andar", b.anda, "")
	await pasos(60 * 8)
	ver("si se queda sola, espera", b.hecho < 14.0 and b.position.distance_to(p.position) > Carreta.CERCA - 0.5, "%.1f m" % b.hecho)
	var n := 0
	var comidas := 0
	var peleas := 0
	while j.mision.paso == Mision.Paso.TRABAJO_1 and n < 60 * 170:
		if b.peleando and not j._rivales.is_empty():
			peleas += 1
			await pelear(func(): return not b.peleando, true)
			p.vida.curar(200)
		var lado := 1.0 if b.to_local(p.position).x > 0.0 else -1.0
		var meta := b.global_transform * Vector3(2.2 * lado, 0, 2.2)
		if b.comiendo and k._marques.activo:
			meta = b.global_transform * Vector3(1.6 * lado, 0, 3.0)
			if p.position.distance_to(k._marques.position) < 2.4:
				j.mandos.tactil = Vector2.ZERO
				await pasos(4)
				j.mandos.hablar.emit()
				await pasos(3)
				await leer()
				comidas += 1
		var v := meta - p.position
		hacia(Vector2(v.x, v.z) if Vector2(v.x, v.z).length() > 0.5 else Vector2.ZERO)
		if j.interfaz.hablando(): await leer()
		await pasos(1)
		n += 1
	j.mandos.tactil = Vector2.ZERO
	ver("dos emboscadas y dos comidas", comidas == 2 and peleas >= 2, "%d y %d" % [peleas, comidas])
	ver("llega a la aldea", j.mision.paso == Mision.Paso.VUELTA_1 and b.hecho >= b.largo, "en %.0f s, a %.0f m de la salida" % [n / 60.0, b.hecho])
	await pasos(60)
	ver("Fabián se queda en la aldea", k.blas().position.distance_to(j.herrero.position) < 30.0, "")
	# y desde entonces acerca a donde toca
	j.partida.capitulo = 2
	j.mision.poner(Mision.Paso.VIAJE)
	var l: Array = k._con_blas()
	ver("lleva a donde siga la historia", "Calallave" in l[0][0], l[0][0])

func _totems() -> void:
	ver("Fabián ya está en la aldea", k._carreta and not k._carreta.anda and k._carreta.hecho == k._carreta.largo, "")
	await con(j.maestro)
	ver("el segundo son los tótems", j.mision.paso == Mision.Paso.TOTEMS and k._totems.size() == 3 and j.cuadrilla.is_empty(), j.interfaz._meta.text)
	for i in 3:
		var t: Totem = k._totems[i][0]
		p.vida.curar(999)
		p.position = j._suelo(PlanoCruce.TOTEMS[i] + Vector2(0, 7.0))
		await pasos(3)
		if i == 0:
			var v := p.vida.actual
			await pasos(60 * 6)
			ver("la llama quema a quien se queda quieto", p.vida.actual < v, "%.0f" % (v - p.vida.actual))
			p.vida.curar(999)
		var v := p.vida.actual
		var n := 0
		while k._totems[i][1].activo and n < 60 * 12:
			var a := p.position - t.position
			var l := Vector2(a.x, a.z).length()
			hacia(Vector2(-a.x, -a.z).normalized() if l > 1.9 else Vector2.ZERO)
			for b in t.brazos:                    # salta un poco antes de que llegue
				var g := wrapf(atan2(-a.z, a.x) - t._giro - TAU * b / t.brazos, -PI, PI) * signf(t.vel)
				if g > 0.0 and g / absf(t.vel) < 0.24: j.mandos.saltar.emit()
			if l < 2.4: j.mandos.hablar.emit()
			await pasos(1)
			n += 1
		j.mandos.tactil = Vector2.ZERO
		ver("tótem %d: saltando se llega y se arranca" % (i + 1), not t.vivo and v - p.vida.actual < 1.0, "en %.1f s, pierde %.0f" % [n / 60.0, v - p.vida.actual])
	await pasos(130)
	ver("sale el chamán", j.mision.paso == Mision.Paso.TRABAJO_2 and j.cuadrilla.size() == 3, j.interfaz._meta.text)
	for e in j.cuadrilla: e.recibir(9999, p.position)
	await pasos(5)
	await con(j.maestro)
	ver("el tercero es la guardia", j.mision.paso == Mision.Paso.GUARDIA and j._meta() == k._aldric, j.interfaz._meta.text)
	# Primero, sin hacer nada: se pierde y se puede repetir
	await con(k._aldric)
	ver("empieza la guardia", k._relevo != null, j.interfaz._meta.text)
	p.position = j._suelo(Juego.SALIDA)
	var n := 0
	while k._relevo and n < 60 * 60:
		await pasos(1)
		n += 1
	await pasos(120)
	ver("si pasan tres, se repite", j.mision.paso == Mision.Paso.GUARDIA and k._relevo == null and j._rivales.is_empty() and j._meta() == k._aldric, "a los %.0f s" % (n / 60.0))
	p.vida.curar(999)
	await con(k._aldric)
	n = 0
	var lejos: bool = p.heroe["arma"] in ["arco", "baston"]
	while k._relevo and n < 60 * 90:
		var mejor: Enemigo = null
		for q in k._relevo._corren:
			var e: Enemigo = q[0]
			if e.position.distance_to(p.position) < (22.0 if lejos else 11.0) and (mejor == null or e.position.distance_to(p.position) < mejor.position.distance_to(p.position)): mejor = e
		var v := (mejor.position if mejor else j._suelo(Vector2(-21.6, -43.0))) - p.position
		var u := Vector2(v.x, v.z)
		j.mandos.tactil = Vector2.ZERO
		if mejor:
			j.camara.giro = atan2(-v.x, -v.z)
			if n % 10 == 0: j.mandos.atacar.emit()
			if n % 90 == 0: j.mandos.habilidad.emit()
			if not lejos and u.length() > 1.6: hacia(u.normalized())
		elif u.length() > 1.0: hacia(u.normalized())
		await pasos(1)
		n += 1
	j.mandos.tactil = Vector2.ZERO
	await pasos(80)
	ver("plantándose en el camino se gana", j.interfaz.hablando(), "en %.0f s" % (n / 60.0))
	await leer()
	ver("y toca ganarse el relevo", j.mision.paso == Mision.Paso.TRABAJO_3 and j.cuadrilla.size() == 1 and j.cuadrilla[0].f["modelo"] == "aldric" and j.vecino("Aldric") == null, j.interfaz._meta.text)
	var al: Enemigo = j.cuadrilla[0]
	await pasos(20)
	var aqui := al.position
	ver("Aldric saluda antes del duelo", al._ap.current_animation == "Saluda" and al.estado == Enemigo.Estado.PERSIGUE, "")
	await pasos(50)
	ver("y mientras saluda ni anda ni ataca", al._ap.current_animation == "Saluda" and al.position.distance_to(aqui) < 0.1, "")
	await pasos(60)
	ver("luego pelea", al._ap.current_animation != "Saluda", al._ap.current_animation)
	al.recibir(9999, p.position)
	await pasos(130)
	ver("Aldric se despide", j.interfaz.hablando() and j.mision.paso == Mision.Paso.VUELTA_3, j.interfaz._texto.text)
	await pasos(620)
	ver("de rodillas, sin hundirse, mientras se habla", is_instance_valid(al) and al._ap.assigned_animation == "Death" and al.modelo.position.y == 0.0 and not al._ido, "")
	await leer()
	await pasos(20)
	ver("y se va como la niebla", is_instance_valid(al) and al._ido, "")
	await pasos(200)
	ver("sin dejar cuerpo", not is_instance_valid(al), "")
	await con(j.maestro)
	ver("y se sale de maestro", j.mision.paso == Mision.Paso.MAESTRIA, "")
