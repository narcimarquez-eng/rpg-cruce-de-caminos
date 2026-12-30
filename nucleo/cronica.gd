class_name Cronica
extends Node
## Lo que enlaza los mapas: las puertas entre ellos, los capítulos, los héroes que se conocen y los recados.
## Lo propio de cada pueblo está en nucleo/capitulos.

const PUERTA := 3.0
const ROMANOS := ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII"]
const AVISOS_DE_PASO := {
	Mision.Paso.REBANO: "Casilda te espera en su granja, al este",
	Mision.Paso.TRABAJO_1: "Fabián te espera en el camino del sur",
	Mision.Paso.TOTEMS: "Los tótems del chamán siguen en pie",
	Mision.Paso.GUARDIA: "Aldric espera su relevo en el bosque",
	Mision.Paso.PRO_MADRE: "Tu madre te espera en la plaza",
	Mision.Paso.PRO_PAGA: "Antes hay que pagar a Varn",
	Mision.Paso.PRO_PECIO: "Antes necesitas el cuaderno de Varn",
	Mision.Paso.PRO_TORRE: "Los orcos aún tienen tus mapas",
	Mision.Paso.PRO_MAPAS: "Antes, quema los mapas",
	Mision.Paso.PRO_ADIOS: "No te vayas sin despedirte de tu madre",
	Mision.Paso.DA_PADRE: "Tu padre te espera en casa",
	Mision.Paso.DA_ESTELAS: "Antes necesitas la espada de Vharek",
	Mision.Paso.DA_ESPADA: "Antes necesitas la espada de Vharek",
	Mision.Paso.DA_PELEA: "Las gárgolas siguen en el cementerio",
	Mision.Paso.DA_BARRERA: "Los guardias de la barrera no te dejan pasar",
	Mision.Paso.AE_ORIANA: "Oriana sabe algo de Ivo: habla con ella",
	Mision.Paso.AE_JAULAS: "La flauta suena en la senda vieja, no aquí",
	Mision.Paso.AE_PELEA: "Los cuervos siguen en la senda vieja",
	Mision.Paso.AE_REDES: "Aún quedan mirlos en las jaulas",
	Mision.Paso.AE_ADIOS: "Antes, despídete de Oriana",
	Mision.Paso.LY_VIOLANTE: "Tu maestra te llama desde el horno",
	Mision.Paso.LY_CRISTALES: "Antes, sopla los tres frascos",
	Mision.Paso.LY_HORNO: "Antes, sopla los tres frascos",
	Mision.Paso.LY_LUCES: "Aún hay luces sueltas",
	Mision.Paso.LY_CEBO: "Antes, deja los frascos en la orilla",
	Mision.Paso.LY_ADIOS: "Antes, despídete de Violante",
	Mision.Paso.LY_PELEA: "Lo que ha salido del agua no te deja ir",
}
## Dónde esperan, en el cruce, los héroes que se conocen y no van contigo.
const ESPERAN := [[Vector2(36.6, -33.2), -0.6], [Vector2(26.8, -33.6), 1.0], [Vector2(35.8, -38.4), -0.8]]

var caps: Array[Capitulo] = [CapCalallave.new(), CapAltaguarda.new(), CapCantalba.new(), CapClaraluz.new(), CapValle.new(), CapUmbral.new(), CapCumbre.new(), CapCruce.new()]
var aliado: Aliado             ## el que va con el jugador
var compania: Array[Aliado] = []        ## en el Valle Quieto, todos los que van con él
var esperan: Array[Aliado] = []
var puertas: Array = []        ## [ficha de Mapas, Node3D]
var puntos: Array[Punto] = []
var jefe: Enemigo
var _j: Juego
var _aviso := 0.0
var _viajando := false
var _senas := {}               ## vecino → «!» que flota sobre él

func unir(j: Juego) -> void:
	_j = j
	for k in caps:
		k.unir(self)
	for f in Mapas.TODOS[j.mapa]["puertas"]:
		var n := Node3D.new()
		n.position = j._suelo(f["en"])
		j.add_child(n)
		puertas.append([f, n])

# --- Cómo va la historia ---

func _paso() -> int:
	return _j.mision.paso

## El capítulo o prólogo en el que se está ahora, o null.
func _ahora() -> Capitulo:
	for k in caps:
		if k.abarca(_paso()):
			return k
	return null

## El del mapa en el que se está.
func _de_aqui() -> Capitulo:
	for k in caps:
		if k.mapa == _j.mapa:
			return k
	return null

