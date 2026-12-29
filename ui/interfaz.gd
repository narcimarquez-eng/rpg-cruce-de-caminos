class_name Interfaz
extends CanvasLayer
## Vida, objetivo, enemigo y diálogos.

signal dialogo_cerrado
signal frase
signal pausar

const TINTA := Color(0.97, 0.92, 0.82)
const SOMBRA := Color(0.10, 0.08, 0.07)

var vida := Barra.new()
var enemigo := Barra.new()
var _nombre := rotulo("", 21)
var _meta := rotulo("", 21)
var _aviso := Tema.titular("", 46)
var fps := rotulo("", 17)
var marca := Marca.new()
var _caja := PanelContainer.new()
var _quien := rotulo("", 23)
var _texto := rotulo("", 25)
var _lineas: Array = []
var _t := 0.0

static func rotulo(t: String, cuerpo: int) -> Label:
	var l := Label.new()
	l.text = t
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", cuerpo)
	l.add_theme_color_override("font_color", TINTA)
	l.add_theme_color_override("font_outline_color", SOMBRA)
	l.add_theme_constant_override("outline_size", 6)
	return l

func _ready() -> void:
	vida.position = Vector2(24, 24)
	vida.size = Vector2(290, 18)
	add_child(vida)
	_meta.position = Vector2(22, 52)
	add_child(_meta)
	add_child(marca)
	_boton_pausa()
	fps.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	fps.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	fps.offset_right = -92
	fps.offset_top = 26
	add_child(fps)
	enemigo.set_anchors_preset(Control.PRESET_CENTER_TOP)
	enemigo.offset_left = -190
	enemigo.offset_right = 190
	enemigo.offset_top = 24
	enemigo.offset_bottom = 38
	enemigo.color = Color(0.55, 0.50, 0.40)
	add_child(enemigo)
	_nombre.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_nombre.offset_top = 16
	_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemigo.add_child(_nombre)
	enemigo.visible = false
	_aviso.set_anchors_and_offsets_preset(Control.PRESET_HCENTER_WIDE)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.offset_top -= 190
	_aviso.offset_bottom -= 190
	_aviso.modulate.a = 0.0
	add_child(_aviso)
	_dialogo()

func _dialogo() -> void:
	_caja.add_theme_stylebox_override("panel", Tema.panel())
	_caja.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_caja.anchor_left = 0.12
	_caja.anchor_right = 0.88
	_caja.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_caja.offset_bottom = -28
	_caja.visible = false
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_quien.add_theme_font_override("font", load(Tema.TITULAR))
	_quien.add_theme_color_override("font_color", Color(0.95, 0.76, 0.42))
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size.y = 74
	var sigue := rotulo("Toca para seguir", 18)
	sigue.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	sigue.modulate.a = 0.7
	for c in [_quien, _texto, sigue]:
		v.add_child(c)
	_caja.add_child(v)
	add_child(_caja)

func _process(d: float) -> void:
	fps.text = "%d fps" % Engine.get_frames_per_second()
	if _caja.visible:
		_t += d
		_texto.visible_characters = int(_t * 55.0)

## Enseña la vida del enemigo que esté peleando, o la quita con null.
func rival(e: Enemigo) -> void:
	enemigo.visible = e != null
	if e:
		_nombre.text = e.f["nombre"]
		enemigo.poner(e.vida.actual, e.vida.tope)

func objetivo(t: String) -> void:
	_meta.text = t
	_meta.modulate = Color(1.6, 1.4, 0.9)
	create_tween().tween_property(_meta, "modulate", Color.WHITE, 1.5)

func aviso(t: String, dura := 2.0) -> void:
	_aviso.text = t
	var w := create_tween()
	w.tween_property(_aviso, "modulate:a", 1.0, 0.3)
	w.tween_interval(dura)
	w.tween_property(_aviso, "modulate:a", 0.0, 0.7)

func hablar(quien: String, lineas: Array) -> void:
	_quien.text = quien
	_quien.visible = quien != ""
	_lineas = lineas.duplicate()
	_caja.visible = true
	_siguiente()

func hablando() -> bool:
	return _caja.visible

func _siguiente() -> void:
	if _lineas.is_empty():
		_caja.visible = false
		dialogo_cerrado.emit()
		return
	_texto.text = _lineas.pop_front()
	_texto.visible_characters = 0
	_t = 0.0
	frase.emit()

func _input(e: InputEvent) -> void:
	if not _caja.visible:
		return
	var toca: bool = (e is InputEventScreenTouch and e.pressed) \
			or (e is InputEventMouseButton and e.pressed and e.device != InputEvent.DEVICE_ID_EMULATION) \
			or e.is_action_pressed("hablar") or e.is_action_pressed("saltar") or e.is_action_pressed("atacar")
	if toca and _t > 0.15:
		get_viewport().set_input_as_handled()
		if _texto.visible_characters < _texto.text.length():
			_t = 99.0                    # primer toque: enseña la frase entera
		else:
			_siguiente()

func _boton_pausa() -> void:
	var b := Button.new()
	b.theme = Tema.tema()
	b.focus_mode = Control.FOCUS_NONE
	b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	b.offset_left = -78
	b.offset_right = -18
	b.offset_top = 14
	b.offset_bottom = 74
	b.draw.connect(func():
		for x in [21, 33]:
			b.draw_rect(Rect2(x, 19, 7, 22), Tema.TINTA))
	b.pressed.connect(func(): pausar.emit())
	add_child(b)

## Recordatorio de los controles, unos segundos.
func ayuda() -> void:
	var l := rotulo("Pulgar izquierdo: moverte   ·   Arrastra a la derecha: mirar   ·   Dos dedos: acercar" \
			if DisplayServer.is_touchscreen_available() else \
			"WASD: moverte   ·   Clic o J: atacar   ·   Q: habilidad   ·   C: esquivar   ·   Espacio: saltar   ·   E: hablar   ·   Arrastra: mirar", 21)
	l.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = 92
	l.offset_left = 24
	l.offset_right = -24
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(l)
	var t := create_tween()
	t.tween_interval(9.0)
	t.tween_property(l, "modulate:a", 0.0, 1.0)
	t.tween_callback(l.queue_free)
