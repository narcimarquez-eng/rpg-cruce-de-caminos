class_name CapCantalba
extends Capitulo
## Capítulo IV: la canción que Silvan tomó prestada, y de dónde viene Aelis. Textos en Cantalba.

const NOTAS := ["campana_a", "campana_b", "campana_c"]
const LARGOS := [3, 4]         ## notas de cada pregunta del árbol
const RITMO := 0.62            ## segundos entre nota y nota
const VIEJOS := {Mision.Paso.JAULAS: Mision.Paso.POLLUELOS}      ## de las partidas de antes

var pregunta: Array = []       ## qué campanas ha cantado el árbol
var _ronda := 0
var _van := 0                  ## cuántas se han contestado bien
var _cantando := false
var _pollos: Array[Polluelo] = []
var _duermen: Array[Dormida] = []
var _cuelgan: Array[Colgada] = []
var _urraca: Punto
var _cestas: Array[Punto] = []
var _papel: Node3D
var _hoja := 0                 ## qué cesta tapa la hoja
var _jugada := 0               ## rondas ganadas a la urraca
var _aviso_espesura := false

func _init() -> void:
	numero = 4
	titulo = "La canción prestada"
	mapa = "cantalba"
	datos = (Cantalba as Script).get_script_constant_map()
	viaje = Mision.Paso.UMBRIA
	vuelta = Mision.Paso.RETORNO
	arreglado = Mision.Paso.MIRLO
	pro_desde = Mision.Paso.AE_ORIANA
	pro_sale = Mision.Paso.AE_SALIDA
	orden = [Mision.Paso.UMBRIA, Mision.Paso.ORIANA, Mision.Paso.JAULAS, Mision.Paso.POLLUELOS, Mision.Paso.BANDADA, Mision.Paso.ESPESURA, Mision.Paso.URRACA, Mision.Paso.RAICES,
		Mision.Paso.CAMPANAS, Mision.Paso.SILVAN, Mision.Paso.FLAUTA, Mision.Paso.MIRLO, Mision.Paso.RETORNO]
	pro_orden = [Mision.Paso.AE_ORIANA, Mision.Paso.AE_JAULAS, Mision.Paso.AE_PELEA, Mision.Paso.AE_REDES, Mision.Paso.AE_ADIOS, Mision.Paso.AE_SALIDA]

func siguiente(p: int) -> int:
	var n := super(p)
	return VIEJOS.get(n, n)

func arbol() -> ArbolMadre:
	return j.mundo.get_node("ArbolMadre")

func entrar() -> void:
	j.sonido.mudo = not salvado()
	if salvado():
		arbol().pajaros()
		_ivo()
	if salvado() or (paso() in orden and not antes_de(Mision.Paso.SILVAN)):
		arbol().abrir()
	letreros(Cantalba.JAULAS, "Jaula", "jaula")
	for a in Cantalba.COLGADAS:
		var g := Colgada.new()
		g.position = j._suelo(a[0]) - Vector3.UP * 0.05
		g.rotation.y = a[1]
		j.mundo.add_child(g)
		_cuelgan.append(g)
		if not en_prologo(paso()) or paso() in [Mision.Paso.AE_ADIOS, pro_sale]:
			g.suelta = true
			g._jaula.hide()
	c.punto("El atril", Cantalba.ATRIL, 0.0, "atril")
	_urraca = c.punto("La urraca", Cantalba.URRACA, 0.6)
	var u: Node3D = load(Aldea.RUTA + "urraca.glb").instantiate()
	GestorMateriales.vestir(u, true)
	u.position.y = 0.62
	u.rotation.y = 0.75
	u.scale = Vector3.ONE * 1.3
	_urraca.add_child(u)
	for i in Cantalba.CESTAS.size():
		var q := c.punto("Cesta", Cantalba.CESTAS[i])
		var m: Node3D = load(Aldea.RUTA + "cesta.glb").instantiate()
		GestorMateriales.vestir(m, true)
		m.scale = Vector3.ONE * 1.35
		q.add_child(m)
		q.set_meta("cual", i)
		q.activo = false
		_cestas.append(q)
	for i in PlanoCantalba.CAMPANAS.size():
		c.punto("Campana", PlanoCantalba.CAMPANAS[i][0]).set_meta("cual", i)
	c.punto("Las raíces", Cantalba.NIDO, 0.75, "raiz")
	c.punto("La flauta", Cantalba.FLAUTA, 0.6, "flauta")
	for n in c.puntos:
		if n.nombre == "Jaula":
			_que_suene(n)

