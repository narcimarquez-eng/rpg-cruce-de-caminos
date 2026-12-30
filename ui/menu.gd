class_name Menu
extends CanvasLayer
## Portada, pausa, ajustes y créditos.

signal jugar
signal seguir                  ## retomar la partida guardada
signal salir
signal continuar
signal reiniciar
signal toque
signal intro

const CREDITOS := """[b]Historia, héroes, armaduras, casas y castillo[/b]
De Crónicas del Umbral Roto. Creados por el autor del juego en sus estudios Armaduras-glb, Enemigos-juveniles, enemigos-demonios y Mundos-2.0, igual que las texturas del mar

[b]Cabezas y piel[/b]  MakeHuman (CC0)
[b]Animaciones base[/b]  Quaternius, Universal Animation Library (CC0)
[b]Ondas del agua[/b]  three.js (MIT)
[b]Materiales, rocas y cielo[/b]  Poly Haven (CC0)
[b]Música[/b]  RandomMind (CC0)
[b]Sonidos[/b]  Fantozzi, HaelDB, StarNinjas, artisticdude, Brandon Morris, thebardofblasphemy, isaiah658 y Thimras, en OpenGameArt (CC0)
[b]Letras[/b]  Cinzel y Alegreya Sans (SIL Open Font License)
[b]Motor[/b]  Godot Engine (MIT)"""
const CALIDADES := ["Automática", "Alta", "Media", "Baja"]

var ajustes: Ajustes
var en_partida := false
var guardada: Partida
var mision := {}               ## cómo va la historia; lo rellena Juego al pausar
var _honda := false            ## se está en una hoja de la que se vuelve
var _pausada := false
var _velo := ColorRect.new()
var _centro := CenterContainer.new()
var _hoja: Control
var _fondo := ColorRect.new()

func _init() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func _ready() -> void:
	_fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fondo)
	_centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_centro.theme = Tema.tema()
	add_child(_centro)
	_velo.color = Color(0.05, 0.04, 0.04, 0)
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_velo)

func portada() -> void:
	_honda = false
	_pausada = false
	visible = true
	_fondo.color = Color(0.05, 0.04, 0.05, 0.18)
	var v := _nueva(false)
	v.add_child(Tema.titular("El Cruce de Caminos", 62))
	var s := Interfaz.rotulo("Cuatro caminos. Cuatro esquirlas. Un solo Umbral roto.", 26)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	_hueco(v, 26)
	if guardada:
		_boton(v, "Continuar con " + Heroes.DATOS[guardada.heroe]["nombre"], func(): seguir.emit())
	_boton(v, "Nueva partida" if guardada else "Jugar", func(): jugar.emit())
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	for b in [["Ajustes", _ajustes], ["Créditos", _creditos]]:
		_boton(h, b[0], b[1], 220)
	if OS.has_feature("web"):
		_boton(v, "Pantalla completa", _completa)

## La pide la página (herramientas/pagina.html), que también avisa si el navegador no deja.
func _completa() -> void:
	JavaScriptBridge.eval("window.pantallaCompleta && window.pantallaCompleta()", true)

func pausa() -> void:
	_honda = false
	_pausada = true
	visible = true
	en_partida = true
	_fondo.color = Color(0.05, 0.04, 0.05, 0.55)
	var v := _nueva(false)
	v.add_child(Tema.titular("Pausa", 48))
	_hueco(v, 14)
	_boton(v, "Continuar", func(): continuar.emit())
	_boton(v, "Mi misión", _mision)
	if OS.has_feature("web"):
		_boton(v, "Pantalla completa", _completa)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	_boton(h, "Ajustes", _ajustes, 165)
	_boton(h, "Créditos", _creditos, 165)
	_boton(v, "Volver a empezar", func(): reiniciar.emit())
	_boton(v, "Ir a la portada", func(): salir.emit())

