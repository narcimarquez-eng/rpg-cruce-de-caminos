class_name Relevo
extends Node3D
## La guardia de Aldric: los lobos bajan corriendo por el camino hacia la aldea, sin pararse a pelear. Hay que cortarles el paso.

signal pasa(van: int)
signal cambia(quedan: int)
signal acaba(bien: bool)

const TANDAS := [1, 1, 2, 2, 2, 2]
const CADA := 4.4
const TOPE := 3                        ## con tantos que pasen, se pierde
const VEL := 4.3

var terreno: Terreno
var crear := func(_donde: Vector2) -> Enemigo: return null
var _corren: Array = []                ## [enemigo, tramo, desvío, velocidad]
var _tanda := 0
var _t := 1.5
var _pasados := 0
var _fin := false

func total() -> int:
	return TANDAS.reduce(func(a, b): return a + b)

func quedan() -> int:
	return _corren.size() + TANDAS.slice(_tanda).reduce(func(a, b): return a + b, 0)

func _physics_process(d: float) -> void:
	if _fin:
		return
	_t -= d
	if _tanda < TANDAS.size() and _t < 0.0:
		_t = CADA
		for i in TANDAS[_tanda]:
			var r: Array = PlanoCruce.GUARDIA
			var lado: float = [randf_range(-1.6, 1.6), -1.5][int(TANDAS[_tanda] > 1)] + 3.0 * i
			var e: Enemigo = crear.call(r[0] + Vector2(lado, -1.5 * i))
			e.set_physics_process(false)
			_corren.append([e, 1, lado, VEL + 0.10 * _tanda])
			e.cae.connect(func():
				_corren = _corren.filter(func(q): return q[0] != e)
				e.set_physics_process(true)
				cambia.emit(quedan()))
		_tanda += 1
	for q in _corren.duplicate():
		var e: Enemigo = q[0]
		if e._frio > 0.0:
			e._frio -= d
		var ruta: Array = PlanoCruce.GUARDIA
		var i: int = q[1]
		var u: Vector2 = (ruta[mini(i + 1, ruta.size() - 1)] - ruta[i - 1]).normalized()
		var meta: Vector2 = ruta[i] + Vector2(-u.y, u.x) * q[2]
		var p := Vector2(e.position.x, e.position.z)
		var s := p.move_toward(meta, q[3] * (0.45 if e._frio > 0.0 else 1.0) * d)
		e.position = Vector3(s.x, terreno.altura(s.x, s.y), s.y)
		e.modelo.rotation.y = lerp_angle(e.modelo.rotation.y, atan2(meta.x - p.x, meta.y - p.y), 1.0 - exp(-8.0 * d))
		e._animar(e.f["corre"], q[3] / float(e.f["paso_corre"]))
		if s.distance_to(meta) < 0.2:
			q[1] += 1
			if q[1] == ruta.size():
				_corren.erase(q)
				_pasados += 1
				e.provocado.emit(false)
				e.remove_from_group("enemigos")
				e.deshacer()
				pasa.emit(_pasados)
				cambia.emit(quedan())
	if _pasados >= TOPE or (_tanda == TANDAS.size() and _corren.is_empty()):
		_fin = true
		for q in _corren:
			q[0].provocado.emit(false)
			q[0].remove_from_group("enemigos")
			q[0].deshacer()
		acaba.emit(_pasados < TOPE)
