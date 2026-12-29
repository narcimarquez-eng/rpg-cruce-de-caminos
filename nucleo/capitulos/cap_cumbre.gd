class_name CapCumbre
extends Capitulo
## Capítulo VIII y último: las promesas de los cuatro pueblos, la armadura que pagan entre todos y el Coloso. Textos en Guardado.

const AVISA_ENCIERRO := "¡Rompe los cristales!"
var _en_plato: Array = []
var _presos := {}                      ## número de cárcel → compañero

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

func cumbre() -> Cumbre:
	return j.mundo.get_node("Cumbre")

func reparte() -> bool:
	return j.partida.capitulo >= numero and (j.mapa == mapa or (paso() >= Mision.Paso.SUBE and paso() < vuelta))

func preparar() -> void:
	j.partida.juntos = Heroes.ORDEN.filter(func(h): return h != j.partida.heroe)

func revive() -> Vector2:
	return Guardado.REVIVE.get(paso(), Vector2.INF) if j.mapa == mapa else Vector2.INF

func _hecho(p: int) -> bool:
	return salvado() or (paso() > p and paso() <= vuelta)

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
		j._leer(["eco", "zorro"])
		j._reunir({"donde": t["donde"], "quien": t["tropa"]}, 1.0, func(_t: Dictionary):
			j.interfaz.aviso("Las cosas vuelven a caer hacia abajo", 2.2)
			j.partida.oficio.ganar(t["exp"])
			j.interfaz.objetivo("Habla con " + t["quien"])
			c.senalar())
		j.interfaz.objetivo(t["meta"])
	elif l:
		j.interfaz.objetivo("Promesas: %d de 4. Falta %s" % [4 - l.size(), ", ".join(l.map(func(m): return Mapas.TODOS[m]["nombre"]))])

func _limpio() -> bool:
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
	if _hecho(Mision.Paso.BALANZA):
		k.tender()
		_en_plato = [0, 1, 3]
		k.pesar(_en_plato)
	if _hecho(Mision.Paso.COLOSO):
		k.completar()
	if _hecho(Mision.Paso.SOLTAR):
		k.amanecer()
		(j.mundo.get_node("Salida") as Grieta).mostrar(true)
		if j.ronda().get("mapa") != mapa or paso() != Mision.Paso.RONDA:
			_sentar()

## Cuando todo ha acabado, sigue ahí. Se le puede hablar.
func _sentar() -> void:
	var m: Node3D = load("res://assets/modelos/entidades/coloso.glb").instantiate()
	GestorMateriales.vestir(m, true)
	m.position = j._suelo(PlanoCumbre.LECHO)
	j.add_child(m)
	var ap: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]
	ap.get_animation("Rendido").loop_mode = Animation.LOOP_LINEAR
	ap.play("Rendido")
	var n := c.punto("El Coloso", PlanoCumbre.LECHO + Vector2(0, 3.4))
	n.set_meta("jefe", true)
	cumbre()._poste(m.position, 2.2, 4.0)

func llegada(p: int) -> Array:
	return hero()["llega"] if p == Mision.Paso.SUBE and j.mapa == mapa else []

func montar(p: int) -> void:
	for n in c.puntos:
		if n.nombre in ["Pesa", "Balanza"]:
			n.activo = p == Mision.Paso.BALANZA
	match p:
		Mision.Paso.SUBE:
			c.seguir.call_deferred()
		Mision.Paso.GUARDAS, Mision.Paso.COLOSO:
			if p == Mision.Paso.GUARDAS:
				pelea(p)
				return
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

func charla(_v: Node3D) -> Array:
	return []

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Pesa":
			return [[], _mover.bind(n)]
		"Balanza":
			return [Guardado.ESPEJO, func(): pass]
		"Prisión":
			return [[], func(): _soltar(n.get_meta("cual"))]
		"El Coloso":
			if paso() != Mision.Paso.SOLTAR:
				return [Guardado.CABINA, func(): pass]
			return [Guardado.ESTA_TODO + hero()["suelta"] + Guardado.SOLTAR, _amanecer]
	return [hero()["jura"] + Guardado.JURAMENTO, _jurar]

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
	cumbre().amanecer(true)
	cumbre().soltar()
	(j.mundo.get_node("Salida") as Grieta).abrir()
	j.sonido.aviso("trino", 0.0)
	j.sonido.aviso("luz", -2.0)
	j._celebrar()
	c.seguir()

## El último ascenso, y el final.
func cierre() -> void:
	j.partida.oficio.ascender()
	j.interfaz.aviso("Tu oficio: " + j.partida.oficio.titulo(), 3.2)
	j._terminar.call_deferred(Guardado.FINAL + [hero()["fin"]])

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.PROMESAS:
			return j.vecino(Guardado.PUEBLOS[j.mapa]["quien"]) if j.mapa in _faltan() else null
		Mision.Paso.FORJA:
			return j.herrero
		Mision.Paso.BALANZA:
			for i in [4, 0, 3, 1, 2]:
				if not i in _en_plato:
					return c.puntos.filter(func(n): return n.nombre == "Pesa" and n.get_meta("cual") == i)[0]
		Mision.Paso.COLOSO, Mision.Paso.SOLTAR:
			return c.puntos.back()
	return null
