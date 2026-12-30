class_name CapCumbre
extends Capitulo
## Capítulo VIII y último: las promesas de los cuatro pueblos, la armadura que pagan entre todos, el Coloso y la costura de la grieta. Textos en Guardado.

const AVISA_ENCIERRO := "¡Rompe los cristales!"
var _en_plato: Array = []
var _presos := {}                      ## número de cárcel → compañero
var _suben: Suben                      ## lo que se va volando en el pueblo en el que se está
var _lleva := ""                       ## la cosa que se lleva a una ventana
var _devueltas := {}
var _dormido: Node3D
var _sueltas := 0                      ## cuántas veces se ha soltado el hilo

func _init() -> void:
	numero = 8
	titulo = "Lo que guarda el Coloso"
	mapa = "cumbre"
	datos = (Guardado as Script).get_script_constant_map()
	viaje = Mision.Paso.PROMESAS
	vuelta = Mision.Paso.CASA
	arreglado = Mision.Paso.CASA
	pro_desde = -1
	pro_sale = -1
	orden = ORDEN

const ORDEN := [Mision.Paso.PROMESAS, Mision.Paso.FORJA, Mision.Paso.SUBE, Mision.Paso.ALIENTO, Mision.Paso.GUARDAS, Mision.Paso.VENTANAS, Mision.Paso.BALANZA, Mision.Paso.COLOSO, Mision.Paso.SOLTAR, Mision.Paso.COSER, Mision.Paso.CASA]

## Si la historia ya sigue en La Cumbre.
static func arriba(p: int) -> bool:
	return ORDEN.find(p) >= ORDEN.find(Mision.Paso.SUBE)

func cumbre() -> Cumbre:
	return j.mundo.get_node("Cumbre")

func reparte() -> bool:
	return j.partida.capitulo >= numero and (j.mapa == mapa or (arriba(paso()) and paso() != vuelta))

func preparar() -> void:
	j.partida.juntos = Heroes.ORDEN.filter(func(h): return h != j.partida.heroe)

func revive() -> Vector2:
	return Guardado.REVIVE.get(paso(), Vector2.INF) if j.mapa == mapa else Vector2.INF

## En las promesas, el primer pueblo que falte; si se está en uno que falta, ese.
func destino(p: int) -> String:
	if p in [Mision.Paso.FORJA, vuelta]:
		return "cruce"
	if p == Mision.Paso.PROMESAS:
		var l := _faltan()
		return j.mapa if j.mapa in l else l[0] if l else "cruce"
	return mapa

func _faltan() -> Array:
	return Guardado.PUEBLOS.keys().filter(func(m): return not m in j.partida.promesas)

# --- Los cuatro pueblos y la fragua ---

func montar_fuera(p: int) -> void:
	if p != Mision.Paso.PROMESAS:
		return
	var l := _faltan()
	if j.mapa in l:
		var t: Dictionary = Guardado.PUEBLOS[j.mapa]
		if "suben" in t:
			_echar_a_subir(t)
			return
		j._leer(["eco", "zorro"])
		j._reunir({"donde": t["donde"], "quien": t["tropa"]}, 1.0, func(_t: Dictionary):
			j.interfaz.aviso("Las cosas vuelven a caer hacia abajo", 2.2)
			j.partida.oficio.ganar(t["exp"])
			j.interfaz.objetivo("Habla con " + t["quien"])
			c.senalar())
		j.interfaz.objetivo(t["meta"])
	elif l:
		j.interfaz.objetivo("Promesas: %d de 4. Falta %s" % [4 - l.size(), ", ".join(l.map(func(m): return Mapas.TODOS[m]["nombre"]))])

