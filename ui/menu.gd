class_name Menu
extends CanvasLayer
## Portada, pausa, ajustes y créditos.

signal jugar
signal seguir                  ## retomar la partida guardada
signal salir
signal continuar
signal reiniciar
signal toque
signal probar(cual: String)      ## ir derecho a un mapa, sin tocar la partida guardada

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
	for b in [["Ajustes", _ajustes], ["Probar mapas", _pruebas], ["Créditos", _creditos]]:
		_boton(h, b[0], b[1], 220)
	if OS.has_feature("web"):
		_boton(v, "Pantalla completa", _completa)

## La pide la página (herramientas/pagina.html), que también avisa si el navegador no deja.
func _completa() -> void:
	JavaScriptBridge.eval("window.pantallaCompleta && window.pantallaCompleta()", true)

func pausa() -> void:
	visible = true
	en_partida = true
	_fondo.color = Color(0.05, 0.04, 0.05, 0.55)
	var v := _nueva(false)
	v.add_child(Tema.titular("Pausa", 48))
	_hueco(v, 14)
	_boton(v, "Continuar", func(): continuar.emit())
	if OS.has_feature("web"):
		_boton(v, "Pantalla completa", _completa)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	_boton(h, "Ajustes", _ajustes, 165)
	_boton(h, "Créditos", _creditos, 165)
	_boton(v, "Volver a empezar", func(): reiniciar.emit())
	if Muestra.activa:
		_boton(v, "Probar otro mapa", _pruebas)
	_boton(v, "Ir a la portada", func(): salir.emit())

## El final de la historia de un héroe.
func final(cuenta: Array, p: Partida) -> void:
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

func _volver() -> void:
	if en_partida:
		pausa()
	else:
		portada()

func _ajustes() -> void:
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

## Todos los mapas y sus rincones más pesados, para medir los fps.
func _pruebas() -> void:
	var v := _nueva(true)
	v.add_child(Tema.titular("Probar mapas", 40))
	var o := Button.new()
	var pon := func(): o.text = "Con " + Heroes.DATOS[Muestra.quien]["nombre"]
	pon.call()
	o.pressed.connect(func():
		toque.emit()
		Muestra.quien = Heroes.ORDEN[(Heroes.ORDEN.find(Muestra.quien) + 1) % 4]
		pon.call())
	o.custom_minimum_size = Vector2(320, 54)
	o.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(o)
	var g := GridContainer.new()
	g.columns = 2 if _centro.size.x > 760 else 1
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 8)
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(g)
	for n in Muestra.SITIOS:
		_boton(g, Muestra.SITIOS[n]["nombre"], func(): probar.emit(n), 350, 54)
	var t := Interfaz.rotulo("Se ven los fps arriba a la derecha. Tu partida guardada no cambia.", 19)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	_boton(v, "Volver", _volver)

func _creditos() -> void:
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
