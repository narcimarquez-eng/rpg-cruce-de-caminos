extends SceneTree
## godot --headless --fixed-fps 60 -s pruebas/comprobar_menu.gd : portada, pausa, ajustes, sonido y reinicio.
var j: Juego
var mal := 0

func _initialize() -> void:
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(60)
	j = current_scene
	ver("empieza en la portada", j.menu.visible and not j.interfaz.visible and root.get_camera_3d() == j.portada, "")
	ver("suena la música", j.sonido._calma.playing and j.sonido._ambiente.playing, "")
	var a := j.jugador.position
	j.mandos.tactil = Vector2(0, -1)
	await pasos(40)
	ver("en la portada nadie se mueve", a.distance_to(j.jugador.position) < 0.1, "")
	j.mandos.tactil = Vector2.ZERO
	var antes: Dictionary = j.ajustes._v.duplicate()
	pulsa("Ajustes")
	await pasos(3)
	var reglas := j.menu.find_children("*", "HSlider", true, false).filter(func(n): return not n.is_queued_for_deletion())
	reglas[0].value = 0.0
	ver("el volumen llega al bus", AudioServer.is_bus_mute(AudioServer.get_bus_index("Musica")), "")
	pulsa("Automática")
	pulsa("Alta")
	pulsa("Media")
	ver("la calidad baja la resolución", is_equal_approx(root.scaling_3d_scale, 0.58), "%.2f" % root.scaling_3d_scale)
	pulsa("Volver")
	await pasos(3)
	var otro := Ajustes.new()
	ver("los ajustes se guardan", otro.leer("calidad") == 3 and otro.leer("musica") == 0.0, "")
	otro.free()
	for k in antes: j.ajustes.poner(k, antes[k])
	j.ajustes.guardar()
	ver("vuelven a su sitio", is_equal_approx(root.scaling_3d_scale, 1.0), "")
	var q := j.calidad
	q.medir(20.0)
	q.medir(20.0)
	for i in Calidad.PACIENCIA: q.medir(60.0)
	ver("si sobran fps, la imagen se recupera", is_equal_approx(root.scaling_3d_scale, 0.9), "%.2f" % root.scaling_3d_scale)
	for i in Calidad.PACIENCIA: q.medir(60.0)
	q.medir(20.0)
	for i in Calidad.PACIENCIA * 3: q.medir(60.0)
	ver("y no insiste con la que no aguanta", is_equal_approx(root.scaling_3d_scale, 0.9), "%.2f" % root.scaling_3d_scale)
	q.modo = 1
	q.modo = 0
	pulsa("Créditos")
	await pasos(3)
	pulsa("Volver")
	await pasos(3)
	pulsa("Jugar" if j.menu.guardada == null else "Nueva partida")
	await pasos(60)
	ver("se abre la elección de héroe", j.eleccion.visible and root.get_camera_3d() == j.eleccion._camara and j.jugador.visible, "")
	for h in Heroes.ORDEN:
		j.eleccion._fichas[h].pressed.emit()
		await pasos(3)
		ver("posa " + h, j.jugador.heroe == Heroes.DATOS[h] and Heroes.DATOS[h]["nombre"] == j.eleccion._nombre.text, "")
	j.eleccion.elegido.emit("lyra")
	await pasos(200)
	j = current_scene               # su pueblo es otro mapa: la escena es nueva
	j.partida.guarda = false
	ver("cada héroe empieza en su pueblo", j.mapa == "claraluz" and j.mision.paso == Mision.Paso.LY_VIOLANTE, "")
	while j.interfaz.hablando():
		j.interfaz._siguiente()
	await pasos(20)
	ver("Jugar arranca la partida", j.jugando and j.interfaz.visible and not j.menu.visible and root.get_camera_3d() == j.camara, "")
	var cuenta := {}
	j.jugador.hace.connect(func(q): cuenta[q] = cuenta.get(q, 0) + 1)
	j.mandos.tactil = Vector2(0, -1)
	await pasos(300)
	ver("pisadas al correr", cuenta.get("carrera", 0) >= 7 and cuenta.get("carrera", 0) <= 13, "%d en 5 s" % cuenta.get("carrera", 0))
	cuenta.clear()
	j.mandos.tactil = Vector2(0, -0.35)
	await pasos(300)
	ver("pisadas al andar", cuenta.get("paso", 0) >= 6 and cuenta.get("paso", 0) <= 14, "%d en 5 s" % cuenta.get("paso", 0))
	j.mandos.tactil = Vector2(0, -1)
	j.mandos.pausar.emit()
	await pasos(2)
	a = j.jugador.position
	await pasos(40)
	ver("la pausa detiene el mundo", paused and j.menu.visible and a.distance_to(j.jugador.position) < 0.01, "")
	pulsa("Continuar")
	await pasos(10)
	ver("Continuar reanuda", not paused and not j.menu.visible and j.interfaz.visible, "")
	j.sonido.combate(true)
	await pasos(100)
	ver("la lucha cambia la música", j.sonido._lucha.playing and j.sonido._lucha.volume_db > -9.0 and j.sonido._calma.volume_db < -40.0, "")
	j.sonido.combate(false)
	await pasos(300)
	ver("y luego vuelve la calma", not j.sonido._lucha.playing and j.sonido._calma.volume_db > -11.0, "")
	# El botón Atrás del móvil
	var atras := func():
		root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await pasos(2)
	await atras.call()
	ver("Atrás pausa", paused and j.menu.visible, "")
	pulsa("Ajustes")
	await atras.call()
	ver("Atrás sale de los ajustes", paused and j.menu.visible and not j.menu._honda, "")
	await atras.call()
	ver("Atrás reanuda", not paused and not j.menu.visible, "")
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ver("salir de la app pausa", paused and j.menu.visible, "")
	j.menu.continuar.emit()
	await pasos(2)
	j.mandos.pausar.emit()
	await pasos(2)
	pulsa("Volver a empezar")
	await pasos(160)
	var n: Juego = current_scene
	ver("Volver a empezar entra directo", n != j and n.jugando and not paused and n.mapa == "claraluz" and n.mision.paso == Mision.Paso.LY_VIOLANTE, "")
	print("TODO BIEN" if mal == 0 else "%d FALLOS" % mal)
	quit(mal)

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
