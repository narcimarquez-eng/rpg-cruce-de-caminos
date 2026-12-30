class_name Colgada
extends Node3D
## Una jaula que cuelga de un poste muy alto. Una flecha corta la cuerda y el mirlo sale volando.

signal cae

const GANCHO := Vector3(0, 4.52, 1.5)
var suelta := false
var _jaula: Node3D
var _t := randf() * 6.0

func _init() -> void:
	for n in ["horca", "jaula_colgada"]:
		var m: Node3D = load(Aldea.RUTA + n + ".glb").instantiate()
		GestorMateriales.vestir(m, true)
		add_child(m)
		_jaula = m
	_jaula.position = GANCHO
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func blanco() -> Vector3:
	return to_global(GANCHO + Vector3.DOWN * 0.7)

func _process(d: float) -> void:
	_t += d
	if not suelta:
		_jaula.rotation = Vector3(sin(_t * 1.3) * 0.05, 0, sin(_t * 0.9) * 0.06)

func cortar() -> void:
	if suelta:
		return
	suelta = true
	var t := create_tween()
	t.tween_property(_jaula, "position:y", 1.9, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(_jaula, "rotation:x", 0.35, 0.5)
	t.tween_callback(func():
		Bandada.escapa(get_parent(), to_global(Vector3(0, 0.6, GANCHO.z)))
		cae.emit())
