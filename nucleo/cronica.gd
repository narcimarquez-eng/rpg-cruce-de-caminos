class_name Cronica
extends Node
## Lo que enlaza los mapas: las puertas entre ellos, el capítulo de Calallave, el aliado y los recados.

const PUERTA := 3.0
const AVISOS_DE_PASO := {
	Mision.Paso.PRO_MADRE: "Tu madre te espera en la plaza",
	Mision.Paso.PRO_AVISOS: "Antes, mira lo que han clavado",
	Mision.Paso.PRO_PELEA: "Las cobradoras te han visto",
}

var aliado: Aliado
var puertas: Array = []        ## [ficha de Mapas, Node3D]
var puntos: Array[Punto] = []
var varn: Enemigo
var _j: Juego
var _leidos := 0
var _aviso := 0.0
var _viajando := false
var _senas := {}               ## vecino → «!» que flota sobre él

func unir(j: Juego) -> void:
	_j = j
	for f in Mapas.TODOS[j.mapa]["puertas"]:
		var n := Node3D.new()
		n.position = j._suelo(f["en"])
		j.add_child(n)
		puertas.append([f, n])

# --- Cómo va la historia ---

func _en_calallave() -> bool:
	return _j.mapa == "calallave"

func _paso() -> int:
	return _j.mision.paso

## Con las prendas devueltas el pueblo cambia.
func salvado() -> bool:
	return _j.partida.capitulo == 2 and not (_paso() >= Mision.Paso.VIAJE and _paso() <= Mision.Paso.PRENDAS)

## En qué mapa sigue la historia.
func destino() -> String:
	var p := _paso()
	if p == Mision.Paso.RONDA:
		return _j.ronda().get("mapa", "cruce")
	if p == Mision.Paso.PRO_SALIDA:
		return "cruce"
	return "calallave" if (p >= Mision.Paso.VIAJE and p <= Mision.Paso.VOZ) or p >= Mision.Paso.PRO_MADRE else "cruce"

func _abierta() -> bool:
	return _paso() == Mision.Paso.PRO_SALIDA or (_j.partida.capitulo == 2 and _paso() < Mision.Paso.PRO_MADRE)

# --- Al empezar y al cambiar de paso ---

func empezar() -> void:
	if _j.partida.aliado != "":
		_acompanar(_j.partida.aliado)
	if _en_calallave():
		(_j.mundo.get_node("Costa") as Costa).encender(salvado())
		for a in Calallave.AVISOS:
			_aviso_clavado(a)
	montar()

## Pone en el mapa lo que pide el paso en el que se está.
func montar() -> void:
	senalar()
	var p := _paso()
	if p == Mision.Paso.VIAJE and _en_calallave():
		_j.mision.poner(Mision.Paso.MARINA)
		return
	if not _en_calallave():
		return
	match p:
		Mision.Paso.COBRADORAS, Mision.Paso.AHOGADOS, Mision.Paso.PRO_PELEA:
			_pelea(p)
		Mision.Paso.FIADOR:
			_pelea(p)
			_fiador()
		Mision.Paso.ALIADO:
			if aliado == null:
				_esperar()
		Mision.Paso.PRENDAS:
			_arca()

func _pelea(p: int) -> void:
	var t: Dictionary = Calallave.PELEAS[p]
	_j._reunir(t, 1.0, func(_t: Dictionary):
		_j.interfaz.aviso(t["fin"], 2.0)
		if t["exp"]:
			_j.partida.oficio.ganar(t["exp"])
		if p == Mision.Paso.PRO_PELEA:
			await get_tree().create_timer(1.6).timeout
			_j._contar("", Calallave.PRO_SALE, _seguir)
		else:
			_seguir())

func _seguir() -> void:
	_j.mision.poner(_paso() + 1)

# --- Lo que hay en Calallave ---

func _punto(nombre: String, donde: Vector2) -> Punto:
	var n := Punto.new(nombre, _j.jugador)
	n.position = _j._suelo(donde)
	_j.add_child(n)
	puntos.append(n)
	return n