## En qué mapa sigue la historia.
func destino() -> String:
	if _paso() == Mision.Paso.RONDA:
		return _j.ronda().get("mapa", "cruce")
	var k := _ahora()
	return k.destino(_paso()) if k else "cruce"

func abierta(f: Dictionary) -> bool:
	var k := _ahora()
	if k and k.en_prologo(_paso()):
		return _paso() == k.pro_sale
	return _j.partida.capitulo >= f.get("desde", 2) and _j.partida.capitulo <= f.get("hasta", 99) and (not "tras" in f or _j.partida.capitulo > f["desde"] or _tras(f["tras"]))

## Si ya se ha llegado a ese paso, siguiendo el orden del capítulo.
func _tras(p: int) -> bool:
	var k := _ahora()
	if k and p in k.orden:
		return k.orden.find(_paso()) >= k.orden.find(p)
	return _paso() >= p or _paso() in [Mision.Paso.MAESTRIA, Mision.Paso.RONDA]

# --- Al empezar y al cambiar de paso ---

func empezar() -> void:
	if _j.mapa == "cruce" and _j.partida.capitulo >= caps[4].numero:
		(_j.mundo.get_node("Arco") as Arco).encender()
	if _j.mapa == "cruce" and _j.partida.capitulo >= caps[5].numero:
		(_j.mundo.get_node("Grieta") as Grieta).mostrar(true)
	var reparto: Array = caps.filter(func(k: Capitulo): return k.reparte())
	if reparto:
		if _j.mapa == reparto[0].mapa:
			reparto[0].preparar()
			for quien in _j.partida.juntos:
				_acompanar(quien)
	elif _j.partida.aliado != "":
		_acompanar(_j.partida.aliado)
	if _j.mapa == "cruce" and not reparto:
		var n := 0
		for quien in _j.partida.conocidos:
			if quien != _j.partida.aliado and quien != (caps[3] as CapClaraluz).adelantado():
				esperar(quien, ESPERAN[n][0], ESPERAN[n][1])
				n += 1
	if _de_aqui():
		_de_aqui().entrar()
	montar()

## Pone en el mapa lo que pide el paso en el que se está.
func montar() -> void:
	senalar()
	if _ahora() and _ahora() == _de_aqui():
		_ahora().montar(_paso())
	elif _ahora():
		_ahora().montar_fuera(_paso())

func llegada() -> Array:
	return _ahora().llegada(_paso()) if _ahora() else []

func revive() -> Vector2:
	return _ahora().revive() if _ahora() else Vector2.INF

func seguir() -> void:
	_j.mision.poner(_ahora().siguiente(_paso()) if _ahora() else _paso() + 1)

# --- Lo que usan los capítulos ---

func punto(nombre: String, donde: Vector2, giro := 0.0, modelo := "") -> Punto:
	var n := Punto.new(nombre, _j.jugador)
	n.position = _j._suelo(donde)
	n.rotation.y = giro
	_j.add_child(n)
	puntos.append(n)
	if modelo:
		var m: Node3D = load(Aldea.RUTA + modelo + ".glb").instantiate()
		GestorMateriales.vestir(m, true)
		n.add_child(m)
		n.estorbar()
	return n

## Un enemigo que acude a la pelea en marcha: [quién, dx, dz, dureza].
func acude(r: Array, desde: Vector2) -> void:
	var e := _j._enemigo(r[0], desde + Vector2(r[1], r[2]), atan2(-r[1], -r[2]), r[3] if r.size() > 3 else 1.0)
	_j.efectos.enemigo(e)
	_j.particulas.polvo(e.position, 1.6)
	_j.cuadrilla.append(e)
	e.cae.connect(_j._cuenta_bajas)
	e._alzarse.call_deferred()

# --- Los otros héroes ---

func esperar(quien: String, donde: Vector2, rumbo: float) -> void:
	if esperan.any(func(a: Aliado): return a.get_meta("quien") == quien):
		return
	var a := _nuevo_aliado(quien)
	a.position = _j._suelo(donde)
	a.modelo.rotation.y = rumbo
	_j.add_child(a)
	esperan.append(a)

func quien_espera() -> Aliado:
	return esperan.back() if esperan else null

func _nuevo_aliado(quien: String) -> Aliado:
	var a := Aliado.new(quien)
	a.objetivo = _j.jugador
	a.set_meta("quien", quien)
	a.hace.connect(func(que: String):
		_j.sonido.en("arco" if que == "tiro" else "aire", a.global_position + Vector3.UP, -6.0, 1.1))
	return a

