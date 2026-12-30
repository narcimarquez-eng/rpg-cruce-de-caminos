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
var _hallados := {}                    ## los recuerdos de Vharek que se han leído
var _oida := -1                        ## la última piedra de la subida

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
	orden = [Mision.Paso.ABISMO, Mision.Paso.VELADOR, Mision.Paso.PISADAS, Mision.Paso.ECOS, Mision.Paso.DOCE, Mision.Paso.ARCAS, Mision.Paso.CANTO, Mision.Paso.COLOR, Mision.Paso.HORAS, Mision.Paso.RELEVO,
		Mision.Paso.CERROJO, Mision.Paso.ARMERIA, Mision.Paso.GIROS, Mision.Paso.PESO, Mision.Paso.VHAREK, Mision.Paso.JURAMENTO, Mision.Paso.BAJADA]

func escalera() -> Escalera:
	return j.mundo.get_node("Escalera")

## Suben los cuatro. Mientras dura, si el protagonista sale, los demás se quedan dentro.
func reparte() -> bool:
	return j.partida.capitulo >= numero and (j.mapa == mapa or (orden.find(paso()) > 0 and paso() != vuelta))

func preparar() -> void:
	j.partida.juntos = Heroes.ORDEN.filter(func(h): return h != j.partida.heroe)
	for h in j.partida.juntos:
		if not h in j.partida.conocidos:
			j.partida.conocidos.append(h)

func abre() -> void:
	(j.mundo.get_node("Grieta") as Grieta).abrir()

func revive() -> Vector2:
	return Umbral.REVIVE.get(paso(), Vector2.INF) if j.mapa == mapa else Vector2.INF

func entrar() -> void:
	var e := escalera()
	for i in 4:
		c.punto("Arca", PlanoUmbral.ARCAS[i][0], atan2(-33 - PlanoUmbral.ARCAS[i][0].x, 16 - PlanoUmbral.ARCAS[i][0].y), "arca").set_meta("cual", i)
		c.punto("Prisma", PlanoUmbral.PRISMAS[i]).set_meta("cual", i)
		if pasado(Mision.Paso.COLOR):
			e.romper(i)
	c.punto("Lápida", PlanoUmbral.LAPIDA, 0.1, "estela")
	c.punto("Mirlo", PlanoUmbral.VUELO[0])
	c.punto("Losas del reloj", Vector2(33, -7.4))
	c.punto("Círculo", PlanoUmbral.SALAS["doce"][0])
	c.punto("Puerta", PlanoUmbral.PUERTA + Vector2(0, 1.6))
	c.punto("Armadura", PlanoUmbral.PEANA).estorbar()
	c.punto("Broche", Vector2(0, -108))
	c.punto("Huella", Vector2(1.9, 79.4))
	c.punto("Salida", PlanoUmbral.SALAS["giro_c"][0]).activo = false
	c.punto("Cima", Vector2(0, -99)).activo = false
	for i in 3:
		var g: Vector3 = PlanoUmbral.GIROS[i][0]
		var n := c.punto("Torno", Vector2(g.x, g.z))
		n.position.y = g.y
		n.set_meta("cual", i)
		var r: Array = PlanoUmbral.RECUERDOS[i]
		c.punto(r[0], r[1]).set_meta("recuerdo", true)
	c.punto("Losa de la bota", Vector2(5.6, 104)).activo = salvado()
	if pasado(Mision.Paso.PISADAS):
		e.huellas.acabar()
	else:
		e.huellas.pisa.connect(_pisa)
	if pasado(Mision.Paso.GIROS):
		for g in e.giros: g.acabar()
	if pasado(Mision.Paso.CERROJO):
		e.abrir()
	if pasado(Mision.Paso.JURAMENTO):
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
		elif n.nombre == "Huella":
			n.activo = p == Mision.Paso.PISADAS
		elif n.nombre == "Torno":
			n.activo = p == Mision.Paso.GIROS
	for a in c.compania:                       # por ahí se pasa de uno en uno
		a.espera = p in [Mision.Paso.PISADAS, Mision.Paso.GIROS, Mision.Paso.PESO]
		a.plantado = _donde_esperan(p, c.compania.find(a))
	if p in [Mision.Paso.CERROJO, Mision.Paso.ARMERIA] and e._estatua == null:
		e.exponer(j.jugador.heroe)
	match p:
		Mision.Paso.ABISMO:
			c.seguir()
		Mision.Paso.ECOS:
			pelea(p)
		Mision.Paso.GIROS:
			if j.mapa == mapa:
				j._contar.call_deferred("", Umbral.GIRO_CUENTA, func(): pass)
		Mision.Paso.PESO:
			if j.mapa == mapa:
				j._contar.call_deferred("", Umbral.PESO_CUENTA, func(): pass)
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

