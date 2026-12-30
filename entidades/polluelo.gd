class_name Polluelo
extends Punto
## Un polluelo perdido. Al llamarlo sigue en fila a quien lleva delante; si se le deja atrás, se para y pía hasta que se vuelve a por él.

signal perdido
signal llega

const ANDA := 3.9             ## m/s: menos que una carrera
const HUECO := 1.0             ## lo que deja con el de delante
const PIERDE := 11.0
const VUELVE := 4.5
var terreno: Terreno
var casa: Vector2              ## la puerta de la pajarera
var sigue: Node3D              ## a quién sigue, o null
var espera := false            ## se ha quedado atrás
var en_casa := false
var pia := func(_alto: float) -> void: pass
var _m: Node3D
var _t := randf() * 5.0
var _pio := randf() * 3.0

func _init(como: String, quien: Jugador, suelo: Terreno, hogar: Vector2) -> void:
	super(como, quien)
	terreno = suelo
	casa = hogar
	_m = load(Aldea.RUTA + "polluelo.glb").instantiate()
	GestorMateriales.vestir(_m, true)
	_m.scale = Vector3.ONE * 1.25
	add_child(_m)

func _physics_process(d: float) -> void:
	_t += d
	_pio -= d
	if _pio < 0.0 and not en_casa:
		_pio = randf_range(2.0, 4.0)
		pia.call(1.0)
	var p := Vector2(position.x, position.z)
	var meta := p
	if en_casa:
		meta = casa + Vector2(0, -2.6)
	elif sigue:
		var a := Vector2(objetivo.position.x, objetivo.position.z)
		var lejos := p.distance_to(a)
		if not espera and lejos > PIERDE:
			espera = true
			perdido.emit()
		elif espera and lejos < VUELVE:
			espera = false
		var s := Vector2(sigue.position.x, sigue.position.z)
		if not espera and p.distance_to(s) > HUECO:
			meta = s
		if p.distance_to(casa) < 4.5:
			en_casa = true
			llega.emit()
	var va := p.distance_to(meta) > 0.1
	if va:
		var q := p.move_toward(meta, ANDA * d)
		_m.rotation.y = lerp_angle(_m.rotation.y, atan2(meta.x - p.x, meta.y - p.y), 1.0 - exp(-10.0 * d))
		p = q
	elif en_casa:
		hide()
		set_physics_process(false)
	position = Vector3(p.x, terreno.altura(p.x, p.y), p.y)
	# Anda a saltitos y se menea; parado, solo respira
	_m.position.y = absf(sin(_t * 11.0)) * 0.10 if va else 0.0
	_m.rotation.z = sin(_t * 11.0) * 0.16 if va else 0.0
	_m.scale = Vector3.ONE * 1.25 * (1.0 + (0.0 if va else 0.03 * sin(_t * 3.0)))
