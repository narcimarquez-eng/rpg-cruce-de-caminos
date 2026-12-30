class_name CapValle
extends Capitulo
## Capítulo VI: los tres Sellos y sus Guardianes, con los cuatro héroes juntos por primera vez. Textos en Valle.

const CORRE := 7.5                     ## segundos que vive la onda entre piedra y piedra

var _toca := 0                         ## por qué piedra va
var _queda := 0.0                      ## lo que falta para que muera la onda
var _abiertas := 0
var _en_losa := ["", "", "", ""]       ## qué compañero está en cada losa
var _oidos := {}
var _lleva := ""                       ## lo que se ha recogido en la aldea
var _cosas := {}                       ## cosa → su pieza
var _dados: Array[String] = []         ## los vecinos que ya tienen lo suyo
var _girando := false                  ## con las manos en la rueda de la hora
var _bien := false
var _van := 0                          ## faroles encendidos
var _luz := 0.0                        ## lo que lleva encendido el que toca
var _acechan: Array[Acecho] = []

func _init() -> void:
	numero = 6
	titulo = "Las tres luces"
	mapa = "valle"
	datos = (Valle as Script).get_script_constant_map()
	viaje = Mision.Paso.SENDA
	vuelta = Mision.Paso.CIERRE
	arreglado = Mision.Paso.SOPA
	pro_desde = -1
	pro_sale = -1
	orden = [Mision.Paso.SENDA, Mision.Paso.HILARIO, Mision.Paso.VECINOS, Mision.Paso.PUENTE, Mision.Paso.CASCADA, Mision.Paso.RENOS, Mision.Paso.ONDAS, Mision.Paso.ONDAR, Mision.Paso.SELLO_1,
		Mision.Paso.BOSQUE, Mision.Paso.COMPUERTAS, Mision.Paso.FRESNO, Mision.Paso.SELLO_2, Mision.Paso.SOMBRAS, Mision.Paso.TORRE, Mision.Paso.LOSAS, Mision.Paso.UMBRAS, Mision.Paso.VALDEMAR,
		Mision.Paso.SELLO_3, Mision.Paso.SOPA, Mision.Paso.FRAGUA, Mision.Paso.CIERRE]

## Si en este capítulo ya se ha pasado de `p`.
func pasado(p: int) -> bool:
	return salvado() or orden.find(paso()) > orden.find(p)

func abre() -> void:
	(j.mundo.get_node("Arco") as Arco).encender(2.0)

func quieto() -> ValleQuieto:
	return j.mundo.get_node("Quieto")

func destino(p: int) -> String:
	return "cruce" if p in [Mision.Paso.FRAGUA, vuelta] else mapa

## Mientras dura, los demás están en el valle: en el cruce no espera nadie y nadie sigue al jugador fuera.
func reparte() -> bool:
	return (orden.find(paso()) > 0 or (paso() == Mision.Paso.SENDA and j.mapa == mapa)) and orden.find(paso()) <= orden.find(Mision.Paso.SOPA) and j.partida.capitulo == numero

func entrar() -> void:
	var q := quieto()
	q.jugador = j.jugador
	j.terreno.placa = Vector3(PlanoValle.POZA.x, PlanoValle.POZA.y, PlanoValle.RADIO)
	for i in 3:
		c.punto("Sello", PlanoValle.SELLOS[i][0], PlanoValle.SELLOS[i][1]).set_meta("cual", i)
		c.punto("Compuerta", Vector2(PlanoValle.COMPUERTAS[i][0], PlanoValle.COMPUERTAS[i][1])).set_meta("cual", i)
	for i in 4:
		c.punto("Piedra", PlanoValle.PIEDRAS[i], i * 1.3, "estela").set_meta("cual", i)
		c.punto("Losa", PlanoValle.LOSAS[i][0]).set_meta("cual", i)
	c.punto("Reloj", PlanoValle.RUEDA + Vector2(0.4, 0.8))
	_aldea()
	q.puente.entero.connect(_tramo)
	if pasado(Mision.Paso.PUENTE):
		q.puente.acabar()
	if pasado(Mision.Paso.SOMBRAS):
		for i in 3: q.farol(i, 1.0)
	if pasado(Mision.Paso.SELLO_1):
		_soltar(false)
	if pasado(Mision.Paso.COMPUERTAS):
		for i in 3: q.abrir(i)
	if pasado(Mision.Paso.SELLO_2):
		q.apagar()
	if pasado(Mision.Paso.SELLO_3):
		q.dar_hora()