func _donde_esperan(p: int, i: int) -> Vector3:
	var l: float = [-1.7, 0.0, 1.7][i]
	match p:
		Mision.Paso.PISADAS: return j._suelo(Vector2(l - 3.4, 82.0))
		Mision.Paso.GIROS: return j._suelo(Vector2(l, -43.0))
		Mision.Paso.PESO: return j._suelo(Vector2(-13.6, -82.0 + l))
	return Vector3.INF

# --- Las escenas ---

func escena(p: int) -> Array:
	match p:
		Mision.Paso.VELADOR:
			return [{"de": [Vector3(8, 9, 120), Vector3(0, 4, 70)], "a": [Vector3(6, 7, 112), Vector3(0, 5, 50)], "titulo": "Capítulo VII: El que subió antes", "texto": "Dentro de la grieta hay una escalera. La hicieron los Doce para llegar hasta el Coloso.", "dura": 5.5},
				{"de": [Vector3(-26, 34, -72), Vector3(0, 27, -107)], "a": [Vector3(-20, 33, -78), Vector3(0, 27, -107)], "texto": "Arriba del todo está Vharek. Subió hace cien años, sin decírselo a nadie. Nunca bajó."},
				{"de": [Vector3(5, 13, -12), Vector3(0, 13, -24)], "a": [Vector3(2, 12.6, -14), Vector3(0, 13, -24)], "texto": "Tu misión: subir los cuatro juntos y abrir el paso a La Cumbre."}]
		Mision.Paso.VHAREK:
			return [{"de": [Vector3(5, 27.4, -99), Vector3(0, 28, -109)], "a": [Vector3(3, 27.8, -102.5), Vector3(0, 28, -109)], "texto": "Vharek. Lleva cien años guardando el paso, para que nadie repita su error.", "dura": 5.0}]
		Mision.Paso.BAJADA:
			return [{"de": [Vector3(5, 28, -104), Vector3(0, 28.6, -116)], "a": [Vector3(2.5, 27.8, -107), Vector3(0, 28.8, -116)], "texto": "El paso a La Cumbre está abierto. Al otro lado, el Coloso duerme.", "dura": 5.0}]
	return []

func charla(v: Node3D) -> Array:
	if v.nombre == "Orvan":
		if paso() == Mision.Paso.VELADOR:
			return [hero()["velador"] + Umbral.VELADOR, c.seguir]
		if not pasado(Mision.Paso.RELEVO) and pasado(Mision.Paso.VELADOR):
			return [Umbral.VELADOR_ESPERA, func(): pass]
	return []

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Huella":
			var h := escalera().huellas
			if h.ensena():
				return [[], func(): pass]
			return [Umbral.HUELLA if not "huella" in _oidos else [], func():
				_oidos["huella"] = true
				j.sonido.en("luz", n.global_position, -4.0)
				h.ensenar()]
		"Torno":
			return [[], _girar.bind(n.get_meta("cual"))]
		"Petate", "Escudo", "Rayas":
			return [Umbral.RECUERDOS[n.nombre], _recordar.bind(n)]
		"Losa de la bota":
			return [Umbral.ATAJO, _a_la_cima]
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
				c.seguir()
				j.rodar(escena(Mision.Paso.BAJADA))]
		"Nocturna":
			return [Umbral.COLOR + [_pueblo(Mision.Paso.COLOR)], responde]
	if _hallados.size() == 3:
		return [hero()["vharek"] + Umbral.LE_DICES, func():
			c.jefe.vida.quitar(c.jefe.vida.tope * 0.2)
			responde()]
	return [hero()["vharek"], responde]

func _pueblo(p: int) -> String:
	var d: Array = Umbral.PUEBLO[p]
	return d[2] if d[0] == j.partida.heroe else d[1]

# --- Las huellas ---

