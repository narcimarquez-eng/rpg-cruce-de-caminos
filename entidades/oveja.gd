class_name Oveja
extends Node3D
## Una oveja suelta: pace hasta que alguien se le acerca, y entonces anda hacia el lado contrario. Si llega a la entrada del redil, entra.

signal entra

const MIEDO := 6.0                     ## a cuántos metros empieza a apartarse
const PASO := 1.7
const CARRERA := 4.0
const EMBUDO := 6.5                    ## así de cerca de la entrada, va ella sola
const SUELTA := 24.0                   ## lo que se aleja del camino que va del prado al redil
const SUELO := Rect2(44.2, 0.2, 10.6, 9.9)       ## lo que ocupa el redil

var jugador: Jugador
var terreno: Terreno
var dentro := false
var rebano: Array = []
var _sitio := Vector2.ZERO             ## su hueco dentro del redil
var _ap: AnimationPlayer
var _m: Node3D
var _va := Vector2.ZERO
var _t := randf() * 5.0
var _pasea := Vector2.ZERO
var _umbral := false                   ## ya cruza la entrada

func _init(quien: Jugador, suelo: Terreno, hueco: Vector2, negra := false) -> void:
	jugador = quien
	terreno = suelo
	_sitio = hueco
	_m = animal("oveja")
	add_child(_m)
	_ap = _m.find_children("*", "AnimationPlayer", true, false)[0]
	if negra:
		for mi: MeshInstance3D in _m.find_children("*", "MeshInstance3D", true, false):
			var m: BaseMaterial3D = mi.mesh.surface_get_material(0).duplicate()
			m.albedo_color = Color(0.13, 0.11, 0.12)
			mi.material_override = m

## Los animales de animaJS llevan el color en los vértices.
static func animal(cual: String) -> Node3D:
	var m: Node3D = load("res://assets/modelos/animales/%s.glb" % cual).instantiate()
	var ap: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]
	for n in ap.get_animation_list():
		ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		mi.visibility_range_end = 95.0
	ap.play("Graze")
	ap.advance(randf() * 4.0)
	return m

## Donde se deja quieta cuando ya está en el redil.
func guardar() -> void:
	dentro = true
	_umbral = true
	_poner(_sitio)

func _poner(p: Vector2) -> void:
	position = Vector3(p.x, terreno.altura(p.x, p.y), p.y)

func _process(d: float) -> void:
	var p := Vector2(position.x, position.z)
	var j := Vector2(jugador.position.x, jugador.position.z)
	var puerta := PlanoCruce.REDIL
	_t -= d
	var quiere := Vector2.ZERO
	if _umbral:
		if p.distance_to(_sitio) > 0.4:
			quiere = p.direction_to(_sitio if p.y < puerta.y - 0.6 else puerta + Vector2(0, -1.4)) * PASO * 1.3
		elif not dentro:
			dentro = true
			entra.emit()
	else:
		var lejos := p.distance_to(j)
		if lejos < MIEDO:
			quiere = j.direction_to(p) * lerpf(CARRERA, PASO, smoothstep(2.0, MIEDO, lejos))
			for o: Oveja in rebano:             # las que van juntas no se despegan
				var q := Vector2(o.position.x, o.position.z) - p
				if o != self and not o._umbral and q.length() < 7.0 and q.length() > 1.6:
					quiere += q.normalized() * 0.5
		elif _t < 0.0:                          # de rato en rato cambia de mata
			_t = randf_range(4.0, 9.0)
			_pasea = Vector2.from_angle(randf() * TAU) * 0.55 if randf() < 0.4 else Vector2.ZERO
		if quiere == Vector2.ZERO:
			quiere = _pasea
		if p.distance_to(puerta) < EMBUDO and p.y > puerta.y - 0.5:
			quiere = p.direction_to(puerta) * maxf(quiere.length(), PASO)
			if p.distance_to(puerta) < 0.8:
				_umbral = true
		var c := Geometry2D.get_closest_point_to_segment(p, PlanoCruce.PRADO, puerta + Vector2(1.5, 5))
		if p.distance_to(c) > SUELTA:
			quiere += p.direction_to(c) * (p.distance_to(c) - SUELTA + 1.0) * 1.5
		for o: Oveja in rebano:                 # ni se montan unas en otras
			var q := p - Vector2(o.position.x, o.position.z)
			if o != self and q.length() < 1.2:
				quiere += q.normalized() * (1.3 - q.length()) * 3.0
	_va = _va.lerp(quiere, 1.0 - exp(-5.0 * d))
	var sig := p + _va * d
	if not _umbral and SUELO.has_point(sig):            # la cerca se rodea
		sig = Vector2(sig.x, p.y) if not SUELO.has_point(Vector2(sig.x, p.y)) else Vector2(p.x, sig.y) if not SUELO.has_point(Vector2(p.x, sig.y)) else p
	_poner(sig)
	var v := _va.length()
	if v > 0.25:
		_m.rotation.y = lerp_angle(_m.rotation.y, atan2(_va.x, _va.y), 1.0 - exp(-7.0 * d))
	var clip := "Graze" if v < 0.25 else "Walk" if v < 2.6 else "Run"
	if _ap.assigned_animation != clip:
		_ap.play(clip, 0.25)
	_ap.speed_scale = 1.0 if v < 0.25 else v / 1.2 if v < 2.6 else v / 4.2
