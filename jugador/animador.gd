class_name Animador
extends Node
## Elige y mezcla las animaciones de un personaje según su velocidad.

const PASO := 1.02       ## m/s a los que el pie no patina en "Walk"
const CARRERA := 5.7     ## lo mismo en "run"
const CAMBIO := 2.2      ## a partir de aquí corre

## Momento del ciclo (0-1) en que apoya cada pie, medido en las animaciones.
const APOYOS := {"Walk": [0.46, 0.97], "run": [0.03, 0.53]}

signal pisada(corre: bool)

var _ap: AnimationPlayer
var _fase := 0.0

func preparar(modelo: Node) -> void:
	_ap = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for n in ["Idle", "Walk", "run"]:
		_ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_ap.play("Idle")

func mover(vel: float) -> void:
	if vel < 0.15:
		_ciclo("Idle", 1.0)
	else:
		# Histéresis: no parpadea entre paso y carrera
		var corre := vel > CAMBIO + (-0.3 if _ap.assigned_animation == "run" else 0.3)
		if corre:
			_ciclo("run", clampf(vel / CARRERA, 0.6, 1.3))
		else:
			_ciclo("Walk", clampf(vel / PASO, 0.5, 2.1))
		var n := _ap.assigned_animation
		var f := _ap.current_animation_position / _ap.current_animation_length if _ap.is_playing() else 0.0
		for a: float in APOYOS.get(n, []):
			if (_fase < a and f >= a) or (f < _fase - 0.5 and (a > _fase or f >= a)):
				pisada.emit(n == "run")
		_fase = f

func accion(nombre: String, desde := 0.0, ritmo := 1.0, mezcla := 0.1) -> void:
	_ap.speed_scale = 1.0
	_ap.play(nombre, mezcla, ritmo)
	_ap.seek(desde)

## En el aire: la pose de salto se queda quieta hasta tocar suelo.
func aire(tope: float) -> void:
	if _ap.assigned_animation == "jump" and _ap.is_playing() and _ap.current_animation_position >= tope:
		_ap.speed_scale = 0.0

func _ciclo(nombre: String, ritmo: float) -> void:
	if _ap.assigned_animation != nombre:
		# De paso a carrera se conserva la fase: el mismo pie sigue delante
		var fase := -1.0
		if _ap.assigned_animation in ["Walk", "run"] and nombre != "Idle":
			fase = _ap.current_animation_position / _ap.current_animation_length
		_ap.play(nombre, 0.22)
		if fase >= 0.0:
			_ap.seek(fase * _ap.current_animation_length)
	_ap.speed_scale = ritmo
