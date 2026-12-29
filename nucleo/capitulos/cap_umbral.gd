class_name CapUmbral
extends Capitulo
## Capítulo VII: la Escalera de dentro de la grieta, con los cuatro héroes juntos hasta la cima. Textos en Umbral.

const LUZ := 5.2                       ## a cuánto del pájaro se está a salvo
const ESPERA := 6.5                    ## si el jugador se queda más atrás, el pájaro le espera
const VUELA := 3.3                     ## metros por segundo
const BUENA := 0                       ## el arca que dice la verdad sobre sí misma por no decirla: la de la ola
const PROTEGE := [1.25, 0.45, 0.28, 0.16, 0.07]        ## daño que entra a Nocturna según los prismas que queden

var _oidos := {}
var _va := -1.0                        ## por dónde va el pájaro, de 0 a 1; -1: aún no ha salido
var _frio := 0.0
var _acecho := false

func _init() -> void:
	numero = 7
	titulo = "El que subió antes"
	mapa = "umbral"
	datos = (Umbral as Script).get_script_constant_map()
	viaje = Mision.Paso.ABISMO
	vuelta = Mision.Paso.BAJADA
	arreglado = Mision.Paso.BAJADA
	pro_desde = -1
	pro_sale = -1

func escalera() -> Escalera:
	return j.mundo.get_node("Escalera")

## Suben los cuatro. Mientras dura, si el protagonista sale, los demás se quedan dentro.
func reparte() -> bool:
	return j.partida.capitulo >= numero and (j.mapa == mapa or (paso() > viaje and paso() < vuelta))

func preparar() -> void:
	j.partida.juntos = Heroes.ORDEN.filter(func(h): return h != j.partida.heroe)
	for h in j.partida.juntos:
		if not h in j.partida.conocidos:
			j.partida.conocidos.append(h)

func abre() -> void:
	(j.mundo.get_node("Grieta") as Grieta).abrir()

func revive() -> Vector2:
	return Umbral.REVIVE.get(paso(), Vector2.INF) if j.mapa == mapa else Vector2.INF

## Si un paso de la subida ya quedó atrás.
func _hecho(p: int) -> bool:
	return salvado() or (paso() > p and paso() <= vuelta)

func entrar() -> void:
	var e := escalera()
	for i in 4:
		c.punto("Arca", PlanoUmbral.ARCAS[i][0], atan2(-33 - PlanoUmbral.ARCAS[i][0].x, 16 - PlanoUmbral.ARCAS[i][0].y), "arca").set_meta("cual", i)
		c.punto("Prisma", PlanoUmbral.PRISMAS[i]).set_meta("cual", i)
		if _hecho(Mision.Paso.COLOR):
			e.romper(i)
	c.punto("Lápida", PlanoUmbral.LAPIDA, 0.1, "estela")
	c.punto("Mirlo", PlanoUmbral.VUELO[0])
	c.punto("Losas del reloj", Vector2(33, -7.4))
	c.punto("Círculo", PlanoUmbral.SALAS["doce"][0])
	c.punto("Puerta", PlanoUmbral.PUERTA + Vector2(0, 1.6))
	c.punto("Armadura", PlanoUmbral.PEANA).estorbar()
	c.punto("Broche", Vector2(0, -50))
	if _hecho(Mision.Paso.CERROJO):
		e.abrir()
	if _hecho(Mision.Paso.JURAMENTO):
		(j.mundo.get_node("Cima") as Grieta).mostrar(true)

func llegada(p: int) -> Array:
	return hero()["llega"] if p == Mision.Paso.VELADOR and j.mapa == mapa else []

func montar(p: int) -> void:
	var e := escalera()
	var es := {"Arca": Mision.Paso.ARCAS, "Lápida": Mision.Paso.ARCAS, "Mirlo": Mision.Paso.CANTO, "Prisma": Mision.Paso.COLOR, "Losas del reloj": Mision.Paso.HORAS, "Círculo": Mision.Paso.DOCE,
		"Puerta": Mision.Paso.CERROJO, "Armadura": Mision.Paso.ARMERIA, "Broche": Mision.Paso.JURAMENTO}
	for n in c.puntos:
		if n.nombre in es:
			n.activo = p == es[n.nombre] and n.nombre != "Prisma"
	if p in [Mision.Paso.CERROJO, Mision.Paso.ARMERIA] and e._estatua == null:
		e.exponer(j.jugador.heroe)
	match p:
		Mision.Paso.ABISMO:
			c.seguir()
		Mision.Paso.ECOS:
			pelea(p)
		Mision.Paso.CANTO:
			_posar()
		Mision.Paso.COLOR:
			jefe(p, "Nocturna")
			c.jefe.vela = PROTEGE[4]
			e.rehacer()
			e.presa = c.jefe
			c.jefe.provocado.connect(func(si: bool):
				for n in c.puntos:
					if n.nombre == "Prisma":
						n.activo = si and not n.has_meta("roto"))
		Mision.Paso.HORAS:
			e.vaiven(true)
		Mision.Paso.RELEVO:
			e.vaiven(false)
			for a in c.compania:
				a._reaparecer()
			pelea(p)
		Mision.Paso.VHAREK:
			jefe(p, Bestiario.FICHAS["vharek"]["nombre"])
			c.jefe.cae.connect(func():
				j.interfaz.aviso(Umbral.DESPIDE, 3.0)
				for q in j.cuadrilla.duplicate():          # sin él, los suyos descansan
					if is_instance_valid(q) and q.vivo():
						q.recibir.call_deferred(99999.0, q.position + Vector3.FORWARD))
			refuerza("Vharek llama a quienes subieron con él")

