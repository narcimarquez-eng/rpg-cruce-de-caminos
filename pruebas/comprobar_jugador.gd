extends SceneTree
## godot --headless --fixed-fps 60 -s pruebas/comprobar_jugador.gd
var j: Juego
var p: Jugador
var mal := 0

func _initialize() -> void:
	seed(7)
	Juego.directo = true
	j = load("res://nucleo/juego.tscn").instantiate()
	root.add_child(j)
	await pasos(40)
	p = j.jugador
	j.orco.queue_free()      # aquí se mide el movimiento; el combate tiene su propia prueba
	ver("en el suelo al empezar", p.is_on_floor(), "desfase %.3f m" % (p.position.y - suelo()))
	var a := p.position
	j.mandos.tactil = Vector2(0, -1)
	await pasos(120)
	ver("corre", absf(p.velocity.length() - 4.9) < 0.6 and _anim() == "run", "%.1f m/s, %.1f m, %s" % [p.velocity.length(), a.distance_to(p.position), _anim()])
	ver("avanza hacia donde mira la cámara", (p.position - a).normalized().dot(-j.camara.basis.z) > 0.9, "")
	j.mandos.tactil = Vector2(0, -0.35)
	await pasos(60)
	ver("camina", _anim() == "Walk", "%.1f m/s" % p.velocity.length())
	j.mandos.tactil = Vector2.ZERO
	await pasos(40)
	ver("se detiene", p.velocity.length() < 0.4 and _anim() == "Idle", _anim())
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
	var donde := {}
	for i in 70:
		p.position = libre()
		p.velocity = Vector3.ZERO
		j.mandos.tactil = Vector2.from_angle(randf() * TAU)
		j.camara.inclinacion = randf_range(-1.2, 0.45)
		if i % 5 == 0: j.mandos.saltar.emit()
		if i % 7 == 0: j.mandos.esquivar.emit()
		for k in 60:
			await physics_frame
			peor = minf(peor, p.position.y - suelo())
			if k > 5: cam = minf(cam, j.camara.position.y - j.terreno.altura(j.camara.position.x, j.camara.position.z))
			if i % 5 and p.estado == Jugador.Estado.AIRE:
				volando += 1
				donde[i] = p.position.snapped(Vector3.ONE)
	ver("no atraviesa el suelo", peor > -0.15, "%.3f m" % peor)
	ver("la cámara no entra en el suelo", cam > 0.05, "mínimo %.2f m" % cam)
	ver("no se despega al bajar cuestas", volando < 40, "%d fotogramas %s" % [volando, donde])
	p.position = Vector3(119, 0, 0); p.position.y = suelo() + 0.1
	j.camara.giro = -PI / 2
	j.mandos.tactil = Vector2(0, -1)
	await pasos(90)
	ver("no sale del mapa", p.position.x > 121.0 and p.position.x <= 126.0, "x %.1f" % p.position.x)
	await ir(Vector2(33, -40.5), Vector2(33, -48), 150)
	ver("la taberna le cierra el paso", p.position.z > -44.0, "z %.1f" % p.position.z)
	for tramo in [[Vector2(1, 1), Vector2(9, -5)], [Vector2(9, -5), Vector2(20, -7)], [Vector2(20, -7), Vector2(34, -15)], [Vector2(34, -15), Vector2(32, -21)], [Vector2(32, -21), Vector2(33.5, -32)], [Vector2(-10, -22), Vector2(-21, -36)], [Vector2(-21, -36), Vector2(-23, -56)], [Vector2(-10, -22), Vector2(-3.4, -29.6)]]:
		await ir(tramo[0], tramo[1], 420)
		var falta := tramo[1].distance_to(Vector2(p.position.x, p.position.z)) as float
		ver("camino libre hasta %s" % tramo[1], falta < 1.0, "falta %.1f m" % falta)
	quit(1 if mal else 0)

## Un punto al azar donde el héroe cabe de pie: ni dentro de una casa ni de un tronco.
func libre() -> Vector3:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = CapsuleShape3D.new()
	q.shape.radius = 0.4
	q.shape.height = 1.5
	q.collision_mask = 5
	while true:
		var x := randf_range(-60, 60)
		var z := randf_range(-60, 60)
		var y := j.terreno.altura(x, z)
		q.transform.origin = Vector3(x, y + 1.6, z)
		if j.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
			return Vector3(x, y + 0.1, z)
	return Vector3.ZERO

func ir(desde: Vector2, hasta: Vector2, n: int) -> void:
	p.position = Vector3(desde.x, j.terreno.altura(desde.x, desde.y) + 0.1, desde.y)
	p.velocity = Vector3.ZERO
	for k in n:
		var v := hasta - Vector2(p.position.x, p.position.z)
		if v.length() < 0.6: break
		j.mandos.tactil = v.normalized().rotated(j.camara.giro)
		await physics_frame
	j.mandos.tactil = Vector2.ZERO

func pasos(n: int) -> void:
	for i in n: await physics_frame
func suelo() -> float: return j.terreno.altura(p.position.x, p.position.z)
func _anim() -> String: return p.animador._ap.assigned_animation
func ver(que: String, bien: bool, dato: String) -> void:
	print("BIEN  " if bien else "MAL   ", que, "  ", dato)
	if not bien: mal += 1