## La historia en claro: para qué es todo esto, qué toca ahora y por qué, qué está hecho y qué falta.
func _mision() -> void:
	_honda = true
	_fondo.color = Color(0.05, 0.04, 0.05, 0.72)
	var pantalla := get_viewport().get_visible_rect().size
	var ancho := minf(920, pantalla.x - 90)
	var fuera := _nueva(true)
	fuera.add_child(Tema.titular("Mi misión", 40))
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.custom_minimum_size = Vector2(ancho, minf(pantalla.y - 270, 760))
	fuera.add_child(s)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	v.custom_minimum_size.x = ancho - 16
	s.add_child(v)
	var pon := func(t: String, cuerpo: int, tono := Tema.TINTA, antes := 0):
		_hueco(v, antes)
		var l := Interfaz.rotulo(t, cuerpo)
		l.add_theme_color_override("font_color", tono)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = ancho - 20
		v.add_child(l)
	var hecha: bool = mision["acabada"]
	if not hecha:
		pon.call("AHORA", 19, Tema.ORO)
		pon.call(mision["ahora"], 28)
		pon.call("¿Por qué? " + mision["porque"], 22, Color(Tema.TINTA, 0.86))
		for r in mision["recados"]:
			pon.call("Recado: " + r, 20, Color(Tema.TINTA, 0.7))
	pon.call("TU GRAN MISIÓN" if not hecha else "LO HAS CONSEGUIDO", 19, Tema.ORO, 12)
	pon.call(Historia.GRAN_MISION if not hecha else "La grieta ya no es una herida, y todo ha vuelto a su casa. Puedes seguir recorriendo los caminos.", 22)
	if not hecha:
		pon.call(Historia.PLAN, 22, Color(Tema.TINTA, 0.86))
	pon.call(Historia.YO[mision["heroe"]], 22, Color(Tema.TINTA, 0.86))
	pon.call("EL CAMINO", 19, Tema.ORO, 12)
	var hechos: int = 0 if mision["prologo"] else mision["capitulo"] - (0 if mision["descansa"] else 1)
	for i in Historia.CAPITULOS.size():
		var c: Array = Historia.CAPITULOS[i]
		if i < hechos:
			pon.call("%d. %s. Hecho. %s" % [i + 1, c[0], c[2]], 21, Color(0.72, 0.86, 0.60))
		elif i == hechos:
			pon.call("%d. %s. %s" % [i + 1, c[0], c[1]], 21, Color(1.0, 0.86, 0.55))
		else:
			pon.call("%d. %s" % [i + 1, c[0]], 21, Color(Tema.TINTA, 0.55))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	fuera.add_child(h)
	_boton(h, "Volver al juego", func(): continuar.emit(), 260)
	_boton(h, "Ver la introducción", func(): intro.emit(), 300)

## El final de la historia de un héroe.
func final(cuenta: Array, p: Partida) -> void:
	_honda = false
	_pausada = false
	visible = true
	en_partida = true
	_fondo.color = Color(0.05, 0.04, 0.05, 0.78)
	var v := _nueva(true)
	v.add_child(Tema.titular("Fin", 58))
	for t: String in cuenta:
		var l := Interfaz.rotulo(t, 23)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = minf(780, _centro.size.x - 110)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	var hechos := p.recados.keys().filter(func(r): return p.recados[r] >= Recados.TODOS[r]["pasos"].size()).size()
	var s := Interfaz.rotulo("%s, %s   ·   Nivel %d   ·   Recados: %d de %d   ·   Reliquias: %d de %d" % [Heroes.DATOS[p.heroe]["nombre"], p.oficio.titulo(), p.oficio.nivel, hechos, Recados.TODOS.size(), p.reliquias.size(), Reliquias.TODAS.size()], 20)
	s.modulate = Tema.ORO
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s.custom_minimum_size.x = minf(780, _centro.size.x - 110)
	v.add_child(s)
	_hueco(v, 4)
	_boton(v, "Seguir por los caminos", func(): continuar.emit())
	_boton(v, "Vivirla con otro héroe", func(): salir.emit())

func cerrar() -> void:
	visible = false

