class_name CapAltaguarda
extends Capitulo
## Capítulo III: el relevo de la guardia muerta, y de dónde viene Darian. Textos en Altaguarda.

var _sueltos := 0              ## tornos ya sueltos

func _init() -> void:
	numero = 3
	titulo = "El relevo"
	mapa = "altaguarda"
	datos = (Altaguarda as Script).get_script_constant_map()
	viaje = Mision.Paso.SUBIDA
	vuelta = Mision.Paso.VUELTA
	arreglado = Mision.Paso.CUERNO
	pro_desde = Mision.Paso.DA_PADRE
	pro_sale = Mision.Paso.DA_SALIDA

func _guarda() -> Guarda:
	return j.mundo.get_node("Guarda")

func entrar() -> void:
	_guarda().luces(not salvado())
	if salvado() or (paso() >= Mision.Paso.TORNOS and paso() <= vuelta):
		_guarda().abrir()
	letreros(Altaguarda.ESTELAS, "Estela", "estela")
	c.punto("El libro de guardia", Altaguarda.LIBRO, 0.0, "libro").activo = false
	for i in Altaguarda.TORNOS.size():
		var t: Array = Altaguarda.TORNOS[i]
		var n := c.punto("Torno", t[0], t[1], "cadena")
		n.set_meta("cual", i)
		n.activo = false

func llegada(p: int) -> Array:
	match p:
		Mision.Paso.DA_PADRE: return Altaguarda.PRO_LLEGA
		Mision.Paso.PADRE: return hero()["llega"]
	return []

func montar(p: int) -> void:
	for n in c.puntos:
		if n.nombre == "Torno":
			n.activo = p == Mision.Paso.TORNOS and not n.has_meta("suelto") and _en_calma()
		elif n.nombre == "El libro de guardia":
			n.activo = p == Mision.Paso.LIBRO or salvado()
	match p:
		Mision.Paso.SUBIDA:
			c.seguir()
		Mision.Paso.GARGOLAS:
			pelea(p)
		Mision.Paso.DA_PELEA:
			pelea(p, Altaguarda.PRO_SALE)
		Mision.Paso.PORTON:
			c.esperar("lyra" if j.partida.heroe == "darian" else "darian", Altaguarda.PUESTO_ALIADO, -0.3)
		Mision.Paso.CAPITAN:
			jefe(p, "Malrec, capitán de la Guardia")
			refuerza("«¡Guardia, a mí!»")

func _en_calma() -> bool:
	return j.cuadrilla.all(func(e): return not is_instance_valid(e) or not e.vivo())

func charla(v: Node3D) -> Array:
	if v.nombre == "Rodrigo":
		match paso():
			Mision.Paso.DA_PADRE:
				return [Altaguarda.PRO_PADRE, c.seguir]
			Mision.Paso.PADRE:
				return [hero()["padre"] + Altaguarda.ENCARGO, c.seguir]
			Mision.Paso.CUERNO:
				return [Altaguarda.PREMIO, func():
					j.partida.oficio.puntos += 1
					j.partida.oficio.ganar(140)
					j.dar_reliquia("cuerno")
					c.seguir()]
	return []

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Estela":
			return [[n.get_meta("texto")], leer.bind(n, [Mision.Paso.ESTELAS, Mision.Paso.DA_ESTELAS], Altaguarda.ESTELAS.size(), func():
				j.sonido.aviso("cuerno", 0.0)
				j._contar.call_deferred("", [Altaguarda.SUENA], c.seguir))]
		"Torno":
			return [[Altaguarda.TORNO] if _sueltos == 0 else ["El hierro corre. Alguien desenvaina."], _soltar.bind(n)]
		"El libro de guardia":
			if paso() != Mision.Paso.LIBRO:
				return [["La última línea sigue siendo la tuya. Nadie ha escrito debajo."], Callable()]
			return [hero()["libro"], func():
				_guarda().luces(false, true)
				j.particulas.fulgor(n.global_position + Vector3.UP * 1.2, Color(1.0, 0.8, 0.45), true)
				j.sonido.aviso("esquirla", -4.0)
				j.interfaz.aviso("Una a una, las luces de la Guarda se apagan", 3.2)
				c.seguir()]
	return [hero()["capitan"], responde]

## Suelta la cadena: su guardia sale a por quien la ha tocado. Con la última, la torre se abre.
func _soltar(n: Punto) -> void:
	n.set_meta("suelto", true)
	for o in c.puntos:
		if o.nombre == "Torno":
			o.activo = false
	j.sonido.en("choque", n.global_position, 2.0, 0.5)
	j.sonido.en("armadura", n.global_position, 2.0, 0.6)
	j.particulas.polvo(n.global_position, 1.8)
	j.camara.sacudir(0.12)
	j.cuadrilla.clear()
	j._tras_pelea = _vencida
	for r in Altaguarda.GUARDIAS[n.get_meta("cual")]:
		c.acude(r, Vector2(n.position.x, n.position.z))

func _vencida() -> void:
	_sueltos += 1
	j.partida.oficio.ganar(70)
	if _sueltos < Altaguarda.TORNOS.size():
		j.interfaz.aviso("Tornos sueltos: %d de %d" % [_sueltos, Altaguarda.TORNOS.size()], 2.0)
		montar(paso())
		return
	j.interfaz.aviso("La torre queda libre", 2.4)
	j.sonido.aviso("cuerno", -4.0)
	c.seguir()

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.PADRE, Mision.Paso.CUERNO, Mision.Paso.DA_PADRE:
			return j.vecino("Rodrigo")
		Mision.Paso.ESTELAS, Mision.Paso.DA_ESTELAS:
			return sin_leer("Estela")
		Mision.Paso.PORTON:
			return c.quien_espera()
		Mision.Paso.TORNOS:
			var cerca: Punto = null
			for n in c.puntos:
				if n.nombre == "Torno" and not n.has_meta("suelto") and (cerca == null or n.global_position.distance_to(j.jugador.position) < cerca.global_position.distance_to(j.jugador.position)):
					cerca = n
			return cerca
		Mision.Paso.LIBRO:
			for n in c.puntos:
				if n.nombre == "El libro de guardia":
					return n
	return null
