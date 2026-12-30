class_name PuenteRoto
extends Node3D
## Un puente que se quedó a medio caer. Sus tres tramos van y vienen por su propio tiempo: solo hay un momento en que están enteros.

signal entero(tramo: int)

const LOSAS := 3                   ## por tramo
const PASO := 1.2
## Por tramo: en qué momento está entero, en cuál se paró, cuánto se escurre solo y cuánto margen tiene
const TRAMOS := [[0.62, 0.12, 0.0, 0.045], [0.30, 0.95, 0.0, 0.035], [0.55, 1.0, 0.10, 0.045]]
const AGUANTA := 0.7               ## segundos que hay que tenerlo en su sitio
const GIRA := 0.34                 ## cuánto tiempo pasa por segundo con la palanca a fondo

var van := 0                       ## tramos ya puestos
var hora := 0.0                    ## la del tramo que toca
var _t := 0.0
var _losas: Array = []             ## por tramo, [pieza, hacia dónde se va, cómo gira]

func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var r := RandomNumberGenerator.new()
	r.seed = 12
	for i in TRAMOS.size():
		var l := []
		for k in LOSAS:
			var n: Node3D = load(Aldea.RUTA + "puente_losa.glb").instantiate()
			GestorMateriales.vestir(n, true)
			add_child(n)
			l.append([n, Vector3(r.randf_range(-3.0, 3.0), -7.5 - r.randf() * 3.0, r.randf_range(-3.5, 3.5)), Vector3(r.randf_range(-2.4, 2.4), r.randf_range(-1.2, 1.2), r.randf_range(-2.4, 2.4))])
		_losas.append(l)
		_poner(i, TRAMOS[i][1])
	hora = TRAMOS[0][1]

func _poner(i: int, h: float) -> void:
	for k in LOSAS:
		var l: Array = _losas[i][k]
		var f: float = h - TRAMOS[i][0]
		var n: Node3D = l[0]
		var fuera: Vector3 = l[1] * f
		if f < 0.0:                    # antes de estar puestas, bajan del cielo
			fuera = Vector3(-l[1].x, l[1].y * 0.55, -l[1].z) * f
		n.position = Vector3(PASO * (i * LOSAS + k + 0.5), 0, 0) + fuera
		n.rotation = l[2] * f

## Mueve el tiempo del tramo. Devuelve si ya está en su sitio.
func mover(cuanto: float, d: float) -> bool:
	var t: Array = TRAMOS[van]
	hora = clampf(hora + (cuanto * GIRA + t[2]) * d, 0.0, 1.0)
	var bien: bool = absf(hora - t[0]) < t[3]
	_poner(van, lerpf(hora, t[0], 0.85) if bien else hora)
	_t = _t + d if bien else 0.0
	if _t > AGUANTA:
		_fijar()
	return bien

func _fijar() -> void:
	_poner(van, TRAMOS[van][0])
	_t = 0.0
	van += 1
	if van < TRAMOS.size():
		hora = TRAMOS[van][1]
	else:
		_suelo()
	entero.emit(van - 1)

func acabar() -> void:
	for i in TRAMOS.size():
		_poner(i, TRAMOS[i][0])
	van = TRAMOS.size()
	_suelo()

func _suelo() -> void:
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_MUNDO
	var largo := PASO * LOSAS * TRAMOS.size()
	for b in [[Vector3(largo / 2.0, -0.2, 0), Vector3(largo + 0.6, 0.4, 3.0)], [Vector3(largo / 2.0, 0.5, 1.55), Vector3(largo, 1.8, 0.24)], [Vector3(largo / 2.0, 0.5, -1.55), Vector3(largo, 1.8, 0.24)]]:
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		c.shape.size = b[1]
		c.position = b[0]
		s.add_child(c)
	add_child(s)