## Las cosas del pueblo se van hacia el cielo: hay que cogerlas todas.
func _echar_a_subir(t: Dictionary) -> void:
	if is_instance_valid(_suben):
		return
	_suben = Suben.new()
	_suben.jugador = j.jugador
	j.add_child(_suben)
	_suben.poner(t["suben"].map(func(q): return [q[0], q[1], j._suelo(t["donde"] + q[2])]))
	j.interfaz.objetivo(t["meta"])
	_suben.cogida.connect(func(van: int, son: int):
		j.sonido.en("toque", j.jugador.position, -2.0, 0.9 + 0.06 * van)
		j.particulas.fulgor(j.jugador.position + Vector3.UP * 1.6, Color(0.72, 0.45, 1.0), false)
		j.interfaz.aviso(Guardado.CUENTA_SUBEN % [van, son], 1.4))
	_suben.todas.connect(func():
		j.interfaz.aviso("Las cosas vuelven a caer hacia abajo", 2.2)
		j.sonido.aviso("logro", -4.0)
		j.partida.oficio.ganar(t["exp"])
		j.interfaz.objetivo("Habla con " + t["quien"])
		c.senalar())

func _limpio() -> bool:
	if is_instance_valid(_suben) and _suben.quedan() > 0:
		return false
	return j.cuadrilla.all(func(e): return not is_instance_valid(e) or not e.vivo())

func fuera(v: Node3D) -> Array:
	if v == j.herrero and paso() == Mision.Paso.FORJA:
		return [Guardado.FORJA, func():
			j.armar("SR")
			c.seguir()]
	if paso() == Mision.Paso.PROMESAS and j.mapa in _faltan() and v.nombre == Guardado.PUEBLOS[j.mapa]["quien"]:
		if not _limpio():
			return [Guardado.ANTES, func(): pass]
		return [Guardado.PROMESAS[v.nombre], func():
			j.partida.promesas.append(j.mapa)
			j.interfaz.aviso("Promesa de %s: %d de 4" % [Mapas.TODOS[j.mapa]["nombre"], j.partida.promesas.size()], 2.6)
			j.partida.oficio.ganar(180)
			j.sonido.aviso("logro")
			if _faltan().is_empty():
				c.seguir()
			else:
				montar_fuera(paso())
				c.senalar()
				j._anotar()]
	return []

# --- La Cumbre ---

func entrar() -> void:
	var k := cumbre()
	for i in PlanoCumbre.PESAS.size():
		c.punto("Pesa", PlanoCumbre.PESAS[i][2]).set_meta("cual", i)
	c.punto("Balanza", PlanoCumbre.BALANZA + Vector2(0, 1.0))
	for i in 3:
		var n := c.punto("Prisión", PlanoCumbre.PRISIONES[i])
		n.set_meta("cual", i)
		n.activo = false
	for i in PlanoCumbre.VENTANAS.size():
		c.punto("Ventana", PlanoCumbre.VENTANAS[i][1] + Vector2(-signf(PlanoCumbre.VENTANAS[i][1].x) * 0.4, 1.2)).set_meta("cual", i)
		if pasado(Mision.Paso.VENTANAS):
			k.aclarar(i)
	for q in PlanoCumbre.COSAS:
		c.punto(q[0], q[3])
		k.cosas[q[0]].visible = not pasado(Mision.Paso.VENTANAS)
	c.punto("Resguardo", Vector2(0, 50)).activo = false
	c.punto("Losa de la bota", Vector2(5.6, 108)).activo = salvado()
	k.viento.jugador = j.jugador
	k.viento.cambia.connect(func(sopla: bool):
		if sopla:
			j.sonido.aviso("aire", 2.0)
			j.camara.sacudir(0.05)
		elif k.viento._antes and j.jugador.position.z > PlanoCumbre.VIENTO[1]:
			j.interfaz.aviso(Guardado.AVISA_SOPLO, 1.2))
	k.costura.jugador = j.jugador
	k.costura.une.connect(_unir_hilo)
	k.costura.repite.connect(func(): j.interfaz.aviso(Guardado.COSER_REPITE, 1.4))
	k.costura.suelta.connect(func():
		_sueltas += 1
		j.sonido.aviso("vidrio", -8.0)
		j.interfaz.aviso(Guardado.COSER_PISTA if _sueltas % 2 == 0 else Guardado.COSER_SUELTA, 2.8))
	k.costura.cosida.connect(_coser)
	k.costura.visible = pasado(Mision.Paso.SOLTAR)
	if pasado(Mision.Paso.BALANZA):
		k.tender()
		_en_plato = [0, 1, 3]
		k.pesar(_en_plato)
	if not pasado(Mision.Paso.BALANZA):
		_acostar()
	if pasado(Mision.Paso.COLOSO):
		k.completar()
	if pasado(Mision.Paso.SOLTAR):
		k.amanecer(false, 1.0 if pasado(Mision.Paso.COSER) else 0.45)
		if pasado(Mision.Paso.COSER):
			k.costura.acabar()
			(j.mundo.get_node("Salida") as Grieta).mostrar(true)
		if j.ronda().get("mapa") != mapa or paso() != Mision.Paso.RONDA:
			_sentar()