func _ivo() -> void:
	j._vecino(Aldeano.new("ivo", "Ivo", {}, 0.82), Cantalba.PUESTO_IVO, 0.7)

## De la jaula que toca sale, cada pocos segundos, la flauta: se puede ir de oído.
func _que_suene(n: Punto) -> void:
	var t := Timer.new()
	t.wait_time = 6.5
	t.autostart = true
	n.add_child(t)
	t.timeout.connect(func():
		if meta_aqui(paso()) == n and not j.interfaz.hablando() and j._rivales.is_empty():
			j.sonido.en("flauta", n.global_position + Vector3.UP * 2.0, 6.0))

func llegada(p: int) -> Array:
	match p:
		Mision.Paso.AE_ORIANA: return Cantalba.PRO_LLEGA
		Mision.Paso.ORIANA: return hero()["llega"]
	return []

# --- Las escenas ---

func _p(x: float, alto: float, z: float) -> Vector3:
	return Vector3(x, j.terreno.altura(x, z) + alto, z)

func escena(p: int) -> Array:
	match p:
		Mision.Paso.AE_ORIANA:
			return [{"de": [_p(62, 13, 26), _p(26, 3, 8)], "a": [_p(54, 9, 22), _p(26, 3, 8)], "titulo": "Cantalba", "texto": "El pueblo de los pájaros. Cada familia cuida uno, y todos sabían cantar."},
				{"de": [_p(27, 2.6, 8), _p(21, 2.0, 2)], "a": [_p(25, 2.2, 7), _p(21, 2.2, 2)], "texto": "Hasta que la grieta del cielo se llevó las canciones. Luego sonó una flauta, y los pájaros se fueron andando detrás de ella."},
				{"de": [_p(15, 3.4, 27), _p(8, 1.8, 21)], "a": [_p(14, 2.6, 25), _p(8, 1.8, 21)], "texto": "Aelis vive aquí con su hermano Ivo, de ocho años. Esta mañana, la cama de Ivo está vacía."}]
		Mision.Paso.AE_JAULAS:
			return [{"de": [_p(-2.6, 3.4, -0.6), _p(-7.6, 1.8, -10.6)], "a": [_p(-4.4, 2.6, -4.2), _p(-7.6, 1.8, -10.6)], "texto": "Las huellas de Ivo llegan hasta las raíces del Árbol Madre. Las raíces se cierran detrás de él.", "dura": 5.0},
				{"de": [_p(-2, 3, -4), _p(-26, 12, -26)], "a": [_p(-1, 3, -3), _p(-30, 16, -28)], "texto": "Desde muy abajo llega una voz de niño. Canta, pero la canción no es suya.", "dura": 4.6}]
		Mision.Paso.ORIANA:
			return [{"de": [_p(104, 6, 14), _p(82, 3, 12)], "a": [_p(97, 4.4, 13), _p(80, 3, 12)], "titulo": "Capítulo IV: La canción prestada", "texto": "En Cantalba no suena nada. Ni un pájaro, ni una canción."},
				{"de": [_p(10, 6, 6), _p(-26, 12, -26)], "a": [_p(5, 5, 2), _p(-28, 15, -27)], "texto": "Bajo el Árbol Madre, alguien toca una flauta. Se ha llevado la voz de los pájaros y a un niño, Ivo."},
				{"de": [_p(58, 9, -44), _p(58, 1.6, -63)], "a": [_p(58, 6, -48), _p(58, 1.6, -64)], "texto": "Tu misión: juntar las tres partes de la canción del bosque. Con ella se abrirán las raíces."}]
		Mision.Paso.CAMPANAS:
			return [{"de": [_p(-2.6, 4.4, -1), _p(-7.6, 1.4, -10.6)], "a": [_p(-3, 5.4, -5), _p(-12, 0.6, -17)], "texto": "Las raíces se hunden en la tierra. Debajo hay una hondonada.", "dura": 4.2},
				{"de": [_p(-11, 4, -19), _p(-18.5, 1.6, -26.5)], "a": [_p(-13.4, 3, -21), _p(-18.5, 1.8, -26.5)], "texto": "Allí está Silvan, el músico. Toca con las voces que se llevó.", "dura": 4.6}]
		Mision.Paso.FLAUTA:
			return [{"de": [_p(-6, 3, -8), _p(-20, 9, -22)], "a": [_p(-3, 4, -5), _p(-20, 20, -22)], "texto": "Las voces salen de la flauta y buscan a sus dueños.", "dura": 4.4},
				{"de": [_p(50, 8, 24), _p(24, 5, 6)], "a": [_p(46, 10, 22), _p(20, 11, 0)], "texto": "Y Cantalba vuelve a cantar.", "dura": 4.4}]
	return []

