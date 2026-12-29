class_name HojaOficio
extends CanvasLayer
## La hoja del oficio: rango, nivel, dotes que se mejoran con puntos y habilidades aprendidas.

signal cerrada
signal toque
signal mejora(dote: String)

var _centro := CenterContainer.new()
var _hoja: PanelContainer
var _jugador: Jugador

func _init() -> void:
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func _ready() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color(0.05, 0.04, 0.05, 0.6)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	_centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_centro.theme = Tema.tema()
	add_child(_centro)
	# Se mide la pantalla, no el contenedor: este crece con lo que lleva dentro y no acabaría nunca
	get_viewport().size_changed.connect(func():
		if visible:
			_montar.call_deferred())

func abrir(j: Jugador) -> void:
	_jugador = j
	visible = true
	_montar()

func cerrar() -> void:
	visible = false

func _montar() -> void:
	if _hoja:
		_hoja.queue_free()
	var o := _jugador.oficio
	var ancho := minf(get_viewport().get_visible_rect().size.x - 40.0, 1130.0)
	var dos := ancho > 900.0                     # apaisado: dotes y habilidades en dos columnas
	_hoja = PanelContainer.new()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_hoja.add_child(v)
	_centro.add_child(_hoja)
	v.add_child(Tema.titular(o.titulo(), 38))
	v.add_child(_letra("%s  ·  Nivel %d  ·  Gremio del %s" % [_jugador.heroe["nombre"], o.nivel, _jugador.heroe["gremio"]] if o.rango else "%s  ·  Nivel %d" % [_jugador.heroe["nombre"], o.nivel], 22, true))
	var b := Barra.new()
	b.estela = false
	b.color = Color(0.72, 0.52, 0.18)
	b.custom_minimum_size = Vector2(ancho - 60.0, 12)
	b.poner(o.experiencia, o.falta())
	v.add_child(b)
	var aviso := "%d / %d de experiencia" % [o.experiencia, o.falta()]
	if o.en_tope():
		aviso = "Has llegado a lo más alto de tu oficio" if o.rango == Oficio.TOPES.size() - 1 else "Para subir más tienes que ascender en tu gremio" if o.rango else "Para subir más necesitas un gremio que te enseñe"
	v.add_child(_letra(aviso, 19, true))
	var caja: BoxContainer = HBoxContainer.new() if dos else VBoxContainer.new()
	caja.add_theme_constant_override("separation", 34 if dos else 12)
	v.add_child(caja)
	var lado := (ancho - 60.0 - 34.0) / 2.0 if dos else ancho - 60.0
	caja.add_child(_dotes(o, lado))
	caja.add_child(_habilidades(o, lado))
	var c := Button.new()
	c.text = "Seguir"
	c.custom_minimum_size = Vector2(300, 58)
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c.pressed.connect(func():
		toque.emit()
		cerrada.emit())
	v.add_child(c)

func _letra(t: String, cuerpo: int, al_centro := false) -> Label:
	var l := Interfaz.rotulo(t, cuerpo)
	l.add_theme_constant_override("outline_size", 0)
	if al_centro:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _columna(titulo: String, ancho: float) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = ancho
	v.add_theme_constant_override("separation", 8)
	var t := _letra(titulo, 23)
	t.add_theme_color_override("font_color", Tema.ORO)
	v.add_child(t)
	return v

func _dotes(o: Oficio, ancho: float) -> Control:
	var v := _columna("Dotes  ·  %s" % ("1 punto por gastar" if o.puntos == 1 else "%d puntos por gastar" % o.puntos), ancho)
	for d in Oficio.DOTES:
		var f := HBoxContainer.new()
		var t := VBoxContainer.new()
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.add_theme_constant_override("separation", 0)
		var tengo: int = o.dotes[d]
		t.add_child(_letra("%s   %d / %d" % [Oficio.DOTES[d]["nombre"], tengo, Oficio.TOPE_DOTE], 23))
		var dice := _letra(Oficio.DOTES[d]["dice"], 18)
		dice.modulate.a = 0.75
		dice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.add_child(dice)
		f.add_child(t)
		var b := Button.new()
		b.text = "+"
		b.custom_minimum_size = Vector2(66, 56)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.disabled = o.puntos <= 0 or tengo >= Oficio.TOPE_DOTE
		b.modulate.a = 0.35 if b.disabled else 1.0
		b.name = d
		b.pressed.connect(func():
			toque.emit()
			mejora.emit(d)
			_montar())
		f.add_child(b)
		v.add_child(f)
	return v

func _habilidades(o: Oficio, ancho: float) -> Control:
	var v := _columna("Habilidades", ancho)
	var todas: Array = Heroes.HABILIDADES[_jugador.heroe["arma"]]
	for i in todas.size():
		var sabe := i < _jugador.habilidades.size()
		var h: Dictionary = todas[i]
		var n := _letra(h["nombre"], 23)
		if sabe:
			n.add_theme_color_override("font_color", h.get("color", _jugador.heroe["color"]).lightened(0.35))
		v.add_child(n)
		var r := range(Oficio.HABILIDADES.size()).filter(func(k): return Oficio.HABILIDADES[k] > i)
		var t: String = h["dice"].left(1).to_upper() + h["dice"].substr(1) + ". Cada %d s." % roundi(h["recarga"] * o.espera())
		if not sabe:
			t = "La despertará tu esquirla" if i == 0 else "Al ascender a: " + Oficio.RANGOS[o.heroe][r[0]]
		var l := _letra(t, 18)
		l.modulate.a = 0.75
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = ancho
		v.add_child(l)
		n.modulate.a = 1.0 if sabe else 0.55
	if o.es_guardian():
		var g := _letra("Juramento entre todos", 23)
		g.add_theme_color_override("font_color", Tema.ORO)
		v.add_child(g)
		v.add_child(_letra("Tus habilidades vuelven un 20 % antes", 18, true))
	for r in _jugador.reliquias:
		var n := _letra("Reliquia: " + Reliquias.TODAS[r]["nombre"], 23)
		n.add_theme_color_override("font_color", Tema.ORO)
		v.add_child(n)
		var l := _letra(Reliquias.TODAS[r]["dice"], 18)
		l.modulate.a = 0.75
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = ancho
		v.add_child(l)
	return v
