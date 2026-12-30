class_name CapAltaguarda
extends Capitulo
## Capítulo III: el relevo de la guardia muerta, y de dónde viene Darian. Textos en Altaguarda.

const VIEJOS := {Mision.Paso.ESTELAS: Mision.Paso.SONAMBULOS}      ## de las partidas de antes
const CLIPS := {"idle": "Idle", "talk": "Idle", "arms_crossed": "Idle"}
var _sueltos := 0              ## tornos ya sueltos
var _suben: Array[Sonambulo] = []
var _duermen: Array[Sonambulo] = []
var _firmes: Array[Firme] = []
var _guardias: Array[Aldeano] = []
var _llama: Antorcha
var _hojas := 0
var _aviso_cuartel := false
var _echando := false

func _init() -> void:
	numero = 3
	titulo = "El relevo"
	mapa = "altaguarda"
	datos = (Altaguarda as Script).get_script_constant_map()
	viaje = Mision.Paso.SUBIDA
	vuelta = Mision.Paso.VUELTA
	arreglado = Mision.Paso.CUERNO
	pro_desde = Mision.Paso.DA_PADRE
	pro_sale = Mision.Paso.DA_SALIDA
	orden = [Mision.Paso.SUBIDA, Mision.Paso.PADRE, Mision.Paso.ESTELAS, Mision.Paso.SONAMBULOS, Mision.Paso.GARGOLAS, Mision.Paso.LLAMA, Mision.Paso.ORDEN, Mision.Paso.PORTON,
		Mision.Paso.TORNOS, Mision.Paso.CAPITAN, Mision.Paso.LIBRO, Mision.Paso.CUERNO, Mision.Paso.VUELTA]
	pro_orden = [Mision.Paso.DA_PADRE, Mision.Paso.DA_ESTELAS, Mision.Paso.DA_ESPADA, Mision.Paso.DA_PELEA, Mision.Paso.DA_BARRERA, Mision.Paso.DA_SALIDA]

func siguiente(p: int) -> int:
	var n := super(p)
	return VIEJOS.get(n, n)

func _monte() -> Monte:
	return j.mundo.get_node("Monte")

func _guarda() -> Guarda:
	return j.mundo.get_node("Guarda")

func entrar() -> void:
	_guarda().luces(not salvado())
	if salvado() or (paso() in orden and not antes_de(Mision.Paso.TORNOS)):
		_guarda().abrir()
	if not en_prologo(paso()) or paso() == pro_sale:
		_monte().levantar()
	if salvado() or (paso() in orden and not antes_de(Mision.Paso.ORDEN)):
		for i in 3:
			_monte().encender(i)
	for a in Altaguarda.TUMBAS:
		var n := c.punto("Tumba", a[0], a[1], a[2])
		n.set_meta("texto", a[3])
		n.set_meta("mas", a[4])
	for a in Altaguarda.ESPADAS:
		if a[2] == Altaguarda.LA_BUENA and not (en_prologo(paso()) and not _tiene_espada()):
			continue                          # ya la lleva Darian
		var n := c.punto("Espada", a[0], a[1], a[2])
		n.set_meta("texto", a[3])
		n.set_meta("cual", a[2])
	if not salvado():
		for g in Altaguarda.BARRERA_GUARDIAS:
			var v := Aldeano.new("guardia_firme", "Guardia de la barrera", CLIPS, 0.98)
			j._vecino(v, g[0], g[1])
			_guardias.append(v)
		if paso() in orden:
			_formar_dormidos()
	c.punto("El libro de guardia", Altaguarda.LIBRO, 0.0, "libro").activo = false
	for i in Altaguarda.TORNOS.size():
		var t: Array = Altaguarda.TORNOS[i]
		var n := c.punto("Torno", t[0], t[1], "cadena")
		n.set_meta("cual", i)
		n.activo = false

func _tiene_espada() -> bool:
	return paso() in [Mision.Paso.DA_PELEA, Mision.Paso.DA_BARRERA, Mision.Paso.DA_SALIDA]

## Los once que faltan, dormidos y en formación en el patio.
func _formar_dormidos() -> void:
	var m := ["gines", "violante", "telmo", "agueda", "casto"]
	for i in 11:
		var s := Sonambulo.new("Vecino dormido", m[i % 5], [Vector2(-7.5 + (i % 4) * 2.0, -17.0 - (i / 4) * 2.2)], j.jugador, j.terreno)
		s.rotation.y = 0.0
		j.add_child(s)
		_duermen.append(s)

