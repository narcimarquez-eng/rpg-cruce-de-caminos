class_name Interfaz
extends CanvasLayer
## Vida, objetivo, enemigo y diálogos.

signal dialogo_cerrado
signal frase
signal pausar
signal oficio
signal mision

const TINTA := Color(0.97, 0.92, 0.82)
const SOMBRA := Color(0.10, 0.08, 0.07)

var vida := Barra.new()
var enemigo := Barra.new()
var experiencia := Barra.new()
var _nivel := rotulo("", 19)
var _boton_oficio := Button.new()
var _avisos: Array = []        ## los que esperan su turno
var _nombre := rotulo("", 21)
var _meta := rotulo("", 21)
var _recados := rotulo("", 18)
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
	experiencia.position = Vector2(24, 50)
	experiencia.estela = false
	experiencia.size = Vector2(290, 5)
	experiencia.color = Color(0.80, 0.60, 0.22)
	add_child(experiencia)
	_nivel.position = Vector2(22, 58)
	add_child(_nivel)
	_meta.position = Vector2(22, 84)
	add_child(_meta)
	_recados.position = Vector2(22, 114)
	_recados.modulate.a = 0.85
	add_child(_recados)
	add_child(marca)
	_boton_pausa()
	fps.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	fps.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	fps.offset_right = -240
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
	get_viewport().size_changed.connect(_estrechar)
	_estrechar.call_deferred()
	_aviso.set_anchors_and_offsets_preset(Control.PRESET_HCENTER_WIDE)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.offset_left += 170
	_aviso.offset_right -= 170
	_aviso.offset_top -= 190
	_aviso.offset_bottom -= 190
	_aviso.modulate.a = 0.0
	add_child(_aviso)
	_dialogo()

## En vertical, la barra del enemigo baja para no pisar la del héroe.
func _estrechar() -> void:
	var baja := 100.0 if get_viewport().get_visible_rect().size.x < 1040.0 else 0.0
	enemigo.offset_top = 24 + baja
	enemigo.offset_bottom = 38 + baja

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
	fps.text = "%d fps · imagen al %d %%" % [Engine.get_frames_per_second(), roundi(get_viewport().scaling_3d_scale * 100.0)]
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

## Los recados a medias, debajo del objetivo.
func recados(l: Array) -> void:
	_recados.text = "\n".join(l.map(func(t: String): return "·  " + t))

func aviso(t: String, dura := 2.0) -> void:
	_avisos.append([t, dura])
	if _avisos.size() == 1:
		_avisar()

func _avisar() -> void:
	_aviso.text = _avisos[0][0]
	_aviso.add_theme_font_size_override("font_size", 46 if _aviso.text.length() < 40 else 31)      # los largos, más pequeños y en varias líneas
	var w := create_tween()
	w.tween_property(_aviso, "modulate:a", 1.0, 0.3)
	w.tween_interval(_avisos[0][1])
	w.tween_property(_aviso, "modulate:a", 0.0, 0.5)
	w.tween_callback(func():
		_avisos.pop_front()
		if _avisos:
			_avisar())

## Nivel, rango y experiencia. El botón se ilumina si hay puntos por gastar.
func progreso(o: Oficio) -> void:
	_nivel.text = "Nivel %d  ·  %s" % [o.nivel, o.titulo()]
	experiencia.poner(o.experiencia, o.falta())
	_boton_oficio.set_meta("puntos", o.puntos)
	_boton_oficio.queue_redraw()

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
	var o := _boton_oficio
	_esquina(o, 92)
	o.draw.connect(func():
		var c := Vector2(30, 30)
		var puntos: int = o.get_meta("puntos", 0)
		var e: PackedVector2Array = []
		for i in 10:
			e.append(c + Vector2(0, -17.0 if i % 2 == 0 else -7.5).rotated(i * PI / 5))
		o.draw_colored_polygon(e, Tema.ORO if puntos else Color(Tema.TINTA, 0.85))
		if puntos:
			o.draw_circle(Vector2(50, 10), 13, Color(0.70, 0.16, 0.10))
			var f := o.get_theme_default_font()
			var w := f.get_string_size(str(puntos), HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
			o.draw_string(f, Vector2(50 - w / 2, 16), str(puntos), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Tema.TINTA))
	o.pressed.connect(func(): oficio.emit())
	var b := Button.new()
	_esquina(b, 18)
	b.draw.connect(func():
		for x in [21, 33]:
			b.draw_rect(Rect2(x, 19, 7, 22), Tema.TINTA))
	b.pressed.connect(func(): pausar.emit())

	var m := Button.new()                  # un pergamino: «Mi misión»
	_esquina(m, 166)
	m.draw.connect(func():
		m.draw_rect(Rect2(17, 15, 26, 30), Tema.TINTA)
		for y in [21, 37]:
			m.draw_line(Vector2(22, y), Vector2(38, y), Tema.FONDO, 2.0)
		m.draw_colored_polygon([Vector2(30, 24), Vector2(35, 29), Vector2(30, 34), Vector2(25, 29)], Color(0.70, 0.16, 0.10)))
	m.pressed.connect(func(): mision.emit())

func _esquina(b: Button, margen: float) -> void:
	b.theme = Tema.tema()
	b.focus_mode = Control.FOCUS_NONE
	b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	b.offset_left = -margen - 60
	b.offset_right = -margen
	b.offset_top = 14
	b.offset_bottom = 74
	add_child(b)

## Recordatorio de los controles, unos segundos.
func ayuda() -> void:
	var l := rotulo("Pulgar izquierdo: moverte   ·   Arrastra a la derecha: mirar   ·   Dos dedos: acercar" \
			if DisplayServer.is_touchscreen_available() else \
			"WASD: moverte   ·   Clic o J: atacar   ·   Q, R, T: habilidades   ·   O: oficio   ·   C: esquivar   ·   Espacio: saltar   ·   E: hablar   ·   Arrastra: mirar", 21)
	l.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = 124 if _recados.text == "" else 196
	l.offset_left = 24
	l.offset_right = -24
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(l)
	var t := create_tween()
	t.tween_interval(9.0)
	t.tween_property(l, "modulate:a", 0.0, 1.0)
	t.tween_callback(l.queue_free)
