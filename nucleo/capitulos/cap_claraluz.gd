class_name CapClaraluz
extends Capitulo
## Capítulo V: la luz que también llegaba al fondo del lago, y de dónde viene Lyra. Textos en Claraluz.

const COLORES := ["ambar", "verde", "azul"]
const PALIDO := 0.5            ## cuánto color queda al llegar
const NADA := 0.05
const PACIENCIA := 16          ## giros sin acierto antes de dar una pista

var colores := Colores.new()
var _giros := 0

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

func lago() -> Lago:
	return j.mundo.get_node("Lago")

func entrar() -> void:
	j.add_child(colores)
	letreros(Claraluz.CRISTALES, "Vidrio", "cristal")
	var i := 0
	for n in c.puntos:
		if n.nombre == "Vidrio":
			n.set_meta("color", Claraluz.CRISTALES[i][3])
			_tenir(n, Lago.TONOS[Claraluz.CRISTALES[i][3]])
			i += 1
	for k in lago().espejos.size():
		var n := c.punto("Espejo", Vector2.ZERO)
		n.position = lago().espejos[k].position
		n.set_meta("cual", k)
	c.punto("La lente", Claraluz.LENTE, -PI / 2)
	c.punto("El rosetón", Claraluz.ROSETON)
	lago().alcanza.connect(_llega)
	if salvado() or (paso() > Mision.Paso.PASARELA and paso() <= vuelta):
		lago().tender()
	if salvado() or paso() == Mision.Paso.NERTHUL:
		for v in COLORES:
			lago().encender(v)
	if salvado():
		lago().encender("rosa")
	colores.poner(_quedan())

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
	if p == Mision.Paso.CRISTALES:
		var v := Vector3.ONE * PALIDO
		for n in c.puntos:
			if n.has_meta("leido"):
				v[COLORES.find(n.get_meta("color"))] = NADA
		return v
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

## Quien se ha adelantado y espera en la pasarela, o "".
func adelantado() -> String:
	if paso() < viaje or paso() > Mision.Paso.PASARELA:
		return ""
	for quien in ["lyra", "aelis", "darian", "zuri"]:
		if quien != j.partida.heroe and quien != j.partida.aliado:
			return quien
	return ""

func montar(p: int) -> void:
	for n in c.puntos:
		match n.nombre:
			"Vidrio":
				n.activo = p in [Mision.Paso.CRISTALES, Mision.Paso.LY_CRISTALES] and not n.has_meta("leido")
				n.visible = p <= Mision.Paso.CRISTALES or en_prologo(p) if not salvado() else false
			"Espejo", "La lente":
				n.activo = p == Mision.Paso.ESPEJOS or salvado()
			"El rosetón":
				n.activo = p == Mision.Paso.ROSETON
	match p:
		Mision.Paso.VEGA:
			c.seguir()
		Mision.Paso.ORILLA:
			pelea(p)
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
			Mision.Paso.VIOLANTE:
				return [hero()["violante"] + (Claraluz.ENCARGO_LYRA if j.partida.heroe == "lyra" else Claraluz.ENCARGO), c.seguir]
			Mision.Paso.PRISMA:
				return [Claraluz.PREMIO, func():
					j.partida.oficio.puntos += 1
					j.partida.oficio.ganar(220)
					j.dar_reliquia("prisma")
					c.seguir()]
	return []

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Vidrio":
			if paso() == Mision.Paso.LY_CRISTALES:
				return [[Claraluz.PRO_CRISTALES[COLORES.find(n.get_meta("color"))]], func():
					j.sonido.en("vidrio", n.global_position, 0.0)
					leer(n, [Mision.Paso.LY_CRISTALES], 3, c.seguir)
					n.activo = false]
			return [[n.get_meta("texto")], func():
				j.sonido.en("vidrio", n.global_position, 3.0)
				j.particulas.fulgor(n.global_position + Vector3.UP * 0.6, Lago.TONOS[n.get_meta("color")], true)
				leer(n, [Mision.Paso.CRISTALES], 3, c.seguir)
				n.activo = false
				n.visible = false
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
	j.interfaz.aviso("Claraluz recupera sus colores", 3.4)
	c.seguir()
	colores.poner(Vector3.ONE * 1.35, 2.6)          # al principio, casi demasiado
	await j.get_tree().create_timer(5.0, false).timeout
	if j.interfaz.hablando():
		await j.get_tree().create_timer(4.0, false).timeout
	colores.poner(Colores.TODOS, 5.0)
	j._contar("", Claraluz.SELLOS, func(): pass)

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.VIOLANTE, Mision.Paso.PRISMA, Mision.Paso.LY_VIOLANTE:
			return j.vecino("Violante")
		Mision.Paso.CRISTALES, Mision.Paso.LY_CRISTALES:
			return sin_leer("Vidrio")
		Mision.Paso.PASARELA:
			return c.quien_espera()
		Mision.Paso.ESPEJOS:
			return sin_leer("La lente")
		Mision.Paso.ROSETON:
			for n in c.puntos:
				if n.nombre == "El rosetón":
					return n
	return null
