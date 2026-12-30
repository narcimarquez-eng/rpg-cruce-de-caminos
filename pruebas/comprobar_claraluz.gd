extends "res://pruebas/comprobar_altaguarda.gd"
## godot --headless --fixed-fps 60 -s pruebas/comprobar_claraluz.gd -- <héroe> [semilla] : el capítulo V entero y, si es Lyra, su prólogo.

## Cómo hay que dejar los espejos para cada vidriera
const SOLUCIONES := {"verde": {1: 1, 3: 1, 5: 1}, "ambar": {1: 0, 2: 0, 0: 1, 5: 0, 3: 0}, "azul": {1: 1, 3: 1, 5: 0, 0: 0, 4: 1}}

func _initialize() -> void:
	quien = OS.get_cmdline_user_args()[0]
	seed(int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 5)
	var parte := int(OS.get_cmdline_user_args()[2]) if OS.get_cmdline_user_args().size() > 2 else 0      # 1: solo el prólogo; 2: el capítulo hasta tener los tres vidrios; 3: desde ahí
	if quien == "lyra" and parte != 2:
		await prologo()
		if parte == 1:
			print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
			quit(mal)
			return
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
	if parte == 3:
		q.capitulo = 5
		q.paso = Mision.Paso.ORILLA
		q.mapa = "claraluz"
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	if parte == 3:
		p.position = j._suelo(Vector2(38, 48))
		await ermita()
	else:
		await tres_vidrios(parte == 2)

func acaba() -> void:
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

func tres_vidrios(solo: bool) -> void:
	var q := Juego.partida
	ver("el camino del oeste está cerrado", not j.cronica.abierta(j.cronica.puertas[3][0]) and j.cronica.esperan.size() == 2, "nivel %d" % q.oficio.nivel)
	await habla(j.maestro)
	ver("la carta abre el capítulo V", j.partida.capitulo == 5 and j.mision.paso == Mision.Paso.VEGA and j._meta() == j.cronica.puertas[3][1], j.interfaz._meta.text)
	await viaja(3)
	ver("llega a Claraluz andando", j.mapa == "claraluz" and j.mision.paso == Mision.Paso.VIOLANTE and p.is_on_floor() and j.interfaz.hablando(), str(p.position))
	await leer()
	var k: CapClaraluz = j.cronica.caps[3]
	ver("todo está pálido", k.colores.ahora == Vector3.ONE * 0.5, str(k.colores.ahora))
	await anda([Vector2(100, 6), Vector2(84, 9.4), Vector2(62, 10), Vector2(44, 11.4)])
	ver("del arrabal a la plaza se anda", p.position.x < 46.0, str(p.position))
	for n in ["Águeda", "Casto", "Mencía", "Violante"]: await habla(j.vecino(n))
	ver("Violante manda a la tintorería", j.mision.paso == Mision.Paso.TINTES and j._meta() == j.vecino("Águeda"), j.interfaz._meta.text)
	await tintes(k)
	await barca(k)
	await nenufares(k)
	if solo:
		acaba()
	else:
		await ermita()

func ermita() -> void:
	var q := Juego.partida
	var k: CapClaraluz = j.cronica.caps[3]
	var l := k.lago()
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
	p.position = j._suelo(Claraluz.ROSETON + Vector2(0, 1.6))
	await pasos(15)
	j.mandos.hablar.emit()
	await pasos(6)
	for i in 6:
		if j.mision.paso == Mision.Paso.PRISMA: break
		j.interfaz._siguiente()
		await pasos(20)
	ver("se enciende el rosetón", j.mision.paso == Mision.Paso.PRISMA and "rosa" in l.encendidas, j.interfaz._meta.text)
	await pasos(120)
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
	acaba()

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