## Los vecinos parados y lo que se les escapó.
func _aldea() -> void:
	var despiertos := pasado(Mision.Paso.SELLO_3)
	for n in Valle.PARADOS:
		var v: Aldeano = j.vecino(n)
		v._en = {"Alba": 0.9, "Pilar": 1.6, "Ramiro": 2.3, "Blas": 0.4}[n]
		v.parado = not despiertos
		for mi: MeshInstance3D in v.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				var m: Material = mi.get_active_material(i)
				if m is BaseMaterial3D:
					m = m.duplicate()
					if not despiertos:
						m.albedo_color = Color(1.0, 0.82, 0.55)
						m.emission_enabled = true
						m.emission = Color(1.0, 0.62, 0.25)
						m.emission_energy_multiplier = 0.07
					mi.set_surface_override_material(i, m)
	for a in Valle.COSAS:
		var o: Node3D = load(Aldea.RUTA + a[0] + ".glb").instantiate()
		GestorMateriales.vestir(o, true)
		j.mundo.add_child(o)
		_cosas[a[0]] = o
		if pasado(Mision.Paso.VECINOS):
			_dar(a[0], a[3])
			continue
		var n := c.punto("Algo en el aire", a[2])
		n.set_meta("cosa", a[0])
		o.position = j._suelo(a[2]) + Vector3.UP * a[1]
		o.rotation = Vector3(0.3, a[1] * 2.0, 0.25)
		var h := Lucero.halo(Color(1.0, 0.8, 0.45), 1.5)
		o.add_child(h)

func _dar(cosa: String, a_quien: String) -> void:
	var o: Node3D = _cosas[cosa]
	var v: Node3D = j.vecino(a_quien)
	for h in o.get_children():
		if h is MeshInstance3D and h.mesh is QuadMesh:
			h.queue_free()
	o.scale = Vector3.ONE
	o.rotation = v.rotation
	o.position = v.to_global({"cometa": Vector3(0.5, 2.1, 0.5), "hogaza": Vector3(0.0, 1.0, 0.42), "sombrero": Vector3(0, 1.68, 0.02), "campanilla": Vector3(0.38, 1.05, 0.34)}[cosa])

func _soltar(despacio: bool) -> void:
	j.terreno.placa = Vector3.ZERO
	j.jugador._firme = j.jugador.position
	quieto().soltar_agua(despacio)

func llegada(p: int) -> Array:
	return hero()["llega"] if p == Mision.Paso.HILARIO and j.mapa == mapa else []

## Quién espera en un puesto.
func toca_a(p: int) -> String:
	var quien: String = Valle.PUESTOS[p][0]
	return "lyra" if quien == j.partida.heroe else quien

func montar(p: int) -> void:
	for n in c.puntos:
		match n.nombre:
			"Algo en el aire":
				n.activo = p == Mision.Paso.VECINOS and not n.has_meta("dado") and n.get_meta("cosa") != _lleva
			"Reloj":
				n.activo = p == Mision.Paso.PUENTE
			"Sello":
				n.activo = p == [Mision.Paso.SELLO_1, Mision.Paso.SELLO_2, Mision.Paso.SELLO_3][n.get_meta("cual")]
			"Piedra":
				n.activo = p == Mision.Paso.ONDAS
			"Compuerta":
				n.activo = p == Mision.Paso.COMPUERTAS and not n.has_meta("abierta")
			"Losa":
				n.activo = p == Mision.Paso.LOSAS
	match p:
		Mision.Paso.SENDA:
			c.seguir()
		Mision.Paso.SOMBRAS:
			_acechar()
		Mision.Paso.CASCADA, Mision.Paso.BOSQUE, Mision.Paso.TORRE:
			var d: Array = Valle.PUESTOS[p]
			c.esperar(toca_a(p), d[1], d[2])
		Mision.Paso.RENOS, Mision.Paso.UMBRAS:
			c.formar([])
			pelea(p)
		Mision.Paso.ONDAR, Mision.Paso.FRESNO, Mision.Paso.VALDEMAR:
			c.formar([])
			jefe(p, j_nombre(p))
			c.jefe.cae.connect(func(): j.interfaz.aviso(Valle.DESPIDE[p], 3.0))
			var r: Array = Valle.REFUERZOS[p]
			refuerza(r[0], r[1])

