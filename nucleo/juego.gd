class_name Juego
extends Node3D
## Arranque: une mundo, jugador, cámara, mandos, encargo e interfaz, y lleva la portada y la pausa.

const SALIDA := Vector2(3, 10)               ## llega por el camino del sur
const PUESTO_MAESTRO := Vector2(30.6, -33.4)         ## junto al pozo
const PUESTO_ORCO := Vector2(-35.0, -75.5)

static var directo := false                  ## pruebas y «Volver a empezar»: sin portada
static var partida: Partida                  ## la que se está jugando

static var viene_de := ""                    ## de qué mapa se llega, al viajar

var mapa := "cruce"
var mundo: Node3D
var terreno: Terreno
@onready var jugador: Jugador = $Jugador
var mandos := Mandos.new()
var camara := CamaraTercera.new()
var tactil := MandosTactiles.new()
var interfaz := Interfaz.new()
var velo := Velo.new()
var menu := Menu.new()
var ajustes := Ajustes.new()
var sonido := Sonido.new()
var particulas := Particulas.new()
var efectos := Efectos.new()
var calidad := Calidad.new()
var portada := CamaraPortada.new()
var cine := Cine.new()
var jugando := false
var _empezada := false
var mision := Mision.new()
var cronica := Cronica.new()
var vecinos: Array[Aldeano] = []
var herrero: Aldeano
var tabernero: Aldeano
var maestro: Aldeano          ## el de su gremio; llega cuando el herrero le da la armadura
var orco: Enemigo
var cuadrilla: Array[Enemigo] = []       ## los del trabajo en marcha
var hoja := HojaOficio.new()
var _previos: Array = []       ## modelos ya leídos, para que no haya tirón cuando aparezcan
var lobos: Array[Enemigo] = []
var esquirla: Esquirla
var eleccion: Eleccion
var _rivales: Array[Enemigo] = []
var _tras_charla := Callable()
var _tras_pelea := Callable()  ## qué pasa cuando cae el último de la cuadrilla
var _con: Node3D               ## con quién se está hablando

func _ready() -> void:
	if directo and partida == null:
		partida = Partida.nueva("darian", Mision.Paso.INICIO, false)
	mapa = partida.mapa if directo else "cruce"
	mundo = load(Mapas.TODOS[mapa]["escena"]).instantiate()
	add_child(mundo)
	move_child(mundo, 0)
	terreno = mundo.get_node("Terreno")
	jugador.vestir(partida.heroe if directo else "darian", partida.grado if directo else "")
	jugador.position = _suelo(SALIDA)
	jugador.reset_physics_interpolation()
	add_child(mandos)
	add_child(camara)
	jugador.conectar(mandos, camara)
	camara.seguir(jugador, mandos)
	calidad.pasto = mundo.get_node("Pasto")
	calidad.pasto.pisa = jugador
	for n in [mision, cronica, ajustes, sonido, particulas, efectos, cine]:
		add_child(n)
	_interfaz()
	_poblar()
	_combate()
	_menu()
	_oficio()
	efectos.unir(self)
	cronica.unir(self)
	get_window().size_changed.connect(_escalar)
	_escalar()
	mandos.bloqueado = true
	interfaz.visible = false
	add_child(velo)
	velo.listo.connect(_listo)
	# Lo que aún no está en escena pasa también por delante de la cámara, para dejarlo compilado
	var muestra: Node3D = load("res://assets/modelos/entidades/%s.glb" % Mapas.TODOS[mapa]["muestra"]).instantiate()
	add_child(muestra)
	velo.listo.connect(muestra.queue_free)
	var gente: Array = [jugador.modelo, muestra]
	if orco:
		gente.append(orco.modelo)
	velo.preparar(terreno, Mapas.TODOS[mapa]["paradas"], gente, func(p: Vector3):
		muestra.position = p
		for q in Proyectil.CLASES:
			var t := Proyectil.new(q, Color.WHITE, Vector3.DOWN)
			t.position = p + Vector3.UP
			add_child(t)
			velo.listo.connect(t.queue_free)
		var e := Esquirla.new(Color.WHITE, self)
		e.position = p
		add_child(e)
		velo.listo.connect(e.queue_free)
		for z in Arte.FORMAS:
			var a := Arte.new({"zona": z, "radio": 2.0, "impactos": 1, "durante": 0.1, "colores": [Color.WHITE]}, Color.WHITE)
			a.position = p
			add_child(a)
			velo.listo.connect(a.queue_free)
		particulas.polvo(p)
		particulas.chispas(p, Vector3.UP, true)
		particulas.hojas(p, 1.0))