## Hasta que se le despierta, se le ve dormir desde lejos.
func _acostar() -> void:
	_dormido = _coloso("Duerme")
	_dormido.position = j._suelo(PlanoCumbre.LECHO)

func _coloso(como: String) -> Node3D:
	var m: Node3D = load("res://assets/modelos/entidades/coloso.glb").instantiate()
	GestorMateriales.vestir(m, true)
	j.add_child(m)
	var ap: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]
	ap.get_animation(como).loop_mode = Animation.LOOP_LINEAR
	ap.play(como)
	return m

## Cuando todo ha acabado, sigue ahí. Se le puede hablar.
func _sentar() -> void:
	var m := _coloso("Rendido")
	m.position = j._suelo(PlanoCumbre.LECHO)
	var n := c.punto("El Coloso", PlanoCumbre.LECHO + Vector2(0, 3.4))
	n.set_meta("jefe", true)
	cumbre()._poste(m.position, 2.2, 4.0)

func llegada(p: int) -> Array:
	return hero()["llega"] + Guardado.ALIENTO_CUENTA if p == Mision.Paso.SUBE and j.mapa == mapa else []

func montar(p: int) -> void:
	for n in c.puntos:
		if n.nombre in ["Pesa", "Balanza"]:
			n.activo = p == Mision.Paso.BALANZA
		elif n.nombre == "Ventana" or n.nombre in Guardado.COSAS:
			n.activo = p == Mision.Paso.VENTANAS
	var k := cumbre()
	k.viento.activo = p == Mision.Paso.ALIENTO
	k.costura.activa = p == Mision.Paso.COSER
	k.costura.visible = pasado(Mision.Paso.SOLTAR)
	for a in c.compania:                       # la calzada se cruza de uno en uno
		a.espera = p == Mision.Paso.ALIENTO
		a.plantado = j._suelo(Vector2([-1.8, 0.0, 1.8][c.compania.find(a)], 104.4)) if a.espera else Vector3.INF
	match p:
		Mision.Paso.SUBE:
			c.seguir.call_deferred()
		Mision.Paso.VENTANAS:
			_devueltas.clear()
			j._contar.call_deferred("", Guardado.VENTANAS_CUENTA, func(): pass)
		Mision.Paso.COSER:
			for n in c.puntos:
				if n.nombre == "El Coloso":
					n.activo = false               # tiene las manos ocupadas
			j._contar.call_deferred("", Guardado.COSER_CUENTA, func(): pass)
		Mision.Paso.GUARDAS, Mision.Paso.COLOSO:
			if p == Mision.Paso.GUARDAS:
				pelea(p)
				return
			if is_instance_valid(_dormido):
				_dormido.queue_free()
			jefe(p, Bestiario.FICHAS["coloso"]["nombre"])
			c.puntos.back().position.z += 3.6                 # se le habla desde delante
			var e: Coloso = c.jefe
			e.guarda_a.connect(_encerrar)
			e.hinca.connect(func(si: bool):
				if si:
					j.interfaz.aviso("¡De rodillas! Ahora", 1.5))
			e.provocado.connect(func(si: bool):
				if not si:
					for i in _presos.keys():
						_soltar(i))
		Mision.Paso.SOLTAR:
			if _sin_coloso():
				_sentar()
			else:
				c.punto("El Coloso", Vector2(c.jefe.position.x, c.jefe.position.z) + Vector2(sin(c.jefe.modelo.rotation.y), cos(c.jefe.modelo.rotation.y)) * 3.4).set_meta("jefe", true)

