class_name Interfaz
extends CanvasLayer
## Vida, objetivo, enemigo y diálogos.

signal dialogo_cerrado

const TINTA := Color(0.97, 0.92, 0.82)
const SOMBRA := Color(0.10, 0.08, 0.07)

var vida := Barra.new()
var enemigo := Barra.new()
var _nombre := rotulo("Drogath, orco de guerra", 21)
var _meta := rotulo("", 21)
var _aviso := rotulo("", 46)
var _fps := rotulo("", 17)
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
	_fps.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_fps.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_fps.offset_right = -20
	_fps.offset_top = 14
	add_child(_fps)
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
	var e := StyleBoxFlat.new()
	e.bg_color = Color(0.09, 0.07, 0.06, 0.90)
	e.border_color = Color(0.80, 0.66, 0.42)
	e.set_border_width_all(2)
	e.set_corner_radius_all(6)
	e.set_content_margin_all(22)
	_caja.add_theme_stylebox_override("panel", e)
	_caja.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_caja.anchor_left = 0.12
	_caja.anchor_right = 0.88
	_caja.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_caja.offset_bottom = -28
	_caja.visible = false
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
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
	_fps.text = "%d fps" % Engine.get_frames_per_second()
	if _caja.visible:
		_t += d
		_texto.visible_characters = int(_t * 55.0)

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