func j_nombre(p: int) -> String:
	return Bestiario.FICHAS[Valle.PELEAS[p]["quien"][0][0]]["nombre"]

# --- Las escenas ---

func _p(x: float, alto: float, z: float) -> Vector3:
	return Vector3(x, maxf(j.terreno.altura(x, z), 0.0) + alto, z)

func escena(p: int) -> Array:
	match p:
		Mision.Paso.HILARIO:
			return [{"de": [_p(4, 17, 62), _p(0, 6, -60)], "a": [_p(5, 14, 50), _p(1, 6, -60)], "titulo": "Capítulo VI: Las tres luces", "texto": "El Valle Quieto. Aquí son las cinco menos veintitrés desde hace cien años."},
				{"de": [_p(46, 5, 58), _p(60, 1.5, 64)], "a": [_p(49, 3.6, 59), _p(62, 1.5, 64)], "texto": "La noche que se abrió la grieta, tres Guardianes pararon el tiempo para salvar a su gente."},
				{"de": [_p(8, 5, -58), _p(2, 12, -94)], "a": [_p(5, 4, -66), _p(2, 14, -94)], "texto": "Tu misión: encontrar a los otros tres héroes y reparar juntos los tres Sellos."}]
		Mision.Paso.SELLO_1:
			return [{"de": [_p(-60, 5, 4), _p(-76, 7, -21)], "a": [_p(-63, 3.4, 0), _p(-76, 6, -21)], "texto": "La cascada vuelve a caer.", "dura": 4.4},
				{"de": [_p(-44, 7, 16), _p(-30, -1, 0)], "a": [_p(-40, 6, 15), _p(-10, -1, 0)], "texto": "Y el agua corre por el cauce, hacia el bosque que arde.", "dura": 4.6}]
		Mision.Paso.SELLO_2:
			return [{"de": [_p(25, 4.8, 3), _p(38, 2, -6)], "a": [_p(28, 4.2, 1.5), _p(38, 2.5, -7)], "texto": "El fuego vuelve a moverse, y el agua lo alcanza. Entre el humo, un zorro sale corriendo.", "dura": 6.5}]
		Mision.Paso.SELLO_3:
			return [{"de": [_p(3, 4, -72), _p(2, 15, -94)], "a": [_p(2.4, 5, -74), _p(2, 16, -94)], "texto": "El reloj echa a andar.", "dura": 4.6},
				{"de": [_p(47, 3.4, 58), _p(60, 1.6, 64)], "a": [_p(49.4, 2.4, 58.6), _p(56, 2.0, 62)], "texto": "En la aldea, todos terminan el paso que habían empezado.", "dura": 5.0, "hace": _despertar}]
	return []

func _despertar() -> void:
	for n in Valle.PARADOS:
		var v: Aldeano = j.vecino(n)
		v.parado = false
		for mi: MeshInstance3D in v.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				var m: Material = mi.get_active_material(i)
				if m is BaseMaterial3D and m.emission_enabled:
					var t := j.create_tween()
					t.tween_property(m, "albedo_color", Color.WHITE, 1.6)
					t.parallel().tween_property(m, "emission_energy_multiplier", 0.0, 1.6)

func charla(v: Node3D) -> Array:
	if paso() == Mision.Paso.VECINOS and v.nombre in Valle.PARADOS and not v.nombre in _dados:
		return _ofrecer(v)
	if v.nombre == "Hilario":
		match paso():
			Mision.Paso.HILARIO:
				return [hero()["hilario"] + Valle.ENCARGO, c.seguir]
			Mision.Paso.SOPA:
				return [Valle.PREMIO, func():
					j.partida.oficio.puntos += 1
					j.partida.oficio.ganar(320)
					j._celebrar()
					j.interfaz.aviso("Tienes la lágrima, el ascua y el muelle", 3.0)
					c.seguir()]
	return []

