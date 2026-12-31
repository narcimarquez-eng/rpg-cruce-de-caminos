extends SceneTree
## godot --headless --fixed-fps 60 -s pruebas/comprobar_heroes.gd -- <darian|aelis|zuri|lyra> : su aventura entera, de la llegada a la armadura.
var j: Juego
var p: Jugador
var mal := 0
var quien := ""

func _initialize() -> void:
	seed(11)
	quien = OS.get_cmdline_user_args()[0]
	Juego.partida = Partida.nueva(quien, 0, false)
	Juego.directo = true
	j = load("res://nucleo/juego.tscn").instantiate()
	root.add_child(j)
	await pasos(60)
	p = j.jugador
	var h: Dictionary = p.heroe
	# Todas sus armaduras se mueven igual que su ropa de casa
	var ropa: Array = [quien] + Heroes.CLAVES.values().map(func(k): return h[k]["modelo"])
	var tarda := ropa.map(func(r):
		var m: Node3D = load("res://assets/modelos/heroes/%s.glb" % r).instantiate()
		var ap: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]
		var l := ["Idle", "Walk", "run", "jump", "dodge", "Hit"].map(func(c): return snappedf(ap.get_animation(c).length, 0.05))
		m.free()
		return l)
	ver("las armaduras no cambian los gestos", tarda.all(func(l): return l == tarda[0]), "" if tarda.all(func(l): return l == tarda[0]) else str(ropa, tarda))
	ver("llega por su camino", Vector2(p.position.x, p.position.z).distance_to(h["camino"]) < 1.5 and p.is_on_floor(), str(p.position))
	ver("cuenta su llegada", j.interfaz.hablando() and not j.interfaz._quien.visible, j.interfaz._texto.text)
	await leer()
	ver("mira hacia el cruce", p.mirada().dot(Vector3(-p.position.x, 0, -p.position.z).normalized()) > 0.95, "")
	ver("aún no tiene habilidad", p.habilidades.is_empty() and j.lobos.size() == 2, "")
	# Andando por su camino hasta los lobos
	var n := 0
	while j._rivales.is_empty() and n < 900:
		var v: Vector2 = h["lobos"] - Vector2(p.position.x, p.position.z)
		j.mandos.tactil = v.normalized().rotated(j.camara.giro)
		await pasos(1)
		n += 1
	j.mandos.tactil = Vector2.ZERO
	ver("los lobos le salen al paso", not j._rivales.is_empty() and j.interfaz.enemigo.visible, "a los %.1f s" % (n / 60.0))
	var t := await pelear(func(): return j.mision.paso != Mision.Paso.LLEGADA, false)
	ver("vence a los lobos", j.mision.paso == Mision.Paso.ESQUIRLA, "en %.1f s, vida mínima %d de %d" % [t, _minima, p.vida.tope])
	ver("la barra se quita", not j.interfaz.enemigo.visible, "")
	n = 0
	while j.mision.paso == Mision.Paso.ESQUIRLA and not j.interfaz.hablando() and n < 900:
		var v := j.esquirla.position - p.position
		j.mandos.tactil = Vector2(v.x, v.z).normalized().rotated(j.camara.giro)
		await pasos(1)
		n += 1
	j.mandos.tactil = Vector2.ZERO
	await leer()
	ver("la esquirla despierta su habilidad", not p.habilidades.is_empty() and j.mision.paso == Mision.Paso.INICIO, p.habilidades[0]["nombre"])
	# Del cruce al orco
	j.mision.poner(Mision.Paso.CAZA)
	await pasos(90)
	var o := j.orco
	p.vida.curar(200)
	var lejos: bool = h["arma"] in ["arco", "baston"]
	var f := o.modelo.global_basis.z
	var q := o.global_position + f * (9.0 if lejos else 4.0)
	p.position = j._suelo(Vector2(q.x, q.z))
	p.modelo.rotation.y = atan2(-f.x, -f.z)
	j.camara.giro = atan2(f.x, f.z)
	await pasos(5)
	var antes := o.vida.actual
	j.mandos.habilidad.emit()
	await pasos(75)
	ver("la habilidad hiere", o.vida.actual < antes - 20.0, "%.0f" % (antes - o.vida.actual))
	if h["arma"] == "arco": ver("y hiela", o._frio > 0.0, "%.1f s" % o._frio)
	if h["arma"] == "hojas": ver("y aparece detrás", o.de_espaldas(p.position) or o.estado != Enemigo.Estado.GUARDIA, "")
	ver("tarda en volver", p.recargas[0] > 3.0, "%.1f s" % p.recargas[0])
	t = await pelear(func(): return not o.vivo(), true)
	ver("vence al orco", not o.vivo() and j.mision.paso == Mision.Paso.VUELVE, "en %.1f s, vida mínima %d de %d" % [t, _minima, p.vida.tope])
	var d := j.herrero.global_position + j.herrero.global_basis.z * 1.8
	p.position = j._suelo(Vector2(d.x, d.z))
	await pasos(15)
	j.mandos.hablar.emit()
	await pasos(5)
	await leer()
	ver("gana la armadura de grado D", j.partida.grado == "D" and p.coraza < 1.0 and p.modelo.scene_file_path.get_file() == h["armadura"]["modelo"] + ".glb", h["armadura"]["nombre"])
	ver("conserva la habilidad", not p.habilidades.is_empty() and j.mision.paso == Mision.Paso.HECHA, "")
	print(quien, "  TODO BIEN" if mal == 0 else "  %d FALLOS" % mal)
	quit(mal)