func _listo() -> void:
	add_child(calidad)
	ajustes.cambia.connect(_ajustar)
	_ajustar()
	if directo:
		directo = false
		_empezar()
		return
	portada.situar(terreno)
	add_child(portada)
	_portada()
	sonido.empezar()

func _portada() -> void:
	eleccion.cerrar()
	jugador.visible = false
	portada.make_current()
	menu.guardada = Partida.leer()
	menu.portada()

func _elegir() -> void:
	menu.cerrar()
	jugador.visible = true
	eleccion.abrir(terreno)

## Coloca al héroe de la partida donde la dejó y echa a andar.
func _empezar() -> void:
	if partida.mapa != mapa:            # se guardó en otro mapa: se vuelve a montar el juego allí
		directo = true
		get_tree().reload_current_scene()
		return
	menu.cerrar()
	eleccion.cerrar()
	portada.queue_free()
	jugador.visible = true
	jugador.oficio = partida.oficio
	jugador.reliquias = partida.reliquias
	jugador.vestir(partida.heroe, partida.grado)
	partida.oficio.cambia.connect(_al_dia)
	partida.oficio.sube.connect(_subir)
	if not Mision.sin_esquirla(partida.paso):
		jugador.aprender()
	var entra := _entrada()
	jugador.position = _suelo(entra)
	jugador._firme = jugador.position
	var al_cruce := (Vector2.ZERO if mapa == "cruce" else Vector2(0, -160) if mapa in ["umbral", "cumbre"] else Vector2(2, -4)) - entra      # en la Escalera, siempre hacia la cima
	jugador.modelo.rotation.y = atan2(al_cruce.x, al_cruce.y)
	camara.giro = atan2(-al_cruce.x, -al_cruce.y)
	jugador.reset_physics_interpolation()
	mision.gremio = jugador.heroe["gremio"]
	_al_dia()
	if mapa != "cruce":
		_leer(Mapas.TODOS[mapa]["lee"])
	elif Mision.tras_drogath(partida.paso):
		_venir()
	mision.capitulo = partida.capitulo
	mision.ronda = ronda()["meta"]
	_empezada = true
	mision.poner(partida.paso)
	cronica.empezar()
	if orco and Mision.tras_drogath(partida.paso):
		orco.queue_free()
	camara.make_current()
	interfaz.visible = true
	sonido.empezar()
	jugando = true
	match partida.paso:
		Mision.Paso.LLEGADA:
			_lobos()
			if not Cine.apagado:
				await rodar(Cruce.LLEGADA)
			_contar("", jugador.heroe["llega"], interfaz.ayuda)
		Mision.Paso.ESQUIRLA:
			_soltar_esquirla(_suelo(jugador.heroe["lobos"]))
			mandos.bloqueado = false
		_ when cronica.llegada():
			viene_de = ""
			await rodar(cronica._ahora().escena(partida.paso))
			_contar("", cronica.llegada(), interfaz.ayuda if Mision.sin_esquirla(partida.paso) else func(): pass)
		_:
			_al_trabajo()
			if mision.paso == Mision.Paso.RONDA:
				_ronda()
			if viene_de == "":
				interfaz.ayuda()
			mandos.bloqueado = false
	viene_de = ""

## Al llegar se entra por el camino de cada héroe; al viajar, por el del otro mapa; si no, por el centro.
func _entrada() -> Vector2:
	if Muestra.donde != Vector2.INF:
		var aqui := Muestra.donde
		Muestra.donde = Vector2.INF
		return aqui
	if mapa == "cruce" and partida.paso <= Mision.Paso.ESQUIRLA:
		return jugador.heroe["camino"]
	if mapa == "umbral" and viene_de == "cruce" and _arriba():
		return Vector2(0, -104)
	for f in Mapas.TODOS[mapa]["puertas"]:
		if f["a"] == viene_de or (viene_de in Mapas.TODOS and f["a"] == Mapas.TODOS[viene_de].get("por", "")):
			return f["llega"]
	return Mapas.TODOS[mapa]["salida"]

