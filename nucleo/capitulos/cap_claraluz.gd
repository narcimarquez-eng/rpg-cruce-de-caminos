class_name CapClaraluz
extends Capitulo
## Capítulo V: la luz que también llegaba al fondo del lago, y de dónde viene Lyra. Textos en Claraluz.

const VIEJOS := {Mision.Paso.CRISTALES: Mision.Paso.TINTES, Mision.Paso.LY_CRISTALES: Mision.Paso.LY_HORNO}      ## de las partidas de antes
const COLORES := ["ambar", "verde", "azul"]
const PALIDO := 0.5            ## cuánto color queda al llegar
const NADA := 0.05
const PACIENCIA := 16          ## giros sin acierto antes de dar una pista

var colores := Colores.new()
var _giros := 0
var _luces: Array[Lucero] = []
var _bola: MeshInstance3D      ## el vidrio al final de la caña
var _calor := 0.0
var _soplados := 0
var _caldero: Node3D
var _echado := ""              ## lo que ya hay en el caldero
var _tenidas := 0
var _mezclando := false
var _bote: Bote
var _amarre := Node3D.new()    ## a donde se vuelve con la barca
var _boyas: Array[Node3D] = []
var _dadas: Array[int] = []    ## las que ya están encendidas
var _sombra: MeshInstance3D    ## la luz que sigue a la barca
var _hojas: Array[HojaGigante] = []
var _avisado := false
var _casto := false            ## ya ha contado lo de los faroles

func _init() -> void:
	numero = 5
	titulo = "El color del agua"
	mapa = "claraluz"
	datos = (Claraluz as Script).get_script_constant_map()
	viaje = Mision.Paso.VEGA
	vuelta = Mision.Paso.DESPEDIDA
	arreglado = Mision.Paso.PRISMA
	pro_desde = Mision.Paso.LY_VIOLANTE
	pro_sale = Mision.Paso.LY_SALIDA
	orden = [Mision.Paso.VEGA, Mision.Paso.VIOLANTE, Mision.Paso.CRISTALES, Mision.Paso.TINTES, Mision.Paso.BARCA, Mision.Paso.NENUFARES, Mision.Paso.ORILLA, Mision.Paso.PASARELA,
		Mision.Paso.ESPEJOS, Mision.Paso.NERTHUL, Mision.Paso.ROSETON, Mision.Paso.PRISMA, Mision.Paso.DESPEDIDA]
	pro_orden = [Mision.Paso.LY_VIOLANTE, Mision.Paso.LY_CRISTALES, Mision.Paso.LY_HORNO, Mision.Paso.LY_LUCES, Mision.Paso.LY_CEBO, Mision.Paso.LY_PELEA, Mision.Paso.LY_ADIOS, Mision.Paso.LY_SALIDA]

func siguiente(p: int) -> int:
	var n := super(p)
	return VIEJOS.get(n, n)

func lago() -> Lago:
	return j.mundo.get_node("Lago")

func entrar() -> void:
	j.add_child(colores)
	for a in [[Claraluz.VIDRIO_VERDE, "verde"], [Claraluz.VIDRIO_AZUL, "azul"]]:
		var v := c.punto("Vidrio", a[0], 0.6, "cristal")
		v.set_meta("color", a[1])
		_tenir(v, Lago.TONOS[a[1]])
		var h := Lucero.halo(Lago.TONOS[a[1]], 2.6)
		h.position.y = 0.5
		v.add_child(h)
	_tintoreria()
	_agua()
	c.punto("Caña", Claraluz.CANA)
	c.punto("La orilla", Claraluz.CEBO)
	for k in lago().espejos.size():
		var n := c.punto("Espejo", Vector2.ZERO)
		n.position = lago().espejos[k].position
		n.set_meta("cual", k)
	c.punto("La lente", Claraluz.LENTE, -PI / 2)
	c.punto("El rosetón", Claraluz.ROSETON)
	lago().alcanza.connect(_llega)
	if salvado() or (paso() in orden and not antes_de(Mision.Paso.ESPEJOS)):
		lago().tender()
	if salvado() or paso() == Mision.Paso.NERTHUL:
		for v in COLORES:
			lago().encender(v)
	if salvado():
		lago().encender("rosa")
	colores.poner(_quedan())

