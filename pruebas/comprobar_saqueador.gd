extends SceneTree
## godot --headless --fixed-fps 60 -s pruebas/comprobar_saqueador.gd : el saqueador arroja el hacha, se puede esquivar y nunca se queda sin ella.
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
	var c := Juego.SALIDA
	var e := j._enemigo("saqueador", c + Vector2(0, -8), 0.0, 20.0)
	j.efectos.enemigo(e)
	p.position = j._suelo(c)
	await pasos(5)
	ver("trae sus clips", ["Idle", "Walk", "run", "Attack", "AxeThrow", "Hit", "Death"].all(func(n): return e._ap.has_animation(n)), "")
	await prepara(e)
	ver("a media distancia arroja el hacha", _tira(e), "a %.1f m" % e.global_position.distance_to(p.position))
	var v := p.vida.actual
	while _hachas().is_empty(): await physics_frame
	var h: Hacha = _hachas()[0]
	ver("sale de la mano", h.position.distance_to(e.global_position + Vector3.UP * 1.7) < 1.3, str(h.position - e.global_position))
	await pasos(3)
	ver("y en la mano ya no está", _talla(e) < 0.1, "%.3f" % _talla(e))
	await pasos(60)
	ver("acierta a quien no se mueve", is_equal_approx(v - p.vida.actual, e.f["arroja"]["dano"]), "%.1f" % (v - p.vida.actual))
	while e.estado == Enemigo.Estado.ATACA: await physics_frame
	ver("vuelve a tener hacha", _talla(e) > 0.9, "%.2f" % _talla(e))
	var o := j._enemigo("saqueador", c + Vector2(2, -9), 0.0, 20.0)
	await prepara(e)
	ver("si uno arroja, los demás esperan", o._recarga > 2.5, "%.1f s" % o._recarga)
	o.queue_free()
	while e.estado == Enemigo.Estado.ATACA: await physics_frame
	await pasos(90)
	p.vida.curar(200)
	await prepara(e)
	while _hachas().is_empty(): await physics_frame
	v = p.vida.actual
	p.position = j._suelo(Vector2(p.position.x + 2.5, p.position.z))
	await pasos(40)
	ver("apartarse la evita", p.vida.actual == v, "%.0f de %.0f" % [p.vida.actual, v])
	while e.estado == Enemigo.Estado.ATACA: await physics_frame
	await pasos(90)
	await prepara(e)
	while _hachas().is_empty(): await physics_frame
	await pasos(6)
	e._entereza = 0.0
	e.recibir(1.0, p.position)
	await pasos(20)
	ver("si le interrumpen no se queda sin hacha", e.estado == Enemigo.Estado.HERIDO and _talla(e) > 0.9, "%.2f" % _talla(e))
	e._recarga = 99.0
	p.position = j._suelo(Vector2(e.position.x, e.position.z + 9.0))
	await pasos(70)
	ver("persigue corriendo", e._ap.assigned_animation == "run" or e._ap.assigned_animation == "Attack", e._ap.assigned_animation)
	print("TODO BIEN" if mal == 0 else "%d FALLOS" % mal)
	quit(mal)

## Lo deja a ocho metros, de cara y con el arma lista, y espera a que se decida.
func prepara(e: Enemigo) -> void:
	p.position = j._suelo(Juego.SALIDA)
	e.position = j._suelo(Juego.SALIDA + Vector2(0, -8))
	e.modelo.rotation.y = 0.0
	e._pasar(Enemigo.Estado.PERSIGUE)
	e._recarga = 0.0
	var n := 0
	while not _tira(e) and n < 300:
		await physics_frame
		n += 1

func _tira(e: Enemigo) -> bool:
	return e.estado == Enemigo.Estado.ATACA and "cada" in e._a

func _hachas() -> Array:
	return j.get_children().filter(func(o): return o is Hacha)

func _talla(e: Enemigo) -> float:
	var s: Skeleton3D = e.modelo.find_children("*", "Skeleton3D", true, false)[0]
	return s.get_bone_pose_scale(s.find_bone("Hacha")).x

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

func ver(que: String, bien: bool, dato: String) -> void:
	mal += int(not bien)
	print("%s  %s  %s" % ["BIEN " if bien else "FALLO", que, dato])