## Con el broche de Vharek, la grieta deja en lo alto de la Escalera a quien va a La Cumbre.
func _arriba() -> bool:
	return partida.capitulo == 8 and CapCumbre.arriba(partida.paso) or (partida.paso == Mision.Paso.RONDA and ronda().get("mapa") == "cumbre")

## El trabajo que toca de los que se repiten.
func ronda() -> Dictionary:
	var hay := Gremios.RONDAS.filter(func(r): return partida.capitulo >= r.get("desde", 2))
	return hay[partida.oficio.rondas % hay.size()] if hay else Gremios.RONDAS[0]

func vecino(nombre: String) -> Aldeano:
	for v in vecinos:
		if v.nombre == nombre:
			return v
	return null

func _anotar() -> void:
	partida.paso = mision.paso
	partida.escribir()

func _pausar() -> void:
	if hoja.visible:
		_ver_oficio()
		return
	if cine.rodando:
		cine.saltar()
		return
	if not jugando or interfaz.hablando():
		return
	var si := not get_tree().paused
	get_tree().paused = si
	tactil.soltar()
	interfaz.visible = not si
	if si:
		_al_corriente()
		menu.pausa()
	else:
		ajustes.guardar()
		menu.cerrar()

## En el móvil: el botón Atrás, y pausar si se sale de la app.
func _notification(que: int) -> void:
	if que == NOTIFICATION_APPLICATION_PAUSED:
		if not get_tree().paused:
			_pausar()
	elif que == NOTIFICATION_WM_GO_BACK_REQUEST:
		if eleccion and eleccion.visible:
			eleccion.vuelve.emit()
		elif not menu.visible:
			_pausar()
		elif not menu.atras():
			get_tree().quit()

## Una escena, con los mandos quietos y sin nada más en pantalla.
func rodar(planos: Array) -> void:
	if planos.is_empty() or Cine.apagado:
		await cine.rodar(planos)
		return
	mandos.bloqueado = true
	tactil.soltar()
	interfaz.visible = false
	for l in get_tree().get_nodes_in_group("senas"):
		l.modulate.a = 0.0
		l.outline_modulate.a = 0.0
	await cine.rodar(planos)
	for l in get_tree().get_nodes_in_group("senas"):
		l.modulate.a = 1.0
		l.outline_modulate.a = 1.0
	interfaz.visible = true
	mandos.bloqueado = false

## La introducción, antes de empezar una partida.
func _presentar() -> void:
	menu.cerrar()
	eleccion.cerrar()
	await cine.rodar(Historia.INTRO)
	_empezar()

## Lo que enseña «Mi misión».
func _al_corriente() -> void:
	var k := cronica._ahora()
	menu.mision = {"heroe": partida.heroe, "capitulo": partida.capitulo, "ahora": interfaz._meta.text, "descansa": mision.paso in [Mision.Paso.MAESTRIA, Mision.Paso.RONDA] and partida.capitulo > 1,
		"prologo": k != null and k.en_prologo(mision.paso), "acabada": cronica._acabada(), "recados": cronica.pendientes(),
		"porque": Historia.porque(mision.paso, k.porque(mision.paso) if k else "", partida.capitulo)}

func _ver_mision() -> void:
	if not jugando or interfaz.hablando() or menu.visible or cine.rodando:
		return
	_pausar()
	menu._mision()

func _reiniciar() -> void:
	await menu.fundido(func():
		get_tree().paused = false
		partida = Partida.comienzo(partida.heroe, partida.guarda)
		directo = true
		get_tree().reload_current_scene())

## Un mapa cualquiera, sin pasar por la historia ni tocar lo guardado. Solo lo usan las pruebas.
func _probar(cual: String) -> void:
	await menu.fundido(func():
		get_tree().paused = false
		partida = Muestra.montar(cual)
		viene_de = ""
		directo = true
		get_tree().reload_current_scene())

## La historia ha terminado: el final, y después se puede seguir.
func _terminar(cuenta: Array) -> void:
	await get_tree().create_timer(3.4).timeout
	while interfaz.hablando() or get_tree().paused:
		await get_tree().process_frame
	get_tree().paused = true
	tactil.soltar()
	interfaz.visible = false
	sonido.aviso("logro")
	menu.final(cuenta, partida)

