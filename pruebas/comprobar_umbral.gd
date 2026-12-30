extends "res://pruebas/comprobar_valle.gd"
## godot --headless --fixed-fps 60 -s pruebas/comprobar_umbral.gd -- <héroe> [semilla] [1|2|3|4] : el capítulo VII, la Escalera. 1: hasta la sala de los Doce; 2: hasta las losas del reloj; 3: hasta los cruces que giran; 4: el final. Sin parte, entero.

func _initialize() -> void:
	quien = OS.get_cmdline_user_args()[0]
	seed(int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 5)
	parte = int(OS.get_cmdline_user_args()[2]) if OS.get_cmdline_user_args().size() > 2 else 0
	Juego.partida = Partida.nueva(quien, Mision.Paso.MAESTRIA, false)
	var q := Juego.partida
	q.grado = "B"
	q.capitulo = 6
	q.conocidos = Heroes.ORDEN.filter(func(h): return h != quien)
	q.aliado = q.conocidos[1]
	q.juntos = q.conocidos.duplicate()
	q.reliquias = Reliquias.TODAS.keys()
	for r in Recados.TODOS:
		if Recados.TODOS[r].get("capitulo", 2) < 7: q.recados[r] = 3
	for i in 4: q.oficio.ascender()
	q.oficio.ganar(11500)
	q.oficio.puntos += 18
	gasta()
	if parte > 1:
		q.capitulo = 7
		q.paso = [Mision.Paso.ARCAS, Mision.Paso.HORAS, Mision.Paso.GIROS][parte - 2]
		if parte == 4: q.grado = "A"
		q.mapa = "umbral"
		q.oficio.ganar([1200, 3400, 4600][parte - 2])
		gasta()
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	if parte in [0, 1]: await primera()
	if parte in [0, 2]: await alas()
	if parte in [0, 3]: await segunda()
	if parte in [0, 4]: await subida()
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

func primera() -> void:
	var q := Juego.partida
	var grieta: Array = j.cronica.puertas[5]
	ver("la grieta aún no está", not j.cronica.abierta(grieta[0]) and not j.mundo.get_node("Grieta").visible, "nivel %d" % q.oficio.nivel)
	await habla(j.maestro)
	ver("se abre el capítulo VII", q.capitulo == 7 and j.mision.paso == Mision.Paso.ABISMO and j._meta() == grieta[1] and j.mundo.get_node("Grieta").visible, j.interfaz._meta.text)
	p.position = j._suelo(Vector2(-11, 5))
	await anda([Vector2(-14, 11), Vector2(-21, 15.6), Vector2(-23.6, 19.6)])
	ver("y se llega andando", p.position.distance_to(grieta[1].position) < 6.0, str(p.position))
	await viaja(5)
	ver("se entra en la Escalera", j.mapa == "umbral" and j.mision.paso == Mision.Paso.VELADOR and p.is_on_floor() and j.interfaz.hablando() and j.cronica.compania.size() == 3, str(p.position))
	await leer()
	await habla(j.vecino("Orvan"))
	ver("el velador cuenta", j.mision.paso == Mision.Paso.PISADAS, j.interfaz._meta.text)
	await habla(j.vecino("Orvan"))
	# Caerse es volver a donde se hacía pie
	var antes := p.vida.actual
	_cae = true
	p.position = Vector3(14, 3, 96)
	await pasos(240)
	_cae = false
	ver("caerse devuelve arriba", p.position.y > -1.0 and p.is_on_floor() and p.vida.actual < antes, "%s %d de %d" % [p.position, p.vida.actual, antes])
	await huellas()
	await anda([Vector2(0, 38), Vector2(0, 28)])
	ver("se suben los peldaños", p.position.y > 3.8 and p.position.z < 29.0, str(p.position))
	await combate(Mision.Paso.DOCE, "ecos")
	await habla(j._meta())
	ver("las doce sillas", j.mision.paso == Mision.Paso.ARCAS, j.interfaz._meta.text)