func llegada(p: int) -> Array:
	match p:
		Mision.Paso.DA_PADRE: return Altaguarda.PRO_LLEGA
		Mision.Paso.PADRE: return hero()["llega"]
	return []

# --- Las escenas ---

func _p(x: float, alto: float, z: float) -> Vector3:
	return Vector3(x, j.terreno.altura(x, z) + alto, z)

func escena(p: int) -> Array:
	match p:
		Mision.Paso.DA_PADRE:
			return [{"de": [_p(16, 15, 78), _p(0, 5, 20)], "a": [_p(8, 11, 66), _p(0, 6, 10)], "titulo": "Altaguarda", "texto": "Un pueblo de montaña al pie de una fortaleza. Nadie puede salir de él desde hace cien años."},
				{"de": [_p(-9, 5, -4), _p(0, 3, -26)], "a": [_p(-5, 4, -8), _p(0, 4, -28)], "texto": "Los soldados de la fortaleza hacen guardia desde entonces. Su capitán, Vharek, les dijo: «No os mováis hasta que yo vuelva»."},
				{"de": [_p(-31, 2.4, 40), _p(-36.4, 1.4, 36)], "a": [_p(-33, 2.0, 38.6), _p(-36.4, 1.5, 36)], "texto": "Vharek abrió la grieta del cielo y no volvió. Darian es de su familia, y quiere arreglarlo."}]
		Mision.Paso.PADRE:
			return [{"de": [_p(9, 5, 104), _p(2, 2, 86)], "a": [_p(5, 3.4, 97), _p(2, 2, 86)], "titulo": "Capítulo III: El relevo", "texto": "En Altaguarda, los guardias llevan cien años en su puesto. No dejan salir a nadie del pueblo."},
				{"de": [Vector3(-7, 17, 24), _p(0, 4, 0)], "a": [Vector3(-3, 16, 17), _p(0, 5, 0)], "texto": "Cada noche suena un cuerno, y un vecino sube dormido a la fortaleza para ocupar un puesto vacío."},
				{"de": [_p(4, 6, 2 - 12), _p(0, 5, -36)], "a": [_p(2, 7, -16), _p(0, 7, -36)], "texto": "Tu misión: relevar a la guardia, para que los soldados descansen y los vecinos vuelvan a casa."}]
		Mision.Paso.LLAMA:
			return [{"de": [_p(70, 5, 14), _p(62, 2.4, 4)], "a": [_p(68, 7, 12), _p(62, 3, 4)], "texto": "Los tres fuegos arden en el monte.", "dura": 3.6},
				{"de": [Vector3(-7, 17, 24), _p(0, 5, 0)], "a": [Vector3(-4, 16, 18), _p(0, 6, 0)], "texto": "En la fortaleza, cien guardias levantan la cabeza a la vez.", "dura": 4.2}]
		Mision.Paso.LIBRO:
			return [{"de": [_p(-9, 6, -8), _p(0, 7, -36)], "a": [_p(-6, 5, -12), _p(0, 8, -36)], "texto": "Las luces de la fortaleza se apagan una a una. Por primera vez en cien años, la guardia duerme.", "hace": _guarda().luces.bind(false, true)},
				{"de": [_p(3, 3, -11), _p(-5, 1.2, -19)], "a": [_p(0.5, 2.2, -13), _p(-5, 1.4, -19)], "texto": "Y los once vecinos se despiertan, sin entender qué hacen en un patio."}]
	return []

# --- Lo que pide cada paso ---

