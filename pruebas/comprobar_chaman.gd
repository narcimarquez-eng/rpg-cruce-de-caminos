extends SceneTree
## godot --headless --fixed-fps 60 -s pruebas/comprobar_chaman.gd : el chamán lanza desde el cristal del bastón, recula de espaldas y corre.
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
	var e := j._enemigo("chaman", c + Vector2(0, -9), 0.0, 20.0)
	j.efectos.enemigo(e)
	p.position = j._suelo(c)
	await pasos(5)
	ver("trae sus clips", ["Idle", "Walk", "run", "ElementalShot", "Hit", "Death"].all(func(n): return e._ap.has_animation(n)), "")
	e._pasar(Enemigo.Estado.PERSIGUE)
	while _orbes().is_empty(): await physics_frame
	var o: Orbe = _orbes()[0]
	var s: Skeleton3D = e.modelo.find_children("*", "Skeleton3D", true, false)[0]
	var cristal := s.global_transform * s.get_bone_global_pose(s.find_bone("Cristal")).origin
	ver("el orbe nace en el cristal, por delante", o.position.distance_to(cristal) < 0.5 and (o.position - e.global_position).dot(e._frente()) > 0.7, "%s, a %.2f m del cristal" % [o.position - e.global_position, o.position.distance_to(cristal)])
	var v := p.vida.actual
	await pasos(70)
	ver("acierta a quien no se mueve", is_equal_approx(v - p.vida.actual, e.f["dano"]), "%.1f" % (v - p.vida.actual))
	e._pasar(Enemigo.Estado.PERSIGUE)
	e._espera = 9.0
	p.position = j._suelo(Vector2(e.position.x, e.position.z + 3.0))
	var lejos := e.position.distance_to(p.position)
	await pasos(30)
	ver("si te acercas recula andando hacia atrás", e.position.distance_to(p.position) > lejos + 0.2 and e._ap.assigned_animation == "Walk" and e._ap.speed_scale < 0.0, "%.1f → %.1f m" % [lejos, e.position.distance_to(p.position)])
	p.position = j._suelo(Vector2(e.position.x, e.position.z + 17.0))
	await pasos(50)
	ver("si te alejas corre", e._ap.assigned_animation == "run" and e._ap.speed_scale > 0.5, "%s ×%.2f" % [e._ap.assigned_animation, e._ap.speed_scale])
	print("TODO BIEN" if mal == 0 else "%d FALLOS" % mal)
	quit(mal)

func _orbes() -> Array:
	return j.get_children().filter(func(o): return o is Orbe)

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

func ver(que: String, bien: bool, dato: String) -> void:
	mal += int(not bien)
	print("%s  %s  %s" % ["BIEN " if bien else "FALLO", que, dato])
