class_name CapCantalba
extends Capitulo
## Capítulo IV: la canción que Silvan tomó prestada, y de dónde viene Aelis. Textos en Cantalba.

const NOTAS := ["campana_a", "campana_b", "campana_c"]
const LARGOS := [3, 4]         ## notas de cada pregunta del árbol
const RITMO := 0.62            ## segundos entre nota y nota

var pregunta: Array = []       ## qué campanas ha cantado el árbol
var _ronda := 0
var _van := 0                  ## cuántas se han contestado bien
var _cantando := false

func _init() -> void:
	numero = 4
	titulo = "La canción prestada"
	mapa = "cantalba"
	datos = (Cantalba as Script).get_script_constant_map()
	viaje = Mision.Paso.UMBRIA
	vuelta = Mision.Paso.RETORNO
	arreglado = Mision.Paso.MIRLO
	pro_desde = Mision.Paso.AE_ORIANA
	pro_sale = Mision.Paso.AE_SALIDA

func arbol() -> ArbolMadre:
	return j.mundo.get_node("ArbolMadre")

func entrar() -> void:
	j.sonido.mudo = not salvado()
	if salvado():
		arbol().pajaros()
		_ivo()
	if salvado() or (paso() >= Mision.Paso.SILVAN and paso() <= vuelta):
		arbol().abrir()
	letreros(Cantalba.JAULAS, "Jaula", "jaula")
	for i in PlanoCantalba.CAMPANAS.size():
		c.punto("Campana", PlanoCantalba.CAMPANAS[i][0]).set_meta("cual", i)
	c.punto("Las raíces", Cantalba.NIDO, 0.75, "raiz")
	c.punto("La flauta", Cantalba.FLAUTA, 0.6, "flauta")
	for n in c.puntos:
		if n.nombre == "Jaula":
			_que_suene(n)

func _ivo() -> void:
	j._vecino(Aldeano.new("ivo", "Ivo", {}, 0.82), Cantalba.PUESTO_IVO, 0.7)

## De la jaula que toca sale, cada pocos segundos, la flauta: se puede ir de oído.
func _que_suene(n: Punto) -> void:
	var t := Timer.new()
	t.wait_time = 6.5
	t.autostart = true
	n.add_child(t)
	t.timeout.connect(func():
		if meta_aqui(paso()) == n and not j.interfaz.hablando() and j._rivales.is_empty():
			j.sonido.en("flauta", n.global_position + Vector3.UP * 2.0, 6.0))

func llegada(p: int) -> Array:
	match p:
		Mision.Paso.AE_ORIANA: return Cantalba.PRO_LLEGA
		Mision.Paso.ORIANA: return hero()["llega"]
	return []

func montar(p: int) -> void:
	for n in c.puntos:
		match n.nombre:
			"Campana", "Las raíces":
				n.activo = p == Mision.Paso.CAMPANAS
			"La flauta":
				n.activo = p == Mision.Paso.FLAUTA or salvado()
	_por_orden()
	match p:
		Mision.Paso.UMBRIA:
			c.seguir()
		Mision.Paso.BANDADA:
			pelea(p)
		Mision.Paso.AE_PELEA:
			pelea(p, Cantalba.PRO_SALE)
		Mision.Paso.RAICES:
			c.esperar("aelis" if not "aelis" in j.partida.conocidos and j.partida.heroe != "aelis" else "lyra", Cantalba.PUESTO_ALIADO, 2.4)
		Mision.Paso.SILVAN:
			jefe(p, "Silvan, el que canta debajo")
			refuerza("Silvan toca la flauta y las ramas responden")

## Las jaulas se siguen por orden: solo se mira la que toca.
func _por_orden() -> void:
	var toca: Node3D = sin_leer("Jaula") if paso() in [Mision.Paso.JAULAS, Mision.Paso.AE_JAULAS] else null
	for n in c.puntos:
		if n.nombre == "Jaula":
			n.activo = n == toca

func charla(v: Node3D) -> Array:
	if v.nombre == "Oriana":
		match paso():
			Mision.Paso.AE_ORIANA:
				return [Cantalba.PRO_ORIANA + Cantalba.ENCARGO_AELIS, c.seguir]
			Mision.Paso.ORIANA:
				return [hero()["oriana"] + (Cantalba.ENCARGO_AELIS if j.partida.heroe == "aelis" else Cantalba.ENCARGO), c.seguir]
			Mision.Paso.MIRLO:
				return [Cantalba.PREMIO, func():
					j.partida.oficio.puntos += 1
					j.partida.oficio.ganar(180)
					j.dar_reliquia("mirlo")
					j.sonido.aviso("trino", -4.0)
					c.seguir()]
	return []