var _minima := 0.0
## Un jugador corriente: ataca sin parar y, si `esquiva`, se aparta de la mitad de los golpes.
func pelear(fin: Callable, esquiva: bool) -> float:
	var n := 0
	_minima = p.vida.actual
	while not fin.call() and n < 80 * 60 and p.vida.viva():
		var cerca: Enemigo = null
		for e: Enemigo in get_nodes_in_group("enemigos"):
			if e in j._rivales and (cerca == null or e.global_position.distance_to(p.position) < cerca.global_position.distance_to(p.position)): cerca = e
		if cerca == null:
			for e in j.cuadrilla:
				if is_instance_valid(e) and e.vivo(): cerca = e
		j.mandos.tactil = Vector2.ZERO
		if cerca:
			var v := cerca.global_position - p.position
			j.camara.giro = atan2(-v.x, -v.z)
			var tapado := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p.position + Vector3.UP * 1.35, cerca.centro(), 1))
			if v.length() > p.arma["alcance"] * 0.8 or tapado or (p.arma["alcance"] > 6.0 and v.length() > 12.0): j.mandos.tactil = Vector2(v.x, v.z).normalized().rotated(j.camara.giro)
			if esquiva and cerca.estado == Enemigo.Estado.ATACA and absf(cerca._t - cerca.f["impacto"] + 0.2) < 0.01 and randf() < 0.5: j.mandos.esquivar.emit()
			elif esquiva and n % 6 == 0 and randf() < 0.6 and j.get_children().any(func(o): return (o is Orbe or o is Hacha) and o.global_position.distance_to(p.position + Vector3.UP) < 3.0): j.mandos.esquivar.emit()
			elif esquiva and n % 45 == 0 and v.length() < 8.0: j.mandos.emit_signal(["habilidad", "habilidad2", "habilidad3"][n / 45 % 3])
			elif n % 14 == 0: j.mandos.atacar.emit()
		_minima = minf(_minima, p.vida.actual)
		await pasos(1)
		n += 1
	j.mandos.tactil = Vector2.ZERO
	return n / 60.0

func leer() -> void:
	while j.interfaz.hablando():
		j.interfaz._siguiente()
		await pasos(2)
	await pasos(4)

func pasos(n: int) -> void:
	for i in n: await physics_frame

func ver(que: String, bien: bool, dato: String) -> void:
	mal += int(not bien)
	print("%s  %s  %s  %s" % ["BIEN " if bien else "FALLO", quien, que, dato])