## Las tres tinas, el caldero y las telas ya teñidas.
func _tintoreria() -> void:
	for a in Claraluz.TINAS:
		var n := c.punto("Tina", a[0], 0.0, "tina")
		n.set_meta("tinte", a[1])
		_banar(n, Claraluz.TINTES[a[1]])
		var l := Label3D.new()
		l.text = a[2]
		l.font = load(Tema.TITULAR)
		l.font_size = 64
		l.pixel_size = 0.0045
		l.outline_size = 16
		l.outline_modulate = Tema.FONDO
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.visibility_range_end = 18.0
		l.position.y = 1.9
		l.add_to_group("senas")
		n.add_child(l)
	_caldero = load(Aldea.RUTA + "tina.glb").instantiate()
	GestorMateriales.vestir(_caldero, true)
	_caldero.position = j._suelo(Claraluz.CALDERO)
	_caldero.scale = Vector3(1.35, 0.95, 1.35)
	j.mundo.add_child(_caldero)
	_banar(_caldero, Color(0.55, 0.53, 0.50))
	if salvado() or (paso() in orden and not antes_de(Mision.Paso.BARCA)):
		for q in Claraluz.ENCARGOS:
			_tender_tela(q)

## Pinta lo que en la pieza es de «tinte».
func _banar(n: Node3D, tono: Color) -> void:
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i).resource_name == "tinte":
				var m: StandardMaterial3D = GestorMateriales.superficie("tinte", true).duplicate()
				m.albedo_color = tono
				m.emission_enabled = true           # se distingue aunque todo esté pálido
				m.emission = tono
				m.emission_energy_multiplier = 0.35
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				mi.set_surface_override_material(i, m)

func _tender_tela(tono: String) -> void:
	var o: Node3D = load(Aldea.RUTA + "pano.glb").instantiate()
	GestorMateriales.vestir(o, true)
	_banar(o, Claraluz.TINTES[tono])
	o.position = j._suelo(Vector2(78, -41)) + Vector3(-2.4 + 2.4 * Claraluz.ENCARGOS.find(tono), 3.05, -0.1)
	j.mundo.add_child(o)

## La barca, los faroles del agua y las hojas de la laguna.
func _agua() -> void:
	_bote = Bote.new(j.jugador, j.terreno)
	_bote.position = Vector3(PlanoClaraluz.BARCA.x, 0, PlanoClaraluz.BARCA.y)
	_bote.rotation.y = -PI / 2
	_bote.orillas = [[PlanoClaraluz.BARCA, 4.5, Vector2(PlanoClaraluz.EMBARCADERO[0] - 11.0, PlanoClaraluz.EMBARCADERO[1]), 0.64], [PlanoClaraluz.ISLOTE, 12.5, Vector2.INF, -9.0]]
	_bote.estorba = func(p: Vector2) -> bool:
		return (absf(p.x - PlanoClaraluz.PASARELA[0]) < 3.0 and p.y > -11.5) or (p.x > PlanoClaraluz.EMBARCADERO[0] - 13.4 and absf(p.y - PlanoClaraluz.EMBARCADERO[1]) < 2.2)
	_bote.embarca.connect(_a_bordo)
	_bote.atraca.connect(_en_tierra)
	j.add_child(_bote)
	c.puntos.append(_bote)
	_amarre.position = Vector3(PlanoClaraluz.BARCA.x, 0.4, PlanoClaraluz.BARCA.y)
	j.mundo.add_child(_amarre)
	for b in PlanoClaraluz.BOYAS:
		var o: Node3D = load(Aldea.RUTA + "boya.glb").instantiate()
		GestorMateriales.vestir(o, true)
		o.position = Vector3(b.x, 0, b.y)
		j.mundo.add_child(o)
		_boyas.append(o)
	if salvado() or (paso() in orden and not antes_de(Mision.Paso.NENUFARES)):
		for i in _boyas.size():
			_encender_boya(i)
	for h in PlanoClaraluz.HOJAS:
		var o := HojaGigante.new(j.jugador)
		o.position = Vector3(h.x, 0, h.y)
		o.firme = salvado() or (paso() in orden and not antes_de(Mision.Paso.ORILLA))
		j.mundo.add_child(o)
		_hojas.append(o)