func _pisa(bien: bool) -> void:
	if bien:
		j.sonido.en("toque", j.jugador.position, -4.0, 1.0 + 0.04 * escalera().huellas.encendidas())
	else:
		j.sonido.en("choque", j.jugador.position, -6.0, 0.8)
		j.interfaz.aviso(Umbral.HUELLA_FALSA, 1.4)

func _cruzar() -> void:
	var p := j.jugador.position
	var h := escalera().huellas
	if j.jugador.is_on_floor():
		h.pisar(p)
	if j.jugador.is_on_floor() and p.z < 57.0 and p.z > 44.0:
		h.acabar()
		j.partida.oficio.ganar(160)
		j.sonido.aviso("logro", -4.0)
		j.interfaz.aviso(Umbral.HUELLAS_FIN, 2.6)
		c.seguir()
		_juntar()

## Los que esperaban vuelven al lado del jugador.
func _juntar() -> void:
	for a in c.compania:
		a._reaparecer()

# --- Los cruces que giran ---

func _girar(cual: int) -> void:
	var e := escalera()
	if e.giros.any(func(g): return g.gira):
		return
	j.jugador.velocity = Vector3.ZERO
	j.jugador.set_physics_process(false)
	j.jugador.animador.mover(0.0)
	j.sonido.en("choque", j.jugador.position, -4.0, 0.6)
	j.camara.sacudir(0.06)
	e.giros[cual].girar()
	e.giros[cual + 1 if cual < 2 else 1].girar()
	await e.giros[cual].quieto
	j.jugador.set_physics_process(true)

func _salir_de_los_giros() -> void:
	var p := j.jugador.position
	if j.jugador.is_on_floor() and Vector2(p.x, p.z).distance_to(PlanoUmbral.SALAS["giro_c"][0]) < 3.4:
		for g in escalera().giros: g.acabar()
		j.partida.oficio.ganar(180)
		j.sonido.aviso("logro", -4.0)
		j.interfaz.aviso(Umbral.GIROS_FIN, 2.6)
		c.seguir()
		_juntar()

func _recordar(n: Punto) -> void:
	if n.nombre in _hallados:
		return
	_hallados[n.nombre] = true
	j.partida.oficio.ganar(120)
	j.sonido.en("vidrio", n.global_position, -4.0, 0.8)
	j.interfaz.aviso(Umbral.RECUERDO_VA % _hallados.size() if _hallados.size() < 3 else Umbral.RECUERDOS_FIN, 2.2)

# --- Donde casi no se pesa ---

func _flotar() -> void:
	var p := j.jugador.position
	var e := escalera()
	var alto := p.y > 12.0 and p.z < -77.0 and p.z > -96.6 and p.x > -11.0 and p.x < 26.0
	j.jugador.peso = 0.22 if alto and pasado(Mision.Paso.GIROS) else 1.0
	var i := e.en_piedra(p) if alto and j.jugador.is_on_floor() else -1
	if i < 0:
		return
	j.jugador._firme = PlanoUmbral.FLOTAN[i] + Vector3.UP * 0.05
	if i > _oida and paso() == Mision.Paso.PESO:
		_oida = i
		j.sonido.en("toque", p, -4.0, 0.9 + 0.08 * i)
		if i in Umbral.SUBIDA:
			j.interfaz.aviso(Umbral.SUBIDA[i], 3.4)

func _llegar_arriba() -> void:
	if j.jugador.is_on_floor() and j.jugador.position.y > 25.4 and j.jugador.position.z < -97.4:
		j.jugador.peso = 1.0
		j.partida.oficio.ganar(200)
		j.sonido.aviso("logro", -4.0)
		c.seguir()
		_juntar()
		j.rodar(escena(Mision.Paso.VHAREK))

func _a_la_cima() -> void:
	j.jugador.position = j._suelo(Vector2(0, -101))
	j.jugador._firme = j.jugador.position
	j.jugador.velocity = Vector3.ZERO
	j.jugador.reset_physics_interpolation()
	j.sonido.aviso("luz", -4.0)
	_juntar()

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
	_flotar()
	match paso():
		Mision.Paso.PISADAS:
			_cruzar()
		Mision.Paso.GIROS:
			_salir_de_los_giros()
		Mision.Paso.PESO:
			_llegar_arriba()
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
		Mision.Paso.PISADAS: return _punto("Huella") if not "huella" in _oidos else null
		Mision.Paso.GIROS: return _punto("Salida")
		Mision.Paso.PESO: return _punto("Cima")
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
