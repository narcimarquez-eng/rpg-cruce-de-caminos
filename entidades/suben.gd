class_name Suben
extends Node3D
## Las cosas del pueblo, que se caen hacia arriba. Quien las toca antes de que se alejen las devuelve al suelo.

signal cogida(van: int, son: int)
signal todas

const TARDA := 10.0                    ## segundos hasta perderse de vista
const ALTO := 6.5
const CERCA := 1.7

var jugador: Jugador
var _cosas: Array = []                 ## [pieza, sitio, por dónde va (0 a 1), recogida]

## `lista`: [pieza, tamaño, sitio en el suelo].
func poner(lista: Array) -> void:
	for i in lista.size():
		var n: Node3D = load(Aldea.RUTA + lista[i][0] + ".glb").instantiate()
		GestorMateriales.vestir(n, lista[i][0] in Aldea.PROPIOS)
		n.scale = Vector3.ONE * float(lista[i][1])
		add_child(n)
		_cosas.append([n, lista[i][2], fmod(i * 0.37, 0.8), false])
		n.position = lista[i][2]

func quedan() -> int:
	return _cosas.filter(func(q): return not q[3]).size()

## La que está más baja: esa es la que se señala.
func siguiente() -> Node3D:
	var mejor: Node3D = null
	for q in _cosas:
		if not q[3] and (mejor == null or q[0].position.y - q[1].y < mejor.position.y - _suelo_de(mejor)):
			mejor = q[0]
	return mejor

func _suelo_de(n: Node3D) -> float:
	for q in _cosas:
		if q[0] == n:
			return q[1].y
	return 0.0

func _physics_process(d: float) -> void:
	for q in _cosas:
		var n: Node3D = q[0]
		var en: Vector3 = q[1]
		if q[3]:
			n.position = n.position.move_toward(en, 7.0 * d)
			n.rotation = n.rotation.move_toward(Vector3.ZERO, 3.0 * d)
			continue
		q[2] = fmod(q[2] + d / TARDA, 1.0)
		var alto: float = ALTO * q[2] * q[2]
		n.position = en + Vector3(0.3 * sin(q[2] * 9.0), alto, 0.3 * cos(q[2] * 7.0))
		n.rotation = Vector3(0.5 * q[2], q[2] * 4.0, 0.4 * q[2])
		var a := jugador.position - n.position if jugador else Vector3.INF
		if Vector2(a.x, a.z).length() < CERCA and a.y > -2.7:
			q[3] = true
			cogida.emit(_cosas.size() - quedan(), _cosas.size())
			if quedan() == 0:
				todas.emit()