func tintes(k: CapClaraluz) -> void:
	p.position = j._suelo(Vector2(62, 9))
	await anda([Vector2(63.6, 0), Vector2(65.4, -10), Vector2(71.6, -22), Vector2(74.6, -30)])
	ver("a la tintorería se llega andando", p.position.distance_to(k._caldero.position) < 5.0, str(p.position))
	await habla(j.vecino("Águeda"))
	ver("ya se ve el caldero", j._meta() == k._caldero, j.interfaz._meta.text)
	await echar(k, ["rojo", "azul"])
	ver("si sale otro color, no vale", k._tenidas == 0 and k._echado == "", "")
	await echar(k, ["rojo", "rojo", "amarillo"])
	ver("naranja", k._tenidas == 1, "")
	await echar(k, ["amarillo", "azul"])
	ver("verde", k._tenidas == 2, "")
	await echar(k, ["azul", "rojo"])
	ver("morado, y da el vidrio ámbar", j.mision.paso == Mision.Paso.BARCA and k._tenidas == 3, j.interfaz._meta.text)
	await pasos(120)
	ver("se va el ámbar", k.colores.ahora.x < 0.1 and k.colores.ahora.y > 0.4, str(k.colores.ahora))

func echar(k: CapClaraluz, que: Array) -> void:
	for t in que:
		for n in j.cronica.puntos:
			if n.nombre == "Tina" and n.get_meta("tinte") == t:
				p.position = j._suelo(Vector2(n.position.x, n.position.z + 1.6))
				p.velocity = Vector3.ZERO
		await pasos(10)
		j.mandos.hablar.emit()
		await pasos(12)
	await pasos(105)
	if j.interfaz.hablando(): await leer()

func rema(k: CapClaraluz, ruta: Array) -> void:
	for q: Vector2 in ruta:
		for i in 900:
			var v := q - Vector2(k._bote.position.x, k._bote.position.z)
			if v.length() < 2.0: break
			j.mandos.tactil = v.normalized().rotated(j.camara.giro)
			await pasos(1)
	j.mandos.tactil = Vector2.ZERO
	await pasos(40)

func barca(k: CapClaraluz) -> void:
	p.position = j._suelo(Vector2(29.6, 9))
	await anda([Vector2(29, 0), Vector2(29, -8), Vector2(30, -15), Vector2(32.6, -20), Vector2(18.6, -20)])
	ver("al embarcadero se llega andando", p.position.distance_to(k._bote.position) < 3.6 and p.position.y > 0.4, str(p.position))
	ver("la barca está a mano", j._cercano() == k._bote and j._meta() == k._bote, "")
	j.mandos.hablar.emit()
	await pasos(5)
	if j.interfaz.hablando(): await leer()
	await pasos(30)
	ver("sube a la barca", k._bote.a_bordo and p.position.distance_to(k._bote.position) < 1.2, str(p.position))
	ver("y quien le acompaña, también", j.cronica.compania.all(func(a): return a.position.distance_to(k._bote.position) < 2.5), str(j.cronica.compania.size()))
	await rema(k, [Vector2(6, -22), Vector2(-8, -8)])
	ver("no cruza la pasarela", k._bote.position.z < -8.0 and k._bote.a_bordo, str(k._bote.position))
	j.mandos.hablar.emit()
	await pasos(5)
	ver("en medio del agua no se baja", k._bote.a_bordo, "")
	await rema(k, [Vector2(6, -24)])
	for b in PlanoClaraluz.BOYAS:
		await rema(k, [b + Vector2(2.5, 2.5)])
	ver("los cuatro faroles, encendidos", k._dadas.size() == 4, "%d" % k._dadas.size())
	ver("y una luz le sigue bajo el agua", k._sombra != null and k._sombra.position.distance_to(k._bote.position) < 14.0, "")
	await rema(k, [PlanoClaraluz.ISLOTE])
	ver("la barca no sube a tierra", j.terreno.altura(k._bote.position.x, k._bote.position.z) < -0.3 and j._cercano() == k._bote, str(k._bote.position))
	j.mandos.hablar.emit()
	await pasos(20)
	ver("desembarca en seco", not k._bote.a_bordo and p.is_on_floor() and p.position.y > 0.05 and p.is_physics_processing(), str(p.position))
	var n: Punto = k._vidrio("verde")
	ver("el vidrio verde está ahí", j._meta() == n, "")
	await anda([Vector2(n.position.x + 0.8, n.position.z + 1.0)])
	ver("se llega a él andando", p.position.distance_to(n.position) < 2.6, str(p.position))
	await habla(n, 1.5)
	ver("falta el azul", j.mision.paso == Mision.Paso.NENUFARES and j._meta() == k._bote, j.interfaz._meta.text)
	p.position = j._suelo(Vector2(n.position.x, n.position.z))
	await pasos(5)
	p.position = Vector3(k._bote.position.x, j.terreno.altura(k._bote.position.x, k._bote.position.z), k._bote.position.z).move_toward(p.position, 2.2)
	p.position.y = j.terreno.altura(p.position.x, p.position.z) + 0.05
	await pasos(3)
	ver("vuelve a la barca", j._cercano() == k._bote, "")
	j.mandos.hablar.emit()
	await pasos(10)
	ver("la marca lleva al embarcadero", j._meta() == k._amarre, "")
	await rema(k, [Vector2(-28, -58), Vector2(-8, -48), Vector2(8, -28), Vector2(12.6, -21.5)])
	j.mandos.hablar.emit()
	await pasos(20)
	ver("y atraca en el embarcadero", not k._bote.a_bordo and p.is_on_floor() and p.position.y > 0.4, str(p.position))