func _aviso_clavado(a: Array) -> void:
	var n := _punto("Aviso", a[0])
	n.rotation.y = a[1]
	var m: Node3D = load(Aldea.RUTA + "aviso.glb").instantiate()
	GestorMateriales.vestir(m, true)
	n.add_child(m)
	n.set_meta("texto", a[2])

func _arca() -> void:
	var n := _punto("El arca", Calallave.ARCA)
	n.rotation.y = 2.2
	var m: Node3D = load(Aldea.RUTA + "arca.glb").instantiate()
	GestorMateriales.vestir(m, true)
	n.add_child(m)

func _esperar() -> void:
	aliado = _nuevo_aliado("aelis" if _j.partida.heroe == "zuri" else "zuri")
	aliado.position = _j._suelo(Calallave.PUESTO_ALIADO)
	aliado.modelo.rotation.y = 1.2
	_j.add_child(aliado)

func _nuevo_aliado(quien: String) -> Aliado:
	var a := Aliado.new(quien)
	a.objetivo = _j.jugador
	a.set_meta("quien", quien)
	a.hace.connect(func(que: String):
		_j.sonido.en("arco" if que == "tiro" else "aire", a.global_position + Vector3.UP, -6.0, 1.1))
	return a

func _acompanar(quien: String) -> void:
	aliado = _nuevo_aliado(quien)
	aliado.unido = true
	var m := _j.jugador.mirada()
	aliado.position = _j.jugador.position - m * 1.6 + m.rotated(Vector3.UP, PI / 2)
	_j.add_child(aliado)

## Varn no ataca hasta que se le contesta; si se le golpea antes, también vale como respuesta.
func _fiador() -> void:
	varn = _j.cuadrilla[0]
	varn.set_physics_process(false)
	var n := _punto("Varn, el Fiador", Calallave.PELEAS[Mision.Paso.FIADOR]["donde"])
	varn.provocado.connect(func(si: bool):
		if si and n.activo:
			n.activo = false
			varn.set_physics_process(true))
	varn.vida.cambia.connect(_refuerzo)

func _refuerzo(actual: float, tope: float) -> void:
	if actual > tope * 0.5 or actual <= 0.0 or _j.cuadrilla.size() > 1:
		return
	_j.interfaz.aviso("«¡Cobrad!»", 1.4)
	for r in Calallave.REFUERZO:
		var e := _j._enemigo(r[0], Vector2(varn.global_position.x + r[1], varn.global_position.z + r[2]), 0.0, r[3])
		_j.efectos.enemigo(e)
		_j.particulas.polvo(e.position, 1.6)
		_j.cuadrilla.append(e)
		e.cae.connect(_j._cuenta_bajas)
		e._alzarse.call_deferred()

# --- Hablar ---

## Con quién más se puede hablar aquí, aparte de los vecinos.
func otros() -> Array:
	return puntos + ([aliado] if aliado and not aliado.unido else [])