func _sin_coloso() -> bool:
	return not is_instance_valid(c.jefe) or c.jefe.vivo()

func escena(p: int) -> Array:
	match p:
		Mision.Paso.SUBE:
			return [{"de": [Vector3(4, 13, 122), Vector3(0, 3, 70)], "a": [Vector3(2.5, 10, 114), Vector3(0, 5, 50)], "titulo": "Capítulo VIII: Lo que guarda el Coloso", "texto": "La Cumbre. Aquí ha ido guardando el Coloso, cien años, todo lo que se llevó de los pueblos.", "dura": 5.5},
				{"de": [Vector3(11, 12, -16), Vector3(0, 11, -36)], "a": [Vector3(7, 11, -20), Vector3(0, 11, -36)], "texto": "Ahí duerme. No es malo: los Doce le mandaron guardar, y nadie le dijo cuándo parar.", "dura": 5.5},
				{"de": [Vector3(4, 8, 26), Vector3(0, 6, 10)], "a": [Vector3(2, 7.4, 23), Vector3(0, 6, 10)], "texto": "Tu misión: llegar hasta él, leerle las cuatro promesas y pedirle que lo devuelva todo."}]
		Mision.Paso.COSER:
			return [{"de": [Vector3(-9, 10, -12), Vector3(0, 14, -40)], "a": [Vector3(-6, 9.6, -14), Vector3(0, 17, -50)], "texto": "Todo vuela de vuelta a su casa. Pero la grieta sigue abierta en el cielo.", "dura": 5.0}]
		Mision.Paso.CASA:
			return [{"de": [Vector3(8, 13, -8), Vector3(0, 9, -26)], "a": [Vector3(4, 17, -2), Vector3(0, 8.5, -28)], "texto": "La grieta está cosida. Por primera vez en cien años, en La Cumbre amanece.", "dura": 6.0}]
	return []

func charla(_v: Node3D) -> Array:
	return []

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Pesa":
			return [[], _mover.bind(n)]
		"Ventana":
			return _asomarse(n)
		"Losa de la bota":
			return [Guardado.ATAJO, _subir]
		"Hogaza", "Pincel", "Caracola", "Nido pequeño":
			return _coger(n)
		"Balanza":
			return [Guardado.ESPEJO, func(): pass]
		"Prisión":
			return [[], func(): _soltar(n.get_meta("cual"))]
		"El Coloso":
			if paso() != Mision.Paso.SOLTAR:
				return [Guardado.CABINA, func(): pass]
			return [Guardado.ESTA_TODO + hero()["suelta"] + Guardado.SOLTAR, _amanecer]
	return [hero()["jura"] + Guardado.JURAMENTO, _jurar]

# --- El viento ---

func tiempo(_d: float) -> void:
	if j.mapa != mapa:
		return
	if _lleva != "":
		var n: Node3D = cumbre().cosas[_lleva]
		n.position = j.jugador.position + Vector3.UP * (2.15 + 0.06 * sin(Time.get_ticks_msec() / 260.0))
	if paso() == Mision.Paso.ALIENTO and j.jugador.is_on_floor() and j.jugador.position.z < PlanoCumbre.VIENTO[1] - 3.0:
		j.partida.oficio.ganar(220)
		j.sonido.aviso("logro", -4.0)
		j.interfaz.aviso(Guardado.ALIENTO_FIN, 2.4)
		c.seguir()
		for a in c.compania:
			a._reaparecer()

func _subir() -> void:
	j.jugador.position = j._suelo(Vector2(0, -14))
	j.jugador._firme = j.jugador.position
	j.jugador.velocity = Vector3.ZERO
	j.jugador.reset_physics_interpolation()
	j.sonido.aviso("luz", -4.0)
	for a in c.compania:
		a._reaparecer()

# --- Las ventanas ---