## Corre hacia la hoja y salta al llegar al borde de la que pisa.
func brinca(a: Vector2, desde: Vector2, r: float) -> void:
	for i in 200:
		var v := a - Vector2(p.position.x, p.position.z)
		if v.length() < 0.35 and p.is_on_floor(): break
		j.mandos.tactil = v.normalized().rotated(j.camara.giro) * clampf(v.length() / 1.2, 0.3, 1.0)
		if p.is_on_floor() and v.length() > 1.5 and Vector2(p.position.x, p.position.z).distance_to(desde) > r: j.mandos.saltar.emit()
		await pasos(1)
	j.mandos.tactil = Vector2.ZERO

func nenufares(k: CapClaraluz) -> void:
	p.position = j._suelo(Vector2(32, 14))
	await anda([Vector2(38, 26), Vector2(37, 40), Vector2(38, 49.4)])
	ver("a la laguna se llega andando", p.position.z > 47.5, str(p.position))
	await anda([Vector2(38, 60)])
	ver("si cae al agua, vuelve a la orilla", p.position.z < 53.0 and p.position.y > -0.64, str(p.position))
	# parado encima, la hoja se hunde y le tira
	p.position = Vector3(PlanoClaraluz.HOJAS[1].x, 0.2, PlanoClaraluz.HOJAS[1].y)
	p.velocity = Vector3.ZERO
	await pasos(30)
	ver("la hoja aguanta un momento", p.is_on_floor() and k._hojas[1].pisada, str(p.position))
	await pasos(190)
	ver("y luego se hunde", p.position.z < 51.5, str(p.position))
	await pasos(120)
	ver("la hoja vuelve a subir", absf(k._hojas[1].position.y) < 0.05, "%.2f" % k._hojas[1].position.y)
	var ida := PlanoClaraluz.HOJAS + [Claraluz.VIDRIO_AZUL + Vector2(0.3, -2.6)]
	for v in 6:
		p.position = j._suelo(Vector2(38, 50.2))
		p.velocity = Vector3.ZERO
		await pasos(10)
		var de := Vector2(38, 50.2)
		for q in ida:
			await brinca(q, de, 0.6 if de.y < 51.0 else 0.85)
			de = q
			if p.position.z < 51.5: break
		if p.position.z > 66.0: break
	ver("de hoja en hoja llega al islote", p.position.z > 66.0 and p.is_on_floor(), str(p.position))
	if j.cronica.compania:
		ver("quien le acompaña espera en la orilla", j.cronica.compania[0].position.z < 52.0, str(j.cronica.compania[0].position))
	await habla(k._vidrio("azul"), 1.5)
	await pasos(10)

