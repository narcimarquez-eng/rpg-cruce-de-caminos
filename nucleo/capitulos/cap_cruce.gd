class_name CapCruce
extends Capitulo
## Capítulo I: lo que el cruce añade al encargo del herrero y a los trabajos del gremio. Textos en Cruce; lo de siempre, en Mision y Gremios.

const ORDEN := [Mision.Paso.REBANO, Mision.Paso.CAZA, Mision.Paso.TRABAJO_1, Mision.Paso.TOTEMS, Mision.Paso.GUARDIA]
const RITMOS := [[1, 1.25], [1, -1.6], [2, 1.05]]         ## llamas de cada tótem, y lo que corren
var _ovejas: Array[Oveja] = []
var _lobos := false
var _troncos: Troncos
var _cuerda: Punto
var _carreta: Carreta
var _marques: Punto
var _totems: Array = []                ## [Totem, Punto]
var _aldric: Aldeano
var _relevo: Relevo
var _visto := false
var _aspas: Node3D

func _init() -> void:
	numero = 1
	titulo = "El cruce de caminos"
	mapa = "cruce"
	datos = (Cruce as Script).get_script_constant_map()
	viaje = -1
	vuelta = -1
	pro_desde = -1
	pro_sale = -1
	orden = ORDEN

func casilda() -> Aldeano:
	return j.vecino("Casilda")

func blas() -> Aldeano:
	return j.vecino("Fabián")

func entrar() -> void:
	for i in 5:
		var o := Oveja.new(j.jugador, j.terreno, Vector2(46.8 + 1.7 * (i % 3) + 0.6 * (i / 3), 4.0 + 3.0 * (i / 3)), i == 2)
		_ovejas.append(o)
		j.add_child(o)
		o.guardar()
	for o in _ovejas:
		o.rebano = _ovejas
	_troncos = Troncos.new(j.terreno, j.jugador)
	j.add_child(_troncos)
	_troncos.para.connect(func(si: bool):
		j.interfaz.aviso(Cruce.ACIERTO if si else Cruce.FALLO, 2.0))
	_troncos.lista.connect(func():
		if paso() == Mision.Paso.CAZA:
			_cuerda.activo = true
			j.interfaz.aviso(Cruce.LISTA, 2.0))
	c.punto("Mapa en la mesa", Vector2(-31.6, -83.6))
	c.punto("Aviso", Vector2(84.0, -38.4), deg_to_rad(-35), "aviso")
	if Mision.tras_drogath(paso()) and paso() not in [Mision.Paso.VUELVE, Mision.Paso.HECHA]:
		_traer_carreta()
	var g: Node3D = Troncos._pieza("garita")
	g.position = j._suelo(Vector2(PlanoCruce.GARITA.x, PlanoCruce.GARITA.y))
	g.rotation.y = deg_to_rad(PlanoCruce.GARITA.z)
	j.add_child(g)
	for lado in [-1.0, 1.0]:
		_tope(g, Vector3(0.86 * lado, 1.2, 0), Vector3(0.2, 2.4, 1.6))
	_tope(g, Vector3(0, 1.2, -0.75), Vector3(1.7, 2.4, 0.2))
	_molino()

func _tope(n: Node3D, donde: Vector3, mide: Vector3) -> void:
	var f := CollisionShape3D.new()
	f.shape = BoxShape3D.new()
	f.shape.size = mide
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_ESTORBO
	s.position = donde
	s.add_child(f)
	n.add_child(s)

func _molino() -> void:
	var m := PlanoCruce.MOLINO
	var eje := Basis(Vector3.UP, deg_to_rad(m.z))
	_aspas = Troncos._pieza("molino_aspas")
	_aspas.position = Vector3(m.x, j.terreno.altura(m.x, m.y) + 6.94, m.y) + eje * Vector3(0, 0, 3.2)
	_aspas.basis = eje
	_aspas.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	j.add_child(_aspas)
	var t := _aspas.create_tween().set_loops()
	t.tween_method(func(a: float): _aspas.basis = eje * Basis(Vector3.BACK, a), 0.0, TAU, 14.0)

