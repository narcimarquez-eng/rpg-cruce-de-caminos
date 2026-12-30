class_name Capitulo
extends RefCounted
## Un pueblo con su historia: el capítulo que viven los cuatro héroes y el prólogo del que nació allí.
## Aquí está lo común; cada pueblo añade lo suyo en su propio archivo.

var c: Cronica
var j: Juego
var numero := 2                ## qué capítulo es
var titulo := ""
var mapa := ""
var datos: Dictionary          ## las constantes de su archivo de textos
var viaje := 0                 ## primer paso del capítulo: ir hasta allí
var vuelta := 0                ## último: contárselo al gremio
var arreglado := 0             ## desde qué paso el pueblo ya ha cambiado
var pro_desde := 0             ## el prólogo, y su último paso, que es salir del pueblo
var pro_sale := 0
var orden: Array = []          ## los pasos del capítulo, si no van seguidos; y los del prólogo
var pro_orden: Array = []
var _leidos := 0

func unir(cronica: Cronica) -> void:
	c = cronica
	j = cronica._j

func paso() -> int:
	return j.mision.paso

func abarca(p: int) -> bool:
	return (p in orden if orden else p >= viaje and p <= vuelta) or en_prologo(p)

## El paso que va después de este.
func siguiente(p: int) -> int:
	for l in [orden, pro_orden]:
		var i: int = l.find(p)
		if i >= 0 and i < l.size() - 1:
			return l[i + 1]
	return p + 1

## Si en este capítulo aún falta para llegar a `hasta`.
func antes_de(hasta: int) -> bool:
	return orden.find(paso()) >= 0 and orden.find(paso()) < orden.find(hasta) if orden else paso() >= viaje and paso() < hasta

func en_prologo(p: int) -> bool:
	return p in pro_orden if pro_orden else p >= pro_desde and p <= pro_sale

## Si el pueblo ya está como lo deja el final del capítulo.
func salvado() -> bool:
	return j.partida.capitulo > numero or (j.partida.capitulo == numero and not antes_de(arreglado))

## Si en este capítulo ya se ha pasado de `p`.
func pasado(p: int) -> bool:
	return salvado() or orden.find(paso()) > orden.find(p)

func destino(p: int) -> String:
	return "cruce" if p in [vuelta, pro_sale] else mapa

func hero() -> Dictionary:
	return datos["HEROES"][j.partida.heroe]

# --- Lo que cada pueblo cambia ---

## Al cargar su mapa.
func entrar() -> void: pass
## Pone en su mapa lo que pide el paso.
func montar(_p: int) -> void: pass
## Lo que se cuenta nada más llegar, o [].
func llegada(_p: int) -> Array: return []
## La escena que se ve antes de contarlo: planos de Cine, o [].
func escena(_p: int) -> Array: return []
## Por qué hay que hacer lo que toca, para «Mi misión».
func porque(p: int) -> String: return datos.get("PORQUES", {}).get(p, "")
func charla(_v: Node3D) -> Array: return []
func mirar(_n: Punto) -> Array: return []
## Pone en otro mapa lo que pide el paso.
func montar_fuera(_p: int) -> void: pass
## Después de las palabras del gremio.
func cierre() -> void: pass
## Lo que cambia en otro mapa mientras dura el capítulo.
func fuera(_v: Node3D) -> Array: return []
## Lo que dice un héroe que espera, si no se une como siempre.
func heroe(_a: Aliado) -> Array: return []
func tiempo(_d: float) -> void: pass
## Al aceptar la carta, en el cruce.
func abre() -> void: pass
## Si los otros tres van repartidos o juntos por su mapa, y no esperando en el cruce.
func reparte() -> bool: return false
## Antes de que aparezcan los compañeros.
func preparar() -> void: pass
## Dónde se vuelve en sí al caer, o INF si es donde siempre.
func revive() -> Vector2: return Vector2.INF
func meta_aqui(_p: int) -> Node3D: return null

## Lo que dicen sus vecinos cuando no hay nada más urgente.
func parla(v: Node3D) -> Array:
	return [datos["CHARLA"][v.nombre][int(salvado())], Callable()] if v.nombre in datos["CHARLA"] else []

# --- Piezas que comparten ---

## Coloca una pelea; al acabar da su experiencia y sigue, contando antes algo si se le pide.
func pelea(p: int, cuenta := []) -> void:
	var t: Dictionary = datos["PELEAS"][p]
	j._reunir(t, 1.0, func(_t: Dictionary):
		j.interfaz.aviso(t["fin"], 2.0)
		if t["exp"]:
			j.partida.oficio.ganar(t["exp"])
		if cuenta:
			await j.get_tree().create_timer(1.6).timeout
			j._contar("", cuenta, c.seguir)
		else:
			c.seguir())

## Un jefe que no ataca hasta que se le contesta. Si se le golpea antes, también vale como respuesta.
func jefe(p: int, nombre: String) -> void:
	pelea(p)
	c.jefe = j.cuadrilla[0]
	c.jefe.set_physics_process(false)
	var n := c.punto(nombre, datos["PELEAS"][p]["donde"])
	n.set_meta("jefe", true)
	c.jefe.provocado.connect(func(si: bool):
		if si and n.activo:
			n.activo = false
			c.jefe.set_physics_process(true))

func responde() -> void:
	if c.jefe and c.jefe.estado == Enemigo.Estado.GUARDIA:
		c.jefe._alzarse()

## Llama a los suyos cuando le queda media vida.
func refuerza(grito: String, quienes: Array = datos.get("REFUERZO", [])) -> void:
	c.jefe.vida.cambia.connect(func(actual: float, tope: float):
		if actual > tope * 0.5 or actual <= 0.0 or j.cuadrilla.size() > 1:
			return
		j.interfaz.aviso(grito, 1.4)
		for r in quienes:
			c.acude(r, Vector2(c.jefe.global_position.x, c.jefe.global_position.z)))

## Pone letreros que hay que leer: [sitio, giro, texto].
func letreros(lista: Array, nombre: String, modelo: String) -> void:
	for a in lista:
		var n := c.punto(nombre, a[0], a[1], modelo)
		n.set_meta("texto", a[2])

## Cuenta los letreros leídos en los pasos que lo piden; con el último llama a `luego`.
func leer(n: Punto, en_pasos: Array, cuantos: int, luego: Callable) -> void:
	if n.has_meta("leido") or not paso() in en_pasos:
		return
	n.set_meta("leido", true)
	_leidos += 1
	c.senalar()
	if _leidos < cuantos:
		j.interfaz.aviso("%s: %d de %d" % [n.nombre, _leidos, cuantos], 1.3)
	else:
		luego.call()

func sin_leer(nombre: String) -> Node3D:
	for n in c.puntos:
		if n.nombre == nombre and not n.has_meta("leido"):
			return n
	return null

## Una hoja de papel que se ve de lejos.
func papel() -> Node3D:
	var o := MeshInstance3D.new()
	var m := PlaneMesh.new()
	m.size = Vector2(0.42, 0.56)
	var t := StandardMaterial3D.new()
	t.albedo_color = Color(0.93, 0.84, 0.62)
	t.emission_enabled = true
	t.emission = Color(1.0, 0.8, 0.45)
	t.emission_energy_multiplier = 0.35
	m.material = t
	o.mesh = m
	o.position.y = 1.04
	o.rotation.y = 0.4
	return o
