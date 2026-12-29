class_name Coloso
extends Enemigo
## El Guardián Colosal. De pie, los golpes apenas le entran: cada uno carga su rodilla y, cuando se llena, cae y queda abierto.
## Barre, golpea el suelo (la onda se salta), llama lo que guarda para que caiga del cielo y abraza para quedarse con quien pille.

signal hinca(si: bool)
signal guarda_a                 ## a dos tercios de vida: encierra a los compañeros

const DE_PIE := 0.55            ## qué parte del daño le entra
const HINCADO := 1.75
const RODILLA := 0.085           ## qué parte de su vida hay que quitarle para que caiga
const ABIERTO := 5.4
## `delante` y `radio`: dónde pega; `avisa`: cuándo se enciende el círculo.
const GOLPES := {
	"barrido": {"clip": "Attack", "impacto": 1.30, "fin": 2.35, "delante": 3.0, "radio": 4.6, "dano": 58.0},
	"suelo": {"clip": "SpecialSkill", "impacto": 1.42, "fin": 2.75, "delante": 2.8, "radio": 4.0, "dano": 66.0, "onda": true},
	"lluvia": {"clip": "Llama", "impacto": 0.85, "fin": 2.6, "delante": 0.0, "radio": 0.0, "dano": 40.0},
	"abrazo": {"clip": "Guarda", "impacto": 3.0, "fin": 4.0, "delante": 2.4, "radio": 4.4, "dano": 70.0, "tira": 3.1},
}

var acto := "duerme"            ## duerme, despierta, acecha, golpea, hincado, vuelve
var fase := 1
var encierra := true            ## en los entrenamientos no se queda con nadie
var _rodilla := 0.0
var _golpe: Dictionary
var _turno := 0
var _corazon: Array[StandardMaterial3D] = []
var _fuera := 0.0               ## cuánto lleva sin nadie a quien guardar

func _init(que := "coloso", dureza := 1.0) -> void:
	super(que, dureza)
	GestorMateriales.vestir(modelo, true)
	vela = DE_PIE
	for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		m.custom_aabb = AABB(Vector3(-7, -1, -7), Vector3(14, 13, 14))
		for i in m.mesh.get_surface_count():
			if m.mesh.surface_get_material(i).resource_name in ["corazon", "runa"]:
				var c: StandardMaterial3D = m.get_surface_override_material(i).duplicate()
				m.set_surface_override_material(i, c)
				_corazon.append(c)
	_aviso = MeshInstance3D.new()
	_aviso.material_override = Arte.circulo(f["aviso"])
	_aviso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_aviso.visible = false
	add_child(_aviso)

func _ready() -> void:
	super()
	for n in ["Duerme", "Rendido"]:
		_ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_ap.play("Duerme")
	_arder(0.35)

## El pecho es donde se apunta, y baja cuando se arrodilla.
func centro() -> Vector3:
	return global_position + Vector3.UP * (2.2 if acto == "hincado" else 3.0)

func _arder(f: float) -> void:
	for m in _corazon:
		m.emission_energy_multiplier = 1.6 * f if m.emission.b < 0.5 else 0.9 * f

func _alzarse() -> void:
	if acto != "duerme":
		return
	_haz("despierta", "Despierta", 0.0)
	estado = Estado.PERSIGUE
	set_physics_process(true)
	hace.emit("ve")
	provocado.emit(true)

func _haz(que: String, clip: String, funde := 0.25) -> void:
	acto = que
	_t = 0.0
	_aviso.visible = false
	_marcar(1.0)
	_ap.play(clip, funde)

func _physics_process(d: float) -> void:
	if _frio > 0.0:                     # el hielo lo frena menos que a los demás
		_frio -= d * 2.0
		d *= 0.75
		if _frio <= 0.0:
			_marcar(_ritmo)
	if _fuego > 0.0 and vivo():
		_quemarse(d)
	_t += d
	_espera -= d
	var a := objetivo.global_position - global_position if objetivo else Vector3.INF
	a.y = 0.0
	var lejos := a.length()
	var presa := objetivo != null and objetivo.vida.viva()
	var meta := Vector3.ZERO
	if estado == Estado.MUERTO:
		if _t > 3.6 and _ap.current_animation != "Rendido":
			_ap.play("Rendido", 0.4)
		return
	_fuera = _fuera + d if not presa and acto != "duerme" else 0.0
	if _fuera > 2.6 and acto != "vuelve":
		_haz("vuelve", "Walk")
		provocado.emit(false)
	match acto:
		"duerme":
			if presa and lejos < f["ver"]:
				_alzarse()
		"despierta":
			_arder(lerpf(0.35, 1.0, clampf(_t / 3.0, 0.0, 1.0)))
			if _t > 4.8:
				_espera = 0.4
				_haz("acecha", "Idle")
		"acecha":
			_mirar(a, d * 0.5)
			if lejos > 5.2:
				meta = _frente() * f["vel"] * (1.25 if fase == 3 else 1.0)
				_moverse(meta.length())
			else:
				_animar("Idle")
			if _espera <= 0.0 and (_de_frente(a, 0.55) or lejos < 2.6):
				_elegir(lejos)
		"golpea":
			_pegar(a, lejos, presa, d)
		"hincado":
			_arder(1.8 + 0.5 * sin(_t * 9.0))
			if _t > ABIERTO:
				_levantarse()
		"vuelve":
			var c := _casa - global_position
			c.y = 0.0
			if c.length() > 0.8 and _t < 20.0:
				_mirar(c, d)
				meta = c.normalized() * f["vuelve"]
				_moverse(meta.length())
			else:
				_dormir()
	_mover(meta, d)