## Funde a negro, hace el cambio y vuelve.
func fundido(cambio: Callable) -> void:
	var t := create_tween()
	t.tween_property(_velo, "color:a", 1.0, 0.35)
	t.tween_callback(cambio)
	t.tween_interval(0.12)
	t.tween_property(_velo, "color:a", 0.0, 0.5)
	await t.finished

## Un parpadeo a negro en plena partida, sin abrir ninguna hoja.
func fundido_corto(cambio: Callable) -> void:
	_centro.visible = false
	_fondo.color.a = 0.0
	visible = true
	await fundido(cambio)
	visible = false
	_centro.visible = true

## El botón Atrás del móvil. Devuelve false si ya no queda a dónde volver.
func atras() -> bool:
	if _honda:
		ajustes.guardar()
		_volver()
	elif en_partida and _pausada:
		continuar.emit()
	else:
		return en_partida
	return true

func _volver() -> void:
	if en_partida:
		pausa()
	else:
		portada()

func _ajustes() -> void:
	_honda = true
	var v := _nueva(true)
	v.add_child(Tema.titular("Ajustes", 40))
	_regla(v, "Música", "musica", 0.0, 1.0)
	_regla(v, "Efectos", "efectos", 0.0, 1.0)
	_regla(v, "Giro de cámara", "camara", 0.4, 2.0)
	var o := Button.new()
	o.text = CALIDADES[ajustes.leer("calidad")]
	o.custom_minimum_size.x = 320
	o.pressed.connect(func():
		toque.emit()
		ajustes.poner("calidad", (ajustes.leer("calidad") + 1) % CALIDADES.size())
		o.text = CALIDADES[ajustes.leer("calidad")])
	_fila(v, "Calidad", o)
	var f := Button.new()
	var pon := func(): f.text = "Sí" if ajustes.leer("fps") else "No"
	pon.call()
	f.custom_minimum_size.x = 320
	f.pressed.connect(func():
		toque.emit()
		ajustes.poner("fps", not ajustes.leer("fps"))
		pon.call())
	_fila(v, "Mostrar fps", f)
	_hueco(v, 6)
	_boton(v, "Volver", func():
		ajustes.guardar()
		_volver())

func _creditos() -> void:
	_honda = true
	var v := _nueva(true)
	v.add_child(Tema.titular("Créditos", 40))
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.text = CREDITOS
	r.custom_minimum_size.x = minf(760, _centro.size.x - 110)
	r.add_theme_font_size_override("normal_font_size", 21)
	r.add_theme_font_override("bold_font", load("res://assets/fuentes/alegreya-sans-latin-700-normal.woff2"))
	r.add_theme_font_size_override("bold_font_size", 21)
	r.add_theme_color_override("default_color", Tema.TINTA)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(r)
	_boton(v, "Volver", _volver)

func _nueva(con_panel: bool) -> VBoxContainer:
	if _hoja:
		_hoja.queue_free()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	if con_panel:
		_hoja = PanelContainer.new()
		_hoja.add_child(v)
	else:
		_hoja = v
	_centro.add_child(_hoja)
	return v

func _boton(v: Container, texto: String, hace: Callable, ancho := 340, alto := 62) -> void:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(ancho, alto)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func():
		toque.emit()
		hace.call())
	v.add_child(b)
	if not DisplayServer.is_touchscreen_available() and v.get_children().filter(func(n): return n is Button).size() == 1:
		b.grab_focus.call_deferred()

func _fila(v: VBoxContainer, texto: String, c: Control) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 24)
	var l := Interfaz.rotulo(texto, 25)
	l.custom_minimum_size.x = 210
	h.add_child(l)
	h.add_child(c)
	v.add_child(h)

func _regla(v: VBoxContainer, texto: String, clave: String, lo: float, hi: float) -> void:
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = 0.05
	s.value = ajustes.leer(clave)
	s.custom_minimum_size = Vector2(320, 52)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(func(x: float): ajustes.poner(clave, x))
	s.drag_ended.connect(func(_c: bool): toque.emit())
	_fila(v, texto, s)

func _hueco(v: VBoxContainer, alto: int) -> void:
	var c := Control.new()
	c.custom_minimum_size.y = alto
	v.add_child(c)