# Las alas: la deuda, el canto y el color
func alas() -> void:
	p.position = j._suelo(Vector2(-8, 17))
	await anda([Vector2(-13, 17), Vector2(-24, 17), Vector2(-32, 13)])
	ver("se llega a la primera sala", p.position.distance_to(j._meta().global_position) < 5.0 and p.position.y > 5.6, str(p.position))
	await arca(1)
	ver("sin leer no se abre", vivos() == 0 and j.mision.paso == Mision.Paso.ARCAS, "")
	await habla(j._meta())
	await arca(1)
	ver("la que miente, muerde", vivos() == 2, "")
	await limpia()
	ver("y se sigue buscando", j.mision.paso == Mision.Paso.ARCAS, "")
	await arca(0)
	ver("el arca de la ola", j.mision.paso == Mision.Paso.CANTO, j.interfaz._meta.text)
	# El canto
	var k: CapUmbral = j.cronica.caps[5]
	var e := k.escalera()
	await toca(k._punto("Mirlo"))
	ver("el pájaro sale", k._va >= 0.0, "")
	await pasos(150)
	ver("fuera de la luz se enfría", p.vida.actual < p.vida.tope or k._va < 0.4, "%d" % p.vida.actual)
	var n := 0
	while j.mision.paso == Mision.Paso.CANTO and (k._va >= 0.0) and n < 5400:
		if vivos() > 0:
			j.mandos.tactil = Vector2.ZERO
			await limpia()
		var v := Vector2(e.pajaro.position.x - p.position.x, e.pajaro.position.z - p.position.z)
		j.mandos.tactil = v.normalized().rotated(j.camara.giro) if v.length() > 1.5 else Vector2.ZERO
		if p.vida.actual < p.vida.tope * 0.5: p.vida.curar(999)
		await pasos(1)
		n += 1
	j.mandos.tactil = Vector2.ZERO
	ver("se llega a la otra sala con el pájaro", k._acecho and Vector2(p.position.x, p.position.z).distance_to(Vector2(-33, -16)) < 8.0 and p.position.y > 7.4, "%s en %.1f s" % [p.position, n / 60.0])
	await limpia(Mision.Paso.COLOR)
	ver("vuelve la luz", j.mision.paso == Mision.Paso.COLOR and e._oscuro < 0.1, j.interfaz._meta.text)
	gasta()
	# El color
	p.position = j._suelo(Vector2(-25, -16))
	await anda([Vector2(-14, -16), Vector2(0, -15), Vector2(14, -16), Vector2(24, -16)])
	ver("se cruza hasta la otra ala", p.position.x > 22.0 and p.position.y > 7.4, str(p.position))
	var m := j.cronica.jefe
	await habla(j.cronica.puntos.back(), 2.4)
	ver("Nocturna despierta", m.estado != Enemigo.Estado.GUARDIA, "")
	var va := m.vida.actual
	m.recibir(100.0, p.position)
	ver("los prismas la protegen", va - m.vida.actual < 12.0, "%.1f" % (va - m.vida.actual))
	for i in 4:
		p.vida.curar(999)
		await toca(k.c.puntos.filter(func(x): return x.nombre == "Prisma" and x.get_meta("cual") == i)[0])
	ver("sin prismas, se la hiere", m.vela > 1.0, "%.2f" % m.vela)
	await combate(Mision.Paso.HORAS, "Nocturna", false)
	gasta()