func _acompanar(quien: String) -> void:
	var a := _nuevo_aliado(quien)
	a.unido = true
	var m := _j.jugador.mirada()
	a.position = _j.jugador.position - m * 1.6 + m.rotated(Vector3.UP, PI / 2) * (1.0 - 2.0 * (compania.size() % 2))
	_j.add_child(a)
	aliado = a
	compania.append(a)
	_repartir()

## Cuantos más van, menos daño hace cada uno, y cada cual sigue al jugador por su lado.
func _repartir() -> void:
	for i in compania.size():
		compania[i].parte = [0.42, 0.42, 0.30, 0.24][compania.size()]
		compania[i].lado = [0.0, 1.5, -1.5][i]

## Uno más, sin que se vaya nadie. Solo en el Valle Quieto.
func sumar(a: Aliado) -> void:
	esperan.erase(a)
	a.unido = true
	aliado = a
	compania.append(a)
	_repartir()
	var quien: String = a.get_meta("quien")
	for l: Array in [_j.partida.juntos, _j.partida.conocidos]:
		if not quien in l:
			l.append(quien)
	_j.interfaz.aviso("%s se une a ti" % a.nombre, 2.6)
	_j.sonido.aviso("logro")

## Manda a cada compañero a su losa; el que no esté en la lista vuelve con el jugador.
func formar(quienes: Array) -> void:
	for a in compania:
		var i := quienes.find(a.get_meta("quien"))
		a.plantado = _j._suelo(PlanoValle.LOSAS[i][0]) if i >= 0 else Vector3.INF

## Se une a quien habla; el que iba antes se queda, y desde entonces espera en el cruce.
func _relevar(nuevo: Aliado) -> void:
	var quien: String = nuevo.get_meta("quien")
	if aliado:
		_j.interfaz.aviso("%s os espera en el cruce" % aliado.nombre if _j.mapa != "cruce" else "%s se queda en el cruce" % aliado.nombre, 2.2)
		aliado.unido = false
		esperan.append(aliado)
	esperan.erase(nuevo)
	nuevo.unido = true
	aliado = nuevo
	compania = [nuevo]
	_repartir()
	_j.partida.aliado = quien
	if not quien in _j.partida.conocidos:
		_j.partida.conocidos.append(quien)
	_j.interfaz.aviso("%s se une a ti" % nuevo.nombre, 2.6)
	_j.sonido.aviso("logro")

func _con_heroe(a: Aliado) -> Array:
	var quien: String = a.get_meta("quien")
	if quien in _j.partida.conocidos and not a.has_meta("adelantado"):
		return [[Heroes.DATOS[quien]["espera"]], func():
			_relevar(a)
			_j.partida.escribir()]
	return [_ahora().datos["ALIADO"][quien] + _ahora().datos.get("PORTON", []) + ([_ahora().datos["CONTESTA"]] if "CONTESTA" in _ahora().datos else []), func():
		_relevar(a)
		if _j.mapa == "altaguarda":
			(_j.mundo.get_node("Guarda") as Guarda).abrir(true)
			_j.camara.sacudir(0.1)
		seguir()]

# --- Hablar ---

## Con quién más se puede hablar aquí, aparte de los vecinos.
func otros() -> Array:
	return puntos + esperan

## Lo que dice y lo que pasa después, o [] si de esto no se encarga la crónica.
func charla(v: Node3D) -> Array:
	if v is Punto:
		var pide := _recado_de(v)
		return _recado(pide) if pide != "" else _de_aqui().mirar(v)
	if v is Aliado:
		var l := _ahora().heroe(v) if _ahora() else []
		return l if l else _con_heroe(v)
	if v == _j.maestro:
		var l := _con_maestro()
		if l:
			return l
	var aqui := _de_aqui()
	if _ahora() and _ahora() != aqui:
		var l := _ahora().fuera(v)
		if l:
			return l
	if aqui:
		var l := aqui.charla(v)
		if l:
			return l
	if _j.mision.espera_a() == v.nombre:       # la historia del cruce va primero
		return []
	var r := _recado_de(v)
	if r != "":
		return _recado(r)
	if _acabada() and v.nombre in Guardado.TRAS:
		return [Guardado.TRAS[v.nombre], Callable()]
	return aqui.parla(v) if aqui else []

## Si la historia ha terminado y lo que queda es vivir.
func _acabada() -> bool:
	return _j.partida.capitulo >= Mision.ULTIMO_CAPITULO and _paso() in [Mision.Paso.MAESTRIA, Mision.Paso.RONDA]