func charla(v: Node3D) -> Array:
	if v.nombre == "Orvan":
		if paso() == Mision.Paso.VELADOR:
			return [hero()["velador"] + Umbral.VELADOR, c.seguir]
		if paso() < Mision.Paso.CERROJO and paso() > Mision.Paso.VELADOR:
			return [Umbral.VELADOR_ESPERA, func(): pass]
	return []

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Círculo":
			return [Umbral.DOCE, func():
				j.sonido.aviso("luz", -4.0)
				j.particulas.fulgor(n.global_position + Vector3.UP, Color(0.72, 0.45, 1.0), true)
				c.seguir()]
		"Lápida":
			return [([_pueblo(Mision.Paso.ARCAS)] if not "lapida" in _oidos else []) + Umbral.LAPIDA, func(): _oidos["lapida"] = true]
		"Arca":
			return [[], _abrir.bind(n)] if "lapida" in _oidos else [["El arca tiene un dibujo en la tapa y no tiene cerradura. Será mejor leer antes la lápida."], func(): pass]
		"Mirlo":
			return [[_pueblo(Mision.Paso.CANTO), Umbral.PAJARO] if not "mirlo" in _oidos else [], _echar_a_volar]
		"Prisma":
			return [[], _romper.bind(n)]
		"Losas del reloj":
			return [[_pueblo(Mision.Paso.HORAS), Umbral.HORAS], func(): pass]
		"Puerta":
			return [Umbral.CERROJO, _abrir_puerta]
		"Armadura":
			return [Umbral.ARMERIA, func():
				escalera().recoger()
				j.armar("A")
				c.seguir()]
		"Broche":
			return [Umbral.JURAMENTO + hero()["juramento"], func():
				(j.mundo.get_node("Cima") as Grieta).abrir()
				j.sonido.aviso("luz", 0.0)
				j.camara.sacudir(0.12)
				j.partida.oficio.puntos += 1
				j._celebrar()
				c.seguir()]
		"Nocturna":
			return [Umbral.COLOR + [_pueblo(Mision.Paso.COLOR)], responde]
	return [hero()["vharek"], responde]

func _pueblo(p: int) -> String:
	var d: Array = Umbral.PUEBLO[p]
	return d[2] if d[0] == j.partida.heroe else d[1]

# --- La deuda: cuatro arcas ---

func _abrir(n: Punto) -> void:
	n.activo = false
	j.sonido.en("golpe", n.global_position, -4.0, 0.8)
	if n.get_meta("cual") == BUENA:
		j.partida.oficio.ganar(160)
		j.sonido.aviso("logro", -6.0)
		j._contar("", Umbral.ARCA, c.seguir)
		return
	j.interfaz.aviso("Esta arca mentía", 2.0)
	j.cuadrilla.clear()
	j._tras_pelea = func(): j.interfaz.aviso("Solo una dice la verdad", 2.2)
	for r in Umbral.TRAMPA:
		c.acude(r, Vector2(n.position.x, n.position.z).lerp(PlanoUmbral.SALAS["deuda"][0], 0.35))

# --- El canto: seguir la luz ---

func _posar() -> void:
	_va = -1.0
	_frio = 0.0
	_acecho = false
	escalera().volar(0.0)
	for n in c.puntos:
		if n.nombre == "Mirlo":
			n.activo = true

func _echar_a_volar() -> void:
	_oidos["mirlo"] = true
	for n in c.puntos:
		if n.nombre == "Mirlo":
			n.activo = false
	_va = 0.0
	j.sonido.en("trino", escalera().pajaro.position, 0.0)
	escalera().oscurecer(1.0)

