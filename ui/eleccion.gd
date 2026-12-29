class_name Eleccion
extends CanvasLayer
## Elegir héroe: el propio jugador posa en el cruce mientras el panel cuenta quién es.

signal elegido(quien: String)
signal vuelve
signal toque

const SITIO := Vector2(1.6, 3.6)
var jugador: Jugador
var quien := "darian"
var _camara := Camera3D.new()
var _gala := false             ## enseña la armadura que ganará
var _nombre := Tema.titular("", 44)
var _texto := RichTextLabel.new()
var _ver := Button.new()
var _fichas := {}
var _panel := PanelContainer.new()
var _luz := OmniLight3D.new()
var _altura := 0.0

func _init(j: Jugador) -> void:
	layer = 19
	jugador = j

func _ready() -> void:
	_camara.fov = 38
	_camara.far = 420
	_camara.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_camara)
	_luz.light_energy = 1.1
	_luz.omni_range = 6.0
	_luz.light_color = Color(1.0, 0.90, 0.78)
	add_child(_luz)
	visible = false
	var raiz := Control.new()
	raiz.theme = Tema.tema()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	raiz.add_child(_panel)
	raiz.resized.connect(_colocar)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_panel.add_child(v)
	var fila := GridContainer.new()
	fila.columns = 4
	fila.add_theme_constant_override("h_separation", 8)
	for h: String in Heroes.ORDEN:
		var b := Button.new()
		b.text = Heroes.DATOS[h]["nombre"]
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(0, 58)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 23)
		for e in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			var c: StyleBoxFlat = Tema.tema().get_stylebox(e, "Button").duplicate()
			c.set_content_margin_all(10)
			b.add_theme_stylebox_override(e, c)
		b.pressed.connect(func():
			toque.emit()
			_gala = false
			mostrar(h))
		_fichas[h] = b
		fila.add_child(b)
	v.add_child(fila)
	v.add_child(_nombre)
	_texto.bbcode_enabled = true
	_texto.fit_content = true
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texto.add_theme_font_override("bold_font", load("res://assets/fuentes/alegreya-sans-latin-700-normal.woff2"))
	for t in ["normal_font_size", "bold_font_size"]:
		_texto.add_theme_font_size_override(t, 23)
	_texto.add_theme_color_override("default_color", Tema.TINTA)
	v.add_child(_texto)
	var ir := Button.new()
	_boton(v, ir, "Empezar su historia", func(): elegido.emit(quien))
	var lleno: StyleBoxFlat = Tema.tema().get_stylebox("pressed", "Button").duplicate()
	ir.add_theme_stylebox_override("normal", lleno)
	_boton(v, _ver, "", func():
		_gala = not _gala
		mostrar(quien))
	_boton(v, Button.new(), "Volver", func(): vuelve.emit())

func _boton(v: VBoxContainer, b: Button, texto: String, hace: Callable) -> void:
	b.text = texto
	b.custom_minimum_size.y = 58
	b.pressed.connect(func():
		toque.emit()
		hace.call())
	v.add_child(b)

func abrir(terreno: Terreno) -> void:
	visible = true
	_gala = false
	_altura = terreno.altura(SITIO.x, SITIO.y)
	jugador.position = Vector3(SITIO.x, _altura + 0.02, SITIO.y)
	jugador.velocity = Vector3.ZERO
	jugador.reset_physics_interpolation()
	mostrar(quien)
	_colocar()
	_camara.make_current()

func cerrar() -> void:
	visible = false
	_luz.visible = false

func mostrar(h: String) -> void:
	quien = h
	for k in _fichas:
		_fichas[k].set_pressed_no_signal(k == h)
	jugador.vestir(h, "D" if _gala else "")
	jugador.modelo.rotation.y = 0.35
	_luz.visible = true
	var f: Dictionary = Heroes.DATOS[h]
	var b: Dictionary = Heroes.HABILIDADES[f["arma"]][0]
	_nombre.text = f["nombre"]
	_texto.text = "[center]%s  ·  Gremio del %s[/center]\n\n%s\n\n[b]%s[/b]\n[b]%s:[/b] %s." % [f["de"], f["gremio"], f["desc"], f["estilo"], b["nombre"], b["dice"]]
	_ver.text = "Ver su ropa de casa" if _gala else "Ver su primera armadura"

## En apaisado el panel va a la derecha; en vertical, abajo. El héroe queda centrado en lo que sobra.
func _colocar() -> void:
	var t := (_panel.get_parent() as Control).size
	var ancho := t.x > t.y
	var w := minf(t.x - 32.0, 560.0)
	_panel.custom_minimum_size.x = w
	_panel.reset_size()
	var alto := _panel.get_combined_minimum_size().y
	_panel.position = Vector2(t.x - w - 24.0, maxf((t.y - alto) / 2.0, 8.0)) if ancho else Vector2((t.x - w) / 2.0, t.y - alto - 16.0)
	var lejos := 4.6 if ancho else 7.6
	_camara.position = Vector3(SITIO.x, _altura + 1.15, SITIO.y + lejos)
	_luz.position = Vector3(SITIO.x + 1.2, _altura + 2.2, SITIO.y + 2.2)
	var alto_visto := 2.0 * lejos * tan(deg_to_rad(_camara.fov) / 2.0)
	_camara.h_offset = alto_visto * (w + 24.0) / 2.0 / t.y if ancho else 0.0
	_camara.v_offset = -0.12 if ancho else 0.0
	_camara.rotation.x = 0.0 if ancho else -atan(alto_visto * (alto + 16.0) / 2.0 / t.y / lejos)      # se inclina: bajarla la metería en el suelo

func _process(_d: float) -> void:
	if visible:
		_colocar()