func _salir() -> void:
	Muestra.activa = false
	await menu.fundido(func():
		get_tree().paused = false
		partida = null
		get_tree().reload_current_scene())

func _ajustar() -> void:
	if OS.has_feature("android"):
		Engine.max_fps = 60                      # más solo calienta el móvil y gasta batería
	sonido.volumen(ajustes.leer("musica"), ajustes.leer("efectos"))
	camara.sensibilidad = ajustes.leer("camara")
	calidad.modo = ajustes.leer("calidad")
	interfaz.fps.visible = ajustes.leer("fps") or Muestra.activa

func _menu() -> void:
	menu.ajustes = ajustes
	add_child(menu)
	eleccion = Eleccion.new(jugador)
	add_child(eleccion)
	eleccion.toque.connect(func(): sonido.aviso("toque"))
	eleccion.vuelve.connect(func(): menu.fundido(_portada))
	eleccion.elegido.connect(func(quien: String):
		partida = Partida.comienzo(quien)
		menu.fundido(_presentar))
	menu.jugar.connect(func(): menu.fundido(_elegir))
	menu.seguir.connect(func():
		partida = menu.guardada
		menu.fundido(_empezar))
	menu.salir.connect(_salir)
	menu.intro.connect(func():
		menu.visible = false
		await cine.rodar(Historia.INTRO)
		menu.visible = true)
	interfaz.mision.connect(_ver_mision)
	menu.continuar.connect(_pausar)
	menu.reiniciar.connect(_reiniciar)
	menu.toque.connect(func(): sonido.aviso("toque"))
	mandos.pausar.connect(_pausar)
	interfaz.pausar.connect(_pausar)

func _suelo(p: Vector2) -> Vector3:
	return Vector3(p.x, terreno.piso(p.x, p.y) + 0.05, p.y)

func _poblar() -> void:
	for v in Mapas.TODOS[mapa]["vecinos"]:
		_vecino(Aldeano.new(v[0], v[1], v[4] if v.size() > 4 else {}), v[2], v[3])
	herrero = vecino("Herrero")
	tabernero = vecino("Tabernero")
	mandos.hablar.connect(_hablar)
	interfaz.dialogo_cerrado.connect(_cierra_dialogo)
	if mapa == "cruce":
		_orco()

func _vecino(v: Aldeano, donde: Vector2, rumbo: float) -> void:
	v.objetivo = jugador
	v.position = _suelo(donde)
	v.rotation.y = rumbo
	add_child(v)
	vecinos.append(v)

func _cercano() -> Node3D:
	var mejor: Node3D = null
	var l := INF
	for v in vecinos + cronica.otros():
		if v.al_alcance() and v.global_position.distance_to(jugador.global_position) < l:
			l = v.global_position.distance_to(jugador.global_position)
			mejor = v
	return mejor

func _orco() -> void:
	orco = _enemigo("orco", PUESTO_ORCO, 0.35)
	efectos.enemigo(orco)
	orco.cae.connect(func():
		interfaz.aviso("Enemigo derrotado", 1.4)
		mision.orco_caido())

func _enemigo(que: String, donde: Vector2, rumbo: float, dureza := 1.0) -> Enemigo:
	var e: Enemigo = Coloso.new(que, dureza) if Bestiario.FICHAS[que].get("clase") == "coloso" else Enemigo.new(que, dureza)
	e.objetivo = jugador
	e.position = _suelo(donde)
	e.modelo.rotation.y = rumbo
	add_child(e)
	e.vida.cambia.connect(func(_a: float, _t: float):
		if e in _rivales:
			interfaz.rival(e))
	e.cae.connect(func():
		partida.oficio.ganar(e.f["exp"])
		jugador.mirlo()
		_anotar())
	e.provocado.connect(func(si: bool): _pelea(e, si))
	return e

## Lleva la cuenta de quién está peleando: de ahí salen la barra de vida y la música.
func _pelea(e: Enemigo, si: bool) -> void:
	_rivales = _rivales.filter(func(r): return is_instance_valid(r) and r != e)
	if si:
		_rivales.append(e)
	interfaz.rival(_rivales.back() if _rivales else null)
	sonido.combate(not _rivales.is_empty())