func prologo() -> void:
	Juego.partida = Partida.comienzo("lyra", false)
	Juego.directo = true
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(90)
	coge()
	ver("Lyra empieza en su pueblo", j.mapa == "claraluz" and j.mision.paso == Mision.Paso.LY_VIOLANTE and j.interfaz.hablando() and p.habilidades.is_empty(), "")
	await leer()
	await habla(j.vecino("Violante"))
	var k: CapClaraluz = j.cronica.caps[3]
	ver("a soplar vidrio", j.mision.paso == Mision.Paso.LY_HORNO and j._meta().nombre == "Caña", j.interfaz._meta.text)
	p.position = j._suelo(Claraluz.CANA + Vector2(0, 0.7))
	await pasos(12)
	j.mandos.hablar.emit()                      # la primera vez solo explica
	await pasos(6)
	j.mandos.hablar.emit()
	await pasos(4)
	ver("frío no sale", k._soplados == 0, "")
	for i in 3:
		for n in 400:
			if k._bola and k._bola.scale.x == 1.0 and k._brilla() > 0.8: break
			await pasos(1)
		j.mandos.hablar.emit()
		await pasos(45)
	ver("los tres frascos", k._soplados == 3, "%d" % k._soplados)
	await leer()
	ver("tres luces sueltas", j.mision.paso == Mision.Paso.LY_LUCES and k._luces.size() == 3, j.interfaz._meta.text)
	var fuga := 0
	for a in Claraluz.LUCES:
		p.position = j._suelo(a[0] + Vector2(6, 2))
		await pasos(5)
		var l: Lucero = null
		for x in k._luces:
			if l == null or x.casa == a[0]: l = x
		var n := 0
		while is_instance_valid(l) and l in k._luces and n < 1500:
			var v := Vector2(l.position.x - p.position.x, l.position.z - p.position.z)
			j.mandos.tactil = v.normalized().rotated(j.camara.giro)
			await pasos(1)
			n += 1
			if is_instance_valid(l): fuga = maxi(fuga, l._van)
		j.mandos.tactil = Vector2.ZERO
		ver("atrapa la %s" % a[2], not is_instance_valid(l) or not l in k._luces, "en %.1f s, %d saltos" % [n / 60.0, fuga])
	await pasos(20)
	await leer()
	ver("a la orilla", j.mision.paso == Mision.Paso.LY_CEBO and j._meta().nombre == "La orilla", j.interfaz._meta.text)
	p.position = j._suelo(Vector2(-3, 17))
	await anda([Vector2(-11, 21.5), Vector2(-18, 25.6), Vector2(-25, 28), Vector2(-37, 26.6)])
	ver("la senda de los juncos se anda", p.position.distance_to(j._meta().position) < 4.0, str(p.position))
	await habla(j._meta(), 1.5)
	await pasos(10)
	if j.interfaz.hablando(): await leer()
	ver("salen las ranas", j.mision.paso == Mision.Paso.LY_PELEA and j.cuadrilla.size() == 2, j.interfaz._meta.text)
	await combate(Mision.Paso.LY_ADIOS, "prólogo")
	await leer()
	await habla(j.vecino("Violante"))
	ver("sale hacia el cruce", j.mision.paso == Mision.Paso.LY_SALIDA and j.cronica.abierta(j.cronica.puertas[0][0]), j.interfaz._meta.text)
	await viaja()
	ver("y llega como los demás", j.mapa == "cruce" and j.mision.paso == Mision.Paso.LLEGADA and j.lobos.size() == 2, str(p.position))