func montar(p: int) -> void:
	for n in c.puntos:
		match n.nombre:
			"Campana", "Las raíces":
				n.activo = p == Mision.Paso.CAMPANAS
			"La flauta":
				n.activo = p == Mision.Paso.FLAUTA or salvado()
			"El atril":
				n.activo = p == Mision.Paso.ESPESURA or salvado()
			"La urraca":
				n.activo = p == Mision.Paso.URRACA or salvado()
	if p == Mision.Paso.URRACA:
		_jugada = 0
	_por_orden()
	match p:
		Mision.Paso.UMBRIA, Mision.Paso.JAULAS:
			c.seguir()
		Mision.Paso.POLLUELOS:
			_soltar_pollos()
		Mision.Paso.BANDADA:
			pelea(p, Cantalba.TRAS_BANDADA)
		Mision.Paso.ESPESURA:
			_dormir()
		Mision.Paso.AE_PELEA:
			pelea(p, Cantalba.PRO_SALE)
		Mision.Paso.AE_REDES:
			j.interfaz.aviso(Cantalba.PRO_COLGADAS, 4.6)
			if not j.jugador.lanza.is_connected(_apuntar):
				j.jugador.lanza.connect(_apuntar)
			for g in _cuelgan:
				g.cae.connect(_descolgada)
				_que_cante(g)
		Mision.Paso.RAICES:
			c.esperar("aelis" if not "aelis" in j.partida.conocidos and j.partida.heroe != "aelis" else "lyra", Cantalba.PUESTO_ALIADO, 2.4)
		Mision.Paso.SILVAN:
			jefe(p, "Silvan, el que canta debajo")
			refuerza("Silvan toca la flauta y las ramas responden")

## El mirlo canta en su jaula hasta que se lo suelta.
func _que_cante(g: Colgada) -> void:
	var t := Timer.new()
	t.wait_time = randf_range(3.4, 5.0)
	t.autostart = true
	g.add_child(t)
	t.timeout.connect(func():
		if not g.suelta and not j.interfaz.hablando():
			j.sonido.en("trino", g.blanco(), 2.0))

## Si se dispara más o menos hacia una jaula, la flecha va a su cuerda.
func _apuntar(f: Proyectil) -> void:
	if paso() != Mision.Paso.AE_REDES:
		return
	var m := j.jugador.mirada()
	var mejor: Colgada = null
	var abre := 0.5
	for g in _cuelgan:
		var a := g.blanco() - f.global_position
		var ang := absf(angle_difference(atan2(a.x, a.z), atan2(m.x, m.z)))
		if not g.suelta and a.length() < 24.0 and ang < abre:
			abre = ang
			mejor = g
	if mejor == null:
		return
	var b := mejor.blanco() - f.global_position
	f._rumbo = b.normalized()
	f._orientar()
	await j.get_tree().create_timer(b.length() / float(f.c["vel"]), false).timeout
	j.sonido.en("choque", mejor.blanco(), -4.0, 1.6)
	mejor.cortar()

func _descolgada() -> void:
	c.senalar()
	j.sonido.aviso("trino", -4.0)
	var van := _cuelgan.filter(func(g): return g.suelta).size()
	if van < _cuelgan.size():
		j.interfaz.aviso("Mirlos libres: %d de %d" % [van, _cuelgan.size()], 1.8)
		return
	await j.get_tree().create_timer(1.2, false).timeout
	j._contar("", Cantalba.PRO_SUELTOS, c.seguir)

# --- Los polluelos ---

func _soltar_pollos() -> void:
	for a in Cantalba.POLLUELOS:
		var q := Polluelo.new(a[1], j.jugador, j.terreno, Cantalba.PAJARERA)
		q.position = j._suelo(a[0])
		q.pia = func(_a: float): j.sonido.en("trino", q.global_position, -4.0, 1.7)
		q.perdido.connect(func(): j.interfaz.aviso(Cantalba.POLLUELO_PIERDE % q.nombre, 2.6))
		q.llega.connect(_pollo_en_casa)
		j.add_child(q)
		c.puntos.append(q)
		_pollos.append(q)

