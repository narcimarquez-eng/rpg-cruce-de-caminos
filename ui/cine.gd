class_name Cine
extends CanvasLayer
## Escenas cortas: planos de cámara en el mundo o imágenes, con una frase debajo. Un toque pasa de plano; «Saltar» las acaba.

## En las pruebas sin pantalla no se ruedan: se da por vista cada escena.
static var apagado := DisplayServer.get_name() == "headless"

var rodando := false
var _camara := Camera3D.new()
var _foto := TextureRect.new()
var _antes := TextureRect.new()
var _bandas: Array[ColorRect] = []
var _titulo := Tema.titular("", 50)
var _texto := Interfaz.rotulo("", 28)
var _saltar := Button.new()
var _pasa := false
var _fin := false
var _t := 0.0

func _init() -> void:
	layer = 18
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func _ready() -> void:
	_camara.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_camara.fov = 50
	_camara.far = 420
	add_child(_camara)
	for f in [_antes, _foto]:
		f.set_anchors_preset(Control.PRESET_FULL_RECT)
		f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(f)
	for arriba in [true, false]:
		var b := ColorRect.new()
		b.color = Color(0.03, 0.025, 0.03)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.set_anchors_preset(Control.PRESET_TOP_WIDE if arriba else Control.PRESET_BOTTOM_WIDE)
		if arriba:
			b.offset_bottom = 64
		else:
			b.offset_top = -170
		add_child(b)
		_bandas.append(b)
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_titulo.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_titulo.offset_left = 0
	_titulo.offset_right = 0
	_titulo.offset_top = -262
	_titulo.offset_bottom = -186
	add_child(_titulo)
	_texto.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_texto.anchor_left = 0.08
	_texto.anchor_right = 0.92
	_texto.offset_top = -158
	_texto.offset_bottom = -14
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_texto)
	_saltar.theme = Tema.tema()
	_saltar.text = "Saltar"
	_saltar.focus_mode = Control.FOCUS_NONE
	_saltar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_saltar.offset_left = -160
	_saltar.offset_right = -16
	_saltar.offset_top = 12
	_saltar.offset_bottom = 68
	_saltar.pressed.connect(saltar)
	add_child(_saltar)

func saltar() -> void:
	_fin = true
	_pasa = true

## `planos`: {"foto"} o {"de": [sitio, a dónde mira], "a": [sitio, a dónde mira]}, con "texto", "titulo", "dura" y "hace" si los llevan.
func rodar(planos: Array) -> void:
	if apagado:
		for p in planos:
			if "hace" in p:
				p["hace"].call()
		return
	rodando = true
	_fin = false
	var vieja := get_viewport().get_camera_3d()
	visible = true
	for p: Dictionary in planos:
		if "hace" in p:
			p["hace"].call()
		if _fin:
			continue
		var foto := "foto" in p
		_antes.texture = _foto.texture if foto else null
		_antes.visible = foto
		_foto.visible = foto
		if foto:
			_foto.texture = load(p["foto"])
			_foto.modulate.a = 0.0
		else:
			_camara.make_current()
		_titulo.text = p.get("titulo", "")
		_texto.text = p.get("texto", "")
		var dura: float = maxf(p.get("dura", 4.0), 1.4 + _texto.text.length() * 0.062)
		_pasa = false
		_t = 0.0
		while _t < dura and not _pasa:
			var d := minf(get_process_delta_time(), 0.1)
			_t += d
			var k := _t / dura
			for l in [_titulo, _texto]:
				l.modulate.a = minf(_t * 2.5, 1.0)
			if foto:
				_foto.modulate.a = minf(_t * 1.6, 1.0)
				_foto.pivot_offset = _foto.size / 2.0
				_foto.scale = Vector2.ONE * (1.04 + 0.08 * k)
			else:
				var s := smoothstep(0.0, 1.0, k) * 0.5 + k * 0.5
				var a: Array = p.get("a", p["de"])
				_camara.look_at_from_position((p["de"][0] as Vector3).lerp(a[0], s), (p["de"][1] as Vector3).lerp(a[1], s))
			await get_tree().process_frame
	visible = false
	_foto.texture = null
	rodando = false
	if is_instance_valid(vieja) and vieja.is_inside_tree():
		vieja.make_current()

func _input(e: InputEvent) -> void:
	if not rodando or _t < 0.35:
		return
	var toca: bool = (e is InputEventScreenTouch and e.pressed) \
			or (e is InputEventMouseButton and e.pressed and e.device != InputEvent.DEVICE_ID_EMULATION) \
			or e.is_action_pressed("hablar") or e.is_action_pressed("saltar") or e.is_action_pressed("atacar")
	if toca and not ((e is InputEventScreenTouch or e is InputEventMouseButton) and _saltar.get_global_rect().has_point(e.position)):
		get_viewport().set_input_as_handled()
		_pasa = true
