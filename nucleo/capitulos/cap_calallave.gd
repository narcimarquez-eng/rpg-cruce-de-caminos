class_name CapCalallave
extends Capitulo
## Capítulo II: las tres llaves de la Caja Honda, y de dónde viene Zuri. Textos en Calallave.

const VIEJOS := {Mision.Paso.AVISOS: Mision.Paso.HUELLAS, Mision.Paso.PRO_AVISOS: Mision.Paso.PRO_PAGA, Mision.Paso.PRO_PELEA: Mision.Paso.PRO_TORRE}      ## de las partidas de antes
var _cobra: Aldeano
var _vigias: Array[Vigia] = []
var _mapas: Array[Punto] = []
var _senda: Node3D             ## adónde apunta la flecha en las salinas
var _pisada := 0
var _oleada := 0
var _vista_varn := false
var _caja: Punto

func _init() -> void:
	titulo = "Las tres llaves"
	mapa = "calallave"
	datos = (Calallave as Script).get_script_constant_map()
	viaje = Mision.Paso.VIAJE
	vuelta = Mision.Paso.REGRESO
	arreglado = Mision.Paso.VOZ
	pro_desde = Mision.Paso.PRO_MADRE
	pro_sale = Mision.Paso.PRO_SALIDA
	orden = [Mision.Paso.VIAJE, Mision.Paso.MARINA, Mision.Paso.AVISOS, Mision.Paso.HUELLAS, Mision.Paso.COBRADORAS, Mision.Paso.ALIADO, Mision.Paso.TALLER, Mision.Paso.AHOGADOS,
		Mision.Paso.FIADOR, Mision.Paso.PRENDAS, Mision.Paso.VOZ, Mision.Paso.REGRESO]
	pro_orden = [Mision.Paso.PRO_MADRE, Mision.Paso.PRO_AVISOS, Mision.Paso.PRO_PAGA, Mision.Paso.PRO_PECIO, Mision.Paso.PRO_PELEA, Mision.Paso.PRO_TORRE, Mision.Paso.PRO_MAPAS,
		Mision.Paso.PRO_ADIOS, Mision.Paso.PRO_SALIDA]

func siguiente(p: int) -> int:
	var n := super(p)
	return VIEJOS.get(n, n)

func _costa() -> Costa:
	return j.mundo.get_node("Costa")

func _afueras() -> Afueras:
	return j.mundo.get_node("Afueras")

func entrar() -> void:
	_costa().encender(salvado())
	letreros(Calallave.AVISOS, "Aviso", "aviso")
	if not salvado() and paso() != Mision.Paso.PRENDAS:       # la Caja Honda se ve desde el principio, cerrada
		_caja = c.punto("Caja Honda", Calallave.ARCA, 2.2, "arca")
		_caja.activo = false
	if salvado() or (paso() in orden and not antes_de(Mision.Paso.AHOGADOS)):
		_afueras().abrir_taller(true)

func llegada(p: int) -> Array:
	match p:
		Mision.Paso.PRO_MADRE: return Calallave.PRO_LLEGA
		Mision.Paso.MARINA: return hero()["llega"]
	return []

# --- Las escenas ---

func _p(x: float, alto: float, z: float) -> Vector3:
	return Vector3(x, maxf(j.terreno.altura(x, z), 0.0) + alto, z)