func montar(p: int) -> void:
	match p:
		Mision.Paso.REBANO:
			pass
		Mision.Paso.CAZA:
			if _cuerda == null:
				_cuerda = c.punto("Cuerda", PlanoCruce.CUERDA)
		Mision.Paso.TRABAJO_1:
			_traer_carreta()
		Mision.Paso.TOTEMS:
			_poner_totems()
		Mision.Paso.GUARDIA:
			_poner_aldric()

# --- El rebaño y los troncos ---

func _espantar() -> void:
	for i in 5:
		var o := _ovejas[i]
		o.dentro = false
		o._umbral = false
		o._poner(PlanoCruce.OVEJAS[i])
		o.entra.connect(_entro.bind(o))
	_contar_ovejas()

func _fuera() -> int:
	return _ovejas.filter(func(o): return not o.dentro).size()

func _contar_ovejas() -> void:
	j.interfaz.objetivo("Lleva las ovejas al redil: %d de 5" % (5 - _fuera()))

func _entro(o: Oveja) -> void:
	j.sonido.en("balido", o.position, 0.0, 1.0)
	_contar_ovejas()
	j.interfaz.aviso("Ovejas: %d de 5" % (5 - _fuera()), 1.4)
	if _fuera() == 2 and not _lobos:
		_lobos = true
		j.interfaz.aviso(Cruce.LOBOS, 1.8)
		j._reunir({"donde": Vector2(70, 33), "quien": [["lobo", 0.0, 0.0, 0.8], ["lobo", 2.6, 1.0, 0.8]]}, 1.0, func(_t): _todas())
		for e in j.cuadrilla:
			e._alzarse.call_deferred()
	_todas()

func _todas() -> void:
	if _fuera() == 0 and _sin_enemigos():
		j.interfaz.objetivo("Habla con Casilda")
		j.sonido.aviso("logro", -4.0)
		c.senalar()

func _sin_enemigos() -> bool:
	return j.cuadrilla.all(func(e): return not is_instance_valid(e) or not e.vivo())

func _suelto() -> bool:
	return _ovejas.any(func(o): return o.entra.get_connections().size() > 0)

func tiempo(_d: float) -> void:
	if paso() == Mision.Paso.GUARDIA and not _visto and j.jugador.position.distance_to(_aldric.position) < 22.0 and _relevo == null:
		_visto = true
		j.rodar(Cruce.RELEVO)

func _con_casilda() -> Array:
	if paso() == Mision.Paso.REBANO:
		if not _suelto():
			return [Cruce.PIDE_OVEJAS, _espantar]
		if _fuera() > 0 or not _sin_enemigos():
			return [Cruce.FALTAN, func(): pass]
		return [Cruce.CUENTA_TRONCOS, func():
			j.partida.oficio.ganar(20)
			j.mision.a_por_drogath()
			if paso() == Mision.Paso.CAZA:
				j.rodar(Cruce.CAMPAMENTO)]
	return [Cruce.CHARLA["Casilda"][int(Mision.tras_drogath(paso()))], func(): pass]

# --- La carreta ---

func _traer_carreta() -> void:
	if _carreta:
		return
	_carreta = Carreta.new(PlanoCruce.CARRETA, j.terreno, j.jugador)
	j.add_child(_carreta)
	var b := Aldeano.new("blas", "Fabián")
	j._vecino(b, PlanoCruce.CARRETA[0], 0.0)
	_carreta.blas = b
	_carreta._poner()
	_marques = c.punto("Marqués", PlanoCruce.CARRETA[0])
	_marques.activo = false
	c.senalar()
	if paso() != Mision.Paso.TRABAJO_1:
		_carreta.aparcar()
		return
	_carreta.sola.connect(func(): j.interfaz.aviso(Cruce.LEJOS, 1.8))
	_carreta.pace.connect(func(n: int):
		_marques.position = _carreta.morro()
		_marques.activo = true
		_marques.set_meta("cual", n)
		j.interfaz.objetivo(Cruce.PACE[n])
		j.sonido.en("rebuzno", _carreta.morro(), -2.0, 1.0))
	_carreta.emboscada.connect(_emboscar)
	_carreta.llega.connect(func():
		j._contar("Fabián", Cruce.BLAS_LLEGA, func(): j._acabado(Gremios.TRABAJOS[0])))

