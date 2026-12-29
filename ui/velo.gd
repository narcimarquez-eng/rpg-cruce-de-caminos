class_name Velo
extends CanvasLayer
## Tapa la pantalla al empezar mientras una cámara recorre las zonas del mundo:
## así los sombreadores se compilan antes de jugar y no a tirones durante la partida.

signal listo

const PARADAS := [      ## [posición (x, z), giro en grados]
	[Vector2(3, 10), 0], [Vector2(3, 10), 180], [Vector2(33, -33), 0], [Vector2(33, -33), 180],
	[Vector2(-18, -34), 20], [Vector2(-18, -34), 200]]
const FOTOGRAMAS := 2          ## por parada

var _fondo := ColorRect.new()

func _init() -> void:
	layer = 50
	_fondo.color = Color(0.14, 0.12, 0.11)
	_fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fondo)
	var t := Interfaz.rotulo("El camino comienza…", 34)
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fondo.add_child(t)

## `personajes`: se les pone el fogonazo del golpe para dejarlo compilado también.
func preparar(terreno: Terreno, personajes: Array, en_parada: Callable) -> void:
	var c := Camera3D.new()
	c.far = 400.0
	c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(c)
	c.make_current()
	await get_tree().process_frame
	for p in PARADAS:
		c.position = Vector3(p[0].x, terreno.altura(p[0].x, p[0].y) + 2.2, p[0].y)
		c.rotation = Vector3(-0.08, deg_to_rad(p[1]), 0)
		for m in personajes:
			Destello.en(m)
		en_parada.call(c.position - c.basis.z * 3.0)
		for i in FOTOGRAMAS:
			await get_tree().process_frame
	listo.emit()
	c.queue_free()
	var t := create_tween()
	t.tween_property(_fondo, "modulate:a", 0.0, 0.5)
	t.tween_callback(queue_free)
