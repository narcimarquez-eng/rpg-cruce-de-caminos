class_name Carreta
extends Node3D
## La carreta de Fabián, con Marqués delante. Anda por su ruta mientras alguien vaya a su lado; el burro se para a comer donde le parece.

signal pace(cual: int)
signal emboscada(cual: int)
signal sola
signal llega

const VEL := 2.7
const CERCA := 11.0                    ## si quien la acompaña se aleja más, espera
const COMIDAS := [31.0, 73.0]          ## a cuántos metros de la salida
const EMBOSCADAS := [14.0, 50.0]
const TIRO := 2.55                     ## del eje de la carreta al burro

var ruta: Array
var terreno: Terreno
var jugador: Jugador
var blas: Aldeano
var anda := false
var comiendo := false
var peleando := false
var hecho := 0.0                       ## metros recorridos
var largo := 0.0
var _burro: Node3D
var _ap: AnimationPlayer
var _aviso := 0.0
var _comidas := 0
var _emboscadas := 0
var _ruedas := 0.0

func _init(por: Array, suelo: Terreno, quien: Jugador) -> void:
	ruta = por
	terreno = suelo
	jugador = quien
	for i in ruta.size() - 1:
		largo += (ruta[i] as Vector2).distance_to(ruta[i + 1])
	add_child(Troncos._pieza("carreta"))
	_burro = Oveja.animal("burro")
	_burro.position.z = TIRO
	add_child(_burro)
	_ap = _burro.find_children("*", "AnimationPlayer", true, false)[0]
	_ap.play("Idle")
	for q in [[Vector3(2.1, 1.6, 3.0), Vector3(0, 0.8, -0.3)], [Vector3(0.7, 1.4, 2.0), Vector3(0, 0.7, TIRO)]]:
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		c.shape.size = q[0]
		var s := StaticBody3D.new()
		s.collision_layer = Aldea.CAPA_ESTORBO
		s.position = q[1]
		s.add_child(c)
		add_child(s)

func _ready() -> void:
	_poner()

## Ya aparcada en la aldea.
func aparcar() -> void:
	hecho = largo
	anda = false
	_comidas = COMIDAS.size()
	_emboscadas = EMBOSCADAS.size()
	_poner()
	_animar("Graze")

func morro() -> Vector3:
	return global_transform * Vector3(0, 0, TIRO + 0.6)

func _sitio(s: float) -> Vector2:
	for i in ruta.size() - 1:
		var l: float = ruta[i].distance_to(ruta[i + 1])
		if s <= l:
			return ruta[i].lerp(ruta[i + 1], s / l)
		s -= l
	return ruta[-1]

func _poner() -> void:
	var a := _sitio(maxf(hecho - 1.4, 0.0))
	var b := _sitio(minf(hecho + 1.4, largo))
	var p := (a + b) / 2.0
	var u := (b - a).normalized()
	var alza := terreno.altura(p.x + u.x * TIRO, p.y + u.y * TIRO) - terreno.altura(p.x, p.y)
	position = Vector3(p.x, terreno.altura(p.x, p.y), p.y)
	basis = Basis.looking_at(-Vector3(u.x, clampf(alza / TIRO, -0.3, 0.3), u.y), Vector3.UP)
	_burro.position.y = 0.0
	if blas:
		blas.global_position = global_transform * Vector3(0, 0.89, 0.42)

func arre() -> void:
	comiendo = false

func _animar(clip: String) -> void:
	if _ap.assigned_animation != clip:
		_ap.play(clip, 0.3)

func _physics_process(d: float) -> void:
	if not anda:
		return
	_aviso -= d
	var a := jugador.position - position
	var delante := (jugador.position - morro())
	var estorba := Vector2(delante.x, delante.z).length() < 1.5
	if _emboscadas < EMBOSCADAS.size() and hecho >= EMBOSCADAS[_emboscadas] and not peleando:
		peleando = true
		_emboscadas += 1
		emboscada.emit(_emboscadas - 1)
	if _comidas < COMIDAS.size() and hecho >= COMIDAS[_comidas] and not comiendo:
		comiendo = true
		_comidas += 1
		pace.emit(_comidas - 1)
	if comiendo or peleando or estorba or a.length() > CERCA:
		_animar("Graze" if comiendo else "Idle")
		if a.length() > CERCA and _aviso < 0.0 and not peleando and not comiendo:
			_aviso = 6.0
			sola.emit()
		return
	_animar("Walk")
	_ap.speed_scale = VEL / 1.5
	hecho = minf(hecho + VEL * d, largo)
	_poner()
	if hecho >= largo:
		anda = false
		_ap.speed_scale = 1.0
		_animar("Graze")
		llega.emit()