func _lobos() -> void:
	var c: Vector2 = jugador.heroe["lobos"]
	var lado := c.direction_to(jugador.heroe["camino"]).orthogonal()
	for i in [-1, 1]:
		var l := _enemigo("lobo", c + lado * i * 1.5, atan2(-lado.y, lado.x) + i * 0.5)
		efectos.enemigo(l)
		lobos.append(l)
		l.cae.connect(func():
			if lobos.all(func(q): return not q.vivo()):
				_soltar_esquirla(l.global_position))

func _soltar_esquirla(donde: Vector3) -> void:
	mision.poner(Mision.Paso.ESQUIRLA)
	esquirla = Esquirla.new(jugador.heroe["color"], jugador)
	esquirla.position = _suelo(Vector2(donde.x, donde.z))
	add_child(esquirla)
	esquirla.cogida.connect(func():
		sonido.aviso("esquirla", -4.0)
		particulas.fulgor(jugador.global_position + Vector3.UP * 1.2, jugador.heroe["color"], true)
		_contar("", jugador.heroe["esquirla"], func():
			jugador.aprender()
			mision.poner(Mision.Paso.INICIO)
			interfaz.aviso("Nueva habilidad: " + jugador.habilidades[0]["nombre"], 3.2)
			sonido.aviso("logro")))

func _combate() -> void:
	jugador.vida.cambia.connect(interfaz.vida.poner)
	jugador.caido.connect(func():
		interfaz.aviso("Has caído", 1.8)
		sonido.aviso("caida")
		await get_tree().create_timer(3.2).timeout
		var aqui := cronica.revive()
		jugador.revivir(_suelo(aqui if aqui != Vector2.INF else _entrada())))

func _hablar() -> void:
	_con = _cercano()
	if interfaz.hablando() or _con == null or not jugador.vida.viva():
		return
	_con.hablando = true
	var c := cronica.charla(_con)
	if c.is_empty():
		_contar(_con.nombre, mision.lineas(_con.nombre), _despedida)
	elif c[0].is_empty():              # algo que se toca y ya: sin cuadro de texto
		_con.hablando = false
		c[1].call()
	else:
		_contar("" if _con is Punto and not _con.has_meta("jefe") else _con.nombre, c[0], func():
			_con.hablando = false
			if c[1].is_valid():
				c[1].call())

## Abre el cuadro de texto, para los mandos y al cerrarse sigue con `luego`.
func _contar(quien: String, lineas: Array, luego: Callable) -> void:
	mandos.bloqueado = true
	tactil.soltar()
	tactil.visible = false
	_tras_charla = luego
	interfaz.hablar(quien, lineas)

func _despedida() -> void:
	_con.hablando = false
	if _con == maestro:
		_trato()
		return
	if _con == herrero and mision.conversado():
		_venir()
		cronica.senalar()
		armar("D")

## Se pone la armadura de un grado.
func armar(grado: String) -> void:
	partida.grado = grado
	_anotar()
	jugador.vestir(partida.heroe, grado)
	interfaz.aviso("Armadura de grado %s: %s" % [grado, jugador.heroe[Heroes.CLAVES[grado]]["nombre"]], 3.6)
	_celebrar()

func dar_reliquia(cual: String) -> void:
	if not cual in partida.reliquias:
		partida.reliquias.append(cual)
	interfaz.aviso("Reliquia: " + Reliquias.TODAS[cual]["nombre"], 3.6)
	_celebrar()

func _oficio() -> void:
	add_child(hoja)
	hoja.cerrada.connect(_ver_oficio)
	hoja.toque.connect(func(): sonido.aviso("toque"))
	hoja.mejora.connect(func(d: String):
		if partida.oficio.mejorar(d):
			_anotar())
	interfaz.oficio.connect(_ver_oficio)
	mandos.oficio.connect(_ver_oficio)

## Abre o cierra la hoja del oficio, con el juego en pausa.
func _ver_oficio() -> void:
	if not jugando or interfaz.hablando() or menu.visible:
		return
	var si := not hoja.visible
	get_tree().paused = si
	tactil.soltar()
	interfaz.visible = not si
	if si:
		hoja.abrir(jugador)
	else:
		hoja.cerrar()