func montar(p: int) -> void:
	for n in c.puntos:
		if n.nombre == "Torno":
			n.activo = p == Mision.Paso.TORNOS and not n.has_meta("suelto") and _en_calma()
		elif n.nombre == "El libro de guardia":
			n.activo = p == Mision.Paso.LIBRO or salvado()
	match p:
		Mision.Paso.SUBIDA, Mision.Paso.ESTELAS:
			c.seguir()
		Mision.Paso.SONAMBULOS:
			j.sonido.aviso("cuerno", 0.0)
			j.interfaz.aviso(Altaguarda.CUERNO_SUENA, 4.0)
			for d in Altaguarda.SONAMBULOS:
				var s := Sonambulo.new(d["nombre"], d["modelo"], d["ruta"], j.jugador, j.terreno)
				s.set_meta("texto", d["dice"])
				s.quieto = j.interfaz.hablando
				s.llega.connect(func():
					s.otra_vez()
					j.interfaz.aviso(Altaguarda.SE_ESCAPA % s.nombre, 3.4))
				j.add_child(s)
				c.puntos.append(s)
				_suben.append(s)
		Mision.Paso.GARGOLAS:
			pelea(p, Altaguarda.TRAS_GARGOLAS)
		Mision.Paso.LLAMA:
			j.interfaz.aviso(Altaguarda.LLAMA_AYUDA, 4.0)
			c.punto("Brasero", PlanoAltaguarda.LLAMA)
			for i in 3:
				c.punto("Almenara", PlanoAltaguarda.ALMENARAS[i]).set_meta("cual", i)
				var e := j._enemigo("can", Altaguarda.ACECHAN[i][0], randf() * TAU, Altaguarda.ACECHAN[i][1])
				j.efectos.enemigo(e)
			_revisar_fuegos()
		Mision.Paso.ORDEN:
			_aviso_cuartel = false
			var q := PlanoAltaguarda.CUARTEL
			for f in Altaguarda.FIRMES:
				var g := Firme.new(f, j.jugador, j.terreno, Rect2(q.x - 5.9, q.y - 8.3, 11.8, 16.6))
				g.quieto = func(): return j.interfaz.hablando() or _echando or j.menu.visible
				g.toca.connect(_echado)
				j.add_child(g)
				_firmes.append(g)
			for h in Altaguarda.HOJAS:
				var n := c.punto("Hoja", h[0])
				n.set_meta("texto", h[1])
				n.add_child(_papel())
		Mision.Paso.DA_PELEA:
			pelea(p, Altaguarda.PRO_TRAS)
		Mision.Paso.PORTON:
			c.esperar("lyra" if j.partida.heroe == "darian" else "darian", Altaguarda.PUESTO_ALIADO, -0.3)
		Mision.Paso.CAPITAN:
			jefe(p, "Malrec, capitán de la Guardia")
			refuerza("«¡Guardia, a mí!»")

func _papel() -> Node3D:
	var o := MeshInstance3D.new()
	var m := PlaneMesh.new()
	m.size = Vector2(0.42, 0.56)
	var t := StandardMaterial3D.new()
	t.albedo_color = Color(0.93, 0.84, 0.62)
	t.emission_enabled = true
	t.emission = Color(1.0, 0.8, 0.45)
	t.emission_energy_multiplier = 0.35
	m.material = t
	o.mesh = m
	o.position.y = 1.04
	o.rotation.y = 0.4
	return o

func tiempo(_d: float) -> void:
	if paso() == Mision.Paso.ORDEN and not _aviso_cuartel and j.jugador.position.distance_to(j._suelo(Altaguarda.PUERTA_CUARTEL)) < 5.0:
		_aviso_cuartel = true
		j._contar("", Altaguarda.CUARTEL, func(): j.interfaz.aviso(Altaguarda.FIRMES_AYUDA, 5.0))

func _echado() -> void:
	if _echando:
		return
	_echando = true
	j.sonido.aviso("caida")
	j.mandos.bloqueado = true
	await j.menu.fundido_corto(func():
		j.jugador.position = j._suelo(Altaguarda.PUERTA_CUARTEL)
		j.jugador.velocity = Vector3.ZERO
		j.jugador.reset_physics_interpolation()
		for g in _firmes:
			g.volver())
	j.mandos.bloqueado = false
	_echando = false
	j.interfaz.aviso(Altaguarda.FIRME_TOCA, 3.0)

## Con llama en la mano se encienden las almenaras; sin ella, se coge de cualquier fuego.
func _revisar_fuegos() -> void:
	var lleva := is_instance_valid(_llama) and _llama.queda > 0.0
	for n in c.puntos:
		if n.nombre == "Brasero":
			n.activo = not lleva
		elif n.nombre == "Almenara":
			n.activo = _monte().arde(n.get_meta("cual")) != lleva
	c.senalar()

func _coger_fuego() -> void:
	_llama = Antorcha.new(j.jugador)
	_llama.quieta = j.interfaz.hablando
	_llama.muerta.connect(func():
		_llama = null
		j.sonido.aviso("toque")
		j.interfaz.aviso(Altaguarda.LLAMA_MUERE, 3.4)
		_revisar_fuegos())
	j.add_child(_llama)
	j.sonido.aviso("esquirla", -14.0)
	_revisar_fuegos()