func _emboscar(n: int) -> void:
	j.interfaz.aviso(Cruce.EMBOSCADA[n], 1.8)
	var d := _carreta._sitio(_carreta.hecho + 9.0)
	j._reunir({"donde": d, "quien": [["saqueador", 1.5, 0.0]] if n == 0 else [["saqueador", -1.8, 0.0], ["saqueador", 1.8, -0.8]]}, 1.0, func(_t):
		_carreta.peleando = false
		j.interfaz.objetivo("Acompaña la carreta hasta la aldea"))
	for e in j.cuadrilla:
		e._alzarse.call_deferred()

func _con_blas() -> Array:
	if paso() == Mision.Paso.TRABAJO_1:
		if _carreta.anda:
			return [["Tranquilo, Marqués, tranquilo. … Se lo digo a él, pero es por mí."], func(): pass]
		return [Cruce.BLAS_PIDE, func():
			_carreta.anda = true
			j.interfaz.objetivo("Acompaña la carreta hasta la aldea")]
	var a := c.destino()
	if a != "cruce":
		a = Mapas.TODOS[a].get("por", a)
		for p in c.puertas:
			if p[0]["a"] == a and c.abierta(p[0]):
				return [[Cruce.BLAS_LLEVA % Mapas.TODOS[a]["nombre"]], func(): c._viajar(p[0])]
	return [Cruce.CHARLA["Fabián"][int(salvado())], func(): pass]

# --- Los tótems ---

func _poner_totems() -> void:
	if _totems:
		return
	for i in 3:
		var t := Totem.new(j.jugador, j.terreno, RITMOS[i][0], RITMOS[i][1])
		t.position = j._suelo(PlanoCruce.TOTEMS[i])
		t.suena = func(que: String, db: float): j.sonido.en(que, t.position + Vector3.UP, db, 1.0)
		t.quema.connect(func(): j.sonido.en("poder", j.jugador.position, -6.0, 1.3))
		j.add_child(t)
		_totems.append([t, c.punto("Tótem", PlanoCruce.TOTEMS[i])])

func _arrancar(n: Punto) -> void:
	for q in _totems:
		if q[1] == n:
			n.activo = false
			q[0].arrancar()
			j.particulas.fulgor(n.position + Vector3.UP * 1.5, Color(0.6, 0.3, 1.0), true)
			j.particulas.polvo(n.position, 1.8)
			j.sonido.en("golpe", n.position, 0.0, 0.5)
			j.camara.sacudir(0.12)
	var van := _totems.filter(func(q): return not q[1].activo).size()
	j.interfaz.aviso(Cruce.TOTEM % van, 1.6)
	if van == 3:
		await j.get_tree().create_timer(1.8).timeout
		j.interfaz.aviso(Cruce.SIN_TOTEMS, 2.4)
		j.mision.poner(Mision.Paso.TRABAJO_2)
		j._al_trabajo()
	else:
		c.senalar()

# --- La guardia de Aldric ---

func _poner_aldric() -> void:
	if _aldric:
		return
	_aldric = Aldeano.new("aldric", "Aldric", {"idle": "Guardia", "talk": "Habla", "arms_crossed": "Vigila", "rato": 5.7}, 1.22)
	j._vecino(_aldric, PlanoCruce.ALDRIC, 1.4)
	c.senalar()

func _con_aldric() -> Array:
	if _relevo:
		return [["«Mira al camino, no a mí.»"], func(): pass]
	return [Cruce.OTRA_VEZ if _aldric.has_meta("otra") else Cruce.ALDRIC, _de_guardia]