func _al_dia() -> void:
	jugador.mejorar()
	interfaz.progreso(partida.oficio)

func _subir(nivel: int) -> void:
	interfaz.aviso("Nivel %d" % nivel, 1.6)
	_celebrar()

func _celebrar() -> void:
	var p := jugador.global_position + Vector3.UP
	particulas.fulgor(p, jugador.heroe["color"], true)
	particulas.polvo(p, 1.2, jugador.heroe["color"].lightened(0.5))
	jugador.vida.curar(jugador.vida.tope)
	sonido.aviso("logro")

## Llega quien le enseñará el oficio, y se leen los modelos de los enemigos que manda buscar.
func _venir() -> void:
	if maestro:
		return
	var m: Dictionary = Gremios.MAESTROS[mision.gremio]
	maestro = Aldeano.new(m["modelo"], m["nombre"], {"idle": "Idle", "talk": "Idle", "arms_crossed": "victory"}, 0.92)
	_vecino(maestro, PUESTO_MAESTRO, 0.9)
	_leer(["saqueador", "chaman", "aldric", "lobo"])

func _leer(modelos: Array) -> void:
	for n in modelos:
		_previos.append(load("res://assets/modelos/entidades/%s.glb" % n))

## Lo que pasa al terminar de hablar con el maestro: entrar en el gremio, ascender o recibir trabajo.
func _trato() -> void:
	match mision.paso:
		Mision.Paso.HECHA, Mision.Paso.VUELTA_1, Mision.Paso.VUELTA_2, Mision.Paso.VUELTA_3:
			if mision.paso != Mision.Paso.HECHA:
				partida.oficio.ganar(Gremios.TRABAJOS[mision.trabajo()]["exp"])
			partida.oficio.ascender()
			var sabia := jugador.habilidades.size()
			jugador.aprender()
			interfaz.aviso("Tu oficio: " + partida.oficio.titulo(), 2.6)
			if jugador.habilidades.size() > sabia:
				interfaz.aviso("Nueva habilidad: " + jugador.habilidades[-1]["nombre"], 2.8)
			_celebrar()
			mision.poner({Mision.Paso.VUELTA_1: Mision.Paso.TOTEMS, Mision.Paso.VUELTA_2: Mision.Paso.GUARDIA}.get(mision.paso, mision.paso + 1))
		Mision.Paso.MAESTRIA:
			mision.ronda = ronda()["meta"]
			mision.poner(Mision.Paso.RONDA)
			_ronda()

## Los enemigos del trabajo en marcha. El primero, la carreta, lo lleva CapCruce.
func _al_trabajo() -> void:
	if mision.paso in [Mision.Paso.TRABAJO_2, Mision.Paso.TRABAJO_3]:
		_reunir(Gremios.TRABAJOS[mision.trabajo()])

func _ronda() -> void:
	var n := partida.oficio.rondas
	if ronda().get("mapa", "cruce") == mapa:
		_reunir(ronda(), 1.4 + 0.1 * mini(n, 12))

## Coloca a los enemigos de un trabajo.
func _reunir(t: Dictionary, dureza := 1.0, luego := _acabado) -> void:
	cuadrilla.clear()
	_tras_pelea = luego.bind(t)
	var c: Vector2 = t["donde"]
	for q in t["quien"]:
		var e := _enemigo(q[0], c + Vector2(q[1], q[2]), atan2(-c.x, -c.y) + randf_range(-0.6, 0.6), dureza * (q[3] if q.size() > 3 else 1.0))
		efectos.enemigo(e)
		cuadrilla.append(e)
		e.cae.connect(_cuenta_bajas)

func _cuenta_bajas() -> void:
	if _tras_pelea.is_valid() and cuadrilla.all(func(o): return not is_instance_valid(o) or not o.vivo()):
		var luego := _tras_pelea
		_tras_pelea = Callable()
		luego.call()

func _acabado(t: Dictionary) -> void:
	if mision.paso == Mision.Paso.RONDA:
		partida.oficio.rondas += 1
		partida.oficio.ganar(t["exp"])
		mision.poner(Mision.Paso.MAESTRIA)
	else:
		mision.poner(mision.paso + 1)
	interfaz.aviso("Trabajo cumplido", 1.8)
	if "cuenta" in t:
		await get_tree().create_timer(1.8).timeout
		if not interfaz.hablando() and mision.paso == Mision.Paso.VUELTA_3:
			_contar("", t["cuenta"], _se_van)
			return
	await get_tree().create_timer(3.0).timeout
	_se_van()