func _prender(n: Punto) -> void:
	if _monte().arde(n.get_meta("cual")):
		_coger_fuego()
		return
	_monte().encender(n.get_meta("cual"))
	_llama.avivar()
	j.sonido.aviso("logro")
	var van := range(3).filter(_monte().arde).size()
	if van < 3:
		j.interfaz.aviso("Almenaras: %d de 3" % van, 2.0)
		_revisar_fuegos()
		return
	_llama.queue_free()
	_llama = null
	for q in c.puntos:
		if q.nombre in ["Brasero", "Almenara"]:
			q.activo = false
	j.partida.oficio.ganar(90)
	await j.rodar(escena(Mision.Paso.LLAMA))
	j._contar("", Altaguarda.LLAMAS_LISTAS, c.seguir)

func _guardar_hoja(n: Punto) -> void:
	n.activo = false
	n.visible = false
	n.set_meta("leido", true)
	_hojas += 1
	c.senalar()
	if _hojas < Altaguarda.HOJAS.size():
		j.interfaz.aviso("La orden: %d de 3 trozos" % _hojas, 1.6)
		return
	for g in _firmes:
		g.descansa = true
	j.sonido.aviso("logro")
	j.partida.oficio.ganar(90)
	j._contar.call_deferred("", Altaguarda.ORDEN_ENTERA, c.seguir)

func _probar_espada(n: Punto) -> void:
	if n.get_meta("cual") != Altaguarda.LA_BUENA:
		j.sonido.aviso("toque")
		return
	n.activo = false
	n.visible = false
	n.process_mode = Node.PROCESS_MODE_DISABLED
	j.sonido.aviso("esquirla", -6.0)
	j.particulas.fulgor(n.global_position + Vector3.UP, Color(0.6, 0.8, 1.0), true)
	c.seguir()

func _en_calma() -> bool:
	return j.cuadrilla.all(func(e): return not is_instance_valid(e) or not e.vivo())

func charla(v: Node3D) -> Array:
	if v.nombre == "Rodrigo":
		match paso():
			Mision.Paso.DA_PADRE:
				return [Altaguarda.PRO_PADRE, c.seguir]
			Mision.Paso.PADRE:
				return [hero()["padre"] + Altaguarda.AYUDA, c.seguir]
			Mision.Paso.CUERNO:
				return [Altaguarda.PREMIO, func():
					j.partida.oficio.puntos += 1
					j.partida.oficio.ganar(140)
					j.dar_reliquia("cuerno")
					c.seguir()]
	if v.nombre == "Guardia de la barrera":
		if paso() == Mision.Paso.DA_BARRERA:
			return [Altaguarda.PRO_BARRERA, func():
				_monte().levantar(true)
				j.sonido.aviso("logro")
				c.seguir()]
		if en_prologo(paso()):
			return [[Altaguarda.PRO_BARRERA[4].get_slice("«", 1).trim_suffix("»") if paso() == pro_sale else "¡Alto! Nadie sale de Altaguarda. Órdenes del capitán."], Callable()]
		if j.partida.heroe == "darian":
			return [Altaguarda.GUARDIA_DARIAN, Callable()]
	return []

func mirar(n: Punto) -> Array:
	if n is Sonambulo:
		if not n in _suben:
			return [["Duerme de pie, con los ojos cerrados. No se despierta por mucho que lo llames."], Callable()]
		return [["%s abre los ojos. «%s»" % [n.nombre, n.get_meta("texto")]], _despertar.bind(n)]
	match n.nombre:
		"Tumba":
			var l := [n.get_meta("texto")]
			if n.get_meta("mas"):
				l.append(n.get_meta("mas"))
			return [l, leer.bind(n, [Mision.Paso.DA_ESTELAS], Altaguarda.TUMBAS.size(), func():
				j._contar.call_deferred("", Altaguarda.PRO_ESPADAS, c.seguir))]
		"Espada":
			if paso() != Mision.Paso.DA_ESPADA:
				return [[n.get_meta("texto")], Callable()]
			var es: bool = n.get_meta("cual") == Altaguarda.LA_BUENA
			return [Altaguarda.PRO_SI if es else [n.get_meta("texto"), Altaguarda.PRO_NO], _probar_espada.bind(n)]
		"Brasero":
			return [[], _coger_fuego]
		"Almenara":
			return [[], _prender.bind(n)]
		"Hoja":
			return [[n.get_meta("texto")], _guardar_hoja.bind(n)]
		"Torno":
			return [[Altaguarda.TORNO] if _sueltos == 0 else ["El hierro corre. Alguien desenvaina."], _soltar.bind(n)]
		"El libro de guardia":
			if paso() != Mision.Paso.LIBRO:
				return [["La última línea sigue siendo la tuya. Nadie ha escrito debajo."], Callable()]
			return [hero()["libro"], func():
				n.activo = false
				j.particulas.fulgor(n.global_position + Vector3.UP * 1.2, Color(1.0, 0.8, 0.45), true)
				j.sonido.aviso("esquirla", -4.0)
				await j.rodar(escena(Mision.Paso.LIBRO))
				_guarda().luces(false, true)
				for s in _duermen:
					s.queue_free()
				for v in _guardias:
					j.vecinos.erase(v)
					if v in c._senas:
						c._senas.erase(v)
					v.queue_free()
				_duermen.clear()
				_guardias.clear()
				c.seguir()]
	return [hero()["capitan"], responde]

