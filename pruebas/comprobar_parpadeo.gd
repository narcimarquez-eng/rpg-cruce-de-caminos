extends SceneTree
## godot -s pruebas/comprobar_parpadeo.gd [-- carpeta]: la cámara da un paso corto que obliga a repartir los
## árboles. La imagen de ese instante y la de después, sin mover nada, deben ser casi iguales.
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var v: Node = load("res://pruebas/visor_mundo.tscn").instantiate()
	root.add_child(v)
	await process_frame
	v.get_node("Interfaz").visible = false
	v.get_node("Cruce/Pasto").visible = false
	# Sin viento, dos imágenes con la cámara en el mismo sitio tienen que ser idénticas
	var viento: ShaderInclude = load("res://materiales/viento.gdshaderinc")
	viento.code = viento.code.replace("TIME", "0.0")
	var hojas: Shader = load("res://materiales/follaje.gdshader")
	hojas.code = hojas.code.replace("TIME", "0.0")
	var mal := 0
	var sitios := ["Castillo", "Camino al bosque"]
	if OS.get_environment("SITIO") != "":      # SITIO=1 mira solo el segundo: así se pueden repartir
		sitios = [sitios[int(OS.get_environment("SITIO"))]]
	for n in sitios:
		v.ver(n)
		await _esperar(12)
		for paso in 3:
			v.cam.position -= v.cam.global_basis.z * 1.05
			await process_frame          # reparte
			await process_frame
			var antes := root.get_texture().get_image()
			await _esperar(12)
			await process_frame
			await process_frame
			var luego := root.get_texture().get_image()
			var k := _cambio(antes, luego)
			if k > 0.3: mal += 1
			print("BIEN  " if k <= 0.3 else "MAL   ", n, " paso ", paso, ": cambia el %.2f %% de la imagen" % k)
			if a.size() and paso == 0:
				antes.save_png("%s/p_%s_a.png" % [a[0], n.left(4)])
				luego.save_png("%s/p_%s_b.png" % [a[0], n.left(4)])
	quit(1 if mal else 0)

func _esperar(n: int) -> void:
	RenderingServer.render_loop_enabled = false      # mientras se espera no hace falta pintar
	for i in n:
		await physics_frame
		await process_frame
	RenderingServer.render_loop_enabled = true

func _cambio(a: Image, b: Image) -> float:
	var c := 0
	for y in range(0, a.get_height(), 2):
		for x in range(0, a.get_width(), 2):
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			if absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.25:
				c += 1
	return 400.0 * c / (a.get_width() * a.get_height())
