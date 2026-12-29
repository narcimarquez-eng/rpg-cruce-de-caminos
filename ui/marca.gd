class_name Marca
extends Control
## Señala el objetivo: un rombo sobre él o, si queda fuera de la vista, una flecha en el borde.

const MARGEN := Vector2(74, 140)
const ABAJO := 340.0           ## alto que se deja libre para la palanca y los botones
var destino: Node3D
var alto := 2.5
var desde: Node3D
var _p := Vector2.ZERO
var _giro := INF               ## INF = a la vista
var _lejos := 0.0

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_d: float) -> void:
	var cam := get_viewport().get_camera_3d()
	visible = is_instance_valid(destino) and cam != null
	if not visible:
		return
	var m := destino.global_position + Vector3.UP * alto
	_lejos = destino.global_position.distance_to(desde.global_position)
	visible = _lejos > 3.5
	var p := cam.unproject_position(m)
	var detras := cam.is_position_behind(m)
	var caja := Rect2(MARGEN, size - MARGEN - Vector2(MARGEN.x, ABAJO))
	var c := caja.get_center()
	if not detras and caja.has_point(p):
		_p = p
		_giro = INF
	else:
		var v := p - c
		if detras:
			v = -v
			if absf(v.y) < absf(v.x) * 0.2:
				v.y = absf(v.x) * 0.2
		v = v.normalized() if v.length() > 1.0 else Vector2.DOWN
		var k := minf(caja.size.x / 2.0 / maxf(absf(v.x), 0.001), caja.size.y / 2.0 / maxf(absf(v.y), 0.001))
		_p = c + v * k
		_giro = v.angle()
	queue_redraw()

func _draw() -> void:
	var late := 1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.004)
	var pts: PackedVector2Array
	if _giro == INF:
		pts = [Vector2(0, -15), Vector2(10, 0), Vector2(0, 15), Vector2(-10, 0)]
	else:
		pts = [Vector2(20, 0), Vector2(-10, 13), Vector2(-3, 0), Vector2(-10, -13)]
	var t := Transform2D(0.0 if _giro == INF else _giro, Vector2.ONE * late, 0.0, _p)
	draw_colored_polygon(t * pts, Tema.ORO)
	pts.append(pts[0])
	draw_polyline(t * pts, Color(Tema.FONDO, 0.9), 2.5, true)
	var f := get_theme_default_font()
	var s := "%d m" % int(_lejos)
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	draw_string_outline(f, _p + Vector2(-w / 2, 38), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 6, Tema.FONDO)
	draw_string(f, _p + Vector2(-w / 2, 38), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Tema.TINTA)
