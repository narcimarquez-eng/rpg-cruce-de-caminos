extends SceneTree
## godot --headless --fixed-fps 60 -s pruebas/comprobar_jugador.gd
var j: Juego
var p: Jugador
var mal := 0

func _initialize() -> void:
	seed(7)
	j = load("res://nucleo/juego.tscn").instantiate()
	root.add_child(j)
	await pasos(40)
	p = j.jugador
	ver("en el suelo al empezar", p.is_on_floor(), "desfase %.3f m" % (p.position.y - suelo()))
	var a := p.position
	j.mandos.tactil = Vector2(0, -1)
	await pasos(120)
	ver("corre", absf(p.velocity.length() - 4.9) < 0.6 and _anim() == "run", "%.1f m/s, %.1f m, %s" % [p.velocity.length(), a.distance_to(p.position), _anim()])
	ver("avanza hacia donde mira la cámara", (p.position - a).normalized().dot(-j.camara.basis.z) > 0.9, "")
	j.mandos.tactil = Vector2(0, -0.35)
	await pasos(60)
	ver("camina", _anim() == "walk", "%.1f m/s" % p.velocity.length())
	j.mandos.tactil = Vector2.ZERO
	await pasos(40)
	ver("se detiene", p.velocity.length() < 0.4 and _anim() == "idle", _anim())
	var y := p.position.y
	var alto := 0.0
	var aire := 0
	j.mandos.saltar.emit()
	for i in 60:
		await physics_frame
		alto = maxf(alto, p.position.y - y)
		aire += int(not p.is_on_floor())
	ver("salta", alto > 0.5 and alto < 1.1 and p.is_on_floor(), "%.2f m, %.2f s" % [alto, aire / 60.0])
	await pasos(40)
	a = p.position
	j.mandos.esquivar.emit()
	await pasos(80)
	ver("esquiva", a.distance_to(p.position) > 2.5 and p.estado == Jugador.Estado.SUELO, "%.1f m" % a.distance_to(p.position))
	# Paseo al azar por todo el mapa, con saltos y esquivas
	var peor := 0.0
	var cam := INF
	var volando := 0
	for i in 70:
		p.position = Vector3(randf_range(-60, 60), 0, randf_range(-60, 60))
		p.position.y = suelo() + 0.1
		p.velocity = Vector3.ZERO
		j.mandos.tactil = Vector2.from_angle(randf() * TAU)
		j.camara.inclinacion = randf_range(-1.2, 0.45)
		if i % 5 == 0: j.mandos.saltar.emit()
		if i % 7 == 0: j.mandos.esquivar.emit()
		for k in 60:
			await physics_frame
			peor = minf(peor, p.position.y - suelo())
			if k > 5: cam = minf(cam, j.camara.position.y - j.terreno.altura(j.camara.position.x, j.camara.position.z))
			if i % 5 and p.estado == Jugador.Estado.AIRE: volando += 1
	ver("no atraviesa el suelo", peor > -0.15, "%.3f m" % peor)
	ver("la cámara no entra en el suelo", cam > 0.05, "mínimo %.2f m" % cam)
	ver("no se despega al bajar cuestas", volando < 40, "%d fotogramas" % volando)
	p.position = Vector3(59, 0, 0); p.position.y = suelo() + 0.1
	j.camara.giro = -PI / 2
	j.mandos.tactil = Vector2(0, -1)
	await pasos(90)
	ver("no sale del mapa", p.position.x <= 60.0, "x %.1f" % p.position.x)
	quit(1 if mal else 0)

func pasos(n: int) -> void:
	for i in n: await physics_frame
func suelo() -> float: return j.terreno.altura(p.position.x, p.position.z)
func _anim() -> String: return p.animador._ap.assigned_animation
func ver(que: String, bien: bool, dato: String) -> void:
	print("BIEN  " if bien else "MAL   ", que, "  ", dato)
	if not bien: mal += 1
