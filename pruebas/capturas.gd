extends SceneTree
## godot -s pruebas/capturas.gd -- <carpeta> <vista>... : guarda una imagen de cada vista de VisorMundo.
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var v: Node = load("res://pruebas/visor_mundo.tscn").instantiate()
	root.add_child(v)
	await process_frame
	v.get_node("Interfaz").visible = false
	for n in a.slice(1):
		v.ver(n)
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await process_frame
		var info := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		print(n, ": ", info, " triángulos, ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " órdenes de dibujo (con sombras)")
		root.get_texture().get_image().save_png("%s/%s.png" % [a[0], n])
	quit()
