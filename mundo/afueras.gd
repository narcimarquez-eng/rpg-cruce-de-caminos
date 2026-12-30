class_name Afueras
extends Node3D
## Lo que se mueve en las afueras de Calallave: las aspas del molino, la cerradura del taller de Nerea, la hoguera y las huellas en la sal.

const DIBUJOS := ["el sol", "la llave", "las olas", "la gaviota"]      ## en el sentido del reloj, como en rueda.glb
const CLAVE := [0, 3, 1]                                   ## sol, gaviota, llave
const CUERPO := 0.62                                       ## escala de las cobradoras
@export var terreno: Terreno
var ruedas := [2, 1, 3]                                    ## qué dibujo tiene arriba cada una
var _ruedas: Array[Node3D] = []
var _hoja: Node3D
var _tope: StaticBody3D
var _aspas: Node3D
var _fuego: Node3D

func _ready() -> void:
	var m := PlanoCalallave.MOLINO
	var eje := Basis(Vector3.UP, deg_to_rad(m.z))
	_aspas = _pieza("molino_aspas", Vector3(m.x, terreno.altura(m.x, m.y) + 6.94, m.y) + eje * Vector3(0, 0, 3.2), m.z)
	_aspas.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in 3:
		_ruedas.append(_pieza("rueda", taller(Vector3([-2.55, 0.0, 2.55][i], 1.35 if i != 1 else 3.95, 0.40)), PlanoCalallave.TALLER.z))
		_ruedas[i].rotate_object_local(Vector3.BACK, ruedas[i] * PI / 2)
	_hoja = _pieza("taller_hoja", taller(Vector3(0, 0, -0.2)), PlanoCalallave.TALLER.z)
	_tope = StaticBody3D.new()
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = Vector3(3.0, 4.0, 0.5)
	_tope.add_child(c)
	_tope.position = taller(Vector3(0, 2, -0.2))
	_tope.rotation.y = deg_to_rad(PlanoCalallave.TALLER.z)
	add_child(_tope)
	_pieza("hoguera", _en(PlanoCalallave.HOGUERA), 0.0)

func _en(p: Vector2, alto := 0.0) -> Vector3:
	return Vector3(p.x, terreno.altura(p.x, p.y) + alto, p.y)

func _pieza(nombre: String, p: Vector3, giro: float) -> Node3D:
	var n: Node3D = load(Aldea.RUTA + nombre + ".glb").instantiate()
	GestorMateriales.vestir(n, true)
	add_child(n)
	n.position = p
	n.rotation.y = deg_to_rad(giro)
	for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		g.visibility_range_end = 170.0 if nombre == "molino_aspas" else 75.0
	return n

## De las medidas del taller (x a la derecha, z hacia fuera) a las del mundo.
func taller(p: Vector3) -> Vector3:
	var t := PlanoCalallave.TALLER
	return _en(Vector2(t.x, t.y)) + Basis(Vector3.UP, deg_to_rad(t.z)) * p

## Gira una rueda al dibujo siguiente. Devuelve cuál queda arriba.
func girar(i: int) -> String:
	ruedas[i] = (ruedas[i] + 1) % 4
	var de := _ruedas[i].basis
	create_tween().tween_method(func(k: float): _ruedas[i].basis = de * Basis(Vector3.BACK, k * PI / 2), 0.0, 1.0, 0.35)
	return DIBUJOS[ruedas[i]]

func acertada() -> bool:
	return ruedas == CLAVE

func abrir_taller(ya := false) -> void:
	_tope.process_mode = Node.PROCESS_MODE_DISABLED
	_tope.collision_layer = 0
	var fin := taller(Vector3(-2.7, 0, -0.35))
	if ya:
		_hoja.position = fin
	else:
		create_tween().tween_property(_hoja, "position", fin, 1.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

func prender(si: bool) -> void:
	if _fuego:
		_fuego.queue_free()
		_fuego = null
	if si:
		_fuego = arder(PlanoCalallave.HOGUERA, 0.5, 2.6)

## Fuego en un sitio; dura hasta que se quita.
func arder(p: Vector2, alto: float, tamano: float) -> Node3D:
	var n := Node3D.new()
	n.position = _en(p, alto)
	n.add_child(Aldea.llamas([Vector3.ZERO], tamano))
	var l := OmniLight3D.new()
	l.position.y = 1.0
	l.light_color = Color(1.0, 0.55, 0.22)
	l.light_energy = 1.4 * tamano
	l.omni_range = 5.0 * tamano
	n.add_child(l)
	add_child(n)
	return n

## Una fila de pisadas en la sal, de un punto a otro.
func pisadas(a: Vector2, b: Vector2) -> void:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_normal(Vector3.UP)
	for t: Array in [[0.0, 0.10, 0.045], [0.13, 0.05, 0.035]]:            # planta y talón
		for k in 8:
			s.add_vertex(Vector3(0, 0, t[0]))
			for q in [k, k + 1]:
				s.add_vertex(Vector3(sin(q * TAU / 8) * t[2], 0, t[0] - cos(q * TAU / 8) * t[1]))
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.20, 0.13, 0.12)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	s.set_material(m)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = s.commit()
	mm.instance_count = int(a.distance_to(b) / 0.55)
	var u := a.direction_to(b)
	for i in mm.instance_count:
		var p := a + u * i * 0.55 + u.orthogonal() * (0.16 if i % 2 else -0.16)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, atan2(-u.x, -u.y)).scaled(Vector3.ONE * 1.9), _en(p, 0.09)))
	var o := MultiMeshInstance3D.new()
	o.multimesh = mm
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)

func _process(d: float) -> void:
	_aspas.rotate_object_local(Vector3.BACK, -0.35 * d)