## El herrero del cruce, con los tres regalos.
func fuera(v: Node3D) -> Array:
	if paso() == Mision.Paso.FRAGUA and v == j.herrero:
		return [Valle.FRAGUA, func():
			j.armar("B")
			c.seguir()]
	return []

## Quien esperaba en uno de los puestos se une sin que se vaya nadie.
func heroe(a: Aliado) -> Array:
	if not paso() in Valle.PUESTOS:
		return []
	return [Valle.ALIADO[paso()][a.get_meta("quien")], func():
		c.sumar(a)
		c.seguir()]

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Piedra":
			return _explica("piedra", Valle.PIEDRA, tocar.bind(n.get_meta("cual")))
		"Algo en el aire":
			return [[], _coger.bind(n)]
		"Reloj":
			return [[], _agarrar]
		"Losa":
			return _explica("losa", Valle.LOSA, rotar.bind(n.get_meta("cual")))
		"Compuerta":
			return [[], _abrir.bind(n)]
		"Sello":
			return [hero()["sello"] if paso() == Mision.Paso.SELLO_3 else Valle.SELLO[paso()], _sellar]
	return [hero()[{Mision.Paso.ONDAR: "ondar", Mision.Paso.FRESNO: "fresno"}.get(paso(), "valdemar")], responde]

## La primera vez cuenta cómo va; después, se toca y ya.
func _explica(que: String, texto: String, hace: Callable) -> Array:
	if que in _oidos:
		return [[], hace]
	_oidos[que] = true
	return [[texto], hace]

# --- La aldea: cada cosa a su dueño ---

## Lleva una sola cosa: si ya tenía otra, la deja donde estaba.
func _coger(n: Punto) -> void:
	if _lleva:
		_soltar_cosa()
	_lleva = n.get_meta("cosa")
	j.sonido.en("toque", n.global_position, 0.0, 1.3)
	for a in Valle.COSAS:
		if a[0] == _lleva:
			j.interfaz.aviso(Valle.LLEVA % (a[4] as String).to_lower(), 2.2)
	montar(paso())
	c.senalar()

func _soltar_cosa() -> void:
	for a in Valle.COSAS:
		if a[0] == _lleva:
			_cosas[_lleva].position = j._suelo(a[2]) + Vector3.UP * a[1]
	_lleva = ""

func _ofrecer(v: Node3D) -> Array:
	if _lleva == "":
		return [Valle.PARADOS[v.nombre], Callable()]
	for a in Valle.COSAS:
		if a[0] == _lleva and a[3] != v.nombre:
			j.interfaz.aviso(Valle.NO_ES, 1.8)
			return [Valle.PARADOS[v.nombre], Callable()]
	var cosa := _lleva
	_lleva = ""
	_dados.append(v.nombre)
	_dar(cosa, v.nombre)
	for n in c.puntos:
		if n.nombre == "Algo en el aire" and n.get_meta("cosa") == cosa:
			n.set_meta("dado", true)
	j.sonido.en("vidrio", v.global_position, 0.0, 0.9)
	j.particulas.fulgor(v.global_position + Vector3.UP * 1.3, Color(1.0, 0.8, 0.45), true)
	j.partida.oficio.ganar(60)
	return [Valle.CUENTA[v.nombre], func():
		montar(paso())
		if _dados.size() == Valle.COSAS.size():
			j.sonido.aviso("logro")
			j._contar.call_deferred("", Valle.SABES, c.seguir)
			return
		j.interfaz.aviso("Quedan %d" % (Valle.COSAS.size() - _dados.size()), 1.4)
		c.senalar()]

## La cosa que lleva va flotando a su lado.
func _acompana(d: float) -> void:
	if _lleva:
		var o: Node3D = _cosas[_lleva]
		var p := j.jugador.position + j.jugador.modelo.global_basis * Vector3(0.75, 1.35 + 0.08 * sin(Time.get_ticks_msec() * 0.003), 0.1)
		o.position = o.position.lerp(p, 1.0 - exp(-7.0 * d))

# --- El puente: buscar el momento ---

