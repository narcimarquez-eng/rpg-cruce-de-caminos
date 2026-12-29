extends SceneTree
## godot --headless --fixed-fps 60 -s pruebas/comprobar_mapas.gd : «Probar mapas» lleva a cada sitio, con los fps a la vista, y no toca la partida guardada.
var mal := 0

func _initialize() -> void:
	var antes := _guardado()
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(40)
	var visto := {}
	for n in Muestra.SITIOS:
		Muestra.quien = Heroes.ORDEN[visto.size() % 4]
		if visto.is_empty():
			pulsa("Probar mapas")
			await pasos(3)
			pulsa(Muestra.SITIOS[n]["nombre"])
		else:
			current_scene.mandos.pausar.emit()
			await pasos(3)
			pulsa("Probar otro mapa")
			await pasos(3)
			pulsa(Muestra.SITIOS[n]["nombre"])
		await pasos(150)
		var j: Juego = current_scene
		while j.interfaz.hablando():
			j.interfaz._siguiente()
			await pasos(2)
		var p := Vector2(j.jugador.position.x, j.jugador.position.z)
		var s: Dictionary = Muestra.SITIOS[n]
		ver(n, j.mapa == s["mapa"] and j.jugando and j.interfaz.fps.visible and p.distance_to(s["en"]) < 6.0 and j.jugador.vida.viva() and j.jugador.heroe == Heroes.DATOS[Muestra.quien] and (not "paso" in s or j.mision.paso == s["paso"]),
			"%s %s %s con %s" % [j.mapa, j.jugador.position, j.interfaz._meta.text, Muestra.quien])
		visto[n] = true
	current_scene.partida.escribir()
	ver("la partida guardada no cambia", _guardado() == antes, "")
	current_scene.mandos.pausar.emit()
	await pasos(3)
	pulsa("Ir a la portada")
	await pasos(100)
	ver("y se vuelve a la portada", current_scene.menu.visible and not Muestra.activa, "")
	print("TODO BIEN" if mal == 0 else "%d FALLOS" % mal)
	quit(mal)

func _guardado() -> String:
	return FileAccess.get_file_as_string(Partida.ARCHIVO) if FileAccess.file_exists(Partida.ARCHIVO) else ""

func pulsa(texto: String) -> void:
	for b: Button in current_scene.menu.find_children("*", "Button", true, false):
		if b.text == texto and not b.is_queued_for_deletion() and not b.get_parent().is_queued_for_deletion():
			b.pressed.emit()
			return
	ver("existe el botón " + texto, false, "")

func pasos(n: int) -> void:
	for i in n: await physics_frame

func ver(que: String, bien: bool, dato: String) -> void:
	mal += int(not bien)
	print("%s  %s  %s" % ["BIEN " if bien else "FALLO", que, dato])