func _coger(n: Punto) -> Array:
	if _lleva == n.nombre:
		return [[], func(): pass]
	if _lleva != "":
		return [[], func(): j.interfaz.aviso(Guardado.LLEVAS, 1.8)]
	return [[Guardado.COSAS[n.nombre]], func():
		_lleva = n.nombre
		n.activo = false
		j.sonido.en("toque", n.global_position, -2.0)
		c.senalar()]

func _asomarse(n: Punto) -> Array:
	var i: int = n.get_meta("cual")
	var de: String = PlanoCumbre.VENTANAS[i][0]
	if i in _devueltas:
		return [[Guardado.VISTAS[de][1]], func(): pass]
	if _lleva == "":
		return [[Guardado.VISTAS[de][0]], func(): pass]
	var es: String = PlanoCumbre.COSAS.filter(func(q): return q[0] == _lleva)[0][4]
	if es != de:
		return [[Guardado.VISTAS[de][0]], func():
			j.sonido.en("choque", n.global_position, -8.0, 0.7)
			j.interfaz.aviso(Guardado.NO_ES, 1.8)
			_dejar()]
	return [[Guardado.VISTAS[de][1]], _devolver.bind(i, n)]

## Vuelve sola a su peana.
func _dejar() -> void:
	var o: Node3D = cumbre().cosas[_lleva]
	for q in c.puntos:
		if q.nombre == _lleva:
			q.activo = true
	_lleva = ""
	j.create_tween().tween_property(o, "position", o.get_meta("sitio"), 0.9).set_trans(Tween.TRANS_CUBIC)
	c.senalar()

func _devolver(i: int, n: Punto) -> void:
	cumbre().cosas[_lleva].visible = false
	_lleva = ""
	_devueltas[i] = true
	cumbre().aclarar(i, true)
	j.sonido.aviso("luz", -4.0)
	j.particulas.fulgor(n.global_position + Vector3.UP * 1.8, Color(1.0, 0.82, 0.48), true)
	j.partida.oficio.ganar(80)
	j.interfaz.aviso(Guardado.VAN % _devueltas.size(), 1.8)
	if _devueltas.size() < PlanoCumbre.VENTANAS.size():
		c.senalar()
		return
	j.camara.sacudir(0.10)
	j._contar("", Guardado.VENTANAS_FIN, c.seguir)

# --- La balanza ---

func _mover(n: Punto) -> void:
	var i: int = n.get_meta("cual")
	var q: Array = PlanoCumbre.PESAS[i]
	var estaba := i in _en_plato
	if estaba:
		_en_plato.erase(i)
	else:
		_en_plato.append(i)
	var suma := cumbre().pesar(_en_plato)
	j.sonido.en("choque", n.global_position, -4.0, 0.6)
	j.particulas.fulgor(n.global_position + Vector3.UP * 0.6, Color(1.0, 0.78, 0.40), false)
	if suma != Cumbre.DOCE:
		j.interfaz.aviso("%s: %s %d. En el plato, %d" % [q[0], "pesaba" if estaba else "pesa", q[1], suma], 2.4)
		return
	j.interfaz.aviso("Doce", 2.0)
	j.sonido.aviso("luz", -2.0)
	j.camara.sacudir(0.12)
	cumbre().tender(true)
	j.partida.oficio.ganar(260)
	c.seguir()

# --- El Coloso ---

func _jurar() -> void:
	cumbre().completar(true)
	j.sonido.aviso("cuerno", -2.0)
	j.camara.sacudir(0.10)
	responde()

func responde() -> void:
	if c.jefe:
		c.jefe._alzarse()

func _encerrar() -> void:
	j.interfaz.aviso(AVISA_ENCIERRO, 3.0)
	j.sonido.aviso("vidrio", 0.0)
	c.jefe.vela = 0.06
	for i in mini(3, c.compania.size()):
		var a: Aliado = c.compania[i]
		_presos[i] = a
		a.set_physics_process(false)
		a.velocity = Vector3.ZERO
		a._g = {}
		a._anima.mover(0.0)
		j.particulas.fulgor(a.global_position + Vector3.UP, Color(0.6, 0.35, 1.0), true)
		a.position = j._suelo(PlanoCumbre.PRISIONES[i])
		a.reset_physics_interpolation()
		cumbre().encerrar(i, true)
	for n in c.puntos:
		if n.nombre == "Prisión":
			n.activo = n.get_meta("cual") in _presos