func escena(p: int) -> Array:
	match p:
		Mision.Paso.PRO_MADRE:
			return [{"de": [_p(24, 12, 48), _p(0, 4, -14)], "a": [_p(16, 8, 40), _p(0, 4, -14)], "titulo": "Calallave", "texto": "Un pueblo de la costa donde se hacen las llaves de todo el reino."},
				{"de": [_p(-30, 4, 30), _p(-48, 1.5, 17)], "a": [_p(-36, 3, 28), _p(-50, 1, 17)], "texto": "En la cala vive Varn, un prestamista. Cuando alguien no puede pagarle, le quita algo suyo: la risa, un recuerdo, la voz."},
				{"de": [_p(-2.6, 1.9, -11.2), _p(-7.4, 1.4, -13.6)], "a": [_p(-3.8, 1.8, -11.9), _p(-7.4, 1.5, -13.6)], "texto": "A Marina, la cerrajera, le quitó la voz. Su hija, Zuri, lleva un año buscando el dinero para recuperarla."}]
		Mision.Paso.MARINA:
			return [{"de": [_p(-6, 14, -112), _p(4, 0, -60)], "a": [_p(-1, 9, -98), _p(4, 0, -40)], "titulo": "Capítulo II: Las tres llaves", "texto": "En Calallave, un prestamista le quita a la gente la voz, la risa y los recuerdos."},
				{"de": [Vector3(70, 11, 33), _p(47, 9, 21)], "a": [Vector3(70, 12, 14), _p(47, 9.5, 21)], "texto": "El faro está apagado desde que Varn se quedó con su luz."},
				{"de": [_p(-34, 4, 29), _p(-50, 1, 17)], "a": [_p(-40, 2.6, 25), _p(-50.5, 1, 17)], "texto": "Lo guarda todo en la Caja Honda, en la cala. Tu misión: abrirla y devolverle a cada uno lo suyo."}]
		Mision.Paso.FIADOR:
			return [{"de": [_p(-38, 3.5, 25), _p(-45, 1.6, 20.5)], "a": [_p(-41.5, 1.4, 23.6), _p(-45, 2.1, 20.5)], "titulo": "Varn, el prestamista", "texto": "Se ha quedado con medio pueblo, y dice que todo es legal.", "dura": 5.0}]
		Mision.Paso.PRENDAS:
			return [{"de": [_p(-46, 1.8, 20), _p(-50.5, 0.9, 17)], "a": [_p(-45, 4, 21), _p(-50.5, 5, 17)], "texto": "La Caja Honda se abre, y todo lo que Varn se quedó sale volando."},
				{"de": [Vector3(70, 11, 33), _p(47, 9, 21)], "a": [Vector3(70, 12, 14), _p(47, 9.5, 21)], "texto": "La luz vuelve al faro.", "hace": _costa().encender.bind(true)},
				{"de": [_p(-3.0, 1.9, -11.5), _p(-7.4, 1.4, -13.6)], "a": [_p(-4.4, 1.8, -12.3), _p(-7.4, 1.5, -13.6)], "texto": "Rocío se ríe por primera vez en un año. Ginés grita el nombre de su barca. Y Marina… Marina habla."}]
	return []

# --- Lo que pide cada paso ---

func montar(p: int) -> void:
	if p != Mision.Paso.PRO_PAGA and _cobra:
		j.vecinos.erase(_cobra)
		c._senas.erase(_cobra)
		_cobra.marcharse(Calallave.AL_MAR, j.terreno, "Run", 4.2)      # con las monedas, al mar
		_cobra = null
	match p:
		Mision.Paso.VIAJE, Mision.Paso.AVISOS, Mision.Paso.PRO_AVISOS, Mision.Paso.PRO_PELEA:
			c.seguir()
		Mision.Paso.PRO_PAGA:
			_cobra = Aldeano.new("cobradora", "Cobradora", {"idle": "Sentada", "talk": "Cuenta", "arms_crossed": "Vigila", "rato": 4.2}, Afueras.CUERPO)
			Enemigo.vetas(_cobra, Bestiario.FICHAS["cobradora"]["vetas"])
			j._vecino(_cobra, Calallave.COBRADORA, -2.4)
			c.senalar()
		Mision.Paso.PRO_PECIO:
			c.punto("Cuaderno", Calallave.CUADERNO, 0.4, "libro")
			for r in Calallave.RONDAS:
				var v := Vigia.new(r, j.jugador, j.terreno)
				j.add_child(v)
				_vigias.append(v)
				v.visto.connect(_descubierto)
		Mision.Paso.PRO_TORRE:
			pelea(p)
		Mision.Paso.PRO_MAPAS:
			for m in Calallave.MAPAS_ORCOS:
				var n := c.punto("Mapa", m[0], m[1], "mesa_mapa")
				n.set_meta("texto", m[2])
				_mapas.append(n)
		Mision.Paso.HUELLAS:
			_senda = Node3D.new()
			j.add_child(_senda)
			_pisada = 0
			_senda.position = j._suelo(Calallave.HUELLAS[0])
			_afueras().pisadas(Calallave.HUELLAS[0], Calallave.HUELLAS[1])
			c.punto("Montón de sal", Calallave.MONTON, 0.0, "monton_sal")
		Mision.Paso.COBRADORAS:
			pelea(p)
			for e in j.cuadrilla:
				e._alzarse.call_deferred()
		Mision.Paso.ALIADO:
			c.esperar("aelis" if j.partida.heroe == "zuri" else "zuri", Calallave.PUESTO_ALIADO, 1.0)
		Mision.Paso.TALLER:
			for i in 3:
				var q := _afueras().taller(Vector3([-2.55, 0.0, 2.55][i], 0, 1.3))
				c.punto("Rueda", Vector2(q.x, q.z)).set_meta("rueda", i)
			var q := _afueras().taller(Vector3(0, 0, 4.4))
			c.punto("Inscripción", Vector2(q.x, q.z), deg_to_rad(PlanoCalallave.TALLER.z), "aviso")
		Mision.Paso.AHOGADOS:
			c.punto("Hoguera", PlanoCalallave.HOGUERA)
		Mision.Paso.FIADOR:
			jefe(p, "Varn, el Fiador")
			refuerza("«¡Venid a cobrar!»")
		Mision.Paso.PRENDAS:
			if _caja:
				c.puntos.erase(_caja)
				_caja.queue_free()
			c.punto("El arca", Calallave.ARCA, 2.2, "arca")

