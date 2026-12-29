class_name CapValle
extends Capitulo
## Capítulo VI: los tres Sellos y sus Guardianes, con los cuatro héroes juntos por primera vez. Textos en Valle.

const CORRE := 7.5                     ## segundos que vive la onda entre piedra y piedra

var _toca := 0                         ## por qué piedra va
var _queda := 0.0                      ## lo que falta para que muera la onda
var _abiertas := 0
var _en_losa := ["", "", "", ""]       ## qué compañero está en cada losa
var _oidos := {}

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

func abre() -> void:
	(j.mundo.get_node("Arco") as Arco).encender(2.0)

func quieto() -> ValleQuieto:
	return j.mundo.get_node("Quieto")

func destino(p: int) -> String:
	return "cruce" if p in [Mision.Paso.FRAGUA, vuelta] else mapa

## Mientras dura, los demás están en el valle: en el cruce no espera nadie y nadie sigue al jugador fuera.
func reparte() -> bool:
	return (paso() > Mision.Paso.SENDA or (paso() == Mision.Paso.SENDA and j.mapa == mapa)) and paso() <= Mision.Paso.SOPA and j.partida.capitulo == numero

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
	var p := paso()
	if salvado() or (p > Mision.Paso.SELLO_1 and p <= vuelta):
		_soltar(false)
	if salvado() or (p > Mision.Paso.COMPUERTAS and p <= vuelta):
		for i in 3: q.abrir(i)
	if salvado() or (p > Mision.Paso.SELLO_2 and p <= vuelta):
		q.apagar()
	if salvado() or (p > Mision.Paso.SELLO_3 and p <= vuelta):
		q.dar_hora()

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

func charla(v: Node3D) -> Array:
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
	if paso() == Mision.Paso.LOSAS and not j.interfaz.hablando():
		_losas()

# --- Los Sellos ---

func _sellar() -> void:
	j.sonido.aviso("luz", 0.0)
	j.camara.sacudir(0.14)
	j.particulas.fulgor(j.jugador.global_position + Vector3.UP * 1.6, Color(0.72, 0.45, 1.0), true)
	match paso():
		Mision.Paso.SELLO_1:
			_soltar(true)
			j.interfaz.aviso("La cascada vuelve a caer", 3.0)
		Mision.Paso.SELLO_2:
			quieto().apagar(true)
			j.interfaz.aviso("El fuego corre, y el agua lo alcanza", 3.0)
		Mision.Paso.SELLO_3:
			quieto().dar_hora(true)
			j.interfaz.aviso("La torre vuelve a dar luz", 3.0)
			c.seguir()
			await j.get_tree().create_timer(6.0, false).timeout
			if not j.interfaz.hablando():
				j._contar("", Valle.GRIETA, func(): pass)
			return
	c.seguir()

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.HILARIO, Mision.Paso.SOPA:
			return j.vecino("Hilario")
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