func _soltar(i: int) -> void:
	for n in c.puntos:
		if n.nombre == "Prisión" and n.get_meta("cual") == i:
			n.activo = false
	cumbre().encerrar(i, false)
	var a: Aliado = _presos[i]
	_presos.erase(i)
	a.set_physics_process(true)
	j.sonido.en("vidrio", a.global_position, 2.0)
	j.particulas.fulgor(a.global_position + Vector3.UP * 1.4, a.heroe["color"], true)
	if not c.jefe.vivo() or c.jefe.fase == 1 or c.jefe.acto == "vuelve":
		return
	if _presos.is_empty():
		j.interfaz.aviso("Los cuatro, otra vez", 1.8)
		(c.jefe as Coloso).hincar()
	else:
		j.interfaz.aviso("%s ya puede moverse. Quedan %d" % [a.nombre, _presos.size()], 1.8)

func _amanecer() -> void:
	cumbre().amanecer(true, 0.45)
	cumbre().soltar()
	j.sonido.aviso("trino", 0.0)
	j.sonido.aviso("luz", -2.0)
	j._celebrar()
	_a_su_sitio()
	await j.rodar(escena(Mision.Paso.COSER))
	c.seguir()

## Se rindió donde le pilló la pelea: vuelve a sentarse en su lecho y deja libre el dibujo del suelo.
func _a_su_sitio() -> void:
	if _sin_coloso():
		return
	c.jefe.position = j._suelo(PlanoCumbre.LECHO)
	c.jefe.modelo.rotation.y = 0.0
	c.jefe.reset_physics_interpolation()
	if j.jugador.position.distance_to(c.jefe.position) < 5.0:
		j.jugador.position = j._suelo(PlanoCumbre.LECHO + Vector2(0, 8.0))
		j.jugador.reset_physics_interpolation()

# --- La costura ---

func _unir_hilo(van: int) -> void:
	j.sonido.en("toque", j.jugador.position, -2.0, 0.8 + 0.07 * van)
	if van > 0:
		j.particulas.fulgor(j.jugador.position + Vector3.UP * 0.4, Color(1.0, 0.74, 0.34), false)
		j.interfaz.aviso(Guardado.COSER_VAN % van, 1.0)

func _coser() -> void:
	cumbre().amanecer(true)
	(j.mundo.get_node("Salida") as Grieta).abrir()
	j.sonido.aviso("cuerno", -4.0)
	j.camara.sacudir(0.14)
	j.partida.oficio.ganar(300)
	j._celebrar()
	await j.rodar(escena(Mision.Paso.CASA))
	j._contar("", Guardado.COSER_FIN, c.seguir)

## El último ascenso, y el final.
func cierre() -> void:
	j.partida.oficio.ascender()
	j.interfaz.aviso("Tu oficio: " + j.partida.oficio.titulo(), 3.2)
	j._terminar.call_deferred(Guardado.FINAL + [hero()["fin"]])

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.PROMESAS:
			if is_instance_valid(_suben) and _suben.quedan() > 0:
				return _suben.siguiente()
			return j.vecino(Guardado.PUEBLOS[j.mapa]["quien"]) if j.mapa in _faltan() else null
		Mision.Paso.FORJA:
			return j.herrero
		Mision.Paso.ALIENTO:
			return c.puntos.filter(func(n): return n.nombre == "Resguardo")[0]
		Mision.Paso.VENTANAS:
			if _lleva == "":
				for n in c.puntos:
					if n.nombre in Guardado.COSAS and n.activo and cumbre().cosas[n.nombre].visible:
						return n
		Mision.Paso.BALANZA:
			for i in [4, 0, 3, 1, 2]:
				if not i in _en_plato:
					return c.puntos.filter(func(n): return n.nombre == "Pesa" and n.get_meta("cual") == i)[0]
		Mision.Paso.COLOSO, Mision.Paso.SOLTAR:
			return c.puntos.back()
	return null