func _encender_boya(i: int) -> void:
	_dadas.append(i)
	for mi: MeshInstance3D in _boyas[i].find_children("*", "MeshInstance3D", true, false):
		for k in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(k).resource_name == "vidrio_boya":
				var m := StandardMaterial3D.new()
				m.albedo_color = Color(1.0, 0.72, 0.35)
				m.emission_enabled = true
				m.emission = Color(1.0, 0.66, 0.28)
				m.emission_energy_multiplier = 1.8
				mi.set_surface_override_material(k, m)
	var h := Lucero.halo(Color(1.0, 0.68, 0.3), 3.6)
	h.position.y = 1.15
	_boyas[i].add_child(h)
	var r := Lucero.halo(Color(1.0, 0.6, 0.22), 7.0, true)        # su reflejo
	r.position.y = 0.05
	_boyas[i].add_child(r)

func _tenir(n: Node3D, tono: Color) -> void:
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i).resource_name == "cristal":
				mi.set_surface_override_material(i, GestorMateriales.vidrio(tono))

## Cuánto queda de cada color, según por dónde vaya la historia: x ámbar, y verde, z azul.
func _quedan() -> Vector3:
	if salvado():
		return Colores.TODOS
	var p := paso()
	if p == Mision.Paso.BARCA:
		return Vector3(NADA, PALIDO, PALIDO)
	if p == Mision.Paso.NENUFARES:
		return Vector3(NADA, NADA, PALIDO)
	if p in [Mision.Paso.ORILLA, Mision.Paso.PASARELA, Mision.Paso.ROSETON]:
		return Vector3.ONE * NADA
	if p in [Mision.Paso.ESPEJOS, Mision.Paso.NERTHUL]:
		var v := Vector3.ONE * NADA
		for q in lago().encendidas:
			if q in COLORES:
				v[COLORES.find(q)] = 1.0
		return v
	return Vector3.ONE * PALIDO

func llegada(p: int) -> Array:
	match p:
		Mision.Paso.LY_VIOLANTE: return Claraluz.PRO_LLEGA
		Mision.Paso.VIOLANTE: return hero()["llega"]
	return []

# --- Las escenas ---

func _p(x: float, alto: float, z: float) -> Vector3:
	return Vector3(x, maxf(j.terreno.altura(x, z), 0.0) + alto, z)

func escena(p: int) -> Array:
	match p:
		Mision.Paso.LY_VIOLANTE:
			return [{"de": [_p(56, 15, 30), _p(20, 2, 0)], "a": [_p(50, 12, 27), _p(14, 2, -4)], "titulo": "Claraluz", "texto": "El pueblo del vidrio, a la orilla del lago. En ningún sitio había tantos colores."},
				{"de": [_p(-17, 7, 6), _p(-17, 6, -30)], "a": [_p(-17, 6, 0), _p(-17, 6.5, -30)], "texto": "Su tesoro era el rosetón de la ermita, una ventana redonda. La noche de la grieta se rompió, y los colores empezaron a apagarse."},
				{"de": [_p(38.6, 2.4, 13), _p(32, 1.9, 4)], "a": [_p(37, 2.2, 11.4), _p(32, 1.8, 5)], "texto": "Lyra aprende a hacer vidrio con Violante. Y desde hace unos días, Violante olvida cosas."}]
		Mision.Paso.LY_CEBO:
			return [{"de": [_p(-44, 3.4, 30), _p(-36, 0.2, 14)], "a": [_p(-42.6, 2.4, 28), _p(-36, 0.2, 12)], "texto": "Algo grande se mueve bajo el agua, hacia la luz de los frascos.", "dura": 4.8, "hace": _asoma}]
		Mision.Paso.VIOLANTE:
			return [{"de": [_p(112, 8, 6), _p(80, 3, 10)], "a": [_p(105, 6.5, 6.4), _p(78, 3, 10)], "titulo": "Capítulo V: El color del agua", "texto": "Claraluz era el pueblo de los colores. Hoy parece un dibujo sin pintar."},
				{"de": [_p(4, 11, 14), _p(-17, 5, -22)], "a": [_p(0, 9, 8), _p(-17, 6, -24)], "texto": "En la ermita del lago había una gran ventana redonda. Se rompió, y sus tres vidrios cayeron lejos."},
				{"de": [_p(44, 7, 48), _p(38, 0.5, 70)], "a": [_p(42, 5.5, 50), _p(38, 0.5, 71)], "texto": "Tu misión: encontrar el vidrio ámbar, el verde y el azul, y devolver la luz a la ermita."}]
		Mision.Paso.ESPEJOS:
			return [{"de": [_p(-13.4, 3.6, 13), _p(-8, 1.6, 0)], "a": [_p(-12.4, 3.0, 9), _p(-8, 1.0, -2)], "texto": "La tabla baja de golpe. Después de tanto tiempo, se puede volver a la ermita.", "dura": 4.4}]
		Mision.Paso.NERTHUL:
			return [{"de": [_p(-27, 4.0, -8), _p(-41, 1.8, -13)], "a": [_p(-30.5, 2.6, -10), _p(-41, 2.0, -13)], "texto": "Nerthul, el que vive en el fondo. Ha visto luz en la ermita y ha subido a buscarla.", "dura": 5.0}]
		Mision.Paso.ROSETON:
			return [{"de": [_p(-12.4, 5, -13), _p(-17, 6.5, -30)], "a": [_p(-13.2, 5.6, -16), _p(-17, 7, -30)], "texto": "El rosetón se enciende, entero otra vez.", "dura": 4.0},
				{"de": [_p(47, 13, 15), _p(14, 2, -2)], "a": [_p(52, 16, 20), _p(12, 2, -4)], "texto": "Y Claraluz recupera sus colores.", "dura": 5.0}]
	return []

