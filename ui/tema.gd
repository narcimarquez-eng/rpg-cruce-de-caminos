class_name Tema
## Letra, colores y botones comunes a toda la interfaz.

const ORO := Color(0.88, 0.70, 0.40)
const TINTA := Color(0.97, 0.92, 0.82)
const FONDO := Color(0.09, 0.07, 0.06)
const TITULAR := "res://assets/fuentes/cinzel-latin-700-normal.woff2"

static var _tema: Theme

static func panel(alfa := 0.9, margen := 24) -> StyleBoxFlat:
	var e := StyleBoxFlat.new()
	e.bg_color = Color(FONDO, alfa)
	e.border_color = Color(ORO, 0.85)
	e.set_border_width_all(2)
	e.set_corner_radius_all(6)
	e.set_content_margin_all(margen)
	return e

static func tema() -> Theme:
	if _tema:
		return _tema
	_tema = Theme.new()
	_tema.default_font_size = 26
	for c in ["Button", "OptionButton", "CheckButton"]:
		for s in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
			var e := panel(0.62, 14)
			e.content_margin_left = 26
			e.content_margin_right = 26
			if s in ["hover", "focus"]:
				e.bg_color = Color(0.24, 0.16, 0.09, 0.85)
			elif s in ["pressed", "hover_pressed"]:
				e.bg_color = Color(0.45, 0.22, 0.10, 0.95)
			_tema.set_stylebox(s, c, e)
		_tema.set_color("font_color", c, TINTA)
	_tema.set_stylebox("panel", "PanelContainer", panel())
	var riel := StyleBoxFlat.new()
	riel.bg_color = Color(TINTA, 0.22)
	riel.set_corner_radius_all(5)
	riel.set_content_margin_all(5)
	_tema.set_stylebox("slider", "HSlider", riel)
	var lleno := riel.duplicate()
	lleno.bg_color = ORO
	_tema.set_stylebox("grabber_area", "HSlider", lleno)
	_tema.set_stylebox("grabber_area_highlight", "HSlider", lleno)
	var t := GradientTexture2D.new()
	t.width = 38
	t.height = 38
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.gradient = Gradient.new()
	t.gradient.offsets = [0.0, 0.88, 0.97]
	t.gradient.colors = [TINTA, TINTA, Color(TINTA, 0)]
	for n in ["grabber", "grabber_highlight"]:
		_tema.set_icon(n, "HSlider", t)
	return _tema

static func titular(texto: String, cuerpo: int) -> Label:
	var l := Interfaz.rotulo(texto, cuerpo)
	l.add_theme_font_override("font", load(TITULAR))
	l.add_theme_color_override("font_color", ORO)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