func tiempo(_d: float) -> void:
	var aqui := Vector2(j.jugador.position.x, j.jugador.position.z)
	match paso():
		Mision.Paso.HUELLAS:                # las pisadas se van viendo según se siguen
			var h := Calallave.HUELLAS
			if _pisada < h.size() - 1 and aqui.distance_to(h[_pisada]) < (6.0 if _pisada == 0 else 4.0):
				_pisada += 1
				if _pisada > 1:
					_afueras().pisadas(h[_pisada - 1], h[_pisada])
				_senda.position = j._suelo(h[_pisada])
		Mision.Paso.FIADOR:
			if not Cine.apagado and not _vista_varn and c.jefe and c.jefe.estado == Enemigo.Estado.GUARDIA and aqui.distance_to(Vector2(-45, 20.5)) < 15.0:
				_vista_varn = true
				await j.rodar(escena(Mision.Paso.FIADOR))
				if c.jefe.estado == Enemigo.Estado.GUARDIA:
					c.puntos.back().activo = false
					j._contar("Varn", hero()["varn"], responde)

func _descubierto() -> void:
	if paso() != Mision.Paso.PRO_PECIO or c._viajando or j.interfaz.hablando():
		return
	j.sonido.aviso("caida")
	j.mandos.bloqueado = true
	await j.menu.fundido_corto(func():
		j.jugador.position = j._suelo(Calallave.DESCUBIERTA)
		j.jugador.velocity = Vector3.ZERO
		j.jugador.reset_physics_interpolation())
	j.mandos.bloqueado = false
	j.interfaz.aviso(Calallave.PRO_VISTA, 2.6)

# --- Hablar y tocar ---

func charla(v: Node3D) -> Array:
	var suyo := j.partida.heroe == "zuri"
	if v == _cobra and v:
		return [Calallave.PRO_PAGA, func():
			j.interfaz.aviso(Calallave.PRO_AYUDA, 5.0)
			c.seguir()]
	if v.nombre == "Marina":
		match paso():
			Mision.Paso.PRO_MADRE:
				return [Calallave.PRO_MADRE, c.seguir]
			Mision.Paso.PRO_ADIOS:
				return [Calallave.PRO_ADIOS, c.seguir]
			Mision.Paso.MARINA:
				return [(hero()["marina"] + Calallave.PIZARRA.slice(1) if suyo else Calallave.PIZARRA + hero()["marina"]) + Calallave.PIZARRA_LLAVES + (Calallave.PIZARRA_ZURI if suyo else Calallave.PIZARRA_AJENA), c.seguir]
			Mision.Paso.VOZ:
				return [Calallave.VOZ + (Calallave.VOZ_ZURI if suyo else Calallave.VOZ_AJENA) + Calallave.VOZ_PREMIO, func():
					j.armar("C")
					j.partida.oficio.ganar(100)
					c.seguir()]
	return []