## La luz de Nerthul, que pasa por debajo del agua.
func _asoma() -> void:
	var h := Lucero.halo(Color(0.45, 0.85, 1.0), 9.0, true)
	h.position = Vector3(-34, 0.07, 2)
	j.mundo.add_child(h)
	j.sonido.aviso("caida", -8.0)
	var t := j.create_tween()
	t.tween_property(h, "position", Vector3(-37, 0.07, 16), 3.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(h, "scale", Vector3.ONE * 0.05, 0.9)
	t.tween_callback(h.queue_free)

## Quien se ha adelantado y espera en la pasarela, o "".
func adelantado() -> String:
	if not antes_de(Mision.Paso.ESPEJOS):
		return ""
	for quien in ["lyra", "aelis", "darian", "zuri"]:
		if quien != j.partida.heroe and quien != j.partida.aliado:
			return quien
	return ""

func montar(p: int) -> void:
	for n in c.puntos:
		match n.nombre:
			"Vidrio":
				n.activo = p == (Mision.Paso.BARCA if n.get_meta("color") == "verde" else Mision.Paso.NENUFARES)
				n.visible = en_prologo(p) == false and not salvado() and antes_de(Mision.Paso.NENUFARES if n.get_meta("color") == "verde" else Mision.Paso.ORILLA)
			"Tina":
				n.activo = p == Mision.Paso.TINTES and j.partida.has_meta("agueda")
			"Caña":
				n.activo = p == Mision.Paso.LY_HORNO
			"La orilla":
				n.activo = p == Mision.Paso.LY_CEBO
			"Barca", "Tierra":
				n.activo = salvado() or (p in orden and not antes_de(Mision.Paso.BARCA))
			"Espejo", "La lente":
				n.activo = p == Mision.Paso.ESPEJOS or salvado()
			"El rosetón":
				n.activo = p == Mision.Paso.ROSETON
	match p:
		Mision.Paso.VEGA, Mision.Paso.CRISTALES, Mision.Paso.LY_CRISTALES:
			c.seguir()
		Mision.Paso.LY_HORNO:
			_encender_cana()
		Mision.Paso.LY_LUCES:
			_soltar_luces()
		Mision.Paso.ORILLA:
			pelea(p, Claraluz.TRAS_ORILLA)
		Mision.Paso.LY_PELEA:
			pelea(p, Claraluz.PRO_SALE)
		Mision.Paso.PASARELA:
			c.esperar(adelantado(), Claraluz.PUESTO_ALIADO, -0.5)
			c.quien_espera().set_meta("adelantado", true)
		Mision.Paso.ESPEJOS:
			lago().tender(true)
			j.sonido.en("golpe", Vector3(-8, 1, 2), 2.0, 0.6)
			for k in lago().estado.size():          # al volver a empezar, como al principio
				if lago().estado[k] != PlanoClaraluz.ESPEJOS[k][2]:
					lago().girar(k)
		Mision.Paso.NERTHUL:
			jefe(p, "Nerthul, el que subió a mirar")
			refuerza("Nerthul mueve su luz, y el agua responde")
			c.jefe.provocado.connect(func(si: bool):
				if si and colores.ahora.x > 0.5:
					j.interfaz.aviso("Nerthul se bebe los colores", 2.2)
					j.sonido.aviso("vidrio", -2.0)
					lago().apagar()
					colores.poner(Vector3.ONE * NADA, 1.4))

func charla(v: Node3D) -> Array:
	if v.nombre == "Violante":
		match paso():
			Mision.Paso.LY_VIOLANTE:
				return [Claraluz.PRO_VIOLANTE, c.seguir]
			Mision.Paso.LY_ADIOS:
				return [Claraluz.PRO_ADIOS, c.seguir]
			Mision.Paso.VIOLANTE:
				return [hero()["violante"] + Claraluz.AYUDA, c.seguir]
			Mision.Paso.PRISMA:
				return [Claraluz.PREMIO, func():
					j.partida.oficio.puntos += 1
					j.partida.oficio.ganar(220)
					j.dar_reliquia("prisma")
					c.seguir()]
	if v.nombre == "Águeda" and paso() == Mision.Paso.TINTES and not j.partida.has_meta("agueda"):
		return [Claraluz.AGUEDA, func():
			j.partida.set_meta("agueda", true)
			montar(paso())
			c.senalar()
			j.interfaz.aviso(Claraluz.PIDE[Claraluz.ENCARGOS[0]], 3.0)]
	if v.nombre == "Casto" and paso() == Mision.Paso.BARCA:
		_casto = true
		return [Claraluz.CASTO, c.senalar]
	return []

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Caña":
			return [[], _soplar]
		"Tina":
			return [[], _echar.bind(n.get_meta("tinte"))]
		"Barca":
			if _bote.a_bordo:
				return [[], _bote.bajar]
			if paso() == Mision.Paso.BARCA and not _casto:
				_casto = true
				return [Claraluz.CASTO, _embarcar]
			return [[], _embarcar]
		"La orilla":
			return [Claraluz.PRO_CEBO.slice(0, 1), func():
				for i in 3:
					_frasco(j._suelo(Claraluz.CEBO + Vector2(0.4 * (i - 1), -1.0 - 0.2 * (i % 2))), COLORES[i])
				await j.rodar(escena(Mision.Paso.LY_CEBO))
				j._contar("", Claraluz.PRO_CEBO.slice(1), c.seguir)]
		"Vidrio":
			var verde: bool = n.get_meta("color") == "verde"
			if verde and _dadas.size() < _boyas.size():
				return [[Claraluz.FALTAN], Callable()]
			return [Claraluz.VERDE if verde else Claraluz.AZUL, func():
				_coger(n.get_meta("color"), n.global_position)
				for h in _hojas:
					h.firme = not verde
				c.seguir()
				colores.poner(_quedan(), 1.6)]
		"Espejo":
			return [[], girar.bind(n.get_meta("cual"))]
		"La lente":
			return [[Claraluz.MIRA_LENTE], func():
				n.set_meta("leido", true)
				n.activo = false]
		"El rosetón":
			return [hero()["roseton"], _devolver]
	return [hero()["nerthul"], responde]

func _coger(color: String, donde: Vector3) -> void:
	j.sonido.en("vidrio", donde, 3.0)
	j.particulas.fulgor(donde + Vector3.UP * 0.6, Lago.TONOS[color], true)
	j.partida.oficio.ganar(80)

# --- Prólogo: soplar vidrio y atrapar luces ---

func _encender_cana() -> void:
	_bola = MeshInstance3D.new()
	var e := SphereMesh.new()
	e.radius = 0.15
	e.height = 0.3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	e.material = m
	_bola.mesh = e
	_bola.position = j._suelo(Claraluz.BANCO) + Vector3(1.3, 1.1, 0)
	j.mundo.add_child(_bola)
	_bola.add_child(Lucero.halo(Color(1.0, 0.6, 0.15), 1.6))
	_calor = 0.0

## De 0, frío y oscuro, a 1, amarillo y brillante.
func _brilla() -> float:
	return 0.5 - 0.5 * cos(_calor / Claraluz.SOPLOS[mini(_soplados, 2)] * TAU)

func _soplar() -> void:
	if _bola == null or _bola.scale.x > 1.5:
		return
	if not _avisado:
		_avisado = true
		_calor = 0.0
		j.interfaz.aviso(Claraluz.SOPLA_AYUDA, 3.4)
		return
	if _brilla() < 0.72:
		j.sonido.en("toque", _bola.global_position, 0.0, 0.7)
		j.interfaz.aviso(Claraluz.SOPLA_FRIO, 1.4)
		return
	_soplados += 1
	var b := _bola
	j.sonido.en("vidrio", b.global_position, 2.0)
	j.particulas.fulgor(b.global_position, Color(1.0, 0.75, 0.3), true)
	j.interfaz.aviso(Claraluz.SOPLA_BIEN[_soplados - 1], 1.4)
	var t := j.create_tween()
	t.tween_property(b, "scale", Vector3.ONE * 2.1, 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		_frasco(j._suelo(Claraluz.BANCO) + Vector3(-0.5 + 0.35 * _soplados, 0.78, 0.22), "")
		b.scale = Vector3.ONE
		_calor = 0.0
		if _soplados == Claraluz.SOPLOS.size():
			_bola = null
			b.queue_free()
			j.sonido.aviso("logro")
			j._contar("", Claraluz.PRO_FRASCOS, c.seguir))

func _frasco(en: Vector3, color: String) -> void:
	var o: Node3D = load(Aldea.RUTA + "frasco.glb").instantiate()
	GestorMateriales.vestir(o, true)
	o.position = en
	j.mundo.add_child(o)
	if color:
		var h := Lucero.halo(Lago.TONOS[color], 1.3)
		h.position.y = 0.16
		o.add_child(h)
		h.add_to_group("cebo")

func _soltar_luces() -> void:
	for a in Claraluz.LUCES:
		var l := Lucero.new(Lago.TONOS[a[1]], j.jugador, j.terreno, a[0])
		l.quieta = func(): return j.interfaz.hablando()
		l.cogida.connect(func():
			_luces.erase(l)
			j.particulas.fulgor(l.global_position, l.color, true)
			j.sonido.en("vidrio", l.global_position, 2.0, 1.2)
			l.queue_free()
			c.senalar()
			if _luces:
				j.interfaz.aviso(Claraluz.LUZ_COGIDA % [a[2], 3 - _luces.size()], 1.8)
				return
			j.sonido.aviso("logro")
			j._contar("", Claraluz.PRO_LUCES, c.seguir))
		j.mundo.add_child(l)
		_luces.append(l)

# --- La tintorería ---

func _echar(tono: String) -> void:
	if _mezclando:
		return
	var donde := _caldero.global_position + Vector3.UP
	if tono == _echado:
		j.interfaz.aviso("Ya has echado %s. Elige otro." % tono, 1.6)
		return
	j.sonido.en("caida", donde, -6.0, 1.5)
	j.particulas.fulgor(donde, Claraluz.TINTES[tono], false)
	if _echado == "":
		_echado = tono
		_banar(_caldero, Claraluz.TINTES[tono])
		j.interfaz.aviso("%s… ¿y qué más?" % tono.capitalize(), 1.6)
		return
	var l := [_echado, tono]
	l.sort()
	var sale: String = Claraluz.MEZCLAS["%s+%s" % l]
	_echado = ""
	_mezclando = true
	_banar(_caldero, Claraluz.TINTES[sale])
	j.particulas.fulgor(donde, Claraluz.TINTES[sale], true)
	var bien: bool = sale == Claraluz.ENCARGOS[_tenidas]
	j.sonido.aviso("logro" if bien else "toque")
	j.interfaz.aviso("¡%s!" % sale.capitalize() if bien else Claraluz.MAL % sale, 1.8)
	if bien:
		_tenidas += 1
		_tender_tela(sale)
	await j.get_tree().create_timer(1.6, false).timeout
	_mezclando = false
	_banar(_caldero, Color(0.55, 0.53, 0.50))
	if not bien:
		return
	if _tenidas < Claraluz.ENCARGOS.size():
		j.interfaz.aviso(Claraluz.PIDE[Claraluz.ENCARGOS[_tenidas]], 2.6)
		return
	j._contar("Águeda", Claraluz.TENIDAS, func():
		_coger("ambar", j.jugador.global_position + Vector3.UP * 0.6)
		c.seguir()
		colores.poner(_quedan(), 1.6))

# --- La barca ---

func _embarcar() -> void:
	_bote.pasaje = c.compania.duplicate()
	_bote.subir()

func _a_bordo() -> void:
	j.sonido.aviso("caida", -8.0)
	if not _avisado:
		_avisado = true
		j.interfaz.aviso(Claraluz.BARCA_AYUDA, 3.0)
	if _sombra == null and paso() in orden and antes_de(Mision.Paso.ORILLA):
		_sombra = Lucero.halo(Color(0.45, 0.85, 1.0), 6.5, true)
		_sombra.position = _bote.position + Vector3(-14, 0.06, 3)
		j.mundo.add_child(_sombra)
	c.senalar()

func _en_tierra(_donde: int) -> void:
	if _sombra:
		_sombra.queue_free()
		_sombra = null
	c.senalar()

func tiempo(d: float) -> void:
	match paso():
		Mision.Paso.LY_HORNO:
			if _bola and _bola.scale.x == 1.0:
				_calor += d
				var k := _brilla()
				var m: StandardMaterial3D = (_bola.mesh as SphereMesh).material
				m.albedo_color = Color(0.28, 0.03, 0.01).lerp(Color(1.0, 0.30, 0.03), minf(k * 1.6, 1.0)).lerp(Color(1.0, 0.92, 0.45), smoothstep(0.62, 0.8, k))
				(_bola.get_child(0) as Node3D).scale = Vector3.ONE * (0.25 + 1.1 * smoothstep(0.5, 0.85, k))
		Mision.Paso.BARCA:
			for i in _boyas.size():
				if not i in _dadas and _bote.a_bordo and _boyas[i].position.distance_to(_bote.position) < 5.5:
					_encender_boya(i)
					j.sonido.en("luz", _boyas[i].position, 2.0)
					j.interfaz.aviso("Faroles encendidos: %d de %d" % [_dadas.size(), _boyas.size()], 1.6)
					c.senalar()
		Mision.Paso.NENUFARES:
			var p := j.jugador.position
			if Vector2(p.x, p.z).distance_to(PlanoClaraluz.LAGUNA) > 22.0:
				return
			if not _avisado or p.z < 52.5 and _avisado and not _hojas[0].has_meta("dicho"):
				_hojas[0].set_meta("dicho", true)
				_avisado = true
				j.interfaz.aviso(Claraluz.SALTOS_AYUDA, 3.0)
			for a in c.compania:            # quien va contigo espera en la orilla
				a.plantado = j._suelo(Vector2(35.4, 49.0))
			if p.y < -0.62:
				j.sonido.aviso("caida", -4.0)
				j.particulas.polvo(p + Vector3.UP * 0.5, 1.2)
				j.interfaz.aviso(Claraluz.AL_AGUA, 1.6)
				j.jugador.position = j._suelo(Vector2(38, 50.2))
				j.jugador.velocity = Vector3.ZERO
				j.jugador._firme = j.jugador.position
				j.jugador.reset_physics_interpolation()
		Mision.Paso.ORILLA:
			for a in c.compania:
				a.plantado = Vector3.INF
	if _sombra:                             # va detrás, debajo del agua, y nunca se acerca del todo
		var a := _bote.position - _sombra.position
		a.y = 0.0
		if a.length() > 6.5:
			_sombra.position += a.normalized() * minf(a.length() - 6.5, 4.6) * d
		_sombra.scale = Vector3.ONE * (1.0 + 0.12 * sin(Time.get_ticks_msec() * 0.002))

# --- Los espejos ---

func girar(i: int) -> void:
	_giros += 1
	j.sonido.en("vidrio", lago().espejos[i].global_position + Vector3.UP, -4.0, 1.0 + 0.08 * i)
	lago().girar(i)
	if paso() == Mision.Paso.ESPEJOS and _giros == PACIENCIA:
		_giros = 0
		j.interfaz.aviso("Mira dónde muere el rayo, y gira el último espejo que toca", 3.0)

func _llega(color: String) -> void:
	if paso() != Mision.Paso.ESPEJOS:
		return
	_giros = 0
	lago().encender(color, 1.4)
	colores.poner(_quedan(), 1.8)
	j.partida.oficio.ganar(70)
	j.sonido.aviso("luz", -3.0)
	j.sonido.aviso("logro", -8.0)
	j.interfaz.aviso({"ambar": "Vuelve el ámbar", "verde": "Vuelve el verde", "azul": "Vuelve el azul"}[color], 2.2)
	var van := lago().encendidas.size()
	_espejos(false)
	await j.get_tree().create_timer(2.4, false).timeout
	if van == COLORES.size():
		c.seguir()
		return
	var a: Dictionary = Claraluz.ACUDEN[van - 1]
	j.interfaz.aviso(a["grito"], 2.6)
	j.cuadrilla.clear()
	j._tras_pelea = func():
		j.interfaz.aviso("Quedan %d vidrieras" % (COLORES.size() - van) if van == 1 else "Queda una vidriera", 2.2)
		_espejos(true)
	for r in a["quien"]:
		c.acude(r, PlanoClaraluz.NAVE + Vector2(0, 5.0))

func _espejos(si: bool) -> void:
	for n in c.puntos:
		if n.nombre in ["Espejo", "La lente"]:
			n.activo = si and not n.has_meta("leido")

# --- El rosetón ---

func _devolver() -> void:
	for v in COLORES + ["rosa"]:
		lago().encender(v, 2.6)
	j.sonido.aviso("luz", 0.0)
	j.particulas.fulgor(j.jugador.global_position + Vector3.UP * 2.0, Color(0.72, 0.45, 1.0), true)
	j.camara.sacudir(0.1)
	colores.poner(Vector3.ONE * 1.35, 4.5)          # al principio, casi demasiado
	await j.rodar(escena(Mision.Paso.ROSETON))
	c.seguir()
	colores.poner(Colores.TODOS, 5.0)
	j._contar("", Claraluz.SELLOS, func(): pass)

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.VIOLANTE, Mision.Paso.PRISMA, Mision.Paso.LY_VIOLANTE, Mision.Paso.LY_ADIOS:
			return j.vecino("Violante")
		Mision.Paso.LY_HORNO:
			return sin_leer("Caña")
		Mision.Paso.LY_LUCES:
			return _luces[0] if _luces else null
		Mision.Paso.LY_CEBO:
			return sin_leer("La orilla")
		Mision.Paso.TINTES:
			return _caldero if j.partida.has_meta("agueda") else j.vecino("Águeda") as Node3D
		Mision.Paso.BARCA:
			if not _bote.a_bordo:
				return _vidrio("verde") if _en_islote() else _bote as Node3D
			for i in _boyas.size():
				if not i in _dadas:
					return _boyas[i]
			return _vidrio("verde")
		Mision.Paso.NENUFARES:
			if _bote.a_bordo:
				return _amarre
			return _bote as Node3D if _en_islote() else _vidrio("azul")
		Mision.Paso.PASARELA:
			return c.quien_espera()
		Mision.Paso.ESPEJOS:
			return sin_leer("La lente")
		Mision.Paso.ROSETON:
			for n in c.puntos:
				if n.nombre == "El rosetón":
					return n
	return null

func _vidrio(color: String) -> Node3D:
	for n in c.puntos:
		if n.nombre == "Vidrio" and n.get_meta("color") == color:
			return n
	return null

func _en_islote() -> bool:
	return Vector2(j.jugador.position.x, j.jugador.position.z).distance_to(PlanoClaraluz.ISLOTE) < 13.0
