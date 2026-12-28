class_name Juego
extends Node3D
## Arranque: une mundo, jugador, cámara, mandos, encargo e interfaz.

const SALIDA := Vector2(3, 10)               ## llega por el camino del sur
const PUESTO_HERRERO := Vector2(29.6, -38.2)
const PUESTO_TABERNERO := Vector2(34.7, -41.7)       ## a la puerta de su taberna
const PUESTO_ORCO := Vector2(-21.6, -43.0)

@onready var terreno: Terreno = $Cruce/Terreno
@onready var jugador: Jugador = $Jugador
var mandos := Mandos.new()
var camara := CamaraTercera.new()
var tactil := MandosTactiles.new()
var interfaz := Interfaz.new()
var velo := Velo.new()
var mision := Mision.new()
var herrero := Aldeano.new("herrero", "Herrero")
var tabernero := Aldeano.new("tabernero", "Tabernero")
var orco: Orco
var _con: Aldeano              ## con quién se está hablando

func _ready() -> void:
	jugador.position = _suelo(SALIDA)
	jugador.modelo.rotation.y = PI
	jugador.reset_physics_interpolation()
	add_child(mandos)
	add_child(camara)
	jugador.conectar(mandos, camara)
	camara.seguir(jugador, mandos)
	$Cruce/Pasto.pisa = jugador
	var calidad := Calidad.new()
	calidad.pasto = $Cruce/Pasto
	add_child(mision)
	_interfaz()
	_poblar()
	_combate()
	get_window().size_changed.connect(_escalar)
	_escalar()
	mandos.bloqueado = true
	add_child(velo)
	velo.listo.connect(func():
		camara.make_current()
		mandos.bloqueado = false
		add_child(calidad))
	velo.preparar(terreno, [jugador.modelo, orco.modelo])

func _suelo(p: Vector2) -> Vector3:
	return Vector3(p.x, terreno.altura(p.x, p.y) + 0.05, p.y)

func _poblar() -> void:
	_vecino(herrero, PUESTO_HERRERO, 0.5)
	_vecino(tabernero, PUESTO_TABERNERO, -0.2)
	mandos.hablar.connect(_hablar)
	interfaz.dialogo_cerrado.connect(_despedida)
	_orco()

func _vecino(v: Aldeano, donde: Vector2, rumbo: float) -> void:
	v.objetivo = jugador
	v.position = _suelo(donde)
	v.rotation.y = rumbo
	add_child(v)

func _cercano() -> Aldeano:
	for v: Aldeano in [herrero, tabernero]:
		if v.al_alcance():
			return v
	return null

func _orco() -> void:
	orco = Orco.new()
	orco.objetivo = jugador
	orco.position = _suelo(PUESTO_ORCO)
	orco.modelo.rotation.y = 0.35
	add_child(orco)
	orco.vida.cambia.connect(interfaz.enemigo.poner)
	orco.provocado.connect(func(si: bool):
		interfaz.enemigo.poner(orco.vida.actual, orco.vida.tope)
		interfaz.enemigo.visible = si)
	orco.cae.connect(func():
		interfaz.aviso("Enemigo derrotado", 1.4)
		mision.enemigo_caido())

func _combate() -> void:
	jugador.vida.cambia.connect(interfaz.vida.poner)
	jugador.acierto.connect(func(fuerte: bool): camara.sacudir(0.09 if fuerte else 0.05))
	jugador.herido.connect(func(): camara.sacudir(0.13))
	jugador.caido.connect(func():
		interfaz.aviso("Has caído", 1.8)
		await get_tree().create_timer(3.2).timeout
		jugador.revivir(_suelo(SALIDA)))

func _hablar() -> void:
	_con = _cercano()
	if interfaz.hablando() or _con == null or not jugador.vida.viva():
		return
	mandos.bloqueado = true
	tactil.soltar()
	tactil.visible = false
	_con.hablando = true
	interfaz.hablar(_con.nombre, mision.lineas(_con.nombre))

func _despedida() -> void:
	_con.hablando = false
	tactil.visible = DisplayServer.is_touchscreen_available()
	if _con == herrero and mision.conversado():
		jugador.filo = 1.5
		jugador.vida.curar(jugador.vida.tope)
		interfaz.aviso("Espada afilada: +50 % de daño")
	# El toque que cierra el diálogo no debe contar también como ataque
	await get_tree().process_frame
	mandos.bloqueado = false

func _process(_d: float) -> void:
	tactil.hay_quien = _cercano() != null and jugador.vida.viva()

## En vertical o pantalla dividida, botones y letra conservan el tamaño del dedo.
func _escalar() -> void:
	var v := Vector2(get_window().size)
	var base := minf(v.x / 1280.0, v.y / 800.0)
	get_window().content_scale_factor = clampf(minf(v.x, v.y) / 800.0 / base, 1.0, 1.7)

func _interfaz() -> void:
	tactil.mandos = mandos
	interfaz.add_child(tactil)
	add_child(interfaz)
	mision.objetivo.connect(interfaz.objetivo)
	interfaz.objetivo(Mision.METAS[Mision.Paso.INICIO])
	var ayuda := Interfaz.rotulo("Pulgar izquierdo: moverte   ·   Arrastra a la derecha: mirar   ·   Dos dedos: zoom" \
			if DisplayServer.is_touchscreen_available() else \
			"WASD: moverte   ·   Clic o J: atacar   ·   C: esquivar   ·   Espacio: saltar   ·   E: hablar   ·   Arrastra: mirar", 21)
	ayuda.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	ayuda.offset_top = 92
	ayuda.offset_left = 24
	ayuda.offset_right = -24
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	interfaz.add_child(ayuda)
	var t := create_tween()
	t.tween_interval(9.0)
	t.tween_property(ayuda, "modulate:a", 0.0, 1.0)
	t.tween_callback(ayuda.queue_free)