func mirar(n: Punto) -> Array:
	match n.nombre:
		"Jaula":
			return [[n.get_meta("texto")], func():
				j.sonido.en("flauta", n.global_position, 2.0)
				leer(n, [Mision.Paso.JAULAS, Mision.Paso.AE_JAULAS], Cantalba.JAULAS.size(), c.seguir)
				_por_orden()]
		"Campana":
			return [[], tocar.bind(n.get_meta("cual"))]
		"Las raíces":
			return [[Cantalba.ESCUCHA], preguntar] if pregunta.is_empty() else [[], cantar]
		"La flauta":
			if paso() != Mision.Paso.FLAUTA:
				return [["La flauta sigue en el tocón. Quien pasa, toca una nota. Es la costumbre."], func(): j.sonido.en("flauta", n.global_position)]
			return [hero()["flauta"], _devolver]
	return [hero()["silvan"], responde]

# --- La melodía ---

func preguntar() -> void:
	pregunta.clear()
	for i in LARGOS[_ronda]:
		var n := randi() % 3
		pregunta.append((n + 1) % 3 if i > 0 and n == pregunta[-1] else n)      # nunca dos veces seguidas la misma
	cantar()

func cantar() -> void:
	if _cantando:
		return
	_cantando = true
	_van = 0
	j.interfaz.aviso("Escucha…", 1.2)
	await j.get_tree().create_timer(0.7, false).timeout
	for i in pregunta:
		_suena(i)
		await j.get_tree().create_timer(RITMO, false).timeout
	_cantando = false
	j.interfaz.aviso("Ahora tú: %d campanas" % pregunta.size(), 1.6)

func _suena(i: int) -> void:
	arbol().destello(i)
	j.sonido.en(NOTAS[i], arbol().campanas[i].global_position + Vector3.UP * 2.0, 4.0)

func tocar(i: int) -> void:
	if _cantando:
		return
	_suena(i)
	j.particulas.fulgor(arbol().campanas[i].global_position + Vector3.UP * 1.8 * arbol().campanas[i].scale.y, PlanoCantalba.CAMPANAS[i][3], false)
	if pregunta.is_empty():
		j.interfaz.aviso("Escucha antes a las raíces", 1.6)
		return
	if i != pregunta[_van]:
		_cantando = true
		j.interfaz.aviso("El árbol calla. No era esa", 1.4)
		await j.get_tree().create_timer(1.6, false).timeout
		_cantando = false
		if paso() == Mision.Paso.CAMPANAS:
			cantar()                   # la repite igual: se aprende
		return
	_van += 1
	if _van == pregunta.size():
		_acertada()

func _acertada() -> void:
	_ronda += 1
	pregunta.clear()
	j.partida.oficio.ganar(60)
	j.sonido.aviso("logro", -6.0)
	for n in c.puntos:
		if n.nombre in ["Campana", "Las raíces"]:
			n.activo = false
	if _ronda == 1:
		j.interfaz.aviso("El árbol contesta. Y no ha sido el único en oírte", 2.4)
		j.camara.sacudir(0.12)
		j.cuadrilla.clear()
		j._tras_pelea = func():
			j.interfaz.aviso("Las raíces ceden. Falta una pregunta", 2.2)
			montar(paso())
		await j.get_tree().create_timer(1.0, false).timeout
		for r in Cantalba.BROTAN:
			c.acude(r, PlanoCantalba.RAICES[0] + Vector2(3.0, 2.0))
		return
	arbol().abrir(true)
	j.camara.sacudir(0.2)
	j.sonido.en("golpe", arbol()._puerta.global_position, 4.0, 0.4)
	j.interfaz.aviso("Las raíces se abren", 2.4)
	c.seguir()

## Los cantos vuelven a quien los tenía.
func _devolver() -> void:
	j.sonido.en("flauta", j.jugador.global_position + Vector3.UP, 4.0)
	j.sonido.despertar()
	arbol().pajaros(true)
	j.particulas.fulgor(j.jugador.global_position + Vector3.UP * 1.4, Color(0.6, 1.0, 0.7), true)
	j.interfaz.aviso("Cantalba vuelve a cantar", 3.4)
	_ivo()
	c.seguir()

func meta_aqui(p: int) -> Node3D:
	match p:
		Mision.Paso.ORIANA, Mision.Paso.MIRLO, Mision.Paso.AE_ORIANA:
			return j.vecino("Oriana")
		Mision.Paso.JAULAS, Mision.Paso.AE_JAULAS:
			return sin_leer("Jaula")
		Mision.Paso.RAICES:
			return c.quien_espera()
		Mision.Paso.CAMPANAS:
			return _llamado("Las raíces") if pregunta.is_empty() else null
		Mision.Paso.FLAUTA:
			return _llamado("La flauta")
	return null

func _llamado(nombre: String) -> Punto:
	for n in c.puntos:
		if n.nombre == nombre:
			return n
	return null
