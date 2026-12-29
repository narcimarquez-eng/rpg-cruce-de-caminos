class_name Colores
extends Node
## Apaga o devuelve cada color del mundo por separado (ámbar, verde y azul) con la corrección de color del entorno.
## El violeta nunca se va: es el de las esquirlas. No toca la interfaz.

const N := 17
const TODOS := Vector3.ONE

var ahora := TODOS                     ## cuánto queda de cada uno: x ámbar, y verde, z azul
var _tabla := ImageTexture3D.new()
var _rgb: PackedVector3Array = []      ## cada entrada de la tabla, su gris y a qué color pertenece
var _gris: PackedFloat32Array = []
var _parte: PackedVector3Array = []
var _t: Tween
var _hecho := Vector3.INF

func _init() -> void:
	for b in N:
		for g in N:
			for r in N:
				var c := Color(r, g, b) / float(N - 1)
				c.a = 1.0
				_rgb.append(Vector3(c.r, c.g, c.b))
				_gris.append(c.r * 0.30 + c.g * 0.59 + c.b * 0.11)
				_parte.append(_reparto(c.h * 360.0))
	_tabla.create(Image.FORMAT_RGB8, N, N, N, false, _capas())

func _ready() -> void:
	(get_viewport().get_world_3d().environment as Environment).adjustment_color_correction = _tabla

## Cuánto tiene de ámbar (rojos incluidos), de verde y de azul un tono. Lo que falta hasta 1 es violeta.
static func _reparto(h: float) -> Vector3:
	var ambar := maxf(1.0 - smoothstep(62.0, 82.0, h), smoothstep(296.0, 318.0, h))
	var verde := smoothstep(62.0, 82.0, h) * (1.0 - smoothstep(150.0, 172.0, h))
	var azul := smoothstep(150.0, 172.0, h) * (1.0 - smoothstep(252.0, 272.0, h))
	return Vector3(ambar, verde, azul)

func _capas() -> Array[Image]:
	var l: Array[Image] = []
	var d := PackedByteArray()
	d.resize(N * N * 3)
	var k := 0
	for b in N:
		for i in N * N:
			var p := _parte[k]
			var v := _rgb[k]
			var s := p.dot(ahora) + (1.0 - p.x - p.y - p.z)
			var g := Vector3.ONE * _gris[k]
			v = (g + (v - g) * s).clampf(0.0, 1.0) * 255.0
			d[i * 3] = int(v.x + 0.5)
			d[i * 3 + 1] = int(v.y + 0.5)
			d[i * 3 + 2] = int(v.z + 0.5)
			k += 1
		l.append(Image.create_from_data(N, N, false, Image.FORMAT_RGB8, d))
	return l

func poner(a: Vector3, segundos := 0.0) -> void:
	if _t:
		_t.kill()
	if segundos <= 0.0:
		_mezcla(a)
		return
	_t = create_tween()
	_t.tween_method(_mezcla, ahora, a, segundos).set_trans(Tween.TRANS_SINE)

func _mezcla(a: Vector3) -> void:
	ahora = a
	if a.distance_to(_hecho) < 0.045 and a != TODOS and _t and _t.is_running():      # la tabla se rehace a saltos que no se notan
		return
	_hecho = a
	_tabla.update(_capas())