func parla(v: Node3D) -> Array:
	if v.nombre == "Marina" and not salvado():
		return [[Calallave.PRO_ADIOS.back()] if en_prologo(paso()) else Calallave.MUJER_ESPERA, Callable()]
	return super(v)

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Aviso":
			return [[n.get_meta("texto")], Callable()]
		"Cuaderno":
			return [Calallave.PRO_CUADERNO, func():
				n.activo = false
				n.visible = false
				for v in _vigias:
					v.queue_free()
				_vigias.clear()
				j.interfaz.aviso(Calallave.PRO_TORRE_AYUDA, 4.0)
				c.seguir()]
		"Mapa":
			return [[n.get_meta("texto")], _quemar.bind(n)]
		"Montón de sal":
			return [Calallave.MONTON_ABRE, func():
				n.activo = false
				_senda.queue_free()
				j.particulas.polvo(n.global_position + Vector3.UP * 0.6, 1.4, Color(1, 1, 1))
				c.seguir()] if paso() == Mision.Paso.HUELLAS else []
		"Inscripción":
			return [Calallave.INSCRIPCION, Callable()]
		"Rueda":
			return [[], _girar.bind(n)]
		"Hoguera":
			return [Calallave.HOGUERA_PRENDE, func():
				n.activo = false
				_afueras().prender(true)
				_oleada = 0
				_resistir(datos["PELEAS"][Mision.Paso.AHOGADOS])]
		"El arca":
			return [Calallave.ARCA_ABRE + hero()["prenda"], func():
				n.activo = false
				j.particulas.fulgor(n.global_position + Vector3.UP * 0.8, Color(1.0, 0.85, 0.5), true)
				j.particulas.polvo(n.global_position + Vector3.UP * 0.5, 1.6, Color(1.0, 0.92, 0.7))
				j.sonido.aviso("esquirla", -4.0)
				await j.rodar(escena(Mision.Paso.PRENDAS))
				_costa().encender(true)
				c.seguir()]
	return [hero()["varn"], responde]

func _quemar(n: Punto) -> void:
	n.activo = false
	n.set_meta("leido", true)
	_afueras().arder(Vector2(n.position.x, n.position.z), 0.8, 1.0)
	j.sonido.aviso("esquirla", -14.0)
	c.senalar()
	var van := _mapas.filter(func(m): return m.has_meta("leido")).size()
	if van < _mapas.size():
		j.interfaz.aviso("Mapas: %d de %d" % [van, _mapas.size()], 1.3)
	else:
		j._contar.call_deferred("", Calallave.PRO_DROGATH, c.seguir)

func _girar(n: Punto) -> void:
	if _afueras().acertada():
		return
	var que := _afueras().girar(n.get_meta("rueda"))
	j.sonido.aviso("toque")
	if not _afueras().acertada():
		j.interfaz.aviso("Rueda %d: %s" % [n.get_meta("rueda") + 1, que], 0.7)
		return
	for q in c.puntos:
		if q.nombre in ["Rueda", "Inscripción"]:
			q.activo = false
	j.sonido.aviso("logro")
	j.camara.sacudir(0.1)
	_afueras().abrir_taller()
	await j.get_tree().create_timer(2.0).timeout
	j._contar("", Calallave.TALLER_ABRE, func():
		j.interfaz.aviso("Llaves: 2 de 3", 2.0)
		c.seguir())

## Tres oleadas alrededor de la hoguera.
func _resistir(t: Dictionary) -> void:
	j._reunir(t, 1.0, func(_t: Dictionary):
		if _oleada == Calallave.OLEADAS.size():
			j.interfaz.aviso(datos["PELEAS"][Mision.Paso.AHOGADOS]["fin"], 2.4)
			j.partida.oficio.ganar(datos["PELEAS"][Mision.Paso.AHOGADOS]["exp"])
			_afueras().prender(false)
			c.seguir()
			return
		var o: Array = Calallave.OLEADAS[_oleada]
		_oleada += 1
		j.interfaz.aviso("%s (%d de 3)" % [o[0], _oleada + 1], 1.4)
		await j.get_tree().create_timer(1.6).timeout
		_resistir({"donde": t["donde"], "quien": o[1]}))
	for e in j.cuadrilla:
		j.particulas.polvo(e.position + Vector3.UP * 0.4, 1.4, Color(0.8, 0.9, 1.0))
		e._alzarse.call_deferred()

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.MARINA, Mision.Paso.VOZ, Mision.Paso.PRO_MADRE, Mision.Paso.PRO_ADIOS:
			return j.vecino("Marina")
		Mision.Paso.PRO_PAGA:
			return _cobra
		Mision.Paso.PRO_MAPAS:
			return sin_leer("Mapa")
		Mision.Paso.HUELLAS:                # junto a las huellas, a seguirlas; si se alejan, la flecha vuelve
			return _senda if is_instance_valid(_senda) and (_pisada == 0 or _senda.position.distance_to(j.jugador.position) > 16.0) else null
		Mision.Paso.ALIADO:
			return c.quien_espera()
		Mision.Paso.TALLER:
			return c.puntos.back()
		Mision.Paso.PRO_PECIO, Mision.Paso.AHOGADOS, Mision.Paso.PRENDAS:
			return c.puntos.back() if c.puntos.back().activo else null
	return null