func _agarrar() -> void:
	_girando = not _girando
	j.jugador.set_physics_process(not _girando)
	j.jugador.velocity = Vector3.ZERO
	j.jugador.animador.mover(0.0)
	if _girando:
		j.camara.giro = 1.15                # se mira al puente
		j.camara.inclinacion = -0.30
		j.interfaz.aviso(Valle.RUEDA_AYUDA, 3.4)

func _girar_hora(d: float) -> void:
	var q := quieto()
	var e := j.mandos.direccion().x if _girando else 0.0
	if not _girando and q.puente.van < 2:
		return
	var bien: bool = q.puente.mover(e, d)
	q.aguja.rotation.z = -q.puente.hora * TAU
	if bien and not _bien and _girando:
		j.sonido.en("toque", j.jugador.position, 0.0, 1.5)
		j.interfaz.aviso(Valle.RUEDA_BIEN, 0.8)
	_bien = bien

func _tramo(i: int) -> void:
	j.sonido.en("choque", quieto().puente.position, 0.0, 0.7)
	j.camara.sacudir(0.10)
	j.interfaz.aviso(Valle.TRAMO_PUESTO[i], 2.2)
	j.partida.oficio.ganar(50)
	_bien = false
	if i == 2:
		if _girando:
			_agarrar()
		j.sonido.aviso("logro")
		c.seguir()

## Quien cae al tajo vuelve a la orilla más cercana, y sin puente nadie de los suyos se tira detrás.
func _tajo() -> void:
	var p := j.jugador.position
	if Terreno.mar == -INF and p.y < -1.9 and p.x > -50.0 and p.x < -18.0 and not j.jugador._firme.is_equal_approx(Vector3.INF):
		var y := PlanoValle.PUENTE.x + 3.4 if p.x > PlanoValle.PUENTE.x - PlanoValle.LARGO / 2.0 or not quieto().puente.van == 3 else PlanoValle.PUENTE.x - PlanoValle.LARGO - 3.4
		j.jugador.position = j._suelo(Vector2(y, PlanoValle.PUENTE.y))
		j.jugador.velocity = Vector3.ZERO
		j.jugador._firme = j.jugador.position
		j.jugador.reset_physics_interpolation()
		j.interfaz.aviso(Valle.AL_TAJO, 2.0)

# --- El camino de la torre: no perderlas de vista ---

func _acechar() -> void:
	_van = 0
	_luz = 0.0
	for a in c.compania:
		a.plantado = j._suelo(Vector2(5.6, -13.0) + Vector2(1.6, 0) * c.compania.find(a))
	for s in PlanoValle.SOMBRAS:
		var a := Acecho.new(j.jugador, j.terreno, s)
		a.quieta = func(): return j.interfaz.hablando() or j.cine.rodando or j.jugador.position.z > -19.0
		a.toca.connect(_tocado)
		j.mundo.add_child(a)
		_acechan.append(a)

func _tocado() -> void:
	j.sonido.aviso("golpe", -4.0)
	j.camara.sacudir(0.14)
	j.jugador.vida.quitar(minf(30.0, j.jugador.vida.actual - 1.0))
	j.interfaz.aviso(Valle.SOMBRA_TOCA, 1.8)
	_luz = 0.0
	quieto().farol(_van, 0.0)
	for a in _acechan:
		a.volver()

func _alumbrar(d: float) -> void:
	if not "sombras" in _oidos and j.jugador.position.z < -18.0 and not j.interfaz.hablando():
		_oidos["sombras"] = true
		j._contar("", Valle.SOMBRAS_CUENTA, func(): pass)
	if _van > 2 or j.interfaz.hablando():
		return
	var f: Vector2 = PlanoValle.FAROLES[_van]
	var cerca := Vector2(j.jugador.position.x, j.jugador.position.z).distance_to(f) < 3.0
	_luz = clampf(_luz + (d / 6.5 if cerca else -d / 4.0), 0.0, 1.0)
	quieto().farol(_van, _luz * _luz)
	if _luz < 1.0:
		return
	quieto().farol(_van, 1.0)
	_van += 1
	_luz = 0.0
	j.sonido.aviso("luz", -3.0)
	j.partida.oficio.ganar(60)
	for a in _acechan:
		a.volver()
	if _van < 3:
		j.interfaz.aviso(Valle.FAROL_BIEN % _van, 1.8)
		c.senalar()
		return
	j.interfaz.aviso(Valle.SOMBRAS_FIN, 2.4)
	for a in _acechan:
		j.particulas.fulgor(a.position + Vector3.UP, Color(0.6, 0.35, 1.0), true)
		a.queue_free()
	_acechan.clear()
	c.formar([])
	c.seguir()