func _mover(meta: Vector3, d: float) -> void:
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(meta, 9.0 * d)
	if Terreno.al_vacio(global_position + h.normalized() * 1.5, h.normalized()):
		h = Vector3.ZERO
	velocity = Vector3(h.x, maxf(velocity.y - 18.0 * d, -30.0), h.z)
	move_and_slide()

func _dormir() -> void:
	position = _casa
	reset_physics_interpolation()
	modelo.rotation.y = _rumbo
	estado = Estado.GUARDIA
	vida.curar(vida.tope)
	fase = 1
	_rodilla = 0.0
	_turno = 0
	vela = DE_PIE
	_arder(0.35)
	_haz("duerme", "Duerme", 1.0)

# --- Golpear ---

func _elegir(lejos: float) -> void:
	_turno += 1
	var que := "suelo" if _turno % 2 == 0 else "barrido"
	if lejos > 9.0 and _turno % 3 != 0 or _turno % (4 if fase == 1 else 3) == 0:
		que = "lluvia"
	elif lejos > 6.5 and fase == 1:
		_turno -= 1
		return                          # aún no llega: sigue andando
	if fase > 1 and _turno % 5 == 0:
		que = "abrazo"
	_golpe = GOLPES[que]
	_pega = false
	_haz("golpea", _golpe["clip"])
	estado = Estado.ATACA
	_marcar(1.0 if fase < 3 else 1.18)
	if _golpe["radio"] > 0.0:
		_aviso.mesh = Arte.tender(get_world_3d(), _donde(), _golpe["radio"])
		_aviso.position = _donde() - global_position
	hace.emit("amaga")

## Dónde va a caer el golpe.
func _donde() -> Vector3:
	return global_position + _frente() * float(_golpe["delante"])

func _pegar(a: Vector3, lejos: float, presa: bool, d: float) -> void:
	var t := _t * _ritmo
	var impacto: float = _golpe["impacto"]
	if _golpe["radio"] > 0.0:
		_aviso.visible = not _pega
		_aviso.position = _donde() - global_position
		_aviso.material_override.albedo_color.a = clampf(t / impacto * 1.2, 0.2, 1.0)
	if t < impacto * 0.6:
		_mirar(a, d * 0.30)
	if "tira" in _golpe and not _pega and presa and t > 0.7 and lejos > 2.0:
		objetivo.global_position -= a.normalized() * float(_golpe["tira"]) * d
	if not _pega and t >= impacto:
		_pega = true
		if _golpe["radio"] <= 0.0:
			hace.emit("lanza")
			_llover()
		else:
			hace.emit("arrasa")
			var c := objetivo.global_position - _donde() if presa else Vector3.INF
			c.y = 0.0
			if c.length() < _golpe["radio"]:
				objetivo.recibir(_golpe["dano"], global_position)
			if "onda" in _golpe:
				_ondear(_donde())
	if t > _golpe["fin"]:
		_espera = f["descanso"] * randf_range(0.7, 1.3) * float([1.0, 0.8, 0.5][fase - 1])
		estado = Estado.PERSIGUE
		_haz("acecha", "Idle")

func _ondear(donde: Vector3) -> void:
	for i in (2 if fase == 3 else 1):
		var o := Onda.new(objetivo, 44.0, f["aviso"], i * 0.85)
		o.position = donde
		get_parent().add_child(o)

func _llover() -> void:
	var n: int = [5, 7, 10][fase - 1]
	for i in n:
		var u := Vector2.from_angle(randf() * TAU) * randf_range(2.5, 7.5)
		var c := Caida.new(objetivo, _golpe["dano"], f["aviso"], i * 0.24)
		c.sigue = i % 3 == 0             # una de cada tres va a donde esté
		c.position = objetivo.global_position + Vector3(u.x, 0, u.y)
		get_parent().add_child(c)

# --- Recibir ---

func recibir(dano: float, _desde: Vector3) -> void:
	if not vivo() or acto in ["duerme", "despierta", "vuelve"]:
		return
	Destello.en(modelo, Color(1.0, 0.8, 0.4) if acto == "hincado" else Color(0.55, 0.30, 1.0) if vela < 0.3 else Color(0.8, 0.8, 0.85))
	var suelo: float = vida.tope * [0.6667, 0.3333, 0.0][fase - 1]
	var va := minf(dano * vela, vida.actual - suelo) if fase < 3 else dano * vela
	vida.quitar(maxf(va, 0.0))
	if not vida.viva():
		_morir()
		return
	if fase < 3 and vida.actual <= suelo + 0.5:
		_siguiente()
	elif acto != "hincado":
		_rodilla += maxf(va, 0.0)
		if _rodilla > vida.tope * RODILLA:
			hincar()

func hincar() -> void:
	_rodilla = 0.0
	vela = HINCADO
	estado = Estado.HERIDO
	_haz("hincado", "Rodilla", 0.15)
	hace.emit("arrasa")
	hace.emit("duele")
	hinca.emit(true)

func _levantarse() -> void:
	vela = DE_PIE
	estado = Estado.PERSIGUE
	_arder(1.0)
	_espera = 0.7
	_haz("acecha", "Idle", 0.7)
	hinca.emit(false)

func _siguiente() -> void:
	fase += 1
	_rodilla = 0.0
	if acto == "hincado":
		_levantarse()
	_turno = 0
	if fase == 2 and encierra:
		guarda_a.emit()

func _quemarse(d: float) -> void:
	var antes := ceili(_fuego * 2.0)
	_fuego -= d
	if ceili(_fuego * 2.0) < antes:
		recibir(_quema, global_position)

func _morir() -> void:
	estado = Estado.MUERTO
	_haz("rendido", "Death", 0.2)
	_arder(0.7)
	remove_from_group("enemigos")
	hace.emit("muere")
	provocado.emit(false)
	cae.emit()