func _llamar_pollo(q: Polluelo) -> void:
	q.activo = false
	var fila := _pollos.filter(func(o): return o.sigue and not o.en_casa)
	q.sigue = fila.back() if fila else j.jugador
	j.interfaz.aviso(Cantalba.POLLUELO_SIGUE % q.nombre, 2.4)
	j.sonido.en("trino", q.global_position, 2.0, 1.7)
	c.senalar()

func _pollo_en_casa() -> void:
	for o in _pollos:
		if o.sigue is Polluelo and (o.sigue as Polluelo).en_casa:
			o.sigue = j.jugador
	var van := _pollos.filter(func(o): return o.en_casa).size()
	c.senalar()
	if van < _pollos.size():
		j.interfaz.aviso("Polluelos en casa: %d de %d" % [van, _pollos.size()], 1.8)
		return
	j.partida.oficio.ganar(70)
	j.sonido.aviso("logro")
	await j.get_tree().create_timer(1.4, false).timeout
	j._contar("", Cantalba.PIAN, c.seguir)

# --- La espesura ---

func _dormir() -> void:
	_aviso_espesura = false
	for a in Cantalba.DORMIDAS:
		var q := Dormida.new(j.jugador, randf() * TAU)
		q.position = j._suelo(a)
		q.quieta = func(): return j.interfaz.hablando() or not j._rivales.is_empty()
		q.despierta.connect(func():
			_duermen.erase(q)
			j.interfaz.aviso(Cantalba.DESPIERTA, 1.4)
			var e := j._enemigo("dionea", a, q._m.rotation.y, 0.5)
			j.efectos.enemigo(e)
			e._alzarse.call_deferred())
		j.add_child(q)
		_duermen.append(q)

func tiempo(_d: float) -> void:
	if paso() == Mision.Paso.ESPESURA and not _aviso_espesura and Vector2(j.jugador.position.x - 52.0, j.jugador.position.z + 6.0).length() < 7.0:
		_aviso_espesura = true
		j.interfaz.aviso(Cantalba.ESPESURA_AYUDA, 5.0)

# --- El juego de la urraca ---

func _jugar() -> void:
	_urraca.activo = false
	_hoja = randi() % 3
	if _papel == null:
		_papel = papel()
		_papel.position.y = 0.06
		_papel.scale = Vector3.ONE * 1.3
	else:
		_papel.get_parent().remove_child(_papel)
	_cestas[_hoja].add_child(_papel)
	c.senalar()
	await _ensenar(_cestas[_hoja], 1.3)
	var r: Array = Cantalba.RONDAS_URRACA[_jugada]
	for i in r[0]:
		if paso() != Mision.Paso.URRACA:
			return
		var a: int = [0, 1, 2].pick_random()
		var b: int = (a + 1 + randi() % 2) % 3
		await _cambiar(_cestas[a], _cestas[b], r[1])
	for q in _cestas:
		q.activo = true
	j.interfaz.aviso("¿Dónde está la hoja?", 2.0)

## Levanta la cesta para que se vea lo que hay debajo.
func _ensenar(q: Punto, espera: float) -> void:
	var m: Node3D = q.get_child(0)
	var t := j.create_tween()
	t.tween_property(m, "position:y", 1.1, 0.35).set_trans(Tween.TRANS_SINE)
	t.tween_interval(espera)
	t.tween_property(m, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_SINE)
	await t.finished

## Dos cestas se cruzan, una por delante y otra por detrás.
func _cambiar(a: Punto, b: Punto, dura: float) -> void:
	var pa := a.position
	var pb := b.position
	j.sonido.en("aire", (pa + pb) / 2.0, -10.0, 1.4)
	var t := j.create_tween()
	t.tween_method(func(k: float):
		var s := sin(k * PI) * 0.9
		a.position = pa.lerp(pb, k) + Vector3(0, 0, s)
		b.position = pb.lerp(pa, k) - Vector3(0, 0, s)
		for q in [a, b]:
			q.position.y = j.terreno.altura(q.position.x, q.position.z) + 0.03, 0.0, 1.0, dura).set_trans(Tween.TRANS_SINE)
	await t.finished