# --- La cascada: correr con la onda ---

func tocar(i: int) -> void:
	if paso() != Mision.Paso.ONDAS:
		return
	if i != _toca:
		if i != 0:
			j.interfaz.aviso("Esta piedra calla. Empieza por la primera" if _toca == 0 else "Esta no es la que ha despertado", 1.8)
			return
	_toca = i + 1
	var p: Vector2 = PlanoValle.PIEDRAS[i]
	j.sonido.aviso("cuerno", -9.0)
	j.particulas.fulgor(j._suelo(p) + Vector3.UP * 1.2, Color(0.55, 0.90, 1.0), true)
	quieto().onda(p, CORRE)
	if _toca == PlanoValle.PIEDRAS.size():
		_queda = 0.0
		j.partida.oficio.ganar(90)
		j.interfaz.aviso("La onda llega a la cascada", 2.4)
		j.sonido.aviso("logro", -6.0)
		j.camara.sacudir(0.12)
		c.seguir()
		return
	_queda = CORRE
	j.interfaz.aviso("¡Corre con la onda! %d de 4" % _toca, 1.6)

func paso_del_tiempo(d: float) -> void:
	if _queda <= 0.0 or paso() != Mision.Paso.ONDAS:
		return
	_queda -= d
	if _queda <= 0.0:
		_toca = 0
		j.interfaz.aviso("La onda ha muerto. Vuelve a la primera piedra", 2.4)

# --- El bosque: el agua al fuego ---

func _abrir(n: Punto) -> void:
	n.activo = false
	n.set_meta("abierta", true)
	j.sonido.en("golpe", n.global_position, -2.0, 0.7)
	j.camara.sacudir(0.06)
	quieto().abrir(n.get_meta("cual"), true)
	for q in c.puntos:
		if q.nombre == "Compuerta":
			q.activo = false
	var a: Dictionary = Valle.ACUDEN[_abiertas]
	_abiertas += 1
	j.interfaz.aviso(a["grito"], 2.4)
	j.cuadrilla.clear()
	j._tras_pelea = func():
		j.partida.oficio.ganar(100)
		if _abiertas == 3:
			_abiertas = 0
			c.seguir()
			return
		j.interfaz.aviso("Queda una compuerta" if _abiertas == 2 else "Quedan dos compuertas", 2.2)
		for q in c.puntos:
			if q.nombre == "Compuerta":
				q.activo = not q.has_meta("abierta")
	for r in a["quien"]:
		c.acude(r, Vector2(n.position.x, n.position.z))

# --- La plaza: cada cual en su losa ---

## Pasa la losa al siguiente compañero libre; después del último, queda vacía.
func rotar(i: int) -> void:
	if paso() != Mision.Paso.LOSAS:
		return
	var libres: Array = [""] + c.compania.map(func(a: Aliado): return a.get_meta("quien")).filter(func(q: String): return q == _en_losa[i] or not q in _en_losa)
	_en_losa[i] = libres[(libres.find(_en_losa[i]) + 1) % libres.size()]
	j.sonido.en("toque", j._suelo(PlanoValle.LOSAS[i][0]), 0.0, 0.8 + 0.1 * i)
	c.formar(_en_losa)
	if _en_losa[i]:
		j.interfaz.aviso("%s va a esa losa" % Heroes.DATOS[_en_losa[i]]["nombre"], 1.5)
	else:
		j.interfaz.aviso("Losa libre", 1.2)