func segunda() -> void:
	var k: CapUmbral = j.cronica.caps[5]
	var e := k.escalera()
	ver("las losas van y vienen", e._vaiven and j.mision.paso == Mision.Paso.HORAS, j.interfaz._meta.text)
	var veces := 0
	while j.mision.paso == Mision.Paso.HORAS and veces < 6:
		veces += 1
		p.position = j._suelo(Vector2(33, -7.0))
		p.velocity = Vector3.ZERO
		await pasos(10)
		while e.aguanta(0) < Escalera.FIRME - 0.1: await pasos(1)
		await anda([Vector2(33, 0), Vector2(33, 9)])
		await pasos(20)
	ver("se cruza al compás", j.mision.paso == Mision.Paso.RELEVO, "a la %d, %s" % [veces, p.position])
	ver("y se quedan", not e._vaiven and e._losas.all(func(l): return not l[1].disabled), "")
	await combate(Mision.Paso.CERROJO, "la guardia", false)
	p.position = j._suelo(Vector2(0, -14))
	await anda([Vector2(0, -20), Vector2(0, -28)])
	ver("la puerta corta el paso", p.position.z > -24.0, str(p.position))
	await habla(j._meta())
	await pasos(330)
	ver("se abre", j.mision.paso == Mision.Paso.ARMERIA and e._tranca.disabled, j.interfaz._meta.text)
	var filo := p.filo
	await anda([Vector2(0, -20), Vector2(0, -25.6)])
	await habla(j._meta())
	ver("armadura de grado A", j.partida.grado == "A" and p.filo > filo and p.modelo.scene_file_path.get_file() == p.heroe["armadura_a"]["modelo"] + ".glb" and j.mision.paso == Mision.Paso.GIROS, p.heroe["armadura_a"]["nombre"])
	await pasos(60)