func _elegir(q: Punto) -> void:
	for o in _cestas:
		o.activo = false
	if q != _cestas[_hoja]:
		j.sonido.aviso("toque")
		j.interfaz.aviso(Cantalba.URRACA_FALLO, 2.0)
		await _ensenar(q, 0.7)
		await _ensenar(_cestas[_hoja], 1.0)
		_jugar()
		return
	_jugada += 1
	j.sonido.aviso("logro")
	j.interfaz.aviso(Cantalba.URRACA_ACIERTO if _jugada < 3 else "«¡Tres de tres!»", 1.8)
	await _ensenar(q, 1.0)
	if _jugada < Cantalba.RONDAS_URRACA.size():
		_jugar()
		return
	_papel.hide()
	j.partida.oficio.ganar(90)
	j._contar("", Cantalba.URRACA_PIERDE, c.seguir)

## Las jaulas se siguen por orden: solo se mira la que toca.
func _por_orden() -> void:
	var toca: Node3D = sin_leer("Jaula") if paso() == Mision.Paso.AE_JAULAS else null
	for n in c.puntos:
		if n.nombre == "Jaula":
			n.activo = n == toca

func charla(v: Node3D) -> Array:
	if v.nombre == "Oriana":
		match paso():
			Mision.Paso.AE_ORIANA:
				return [Cantalba.PRO_ORIANA, c.seguir]
			Mision.Paso.AE_ADIOS:
				return [Cantalba.PRO_ADIOS, c.seguir]
			Mision.Paso.ORIANA:
				return [hero()["oriana"] + Cantalba.AYUDA, c.seguir]
			Mision.Paso.MIRLO:
				return [Cantalba.PREMIO, func():
					j.partida.oficio.puntos += 1
					j.partida.oficio.ganar(180)
					j.dar_reliquia("mirlo")
					j.sonido.aviso("trino", -4.0)
					c.seguir()]
	return []

func mirar(n: Punto) -> Array:
	if n is Polluelo:
		return [[], _llamar_pollo.bind(n)]
	match n.nombre:
		"Cesta":
			return [[], _elegir.bind(n)]
		"La urraca":
			if paso() == Mision.Paso.URRACA:
				return [Cantalba.URRACA_RETO, _jugar]
			return [["«¿Otra partida? Hoy no puedo. Estoy contando mis cosas: una, dos, muchas»."], Callable()]
		"El atril":
			if paso() != Mision.Paso.ESPESURA:
				return [["La canción del bosque, entera otra vez. Alguien ha dibujado una urraca en una esquina."], Callable()]
			return [Cantalba.ATRIL_LEE, func():
				j.partida.oficio.ganar(90)
				j.sonido.aviso("logro")
				for q in _duermen:
					q.queue_free()
				_duermen.clear()
				c.seguir()]
		"Jaula":
			return [[n.get_meta("texto")], func():
				j.sonido.en("flauta", n.global_position, 2.0)
				leer(n, [Mision.Paso.AE_JAULAS], Cantalba.JAULAS.size(), func():
					await j.rodar(escena(Mision.Paso.AE_JAULAS))
					j._contar("", Cantalba.PRO_RAICES, c.seguir))
				_por_orden()]
		"Campana":
			return [[], tocar.bind(n.get_meta("cual"))]
		"Las raíces":
			return [[Cantalba.ESCUCHA], preguntar] if pregunta.is_empty() else [[], cantar]
		"La flauta":
			if paso() != Mision.Paso.FLAUTA:
				return [["La flauta sigue en el tocón. Quien pasa, toca una nota. Es la costumbre."], func(): j.sonido.en("flauta", n.global_position)]
			return [hero()["flauta"], _devolver]
	return [hero()["silvan"], responde]

# --- La melodía ---

func preguntar() -> void:
	pregunta.clear()
	for i in LARGOS[_ronda]:
		var n := randi() % 3
		pregunta.append((n + 1) % 3 if i > 0 and n == pregunta[-1] else n)      # nunca dos veces seguidas la misma
	cantar()

func cantar() -> void:
	if _cantando:
		return
	_cantando = true
	_van = 0
	j.interfaz.aviso("Escucha…", 1.2)
	await j.get_tree().create_timer(0.7, false).timeout
	for i in pregunta:
		_suena(i)
		await j.get_tree().create_timer(RITMO, false).timeout
	_cantando = false
	j.interfaz.aviso("Ahora tú: %d campanas" % pregunta.size(), 1.6)

