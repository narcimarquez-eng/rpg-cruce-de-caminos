class_name Giro
extends Node3D
## Un cruce de piedra que flota y gira sobre su torno. Tiene dos brazos en ángulo recto: solo se puede salir por donde apuntan.

signal quieto

const TARDA := 1.1
const NORTE := 0
const ESTE := 1
const SUR := 2
const OESTE := 3
var estado := 0                    ## hacia dónde apunta el primer brazo; el otro va al siguiente
var gira := false
var _eje := Node3D.new()
var _brazos: Array = []            ## [pieza, colisiones]

func _init(como: int) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	estado = como
	var c := _pieza("giro_centro", self)
	c.position = Vector3.ZERO
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_MUNDO
	for q in [[3.0, 1.0, -0.5], [0.42, 1.2, 0.6]]:
		var f := CollisionShape3D.new()
		f.shape = CylinderShape3D.new()
		f.shape.radius = q[0]
		f.shape.height = q[1]
		f.position.y = q[2]
		s.add_child(f)
	add_child(s)
	add_child(_eje)
	for i in 4:
		var b := Node3D.new()
		b.rotation.y = -i * PI / 2.0
		_eje.add_child(b)
		_pieza("giro_brazo", b)
		var t := StaticBody3D.new()
		t.collision_layer = Aldea.CAPA_MUNDO
		var formas := []
		for q in [[Vector3(2.7, 0.5, 6.2), Vector3(0, -0.25, -5.5)], [Vector3(0.2, 1.7, 5.0), Vector3(1.3, 0.6, -5.5)], [Vector3(0.2, 1.7, 5.0), Vector3(-1.3, 0.6, -5.5)]]:
			var f := CollisionShape3D.new()
			f.shape = BoxShape3D.new()
			f.shape.size = q[0]
			f.position = q[1]
			t.add_child(f)
			formas.append(f)
		b.add_child(t)
		_brazos.append([b, formas])
	_eje.rotation.y = -estado * PI / 2.0
	_ver(2)

func _pieza(nombre: String, donde: Node3D) -> Node3D:
	var n: Node3D = load(Aldea.RUTA + nombre + ".glb").instantiate()
	GestorMateriales.vestir(n, true)
	donde.add_child(n)
	return n

func _ver(cuantos: int) -> void:
	for i in 4:
		_brazos[i][0].visible = i < cuantos
		for f in _brazos[i][1]:
			f.set_deferred("disabled", i >= cuantos)

func apunta(hacia: int) -> bool:
	return hacia == estado or hacia == (estado + 1) % 4

func girar() -> void:
	estado = (estado + 1) % 4
	gira = true
	var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	t.tween_property(_eje, "rotation:y", _eje.rotation.y - PI / 2.0, TARDA).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		gira = false
		quieto.emit())

## Con los cuatro brazos puestos ya no hace falta girar nada.
func acabar() -> void:
	_ver(4)