# Los cruces que giran, las piedras que flotan y Vharek
func subida() -> void:
	var k: CapUmbral = j.cronica.caps[5]
	var e := k.escalera()
	await leer()
	p.position = j._suelo(Vector2(0, -25))
	await anda([Vector2(2.6, -27.5), Vector2(0, -31), Vector2(0, -41), Vector2(0, -46)])
	ver("se sube hasta los cruces", p.position.y > 13.6 and p.position.z < -44.0, str(p.position))
	ver("los demás esperan", j.cronica.compania.all(func(a): return a.espera), "")
	await anda([Vector2(0, -55.6)])
	await torno(0)
	ver("gira, y el siguiente también", e.giros[0].estado == 2 and e.giros[1].estado == 3 and p.is_physics_processing(), "%s" % [e.giros.map(func(g): return g.estado)])
	await anda([Vector2(-2, -57), Vector2(-6, -58), Vector2(-12, -58)])
	ver("se sale por el oeste", p.position.x < -10.0 and p.position.y > 13.6, str(p.position))
	_cae = true
	await anda([Vector2(-21, -58)])
	await pasos(150)
	_cae = false
	ver("sin brazo no se pasa", p.position.x > -18.0 and p.position.y > 13.0, str(p.position))
	p.position = j._suelo(Vector2(-12, -58))
	await anda([Vector2(-1.4, -58)])
	await torno(0)
	ver("a la segunda, encajan", e.giros[1].apunta(Giro.ESTE) and e.giros[0].apunta(Giro.OESTE), "%s" % [e.giros.map(func(g): return g.estado)])
	await anda([Vector2(-12, -58), Vector2(-22.6, -58)])
	for i in 3: await torno(1)
	await anda([Vector2(-24, -61), Vector2(-24, -70), Vector2(-24, -80.6)])
	ver("se llega al tercero", p.position.z < -76.0 and p.position.y > 13.6, "%s %s" % [p.position, e.giros.map(func(g): return g.estado)])
	for i in 2: await torno(2)
	for n in ["Petate", "Escudo", "Rayas"]:
		var q := k._punto(n)
		var antes := p.position
		p.position = j._suelo(Vector2(q.position.x, q.position.z) + Vector2(0, 0.6))
		await pasos(8)
		j.mandos.hablar.emit()
		await pasos(6)
		await leer()
		p.position = antes
	ver("los tres recuerdos", k._hallados.size() == 3, "")
	await anda([Vector2(-21, -82), Vector2(-14, -82)])
	await leer()
	ver("se sale de los cruces", j.mision.paso == Mision.Paso.PESO and e.giros.all(func(g): return g._brazos[3][0].visible), j.interfaz._meta.text)
	# Donde casi no se pesa
	await pasos(20)
	await leer()
	p.position = j._suelo(Vector2(-9.4, -81.2))
	await pasos(10)
	ver("casi no se pesa", p.peso < 0.5, "")
	for i in PlanoUmbral.FLOTAN.size():
		await salta_a(PlanoUmbral.FLOTAN[i])
		if e.en_piedra(p.position) != i:
			ver("piedra %d" % (i + 1), false, str(p.position))
			p.position = PlanoUmbral.FLOTAN[i] + Vector3.UP * 0.1
			await pasos(20)
	ver("se salta de piedra en piedra", p.position.y > 25.0, str(p.position))
	_cae = true
	p.position = PlanoUmbral.FLOTAN[8] + Vector3(4, 0, 2)
	await pasos(300)
	_cae = false
	ver("quien cae vuelve a la última piedra", e.en_piedra(p.position) == 8, str(p.position))
	await salta_a(Vector3(0, 26, -99))
	await pasos(20)
	ver("se llega a la cima", p.position.y > 25.6 and p.position.z < -97.0 and j.mision.paso == Mision.Paso.VHAREK and p.peso == 1.0, str(p.position))
	ver("y están los cuatro", j.cronica.compania.all(func(a): return a.position.distance_to(p.position) < 6.0 and not a.espera), "")
	p.recibir(99999, p.position + Vector3.UP)
	await pasos(400)
	ver("caer aquí no es volver al principio", p.vida.viva() and p.position.z < -90.0, str(p.position))
	var tope := j.cronica.jefe.vida.actual
	await jefe(Mision.Paso.VHAREK, Mision.Paso.JURAMENTO, "Vharek")
	ver("los recuerdos le pesan", k._hallados.size() == 3 and tope > 0.0, "")
	await habla(j._meta())
	await pasos(120)
	ver("el juramento", j.mision.paso == Mision.Paso.BAJADA and j.mundo.get_node("Cima").visible, j.interfaz._meta.text)
	await habla(j.vecino("Orvan"))
	p.position = j._suelo(Vector2(0, -104))
	await pasos(5)
	ver("se sale por arriba", j._meta() == j.cronica.puertas[1][1], "")
	await viaja(1)
	ver("vuelve al cruce", j.mapa == "cruce" and j.mision.paso == Mision.Paso.BAJADA and j._meta() == j.maestro, j.interfaz._meta.text)
	await habla(j.maestro)
	ver("capítulo VII cerrado", j.mision.paso == Mision.Paso.MAESTRIA, j.interfaz._meta.text)
	await viaja(5)
	for i in 3: await habla(j.vecino("Orvan"))
	ver("salen los recados", ["farol", "duodecima", "canta"].all(func(r): return j.partida.recados.get(r) == 1), "")
	await viaja()
	for q in [[0, "Telmo"], [1, "Rodrigo"], [2, "Oriana"]]:
		await viaja(q[0])
		await habla(j.vecino(q[1]))
		await viaja()
	var l := Gremios.RONDAS.filter(func(r): return r.get("desde", 2) <= 7)
	j.partida.oficio.rondas = l.size() - 2
	j.partida.capitulo = 8                  # que ofrezca una ronda y no el capítulo que sigue
	await habla(j.maestro)
	j.partida.capitulo = 7
	ver("la ronda lleva a la Escalera", j.mision.paso == Mision.Paso.RONDA and j._meta() == j.cronica.puertas[5][1], j.interfaz._meta.text)
	await viaja(5)
	for i in 3: await habla(j.vecino("Orvan"))
	ver("todos los recados", j.cronica.pendientes().is_empty() and j.partida.recados.values().all(func(x): return x == 3), "nivel %d" % j.partida.oficio.nivel)
	e = j.mundo.get_node("Escalera")
	await habla(j.cronica.caps[5]._punto("Losa de la bota"))
	ver("la losa de la bota lleva arriba", p.position.y > 25.0, str(p.position))
	ver("la puerta sigue abierta", e._tranca.disabled and not e._vaiven and j.cronica.compania.size() == 3, "")
	await combate(Mision.Paso.MAESTRIA, "ronda en la sala")

