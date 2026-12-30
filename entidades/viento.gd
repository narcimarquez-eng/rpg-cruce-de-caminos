class_name Viento
extends Obra
## La respiración del Coloso sobre la calzada: calma, un aviso y un soplo que empuja hacia atrás. Tras una losa no llega.

signal cambia(sopla: bool)

const CALMA := 3.0
const AVISO := 1.0
const SOPLO := 2.3
const FUERZA := 7.2                    ## metros por segundo: más de lo que corre el jugador
const TRAS := 2.7                      ## hasta cuánto por detrás protege una losa
const ANCHO := 1.65

var jugador: Jugador
var activo := false
var fuerza := 0.0                      ## de 0 a 1
var _t := 0.0
var _antes := false
var _polvo: CPUParticles3D

func _ready() -> void:
	for a: Vector2 in PlanoCumbre.ABRIGOS:
		var n := _pieza("abrigo", a, 0.05)
		n.rotation.y = PI                    # los puntales, del lado del que se resguarda
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		c.shape.size = Vector3(3.0, 3.0, 0.7)
		var s := StaticBody3D.new()
		s.collision_layer = Aldea.CAPA_ESTORBO
		s.position = n.position + Vector3.UP * 1.5
		s.add_child(c)
		add_child(s)
	var largo: float = PlanoCumbre.VIENTO[0] - PlanoCumbre.VIENTO[1]
	_polvo = _nube(70, 1.7, 0.16, Vector3(4.2, 2.0, largo * 0.35), Color(0.96, 0.84, 0.80), 0.75)
	_polvo.position = Vector3(0, 2.2, PlanoCumbre.VIENTO[1] + largo * 0.35)
	_polvo.preprocess = 0.0
	_polvo.direction = Vector3(0, 0.02, 1)
	_polvo.spread = 4.0
	_polvo.initial_velocity_min = 15.0
	_polvo.initial_velocity_max = 21.0
	_polvo.gravity = Vector3.ZERO
	(_polvo.mesh as QuadMesh).size = Vector2(0.10, 0.10)

func _en_calzada(p: Vector3) -> bool:
	return p.z < PlanoCumbre.VIENTO[0] and p.z > PlanoCumbre.VIENTO[1] and absf(p.x) < 5.0

static func a_cubierto(p: Vector3) -> bool:
	for a: Vector2 in PlanoCumbre.ABRIGOS:
		if p.z > a.y and p.z < a.y + TRAS and absf(p.x - a.x) < ANCHO:
			return true
	return false

func _physics_process(d: float) -> void:
	_t = fmod(_t + d, CALMA + AVISO + SOPLO) if activo else 0.0
	var sopla := _t > CALMA + AVISO
	var antes := _t > CALMA and not sopla
	_polvo.emitting = activo and (sopla or antes)
	_polvo.speed_scale = 1.0 if sopla else 0.35
	fuerza = move_toward(fuerza, 1.0 if sopla else 0.0, 4.0 * d)
	if antes != _antes:
		_antes = antes
		cambia.emit(sopla)
	if fuerza > 0.0 and jugador and jugador.vida.viva() and _en_calzada(jugador.position) and not a_cubierto(jugador.position):
		jugador.move_and_collide(Vector3(0, 0, FUERZA * fuerza * d))
