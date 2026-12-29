class_name MandosTactiles
extends Control
## Palanca a la izquierda, botones de acción a la derecha y el resto de la pantalla para mirar. Pellizco: zoom.

const RADIO := 95.0
const BOTON := {"atacar": 74.0, "saltar": 54.0, "esquivar": 54.0, "hablar": 58.0, "habilidad": 56.0, "habilidad2": 52.0, "habilidad3": 52.0}
const HABILIDADES := {"habilidad": Vector2(255, 235), "habilidad2": Vector2(396, 165), "habilidad3": Vector2(378, 295)}
const TINTA := Color(0.97, 0.92, 0.82)
const FONDO := Color(0.10, 0.08, 0.07)

var mandos: Mandos
var hay_quien := false:             ## hay alguien con quien hablar
	set(v):
		if v != hay_quien:
			hay_quien = v
			queue_redraw()
var toca := false:                  ## y lo que hay se toca en vez de hablarle
	set(v):
		if v != toca:
			toca = v
			queue_redraw()
var jugador: Jugador                ## para enseñar sus habilidades y lo que les falta
var _palanca := -1                  ## índice del dedo
var _origen := Vector2.ZERO
var _punto := Vector2.ZERO
var _miran := {}                    ## dedo -> posición
var _pulsados := {}                 ## dedo -> botón

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	resized.connect(queue_redraw)

func _botones() -> Dictionary:
	var b := {"atacar": size - Vector2(120, 130), "saltar": size - Vector2(95, 290), "esquivar": size - Vector2(270, 95)}
	for i in (jugador.habilidades.size() if jugador else 0):
		var n: String = HABILIDADES.keys()[i]
		b[n] = size - HABILIDADES[n]
	if hay_quien:
		b["hablar"] = size - Vector2(230, 365)
	return b

func _process(_d: float) -> void:
	if visible and jugador and jugador.recargas.max() > 0.0:
		queue_redraw()

func _reposo() -> Vector2:
	return Vector2(165, size.y - 165)

func _notification(que: int) -> void:
	# Al cambiar de aplicación el navegador puede no avisar de que se levantó el dedo
	if que == NOTIFICATION_APPLICATION_FOCUS_OUT or que == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_miran.clear()
		_pulsados.clear()
		_soltar_palanca()

## Suelta todo (al abrir un diálogo).
func soltar() -> void:
	_miran.clear()
	_pulsados.clear()
	mandos.mirando = false
	_soltar_palanca()

func _input(e: InputEvent) -> void:
	if mandos.bloqueado:
		return
	if e is InputEventScreenTouch:
		visible = true
		if e.pressed:
			_tocar(e.index, e.position)
		else:
			_levantar(e.index)
		mandos.mirando = not _miran.is_empty()
		queue_redraw()
	elif e is InputEventScreenDrag:
		_arrastrar(e)

func _tocar(dedo: int, p: Vector2) -> void:
	var b := _botones()
	for n in b:
		if p.distance_to(b[n]) < BOTON[n] * 1.15:
			_pulsados[dedo] = n
			mandos.emit_signal(n)
			return
	if _palanca < 0 and p.x < size.x * 0.42 and p.y > size.y * 0.3:
		_palanca = dedo
		_origen = p                 # la palanca nace donde apoyas el pulgar
		_punto = p
	else:
		_miran[dedo] = p

func _levantar(dedo: int) -> void:
	_miran.erase(dedo)
	_pulsados.erase(dedo)
	if dedo == _palanca:
		_soltar_palanca()

func _soltar_palanca() -> void:
	_palanca = -1
	if mandos:
		mandos.tactil = Vector2.ZERO
	queue_redraw()

func _arrastrar(e: InputEventScreenDrag) -> void:
	if e.index == _palanca:
		_punto = e.position
		var v := (_punto - _origen) / RADIO
		if v.length() > 1.0:         # si el dedo se pasa, la base lo sigue
			_origen = _punto - v.normalized() * RADIO
			v = v.normalized()
		mandos.tactil = v if v.length() > 0.12 else Vector2.ZERO
		queue_redraw()
	elif _miran.has(e.index):
		var antes: Vector2 = _miran[e.index]
		if _miran.size() == 1:
			mandos.mirar.emit((e.position - antes) * 0.0055)
		else:
			for otro in _miran:
				if otro != e.index:
					var o: Vector2 = _miran[otro]
					mandos.acercar.emit(antes.distance_to(o) / maxf(e.position.distance_to(o), 1.0))
					break
		_miran[e.index] = e.position

func _draw() -> void:
	var activa := _palanca >= 0
	var c := _origen if activa else _reposo()
	draw_circle(c, RADIO, Color(FONDO, 0.38 if activa else 0.25))
	draw_arc(c, RADIO, 0, TAU, 64, Color(TINTA, 0.65 if activa else 0.4), 2.5, true)
	draw_circle(_punto if activa else c, 38, Color(TINTA, 0.75 if activa else 0.4))
	var f := get_theme_default_font()
	var b := _botones()
	for n in b:
		var on: bool = n in _pulsados.values()
		draw_circle(b[n], BOTON[n], Color(TINTA, 0.8) if on else Color(FONDO, 0.42))
		draw_arc(b[n], BOTON[n], 0, TAU, 48, Color(TINTA, 0.65), 2.5, true)
		var s: String = ("Tocar" if n == "hablar" and toca else n.capitalize())
		var letra := 19 if n in ["habilidad2", "habilidad3"] else 21
		var i := HABILIDADES.keys().find(n)
		if i >= 0:
			var h: Dictionary = jugador.habilidades[i]
			s = h["breve"]
			var falta: float = clampf(jugador.recargas[i] / (h["recarga"] * jugador.oficio.espera()), 0.0, 1.0)
			draw_arc(b[n], BOTON[n] - 5.0, -PI / 2, -PI / 2 + TAU * (1.0 - falta), 48, Color(h.get("color", jugador.heroe["color"]), 0.95 if falta <= 0.0 else 0.55), 6.0, true)
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, letra).x
		draw_string(f, b[n] + Vector2(-w / 2, 7), s, HORIZONTAL_ALIGNMENT_LEFT, -1, letra, FONDO if on else TINTA)