## Lo que dice y lo que pasa después, o [] si de esto no se encarga la crónica.
func charla(v: Node3D) -> Array:
	if v is Punto:
		return _mirar(v)
	if v is Aliado:
		var quien: String = v.get_meta("quien")
		return [Calallave.ALIADO[quien], func():
			v.unido = true
			_j.partida.aliado = quien
			_j.interfaz.aviso("%s se une a ti" % v.nombre, 2.6)
			_j.sonido.aviso("logro")
			_seguir()]
	var h: Dictionary = Calallave.HEROES[_j.partida.heroe]
	var suyo := _j.partida.heroe == "zuri"
	if v == _j.maestro:
		if _paso() == Mision.Paso.MAESTRIA and _j.partida.capitulo == 1:
			return [Calallave.CARTA + h["carta"], func():
				_j.partida.capitulo = 2
				_j.interfaz.aviso("Capítulo II: La deuda", 3.0)
				_j.sonido.aviso("logro")
				_j.mision.poner(Mision.Paso.VIAJE)]
		if _paso() == Mision.Paso.REGRESO:
			return [h["cierra"], func():
				_j.partida.oficio.puntos += 1
				_j.partida.oficio.ganar(120)
				_j._celebrar()
				_j.interfaz.aviso("Capítulo II completado", 3.0)
				_j.mision.poner(Mision.Paso.MAESTRIA)]
	if v.nombre == "Marina":
		match _paso():
			Mision.Paso.PRO_MADRE:
				return [Calallave.PRO_MADRE, _seguir]
			Mision.Paso.MARINA:
				return [Calallave.PIZARRA + h["marina"] + (Calallave.PIZARRA_ZURI if suyo else Calallave.PIZARRA_AJENA), _seguir]
			Mision.Paso.VOZ:
				return [Calallave.VOZ + (Calallave.VOZ_ZURI if suyo else Calallave.VOZ_AJENA) + Calallave.VOZ_PREMIO, func():
					_j.armar("C")
					_j.partida.oficio.ganar(100)
					_seguir()]
	if _historia(v):
		return []
	var r := _recado_de(v)
	if r != "":
		return _recado(r)
	if v.nombre == "Marina" and not salvado() and _paso() != Mision.Paso.PRO_AVISOS and _paso() != Mision.Paso.AVISOS:
		return [Calallave.MUJER_ESPERA, Callable()]
	if v.nombre in Calallave.CHARLA:
		return [Calallave.CHARLA[v.nombre][int(salvado())], Callable()]
	return []

## Si la historia del cruce espera algo de este vecino, va primero.
func _historia(v: Node3D) -> bool:
	return _j.mision.espera_a() == v.nombre

func _mirar(n: Punto) -> Array:
	match n.nombre:
		"Aviso":
			return [[n.get_meta("texto")], func():
				if n.has_meta("leido"):
					return
				if not _paso() in [Mision.Paso.AVISOS, Mision.Paso.PRO_AVISOS]:
					return
				n.set_meta("leido", true)
				_leidos += 1
				senalar()
				if _leidos < Calallave.AVISOS.size():
					_j.interfaz.aviso("Avisos: %d de %d" % [_leidos, Calallave.AVISOS.size()], 1.3)
				elif _paso() == Mision.Paso.AVISOS:
					_seguir()
				else:
					_j._contar.call_deferred("", [Calallave.PRO_VISTO], _seguir)]
		"El arca":
			return [Calallave.ARCA_ABRE + Calallave.HEROES[_j.partida.heroe]["prenda"], func():
				n.activo = false
				_j.particulas.fulgor(n.global_position + Vector3.UP * 0.8, Color(1.0, 0.85, 0.5), true)
				_j.particulas.polvo(n.global_position + Vector3.UP * 0.5, 1.6, Color(1.0, 0.92, 0.7))
				_j.sonido.aviso("esquirla", -4.0)
				(_j.mundo.get_node("Costa") as Costa).encender(true)
				_j.interfaz.aviso("El faro ha vuelto a encenderse", 2.8)
				_seguir()]
	return [Calallave.HEROES[_j.partida.heroe]["varn"], func():
		if varn and varn.estado == Enemigo.Estado.GUARDIA:
			varn._alzarse()]

# --- Recados ---

## El recado que toca con este vecino, o "".
func _recado_de(v: Node3D) -> String:
	if _j.partida.capitulo < 2 or _paso() >= Mision.Paso.PRO_MADRE:
		return ""
	for r in Recados.TODOS:
		var f: Dictionary = Recados.TODOS[r]
		var n: int = _j.partida.recados.get(r, 0)
		if n < f["pasos"].size() and (n > 0 or f["desde"] == 0 or salvado()) and _es(v, f["pasos"][n][0]):
			return r
	return ""

func _es(v: Node3D, quien: String) -> bool:
	return v == _j.maestro if quien == "Gremio" else v.nombre == quien