func _despertar(n: Sonambulo) -> void:
	n.set_meta("leido", true)
	n.despertar()
	c.senalar()
	var van := _suben.filter(func(s): return s.despierto).size()
	j.sonido.aviso("toque")
	if van < _suben.size():
		j.interfaz.aviso("Despiertos: %d de %d" % [van, _suben.size()], 1.6)
	else:
		j.partida.oficio.ganar(70)
		j._contar.call_deferred("", Altaguarda.BAJAN, c.seguir)

## Suelta la cadena: su guardia sale a por quien la ha tocado. Con la última, la torre se abre.
func _soltar(n: Punto) -> void:
	n.set_meta("suelto", true)
	for o in c.puntos:
		if o.nombre == "Torno":
			o.activo = false
	j.sonido.en("choque", n.global_position, 2.0, 0.5)
	j.sonido.en("armadura", n.global_position, 2.0, 0.6)
	j.particulas.polvo(n.global_position, 1.8)
	j.camara.sacudir(0.12)
	j.cuadrilla.clear()
	j._tras_pelea = _vencida
	for r in Altaguarda.GUARDIAS[n.get_meta("cual")]:
		c.acude(r, Vector2(n.position.x, n.position.z))

func _vencida() -> void:
	_sueltos += 1
	j.partida.oficio.ganar(70)
	if _sueltos < Altaguarda.TORNOS.size():
		j.interfaz.aviso("Tornos sueltos: %d de %d" % [_sueltos, Altaguarda.TORNOS.size()], 2.0)
		montar(paso())
		return
	j.interfaz.aviso("La torre queda libre", 2.4)
	j.sonido.aviso("cuerno", -4.0)
	c.seguir()

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.PADRE, Mision.Paso.CUERNO, Mision.Paso.DA_PADRE:
			return j.vecino("Rodrigo")
		Mision.Paso.DA_ESTELAS:
			return sin_leer("Tumba")
		Mision.Paso.DA_ESPADA:
			return c.puntos.filter(func(n): return n.nombre == "Espada")[2]
		Mision.Paso.DA_BARRERA:
			return _guardias[0]
		Mision.Paso.SONAMBULOS:             # el que va más arriba es el que corre prisa
			var va: Sonambulo = null
			for s in _suben:
				if not s.despierto and (va == null or s.ruta.size() - s._i < va.ruta.size() - va._i):
					va = s
			return va
		Mision.Paso.LLAMA:
			var ir: Punto = null
			for n in c.puntos:
				if n.nombre in ["Brasero", "Almenara"] and n.activo and not (n.nombre == "Almenara" and n.get_meta("cual") == 2 and not _monte().arde(0)) and (ir == null or n.global_position.distance_to(j.jugador.position) < ir.global_position.distance_to(j.jugador.position)):
					ir = n
			return ir
		Mision.Paso.ORDEN:
			return sin_leer("Hoja")
		Mision.Paso.PORTON:
			return c.quien_espera()
		Mision.Paso.TORNOS:
			var cerca: Punto = null
			for n in c.puntos:
				if n.nombre == "Torno" and not n.has_meta("suelto") and (cerca == null or n.global_position.distance_to(j.jugador.position) < cerca.global_position.distance_to(j.jugador.position)):
					cerca = n
			return cerca
		Mision.Paso.LIBRO:
			for n in c.puntos:
				if n.nombre == "El libro de guardia":
					return n
	return null