## Las cartas que abren cada capítulo y las palabras que lo cierran.
func _con_maestro() -> Array:
	for k in caps:
		if _paso() == Mision.Paso.MAESTRIA and _j.partida.capitulo == k.numero - 1:
			return [k.datos["CARTA"] + k.hero()["carta"], func():
				_j.partida.capitulo = k.numero
				k.abre()
				_j.interfaz.aviso("Capítulo %s: %s" % [ROMANOS[k.numero], k.titulo], 3.0)
				_j.sonido.aviso("logro")
				_j.mision.poner(k.viaje)]
		if _paso() == k.vuelta:
			return [k.hero()["cierra"], func():
				_j.partida.oficio.puntos += 1
				_j.partida.oficio.ganar(60 * k.numero)
				_j._celebrar()
				_j.interfaz.aviso("Capítulo %s completado" % ROMANOS[k.numero], 3.0)
				_j.mision.poner(Mision.Paso.MAESTRIA)
				k.cierre()]
	return []

# --- Recados ---

## El recado que toca con este vecino, o "".
func _recado_de(v: Node3D) -> String:
	if _j.partida.capitulo < 2 or (_ahora() and _ahora().en_prologo(_paso())):
		return ""
	for r in Recados.TODOS:
		var f: Dictionary = Recados.TODOS[r]
		var n: int = _j.partida.recados.get(r, 0)
		if n < f["pasos"].size() and (n > 0 or _se_ofrece(f)) and _es(v, f["pasos"][n][0]):
			return r
	return ""

func _se_ofrece(f: Dictionary) -> bool:
	var k: Capitulo = caps[f.get("capitulo", 2) - 2]
	return _j.partida.capitulo >= k.numero and (f["desde"] == 0 or k.salvado())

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
			l.add_to_group("senas")
			_senas[v] = l
		_senas[v].visible = v == meta or _recado_de(v) != ""

# --- Adónde ir ---

func meta() -> Node3D:
	if destino() == _j.mapa:
		return meta_aqui()
	var a := destino()
	if puertas.all(func(p): return p[0]["a"] != a):
		a = Mapas.TODOS[a].get("por", a)              # hay sitios a los que se llega por otro
	var mejor: Node3D = null
	for p in puertas:
		if p[0]["a"] == a and abierta(p[0]) and (mejor == null or p[1].position.distance_to(_j.jugador.position) < mejor.position.distance_to(_j.jugador.position)):
			mejor = p[1]
	return mejor if mejor else puertas[0][1]          # de un pueblo a otro se pasa por el cruce

func meta_aqui() -> Node3D:
	var k := _ahora()
	if _paso() == Mision.Paso.MAESTRIA or (k and _paso() == k.vuelta):
		return _j.maestro
	return k.meta_aqui(_paso()) if k and (k == _de_aqui() or k.destino(_paso()) == _j.mapa) else null

# --- Viajar ---

func _process(d: float) -> void:
	_aviso -= d
	if _j == null or not _j.jugando or _viajando or _j.interfaz.hablando() or not _j._rivales.is_empty() or not _j.jugador.vida.viva():
		return
	if _ahora() and _ahora() == _de_aqui():
		_ahora().tiempo(d)
	for p in puertas:
		var a: Vector3 = p[1].position - _j.jugador.position
		if Vector2(a.x, a.z).length() > PUERTA or _j.partida.capitulo > p[0].get("hasta", 99):
			continue
		if abierta(p[0]):
			_viajar(p[0])
		elif _aviso <= 0.0:
			_aviso = 6.0
			_j.interfaz.aviso(p[0]["cerrada"] if "cerrada" in p[0] else AVISOS_DE_PASO.get(_paso(), "Este camino aún no te lleva a ninguna parte" if _paso() == Mision.Paso.MAESTRIA or _ahora() else "Aún te queda algo que hacer en el valle"), 2.4)

func _viajar(f: Dictionary) -> void:
	_viajando = true
	_j.mandos.bloqueado = true
	_j.tactil.soltar()
	if _ahora() and _ahora().en_prologo(_paso()):
		_j.partida.paso = Mision.Paso.LLEGADA
	_j.partida.mapa = f["a"]
	_j.partida.escribir()
	Juego.viene_de = _j.mapa
	_j.menu.visible = true
	_j.menu._fondo.color.a = 0.0
	await _j.menu.fundido(func():
		Juego.directo = true
		get_tree().reload_current_scene())
