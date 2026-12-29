class_name CamaraTercera
extends Camera3D
## Cámara en tercera persona: gira alrededor del jugador y se acerca si algo se interpone.

const ALTO := 1.5
const RADIO := 0.25

var objetivo: Jugador
var giro := 0.0
var inclinacion := -0.2
var distancia := 4.4

var _real := 4.4
var _centro := Vector3.ZERO
var _quieta := 0.0            ## segundos desde el último gesto de cámara
var sensibilidad := 1.0
var _temblor := 0.0
var _esfera := SphereShape3D.new()

func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	fov = 62
	near = 0.1
	far = 420

func seguir(j: Jugador, m: Mandos) -> void:
	objetivo = j
	_esfera.radius = RADIO
	_centro = j.global_position + Vector3.UP * ALTO
	m.mirar.connect(func(v: Vector2):
		giro -= v.x * sensibilidad
		inclinacion = clampf(inclinacion - v.y * sensibilidad, -1.2, 0.45)
		_quieta = 0.0)
	m.acercar.connect(func(f: float): distancia = clampf(distancia * f, 2.0, 7.5))

func _process(d: float) -> void:
	if objetivo == null:
		return
	_quieta += d
	var p := objetivo.get_global_transform_interpolated().origin + Vector3.UP * ALTO
	_centro.x = p.x
	_centro.z = p.z
	_centro.y = lerpf(_centro.y, p.y, 1.0 - exp(-9.0 * d))      # absorbe baches y saltos
	_centro.y = clampf(_centro.y, p.y - 0.5, p.y + 0.5)           # pero nunca se queda bajo tierra
	# Con un solo dedo también se puede jugar: al andar de lado, la cámara acompaña
	if _quieta > 0.6:
		giro -= objetivo.mandos.direccion().x * 0.85 * d
	basis = Basis.from_euler(Vector3(inclinacion, giro, 0))
	var libre := _hueco(_centro, basis.z * distancia)
	_real = minf(libre, lerpf(_real, libre, 1.0 - exp(-5.0 * d)))   # se acerca al instante, se aleja suave
	_temblor = move_toward(_temblor, 0.0, d * 0.5)
	h_offset = randf_range(-1, 1) * _temblor
	v_offset = randf_range(-1, 1) * _temblor
	position = _centro + basis.z * _real

func sacudir(fuerza: float) -> void:
	_temblor = maxf(_temblor, fuerza)

func _hueco(desde: Vector3, brazo: Vector3) -> float:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _esfera
	q.transform.origin = desde
	q.motion = brazo
	q.collision_mask = Aldea.CAPA_MUNDO
	q.exclude = [objetivo.get_rid()]
	return maxf(get_world_3d().direct_space_state.cast_motion(q)[0] * brazo.length(), 0.6)