## Los que se han quedado de rodillas se deshacen en niebla.
func _se_van() -> void:
	for e in cuadrilla:
		if is_instance_valid(e) and not e.vivo() and "niebla" in e.f:
			e.irse()

func _cierra_dialogo() -> void:
	tactil.visible = DisplayServer.is_touchscreen_available()
	_tras_charla.call()
	# El toque que cierra el diálogo no debe contar también como ataque
	await get_tree().process_frame
	if not cine.rodando and not interfaz.hablando():
		mandos.bloqueado = false

func _meta() -> Node3D:
	match mision.paso:
		Mision.Paso.LLEGADA:
			for l in lobos:
				if is_instance_valid(l) and l.vivo():
					return l
		Mision.Paso.ESQUIRLA:
			return esquirla if is_instance_valid(esquirla) else null
		Mision.Paso.CAZA:
			return orco if is_instance_valid(orco) else null
		Mision.Paso.INICIO, Mision.Paso.VUELVE:
			return herrero
		Mision.Paso.HECHA, Mision.Paso.VUELTA_1, Mision.Paso.VUELTA_2, Mision.Paso.VUELTA_3:
			return maestro
	if cronica.destino() == mapa:
		for e in cuadrilla:
			if is_instance_valid(e) and e.vivo():
				return e
	return cronica.meta()

func _process(_d: float) -> void:
	interfaz.marca.destino = _meta() if jugando and _rivales.is_empty() else null
	var p := jugador.global_position
	var arboles := 0.0            # el camino no cuenta como bosque: se mira a los lados
	for l: Vector2 in [Vector2(7, 0), Vector2(-7, 0), Vector2(0, 7), Vector2(0, -7)]:
		arboles = maxf(arboles, terreno.zona(p.x + l.x, p.z + l.y).b)
	particulas.hojas(p, arboles if jugando and mapa == "cruce" else 0.0)
	if mapa == "valle":                 # aquí lo que suena es la cascada, y solo cuando cae
		var q: ValleQuieto = mundo.get_node("Quieto")
		sonido.olas(1.0 - smoothstep(6.0, 55.0, Vector2(p.x, p.z).distance_to(PlanoValle.SALTO)) if q.corre else 0.0)
	else:
		sonido.olas(0.5 * (1.0 - smoothstep(0.3, 2.6, p.y)) if mapa == "claraluz" else 1.0 - clampf((18.0 - p.z) / 55.0, 0.0, 1.0) if Terreno.mar > -INF and not mapa in ["umbral", "cumbre"] else 0.0)
	var cerca := _cercano()
	tactil.hay_quien = cerca != null and jugador.vida.viva()
	tactil.toca = cerca is Punto and cerca.nombre in ["Campana", "Espejo", "Piedra", "Compuerta", "Losa", "Arca", "Rueda", "Mapa", "Hoguera", "Montón de sal", "Prisma", "Prisión", "Pesa", "Brasero", "Almenara", "Hoja", "Cesta", "Tina", "Caña", "Barca", "Vidrio", "Reloj", "Algo en el aire", "Torno", "Huella", "Hogaza", "Pincel", "Caracola", "Nido pequeño", "Cuerda", "Tótem", "Marqués", "Mapa en la mesa"] or cerca is Sonambulo

## En vertical o pantalla dividida, botones y letra conservan el tamaño del dedo.
func _escalar() -> void:
	var v := Vector2(get_window().size)
	var base := minf(v.x / 1280.0, v.y / 800.0)
	get_window().content_scale_factor = clampf(minf(v.x, v.y) / 800.0 / base, 1.0, 1.7)

func _interfaz() -> void:
	tactil.mandos = mandos
	tactil.jugador = jugador
	interfaz.add_child(tactil)
	add_child(interfaz)
	interfaz.marca.desde = jugador
	interfaz.frase.connect(func(): sonido.aviso("hablar", -12.0))
	mision.objetivo.connect(func(t: String):
		interfaz.objetivo(t)
		if _empezada:
			_anotar()
			if jugando:
				cronica.montar())