func huellas() -> void:
	var k: CapUmbral = j.cronica.caps[5]
	var h := k.escalera().huellas
	await anda([Vector2(0, 92), Vector2(1.4, 81)])
	await toca(k._punto("Huella"))
	await leer()
	ver("la sombra enseña el camino", h.ensena(), "%d losas" % h.camino.size())
	await pasos(60 * 12)
	ver("y se va", not h.ensena(), "")
	var falsa := Vector2i(0, 0) if not Vector2i(0, 0) in h.camino else Vector2i(4, 0)
	_cae = true
	p.position = h.global_position + h.sitio(falsa) + Vector3.UP * 0.1
	await pasos(200)
	_cae = false
	ver("la falsa se cae y se vuelve", p.position.z > 77.0 and p.position.y > -1.0, str(p.position))
	p.position = j._suelo(Vector2(h.sitio(h.camino[0]).x, 79))
	var por := []
	for q in h.camino:
		var v := h.global_position + h.sitio(q)
		por.append(Vector2(v.x, v.z))
	await anda(por)
	ver("por las buenas se cruza", h.encendidas() == h.camino.size(), "%d de %d, %s" % [h.encendidas(), h.camino.size(), p.position])
	await anda([Vector2(0, 54)])
	await pasos(20)
	ver("al otro lado aguantan todas", h.hecho and j.mision.paso == Mision.Paso.ECOS and j.cuadrilla.size() == 3, j.interfaz._meta.text)

func torno(i: int) -> void:
	var g: Giro = j.mundo.get_node("Escalera").giros[i]
	await pasos(4)
	j.mandos.hablar.emit()
	await pasos(6)
	while g.gira: await pasos(1)
	await pasos(4)

## Un salto de los de arriba: apunta, salta y corrige en el aire.
func salta_a(a: Vector3) -> void:
	var n := 0
	j.mandos.saltar.emit()
	while n < 240:
		var v := Vector2(a.x - p.position.x, a.z - p.position.z)
		var u := Vector2(p.velocity.x, p.velocity.z)
		var falta := v - u * u.length() / 11.2
		j.mandos.tactil = (falta.limit_length(1.0)).rotated(j.camara.giro)
		await pasos(1)
		n += 1
		if n > 20 and p.is_on_floor(): break
	j.mandos.tactil = Vector2.ZERO
	await pasos(25)

var _ult := Vector3.INF
var _cae := false

## Cuando la prueba lo lleva de un sitio a otro, que cuente como que ha llegado a pie.
func pasos(n: int) -> void:
	if is_instance_valid(p) and not _cae and _ult.distance_to(p.position) > 1.0:
		p._firme = p.position
	await super(n)
	if is_instance_valid(p):
		_ult = p.position

func vivos() -> int:
	return j.cuadrilla.filter(func(e): return is_instance_valid(e) and e.vivo()).size()

func arca(i: int) -> void:
	for n in j.cronica.puntos:
		if n.nombre == "Arca" and n.get_meta("cual") == i:
			await habla2(n)

func habla2(n: Punto) -> void:
	var f := n.global_basis.z
	p.position = j._suelo(Vector2(n.position.x + f.x * 1.6, n.position.z + f.z * 1.6))
	p.velocity = Vector3.ZERO
	await pasos(10)
	j.mandos.hablar.emit()
	await pasos(5)
	await leer()

func limpia(hasta := -1) -> void:
	p.vida.curar(999)
	var s := await pelear(func(): return j.mision.paso == hasta if hasta >= 0 else vivos() == 0, true)
	print("   pelea de %.1f s, vida mínima %d de %d" % [s, _minima, p.vida.tope])
	for e in j.cuadrilla:
		if is_instance_valid(e) and e.vivo() and hasta < 0: print("queda ", e.f["nombre"], " en ", e.position, " yo ", p.position)
	await remata(func(): return j.mision.paso != hasta if hasta >= 0 else vivos() > 0)