func _recado(r: String) -> Array:
	var f: Dictionary = Recados.TODOS[r]
	var n: int = _j.partida.recados.get(r, 0)
	return [f["pasos"][n][1], func():
		_j.partida.recados[r] = n + 1
		if n + 1 == f["pasos"].size():
			_j.interfaz.aviso("Recado hecho: " + f["nombre"], 2.4)
			_j.sonido.aviso("logro")
			if f["premio"] == "punto":
				_j.partida.oficio.puntos += 1
			_j.partida.oficio.ganar(f["exp"])
		else:
			_j.interfaz.aviso("Recado: " + f["nombre"], 2.0)
			_j.sonido.aviso("esquirla", -10.0)
		senalar()
		_j.partida.escribir()]

## Lo que queda por hacer de los recados aceptados.
func pendientes() -> Array:
	var l := []
	for r in Recados.TODOS:
		var n: int = _j.partida.recados.get(r, 0)
		if n > 0 and n < Recados.TODOS[r]["pasos"].size():
			l.append(Recados.TODOS[r]["pasos"][n - 1][2])
	return l

## Un «!» sobre quien tiene algo que decir, y los recados en pantalla.
func senalar() -> void:
	_j.interfaz.recados(pendientes())
	var meta := meta_aqui()
	for v in _j.vecinos:
		if not v in _senas:
			var l := Label3D.new()
			l.text = "!"
			l.font = load(Tema.TITULAR)
			l.font_size = 96
			l.pixel_size = 0.0045
			l.outline_size = 20
			l.modulate = Tema.ORO
			l.outline_modulate = Tema.FONDO
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.position.y = 2.25
			l.visibility_range_end = 40.0
			v.add_child(l)
			_senas[v] = l
		_senas[v].visible = v == meta or _recado_de(v) != ""

# --- Adónde ir ---

func meta() -> Node3D:
	if destino() != _j.mapa:
		for p in puertas:
			if p[0]["a"] == destino():
				return p[1]
	return meta_aqui()

func meta_aqui() -> Node3D:
	match _paso():
		Mision.Paso.REGRESO, Mision.Paso.MAESTRIA:
			return _j.maestro
		Mision.Paso.MARINA, Mision.Paso.VOZ, Mision.Paso.PRO_MADRE:
			return _j.vecino("Marina")
		Mision.Paso.AVISOS, Mision.Paso.PRO_AVISOS:
			for n in puntos:
				if n.nombre == "Aviso" and not n.has_meta("leido"):
					return n
		Mision.Paso.ALIADO:
			return aliado
		Mision.Paso.PRENDAS:
			return puntos.back() if puntos else null
	return null

# --- Viajar ---

func _process(d: float) -> void:
	_aviso -= d
	if _j == null or not _j.jugando or _viajando or _j.interfaz.hablando() or not _j._rivales.is_empty() or not _j.jugador.vida.viva():
		return
	for p in puertas:
		var a: Vector3 = p[1].position - _j.jugador.position
		if Vector2(a.x, a.z).length() > PUERTA:
			continue
		if _abierta():
			_viajar(p[0])
		elif _aviso <= 0.0:
			_aviso = 6.0
			_j.interfaz.aviso(AVISOS_DE_PASO.get(_paso(), "Aún te queda algo que hacer en el valle"), 2.4)

func _viajar(f: Dictionary) -> void:
	_viajando = true
	_j.mandos.bloqueado = true
	_j.tactil.soltar()
	if _paso() == Mision.Paso.PRO_SALIDA:
		_j.partida.paso = Mision.Paso.LLEGADA
	_j.partida.mapa = f["a"]
	_j.partida.escribir()
	Juego.viene_de = _j.mapa
	_j.menu.visible = true
	_j.menu._fondo.color.a = 0.0
	await _j.menu.fundido(func():
		Juego.directo = true
		get_tree().reload_current_scene())
