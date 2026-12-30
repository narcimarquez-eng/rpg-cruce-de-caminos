extends SceneTree
## godot --headless --fixed-fps 60 -s pruebas/comprobar_combate.gd
var j: Juego
var p: Jugador
var mal := 0

func _initialize() -> void:
	seed(7)
	Juego.directo = true
	j = load("res://nucleo/juego.tscn").instantiate()
	root.add_child(j)
	await pasos(40)
	p = j.jugador
	# Encargo
	ver("empieza pidiendo hablar con el herrero", "herrero" in j.interfaz._meta.text, j.interfaz._meta.text)
	j.mandos.hablar.emit()
	ver("lejos no se puede hablar", not j.interfaz.hablando(), "")
	junto(j.herrero, 1.8)
	await pasos(10)
	ver("aparece el botón de hablar", j.tactil.hay_quien, "")
	await charla()
	ver("el herrero da el encargo", j.mision.paso == Mision.Paso.REBANO, j.interfaz._meta.text)
	j.mision.a_por_drogath()
	j.mandos.tactil = Vector2(0, -1)
	var a := p.position
	await pasos(30)
	j.mandos.tactil = Vector2.ZERO
	ver("tras hablar se vuelve a mover", a.distance_to(p.position) > 0.8, "")
	junto(j.tabernero, 1.8)
	await pasos(10)
	await charla()
	ver("el tabernero no altera el encargo", j.mision.paso == Mision.Paso.CAZA, "")
	# Botones táctiles, con toques de verdad
	j.tactil.visible = true
	await pasos(30)
	await dedo("atacar")
	ver("el botón Atacar ataca", p.estado == Jugador.Estado.ATACA, str(p.estado))
	await pasos(90)
	await dedo("esquivar")
	ver("el botón Esquivar esquiva", p.estado == Jugador.Estado.ESQUIVA, str(p.estado))
	await pasos(90)
	junto(j.herrero, 1.8)
	await pasos(10)
	await dedo("hablar")
	ver("el botón Hablar abre el diálogo", j.interfaz.hablando(), "")
	await charla()
	ver("cerrar el diálogo no lanza un ataque", p.estado == Jugador.Estado.SUELO and not j.mandos.bloqueado, str(p.estado))
	# El orco persigue y golpea
	var o := j.orco
	ver("en guardia", o.estado == Enemigo.Estado.GUARDIA and o.is_on_floor(), str(o.estado))
	junto(o, 8.0)
	await pasos(20)
	ver("descubre al jugador", o.estado == Enemigo.Estado.PERSIGUE and j.interfaz.enemigo.visible, "")
	var n := 0
	while p.vida.actual >= 110.0 and n < 900:
		await physics_frame
		n += 1
	ver("alcanza y golpea", is_equal_approx(p.vida.actual, 110.0 - o.f["dano"]), "a los %.1f s, vida %d" % [n / 60.0, p.vida.actual])
	# Esquivar a tiempo
	var libro := 0
	for i in 4:
		n = 0
		while (o.estado != Enemigo.Estado.ATACA or o._t < float(o.f["impacto"]) - 0.2) and n < 900:
			await physics_frame
			n += 1
		var v := p.vida.actual
		j.mandos.esquivar.emit()
		await pasos(40)
		libro += int(p.vida.actual >= v)
	ver("la esquiva a tiempo libra del golpe", libro == 4, "%d de 4" % libro)
	# Atacar
	p.vida.curar(200)
	junto(o, 2.0)
	await pasos(5)
	var antes := o.vida.actual
	j.mandos.atacar.emit()
	await pasos(40)
	ver("el tajo hiere", is_equal_approx(antes - o.vida.actual, 14.0), "%.0f" % (antes - o.vida.actual))
	antes = o.vida.actual
	var golpes := 0
	n = 0
	while o.vivo() and n < 1800:
		if n % 20 == 0:
			j.mandos.atacar.emit()
			golpes += 1
		if p.vida.actual < 40.0: p.vida.curar(60)
		await physics_frame
		n += 1
	ver("se le puede derrotar", not o.vivo(), "%.1f s más" % (n / 60.0))
	ver("el encargo avanza", j.mision.paso == Mision.Paso.VUELVE and not j.interfaz.enemigo.visible, j.interfaz._meta.text)
	await pasos(600)
	ver("el cuerpo desaparece", not is_instance_valid(o), "")
	# Recompensa
	junto(j.herrero, 1.8)
	await pasos(10)
	await charla()
	ver("recompensa", j.mision.paso == Mision.Paso.HECHA and p.filo > 1.0 and j.partida.grado == "D", j.interfaz._meta.text)
	# Muerte y vuelta
	await pasos(60)
	p.recibir(500, p.position + Vector3.FORWARD)
	await pasos(100)
	ver("cae", p.estado == Jugador.Estado.MUERTO, "")
	j.mandos.tactil = Vector2(0, -1)
	await pasos(20)
	ver("caído no se mueve", Vector2(p.velocity.x, p.velocity.z).length() < 0.1, "")
	j.mandos.tactil = Vector2.ZERO
	await pasos(110)
	ver("reaparece en el cruce con vida", p.estado == Jugador.Estado.SUELO and p.vida.actual == p.vida.tope and Vector2(p.position.x, p.position.z).distance_to(Juego.SALIDA) < 1.0, str(p.position))
	print("TODO BIEN" if mal == 0 else "%d FALLOS" % mal)
	quit(mal)

func dedo(boton: String) -> void:
	for pulsa in [true, false]:
		var e := InputEventScreenTouch.new()
		e.index = 1
		e.pressed = pulsa
		e.position = j.tactil.get_global_transform_with_canvas() * j.tactil._botones()[boton]
		root.push_input(e, true)
		await pasos(3)

func charla() -> void:
	j.mandos.hablar.emit()
	for i in 20:
		if not j.interfaz.hablando(): break
		await pasos(14)
		var e := InputEventScreenTouch.new()
		e.pressed = true
		e.position = Vector2(600, 400)
		root.push_input(e)
	await pasos(6)

## Coloca al jugador delante de alguien, mirándolo.
func junto(quien: Node3D, dist: float) -> void:
	var f: Vector3 = quien.global_basis.z if quien is Aldeano else quien.modelo.global_basis.z
	var q: Vector3 = quien.global_position + f * dist
	p.position = Vector3(q.x, j.terreno.altura(q.x, q.z) + 0.05, q.z)
	p.velocity = Vector3.ZERO
	p.modelo.rotation.y = atan2(-f.x, -f.z)

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

func ver(que: String, bien: bool, dato: String) -> void:
	mal += int(not bien)
	print("%s  %s  %s" % ["BIEN " if bien else "FALLO", que, dato])