func _suena(i: int) -> void:
	arbol().destello(i)
	j.sonido.en(NOTAS[i], arbol().campanas[i].global_position + Vector3.UP * 2.0, 4.0)

func tocar(i: int) -> void:
	if _cantando:
		return
	_suena(i)
	j.particulas.fulgor(arbol().campanas[i].global_position + Vector3.UP * 1.8 * arbol().campanas[i].scale.y, PlanoCantalba.CAMPANAS[i][3], false)
	if pregunta.is_empty():
		j.interfaz.aviso("Escucha antes a las raíces", 1.6)
		return
	if i != pregunta[_van]:
		_cantando = true
		j.interfaz.aviso("El árbol calla. No era esa", 1.4)
		await j.get_tree().create_timer(1.6, false).timeout
		_cantando = false
		if paso() == Mision.Paso.CAMPANAS:
			cantar()                   # la repite igual: se aprende
		return
	_van += 1
	if _van == pregunta.size():
		_acertada()

func _acertada() -> void:
	_ronda += 1
	pregunta.clear()
	j.partida.oficio.ganar(60)
	j.sonido.aviso("logro", -6.0)
	for n in c.puntos:
		if n.nombre in ["Campana", "Las raíces"]:
			n.activo = false
	if _ronda == 1:
		j.interfaz.aviso("El árbol contesta. Y no ha sido el único en oírte", 2.4)
		j.camara.sacudir(0.12)
		j.cuadrilla.clear()
		j._tras_pelea = func():
			j.interfaz.aviso("Las raíces ceden. Falta una pregunta", 2.2)
			montar(paso())
		await j.get_tree().create_timer(1.0, false).timeout
		for r in Cantalba.BROTAN:
			c.acude(r, PlanoCantalba.RAICES[0] + Vector2(3.0, 2.0))
		return
	arbol().abrir(true)
	j.camara.sacudir(0.2)
	j.sonido.en("golpe", arbol()._puerta.global_position, 4.0, 0.4)
	j.interfaz.aviso("Las raíces se abren", 2.4)
	c.seguir()                 # así Silvan ya está abajo cuando se le ve
	await j.rodar(escena(Mision.Paso.CAMPANAS))

## Los cantos vuelven a quien los tenía.
func _devolver() -> void:
	j.sonido.en("flauta", j.jugador.global_position + Vector3.UP, 4.0)
	j.sonido.despertar()
	arbol().pajaros(true)
	await j.rodar(escena(Mision.Paso.FLAUTA))
	j.particulas.fulgor(j.jugador.global_position + Vector3.UP * 1.4, Color(0.6, 1.0, 0.7), true)
	_ivo()
	j._contar("", Cantalba.DEVUELTAS, c.seguir)

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.ORIANA, Mision.Paso.MIRLO, Mision.Paso.AE_ORIANA, Mision.Paso.AE_ADIOS:
			return j.vecino("Oriana")
		Mision.Paso.AE_JAULAS:
			return sin_leer("Jaula")
		Mision.Paso.AE_REDES:
			var g := _cuelgan.filter(func(o): return not o.suelta)
			return _mas_cerca(g)
		Mision.Paso.POLLUELOS:               # los que faltan; con todos en fila, la pajarera
			var q := _pollos.filter(func(o): return o.activo or (o.espera and not o.en_casa))
			return _mas_cerca(q) if q else j.vecino("Oriana")
		Mision.Paso.ESPESURA:
			return _llamado("El atril")
		Mision.Paso.URRACA:
			return _urraca
		Mision.Paso.RAICES:
			return c.quien_espera()
		Mision.Paso.CAMPANAS:
			return _llamado("Las raíces") if pregunta.is_empty() else null
		Mision.Paso.FLAUTA:
			return _llamado("La flauta")
	return null

func _llamado(nombre: String) -> Punto:
	for n in c.puntos:
		if n.nombre == nombre:
			return n
	return null

func _mas_cerca(l: Array) -> Node3D:
	var mejor: Node3D = null
	for n: Node3D in l:
		if mejor == null or n.global_position.distance_to(j.jugador.position) < mejor.global_position.distance_to(j.jugador.position):
			mejor = n
	return mejor