## Cuando los tres están puestos y el jugador pisa la que queda.
func _losas() -> void:
	var vacia := _en_losa.find("")
	if _en_losa.count("") != 1 or not c.compania.all(func(a: Aliado): return a.colocado()):
		_oidos.erase("cuenta")
		return
	var l: Vector2 = PlanoValle.LOSAS[vacia][0]
	if Vector2(j.jugador.position.x, j.jugador.position.z).distance_to(l) > 1.1:
		_oidos.erase("cuenta")
		return
	if "cuenta" in _oidos:
		return
	_oidos["cuenta"] = true
	var bien := 0
	for i in 4:
		if (_en_losa[i] if i != vacia else j.partida.heroe) == PlanoValle.LOSAS[i][2]:
			bien += 1
	if bien < 4:
		j.interfaz.aviso("Ninguna losa se enciende" if bien == 0 else "Se encienden %d de 4 losas" % bien, 2.4)
		j.sonido.aviso("toque", -4.0)
		return
	for i in 4:
		j.particulas.fulgor(j._suelo(PlanoValle.LOSAS[i][0]) + Vector3.UP * 0.6, Heroes.DATOS[PlanoValle.LOSAS[i][2]]["color"], true)
	j.sonido.aviso("luz", -2.0)
	j.interfaz.aviso("Las cuatro losas se encienden", 2.6)
	j.partida.oficio.ganar(120)
	_en_losa = ["", "", "", ""]
	c.seguir()

func tiempo(d: float) -> void:
	paso_del_tiempo(d)
	_tajo()
	_acompana(d)
	match paso():
		Mision.Paso.PUENTE:
			_girar_hora(d)
			for a in c.compania:
				a.plantado = j._suelo(Vector2(-23, 18))
		Mision.Paso.SOMBRAS:
			_alumbrar(d)
	if paso() == Mision.Paso.LOSAS and not j.interfaz.hablando():
		_losas()

# --- Los Sellos ---

func _sellar() -> void:
	j.sonido.aviso("luz", 0.0)
	j.camara.sacudir(0.14)
	j.particulas.fulgor(j.jugador.global_position + Vector3.UP * 1.6, Color(0.72, 0.45, 1.0), true)
	var p := paso()
	match p:
		Mision.Paso.SELLO_1:
			_soltar(true)
			j.interfaz.aviso("La cascada vuelve a caer", 3.0)
		Mision.Paso.SELLO_2:
			quieto().apagar(true)
			j.interfaz.aviso("El fuego corre, y el agua lo alcanza", 3.0)
		Mision.Paso.SELLO_3:
			quieto().dar_hora(true)
			j.interfaz.aviso("La torre vuelve a dar luz", 3.0)
	await j.rodar(escena(p))
	c.seguir()
	if p == Mision.Paso.SELLO_3:
		await j.get_tree().create_timer(1.2, false).timeout
		if not j.interfaz.hablando():
			j._contar("", Valle.GRIETA, func(): pass)

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.HILARIO, Mision.Paso.SOPA:
			return j.vecino("Hilario")
		Mision.Paso.VECINOS:
			for n in c.puntos:
				if n.nombre == "Algo en el aire" and n.activo and _lleva == "":
					return n
			return null                         # de quién es, hay que adivinarlo
		Mision.Paso.PUENTE:
			for n in c.puntos:
				if n.nombre == "Reloj":
					return n
			return null
		Mision.Paso.SOMBRAS:
			return quieto()._faroles[mini(_van, 2)]
		Mision.Paso.CASCADA, Mision.Paso.BOSQUE, Mision.Paso.TORRE:
			return c.quien_espera()
		Mision.Paso.FRAGUA:
			return j.herrero
		Mision.Paso.ONDAS:
			return _punto("Piedra", mini(_toca, 3))
		Mision.Paso.SELLO_1: return _punto("Sello", 0)
		Mision.Paso.SELLO_2: return _punto("Sello", 1)
		Mision.Paso.SELLO_3: return _punto("Sello", 2)
		Mision.Paso.LOSAS:
			var vacia := _en_losa.find("")
			return _punto("Losa", vacia)
		Mision.Paso.COMPUERTAS:
			for n in c.puntos:
				if n.nombre == "Compuerta" and n.activo:
					return n
	return null

func _punto(nombre: String, cual: int) -> Punto:
	for n in c.puntos:
		if n.nombre == nombre and n.get_meta("cual") == cual:
			return n
	return null