func _de_guardia() -> void:
	_relevo = Relevo.new()
	_relevo.terreno = j.terreno
	_relevo.crear = func(donde: Vector2) -> Enemigo:
		var e := j._enemigo("lobo", donde, 0.0, 0.29)
		j.efectos.enemigo(e)
		return e
	j.add_child(_relevo)
	j.sonido.combate(true)
	j.interfaz.objetivo("Que no pasen los lobos. " + Cruce.QUEDAN % _relevo.total())
	_relevo.cambia.connect(func(n: int): j.interfaz.objetivo("Que no pasen los lobos. " + Cruce.QUEDAN % n))
	_relevo.pasa.connect(func(n: int):
		j.interfaz.aviso(Cruce.PASA % n, 1.5)
		j.sonido.aviso("caida", -10.0))
	_relevo.acaba.connect(_fin_de_guardia)

func _fin_de_guardia(bien: bool) -> void:
	_relevo.queue_free()
	_relevo = null
	j.sonido.combate(false)
	_aldric.set_meta("otra", true)
	await j.get_tree().create_timer(1.2).timeout
	if not j.jugador.vida.viva():
		bien = false
	if not bien:
		j.interfaz.objetivo("Vuelve a hablar con Aldric")
		j.interfaz.aviso("Han pasado demasiados", 2.0)
		return
	j._contar("Aldric", Cruce.BUENA_GUARDIA, func():
		var miraba := _aldric.rotation.y
		j.vecinos.erase(_aldric)
		_aldric.queue_free()
		_aldric = null
		j.mision.poner(Mision.Paso.TRABAJO_3)
		var t: Dictionary = Gremios.TRABAJOS[2].duplicate()
		t["donde"] = PlanoCruce.ALDRIC
		j._reunir(t)
		j.cuadrilla[0].modelo.rotation.y = miraba      # es el mismo, en el mismo sitio: no se nota el cambio
		j.cuadrilla[0]._alzarse.call_deferred())

# --- Hablar, mirar y adónde ir ---

func charla(v: Node3D) -> Array:
	match v.nombre:
		"Casilda":
			return _con_casilda()
		"Fabián":
			return _con_blas()
		"Aldric":
			return _con_aldric()
	return []

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Cuerda":
			return [[], func():
				if _troncos.atados:
					n.activo = false
					j.sonido.en("troncos", _pila(), 4.0, 1.0)
					j.camara.sacudir(0.10)
					_troncos.soltar()]
		"Marqués":
			return [[Cruce.ARRE[n.get_meta("cual")]], func():
				n.activo = false
				_carreta.arre()
				j.interfaz.objetivo("Acompaña la carreta hasta la aldea")]
		"Tótem":
			return [[], _arrancar.bind(n)]
		"Mapa en la mesa":
			return [Cruce.MAPA.get(j.partida.heroe, Cruce.MAPA[""]), func(): pass]
		"Aviso":
			return [Cruce.CORTADO, func(): pass]
	return []

func _pila() -> Vector3:
	return j._suelo(PlanoCruce.TRONCOS)

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.REBANO:
			if not _suelto() or _fuera() == 0:
				return casilda()
			var mejor: Oveja = null
			for o in _ovejas:
				if not o._umbral and (mejor == null or o.position.distance_to(j.jugador.position) < mejor.position.distance_to(j.jugador.position)):
					mejor = o
			return mejor if mejor else casilda()
		Mision.Paso.TRABAJO_1:
			return _marques if _marques and _marques.activo else blas()
		Mision.Paso.TOTEMS:
			var mejor: Node3D = null
			for q in _totems:
				if q[1].activo and (mejor == null or q[1].position.distance_to(j.jugador.position) < mejor.position.distance_to(j.jugador.position)):
					mejor = q[1]
			return mejor
		Mision.Paso.GUARDIA:
			return _aldric if _relevo == null else null
	return null
