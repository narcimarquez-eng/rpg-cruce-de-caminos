class_name Juego
extends Node3D
## Arranque: une mundo, jugador, cámara, mandos e interfaz.

@onready var terreno: Terreno = $Cruce/Terreno
@onready var jugador: Jugador = $Jugador
var mandos := Mandos.new()
var camara := CamaraTercera.new()
var tactil := MandosTactiles.new()
var _fps := Label.new()

func _ready() -> void:
	jugador.position = Vector3(3, terreno.altura(3, 10) + 0.05, 10)     # llega por el camino del sur
	jugador.modelo.rotation.y = PI
	jugador.reset_physics_interpolation()
	add_child(mandos)
	add_child(camara)
	jugador.conectar(mandos, camara)
	camara.seguir(jugador, mandos)
	camara.make_current()
	$Cruce/Pasto.pisa = jugador
	var calidad := Calidad.new()
	calidad.pasto = $Cruce/Pasto
	add_child(calidad)
	_interfaz()
	get_window().size_changed.connect(_escalar)
	_escalar()

## En vertical o pantalla dividida, botones y letra conservan el tamaño del dedo.
func _escalar() -> void:
	var v := Vector2(get_window().size)
	var base := minf(v.x / 1280.0, v.y / 800.0)
	get_window().content_scale_factor = clampf(minf(v.x, v.y) / 800.0 / base, 1.0, 1.7)

func _interfaz() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	tactil.mandos = mandos
	capa.add_child(tactil)
	_fps.position = Vector2(20, 14)
	_rotulo(_fps, 20)
	capa.add_child(_fps)
	var ayuda := Label.new()
	ayuda.text = "Pulgar izquierdo: moverte   ·   Arrastra a la derecha: mirar   ·   Dos dedos: zoom" \
			if DisplayServer.is_touchscreen_available() else \
			"WASD: moverte   ·   Mayús: caminar   ·   Espacio: saltar   ·   C: esquivar   ·   Arrastra: mirar"
	ayuda.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	ayuda.offset_top = 56
	ayuda.offset_left = 24
	ayuda.offset_right = -24
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rotulo(ayuda, 23)
	capa.add_child(ayuda)
	var t := create_tween()
	t.tween_interval(9.0)
	t.tween_property(ayuda, "modulate:a", 0.0, 1.0)
	t.tween_callback(ayuda.queue_free)

func _rotulo(l: Label, cuerpo: int) -> void:
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", cuerpo)
	l.add_theme_color_override("font_color", Color(0.97, 0.92, 0.82))
	l.add_theme_color_override("font_outline_color", Color(0.10, 0.08, 0.07))
	l.add_theme_constant_override("outline_size", 6)

func _process(_d: float) -> void:
	_fps.text = "%d fps" % Engine.get_frames_per_second()
