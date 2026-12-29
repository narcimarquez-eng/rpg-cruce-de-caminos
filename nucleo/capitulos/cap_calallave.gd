class_name CapCalallave
extends Capitulo
## Capítulo II: la deuda con el Fiador, y de dónde viene Zuri. Textos en Calallave.

func _init() -> void:
	titulo = "La deuda"
	mapa = "calallave"
	datos = (Calallave as Script).get_script_constant_map()
	viaje = Mision.Paso.VIAJE
	vuelta = Mision.Paso.REGRESO
	arreglado = Mision.Paso.VOZ
	pro_desde = Mision.Paso.PRO_MADRE
	pro_sale = Mision.Paso.PRO_SALIDA

func _costa() -> Costa:
	return j.mundo.get_node("Costa")

func entrar() -> void:
	_costa().encender(salvado())
	letreros(Calallave.AVISOS, "Aviso", "aviso")

func llegada(p: int) -> Array:
	match p:
		Mision.Paso.PRO_MADRE: return Calallave.PRO_LLEGA
		Mision.Paso.MARINA: return hero()["llega"]
	return []

func montar(p: int) -> void:
	match p:
		Mision.Paso.VIAJE:
			c.seguir()
		Mision.Paso.COBRADORAS, Mision.Paso.AHOGADOS:
			pelea(p)
		Mision.Paso.PRO_PELEA:
			pelea(p, Calallave.PRO_SALE)
		Mision.Paso.FIADOR:
			jefe(p, "Varn, el Fiador")
			refuerza("«¡Cobrad!»")
		Mision.Paso.ALIADO:
			c.esperar("aelis" if j.partida.heroe == "zuri" else "zuri", Calallave.PUESTO_ALIADO, 1.2)
		Mision.Paso.PRENDAS:
			c.punto("El arca", Calallave.ARCA, 2.2, "arca")

func charla(v: Node3D) -> Array:
	var suyo := j.partida.heroe == "zuri"
	if v.nombre == "Marina":
		match paso():
			Mision.Paso.PRO_MADRE:
				return [Calallave.PRO_MADRE, c.seguir]
			Mision.Paso.MARINA:
				return [Calallave.PIZARRA + hero()["marina"] + (Calallave.PIZARRA_ZURI if suyo else Calallave.PIZARRA_AJENA), c.seguir]
			Mision.Paso.VOZ:
				return [Calallave.VOZ + (Calallave.VOZ_ZURI if suyo else Calallave.VOZ_AJENA) + Calallave.VOZ_PREMIO, func():
					j.armar("C")
					j.partida.oficio.ganar(100)
					c.seguir()]
	return []

func parla(v: Node3D) -> Array:
	if v.nombre == "Marina" and not salvado() and not paso() in [Mision.Paso.PRO_AVISOS, Mision.Paso.AVISOS]:
		return [Calallave.MUJER_ESPERA, Callable()]
	return super(v)

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Aviso":
			return [[n.get_meta("texto")], leer.bind(n, [Mision.Paso.AVISOS, Mision.Paso.PRO_AVISOS], Calallave.AVISOS.size(), func():
				if paso() == Mision.Paso.AVISOS:
					c.seguir()
				else:
					j._contar.call_deferred("", [Calallave.PRO_VISTO], c.seguir))]
		"El arca":
			return [Calallave.ARCA_ABRE + hero()["prenda"], func():
				n.activo = false
				j.particulas.fulgor(n.global_position + Vector3.UP * 0.8, Color(1.0, 0.85, 0.5), true)
				j.particulas.polvo(n.global_position + Vector3.UP * 0.5, 1.6, Color(1.0, 0.92, 0.7))
				j.sonido.aviso("esquirla", -4.0)
				_costa().encender(true)
				j.interfaz.aviso("El faro ha vuelto a encenderse", 2.8)
				c.seguir()]
	return [hero()["varn"], responde]

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.MARINA, Mision.Paso.VOZ, Mision.Paso.PRO_MADRE:
			return j.vecino("Marina")
		Mision.Paso.AVISOS, Mision.Paso.PRO_AVISOS:
			return sin_leer("Aviso")
		Mision.Paso.ALIADO:
			return c.quien_espera()
		Mision.Paso.PRENDAS:
			return c.puntos.back()
	return null
