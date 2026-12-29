extends SceneTree
## godot --rendering-driver opengl3 -s pruebas/comprobar_arranque.gd : la luz no debe cambiar una vez que se ve el juego.
func _initialize() -> void:
	Juego.directo = true
	var j: Node = load("res://nucleo/juego.tscn").instantiate()
	root.add_child(j)
	var base := -1.0
	var peor := 0.0
	var visto := 0
	for i in 60:
		var t := Time.get_ticks_msec()
		await process_frame
		var img := root.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img = img.get_region(Rect2i(0, img.get_height() / 4, img.get_width(), img.get_height() / 2))
		img.resize(1, 1, Image.INTERPOLATE_LANCZOS)
		var luz := img.get_pixel(0, 0).get_luminance()
		var velo: bool = "velo" in j and is_instance_valid(j.velo)
		print("%2d  %s  luz %.3f  %d ms" % [i, "velo " if velo else "juego", luz, Time.get_ticks_msec() - t])
		if not velo:
			visto += 1
			if base < 0.0: base = luz
			peor = maxf(peor, absf(luz - base) / base)
			if visto >= 14: break
	var bien := visto > 5 and peor < 0.04
	print("%s  la luz cambia como mucho un %.1f %% a la vista" % ["BIEN" if bien else "FALLO", peor * 100])
	quit(0 if bien else 1)
