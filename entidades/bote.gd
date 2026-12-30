class_name Bote
extends Punto
## La barca de Casto: al subir se lleva con la palanca, y solo deja bajar donde hay sitio para desembarcar.

signal embarca
signal atraca(donde: int)

const VEL := 5.4
const HONDO := -0.42           ## con menos agua, encalla
var terreno: Terreno
var orillas: Array = []        ## [centro, radio desde el que se puede bajar, dónde se pisa (o INF: la playa más cercana), alto del suelo]
var estorba := func(_p: Vector2) -> bool: return false
var a_bordo := false
var pasaje: Array = []         ## quienes van con él
var _v := Vector2.ZERO
var _t := 0.0
var _m := Node3D.new()

func _init(quien: Jugador, suelo: Terreno) -> void:
	super("Barca", quien)
	terreno = suelo
	for n in ["barca", "remos"]:
		var o: Node3D = load(Aldea.RUTA + n + ".glb").instantiate()
		GestorMateriales.vestir(o, true)
		_m.add_child(o)
	add_child(_m)

func al_alcance() -> bool:
	return activo and (orilla() >= 0 if a_bordo else objetivo != null and global_position.distance_to(objetivo.global_position) < 4.4)      # es larga: se alcanza desde más lejos

## En qué orilla se puede bajar, o -1.
func orilla() -> int:
	var p := Vector2(position.x, position.z)
	for i in orillas.size():
		if p.distance_to(orillas[i][0]) < orillas[i][1]:
			return i
	return -1

func subir() -> void:
	a_bordo = true
	_v = Vector2.ZERO
	objetivo.velocity = Vector3.ZERO
	objetivo.set_physics_process(false)
	objetivo.animador.mover(0.0)
	for a: Node3D in pasaje:
		a.set_physics_process(false)
		a._anima.mover(0.0)
	_llevar(0.0)
	objetivo.reset_physics_interpolation()
	embarca.emit()

func bajar() -> void:
	var i := orilla()
	if i < 0:
		return
	var o: Array = orillas[i]
	var p: Vector2 = o[2]
	if p == Vector2.INF:            # la playa: desde la barca hacia dentro, hasta pisar en seco
		p = Vector2(position.x, position.z)
		while terreno.altura(p.x, p.y) < 0.12 and p.distance_to(o[0]) > 0.5:
			p = p.move_toward(o[0], 0.25)
	a_bordo = false
	var y := maxf(terreno.altura(p.x, p.y), o[3]) + 0.06
	for a: Node3D in [objetivo] + pasaje:
		a.position = Vector3(p.x, y, p.y) + (Vector3.ZERO if a == objetivo else Vector3(0.6, 0.1, 0.3))
		a.set_physics_process(true)
		a.reset_physics_interpolation()
	objetivo._firme = objetivo.position
	for q in ["_quiere_salto", "_quiere_esquiva", "_quiere_ataque", "_quiere_habilidad"]:
		objetivo.set(q, 0.0)
	atraca.emit(i)

func _libre(p: Vector2) -> bool:
	return terreno.altura(p.x, p.y) < HONDO and not estorba.call(p)

func _physics_process(d: float) -> void:
	_t += d
	if a_bordo:
		var e := objetivo.mandos.direccion()
		var quiere := e.rotated(-objetivo.camara.giro) * VEL
		_v = _v.move_toward(quiere, (3.6 if quiere.length() > 0.3 else 2.0) * d)
		var p := Vector2(position.x, position.z)
		var q := p + _v * d
		if not _libre(q):               # roza la orilla y sigue por donde se pueda
			if _libre(Vector2(q.x, p.y)):
				q = Vector2(q.x, p.y)
				_v.y = 0.0
			elif _libre(Vector2(p.x, q.y)):
				q = Vector2(p.x, q.y)
				_v.x = 0.0
			else:
				q = p
				_v = Vector2.ZERO
		position = Vector3(q.x, 0.0, q.y)
		if _v.length() > 0.3:
			rotation.y = lerp_angle(rotation.y, atan2(_v.x, _v.y), 1.0 - exp(-2.6 * d))
	_m.position.y = -0.10 + 0.03 * sin(_t * 1.1)
	_m.rotation = Vector3(0.012 * sin(_t * 1.7) - 0.02 * _v.length() / VEL, 0, 0.03 * sin(_t * 0.9))
	if a_bordo:
		_llevar(d)

func _llevar(_d: float) -> void:
	objetivo.position = to_global(Vector3(0, _m.position.y + 0.30, -0.5))
	objetivo.modelo.rotation.y = rotation.y
	for i in pasaje.size():
		pasaje[i].position = to_global(Vector3(0.12 * (1 - 2 * (i % 2)), _m.position.y + 0.32, 1.0 - 0.5 * i))
		pasaje[i].modelo.rotation.y = rotation.y