func _guiar(d: float) -> void:
	var e := escalera()
	var lejos := Vector2(e.pajaro.position.x - j.jugador.position.x, e.pajaro.position.z - j.jugador.position.z).length()
	if lejos > 24.0:                       # se cayó o volvió atrás: empieza otra vez
		e.oscurecer(0.0)
		j.interfaz.aviso("El pájaro ha vuelto al principio", 2.2)
		_posar()
		return
	var acosan := j.cuadrilla.any(func(q): return is_instance_valid(q) and q.vivo())
	var luz := LUZ + (3.0 if acosan else 0.0)            # mientras dura la pelea se queda quieto y alumbra más
	e._luz.omni_range = lerpf(e._luz.omni_range, 11.0 + (4.0 if acosan else 0.0), 2.0 * d)
	if lejos < ESPERA and not acosan:
		_va += VUELA * d / Escalera.largo()
		e.volar(_va)
	if lejos > luz:
		_frio += d
		if _frio > 1.0:
			_frio = 0.0
			j.jugador.recibir(20.0, j.jugador.position + Vector3.UP)
			j.interfaz.aviso("Vuelve a la luz", 1.0)
	else:
		_frio = 0.0
	if _va > 0.46 and not _acecho:
		_acecho = true
		j.interfaz.aviso("Algo corre fuera de la luz", 1.8)
		j.cuadrilla.clear()
		j._tras_pelea = func(): j.sonido.en("trino", e.pajaro.position, 0.0)
		for r in Umbral.ACECHO:
			c.acude(["zorro", 0.0, 0.0], Escalera.vuelo(_va + r))
	elif _va >= 1.0:
		_va = -1.0
		e.oscurecer(0.0, 2.5)
		e.pajaro.position += Vector3.UP * 1.4
		j.sonido.aviso("trino", -2.0)
		j.interfaz.aviso("El mirlo canta. Y le contestan", 2.4)
		pelea(Mision.Paso.CANTO)

# --- El color: cuatro prismas ---

func _romper(n: Punto) -> void:
	n.activo = false
	n.set_meta("roto", true)
	escalera().romper(n.get_meta("cual"))
	j.sonido.en("vidrio", n.global_position, 2.0)
	j.particulas.fulgor(n.global_position + Vector3.UP * 1.4, [Color(1.0, 0.45, 0.65), Color(1.0, 0.72, 0.25), Color(0.35, 0.90, 0.45), Color(0.35, 0.60, 1.0)][n.get_meta("cual")], true)
	j.camara.sacudir(0.08)
	var quedan := c.puntos.filter(func(p): return p.nombre == "Prisma" and not p.has_meta("roto")).size()
	c.jefe.vela = PROTEGE[quedan]
	j.interfaz.aviso("Nocturna ya no tiene de dónde beber" if quedan == 0 else "Queda un prisma" if quedan == 1 else "Quedan %d prismas" % quedan, 1.8)

# --- La puerta ---

func _abrir_puerta() -> void:
	for i in 4:
		j.particulas.fulgor(j._suelo(PlanoUmbral.PUERTA) + Vector3([-2.6, -1.35, 1.35, 2.6][i], [1.9, 6.35, 6.35, 1.9][i], 0.9), Heroes.DATOS[Heroes.ORDEN[i]]["color"], true)
	j.sonido.aviso("luz", -2.0)
	j.camara.sacudir(0.10)
	escalera().abrir(true)
	j.partida.oficio.ganar(200)
	c.seguir()

func tiempo(d: float) -> void:
	match paso():
		Mision.Paso.CANTO:
			if _va >= 0.0:
				_guiar(d)
		Mision.Paso.HORAS:
			var p := j.jugador.position
			if j.jugador.is_on_floor() and Vector2(p.x, p.z).distance_to(PlanoUmbral.SALAS["hora"][0]) < 9.4:
				j.partida.oficio.ganar(180)
				j.interfaz.aviso("Las horas se quedan quietas", 2.4)
				j.sonido.aviso("logro", -6.0)
				c.seguir()

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.VELADOR: return j.vecino("Orvan")
		Mision.Paso.DOCE: return _punto("Círculo")
		Mision.Paso.ARCAS: return _punto("Lápida") if not "lapida" in _oidos else null
		Mision.Paso.CANTO: return escalera().pajaro
		Mision.Paso.HORAS: return _punto("Losas del reloj") if j.jugador.position.z < -9.0 else null
		Mision.Paso.CERROJO: return _punto("Puerta")
		Mision.Paso.ARMERIA: return _punto("Armadura")
		Mision.Paso.JURAMENTO: return _punto("Broche")
	return null

func _punto(nombre: String) -> Punto:
	for n in c.puntos:
		if n.nombre == nombre:
			return n
	return null
