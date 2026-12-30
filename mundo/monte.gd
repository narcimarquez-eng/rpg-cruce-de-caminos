class_name Monte
extends Node3D
## Lo que cambia en las afueras de Altaguarda: el palo de la barrera y el fuego de las tres almenaras.

@export var terreno: Terreno
var _palo: Node3D
var _tope: StaticBody3D
var _fuegos := {}              ## qué almenaras arden: número → fuego

func _ready() -> void:
	var b := PlanoAltaguarda.BARRERA
	var y := terreno.altura(b.x, b.y)
	_palo = load(Aldea.RUTA + "barrera_palo.glb").instantiate()
	GestorMateriales.vestir(_palo, true)
	_palo.position = Vector3(b.x - 3.0, y + 1.12, b.y + 0.55)
	_palo.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_palo)
	_tope = StaticBody3D.new()
	_tope.collision_layer = Aldea.CAPA_ESTORBO
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = Vector3(6.4, 4.0, 0.3)
	_tope.add_child(c)
	_tope.position = Vector3(b.x, y + 1.6, b.y + 0.55)
	add_child(_tope)

func levantar(despacio := false) -> void:
	_tope.collision_layer = 0
	if despacio:
		create_tween().tween_property(_palo, "rotation:z", 1.35, 2.4).set_trans(Tween.TRANS_SINE)
	else:
		_palo.rotation.z = 1.35

func encender(i: int) -> void:
	if i in _fuegos:
		return
	var a: Vector2 = PlanoAltaguarda.ALMENARAS[i]
	var n := Node3D.new()
	n.position = Vector3(a.x, terreno.altura(a.x, a.y) + 1.75, a.y)
	n.add_child(Aldea.llamas([Vector3.ZERO], 2.6))
	var l := OmniLight3D.new()
	l.position.y = 1.4
	l.light_color = Color(1.0, 0.55, 0.22)
	l.light_energy = 4.0
	l.omni_range = 14.0
	n.add_child(l)
	add_child(n)
	_fuegos[i] = n

func arde(i: int) -> bool:
	return i in _fuegos
