class_name Juego
extends Node3D
## Arranque: une mundo, jugador, cámara, mandos, encargo e interfaz, y lleva la portada y la pausa.

const SALIDA := Vector2(3, 10)               ## llega por el camino del sur
const PUESTO_HERRERO := Vector2(29.6, -38.2)
const PUESTO_TABERNERO := Vector2(34.7, -41.7)       ## a la puerta de su taberna
const PUESTO_ORCO := Vector2(-21.6, -43.0)

static var directo := false                  ## pruebas y «Volver a empezar»: sin portada

@onready var terreno: Terreno = $Cruce/Terreno
@onready var jugador: Jugador = $Jugador
var mandos := Mandos.new()
var camara := CamaraTercera.new()
var tactil := MandosTactiles.new()
var interfaz := Interfaz.new()
var velo := Velo.new()
var menu := Menu.new()
var ajustes := Ajustes.new()
var sonido := Sonido.new()
var particulas := Particulas.new()
var efectos := Efectos.new()
var calidad := Calidad.new()
var portada := CamaraPortada.new()
var jugando := false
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
	calidad.pasto = $Cruce/Pasto
	for n in [mision, ajustes, sonido, particulas, efectos]:
		add_child(n)
	_interfaz()
	_poblar()
	_combate()
	_menu()
	efectos.unir(self)
	get_window().size_changed.connect(_escalar)
	_escalar()
	mandos.bloqueado = true
	interfaz.visible = false
	add_child(velo)
	velo.listo.connect(_listo)
	velo.preparar(terreno, [jugador.modelo, orco.modelo], func(p: Vector3):
		particulas.polvo(p)
		particulas.chispas(p, Vector3.UP, true)
		particulas.hojas(p, 1.0))

func _listo() -> void:
	add_child(calidad)
	ajustes.cambia.connect(_ajustar)
	_ajustar()
	if directo:
		directo = false
		_empezar()
		return
	portada.situar(terreno)
	add_child(portada)
	portada.make_current()
	menu.portada()
	sonido.empezar()

func _empezar() -> void:
	menu.cerrar()
	portada.queue_free()
	camara.make_current()
	interfaz.visible = true
	interfaz.ayuda()
	sonido.empezar()
	jugando = true
	mandos.bloqueado = false

func _pausar() -> void:
	if not jugando or interfaz.hablando():
		return
	var si := not get_tree().paused
	get_tree().paused = si
	tactil.soltar()
	interfaz.visible = not si
	if si:
		menu.pausa()
	else:
		ajustes.guardar()
		menu.cerrar()

func _reiniciar() -> void:
	await menu.fundido(func():
		get_tree().paused = false
		directo = true
		get_tree().reload_current_scene())

func _ajustar() -> void:
	sonido.volumen(ajustes.leer("musica"), ajustes.leer("efectos"))
	camara.sensibilidad = ajustes.leer("camara")
	calidad.modo = ajustes.leer("calidad")
	interfaz.fps.visible = ajustes.leer("fps")

func _menu() -> void:
	menu.ajustes = ajustes
	add_child(menu)
	menu.jugar.connect(func(): menu.fundido(_empezar))
	menu.continuar.connect(_pausar)
	menu.reiniciar.connect(_reiniciar)
	menu.toque.connect(func(): sonido.aviso("toque"))
	mandos.pausar.connect(_pausar)
	interfaz.pausar.connect(_pausar)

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
		interfaz.enemigo.visible = si
		sonido.combate(si))
	orco.cae.connect(func():
		interfaz.aviso("Enemigo derrotado", 1.4)
		mision.enemigo_caido())

func _combate() -> void:
	jugador.vida.cambia.connect(interfaz.vida.poner)
	jugador.caido.connect(func():
		interfaz.aviso("Has caído", 1.8)
		sonido.aviso("caida")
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
		interfaz.aviso("Espada afilada: +50 % de daño", 3.0)
		sonido.aviso("logro")
	# El toque que cierra el diálogo no debe contar también como ataque
	await get_tree().process_frame
	mandos.bloqueado = false

func _process(_d: float) -> void:
	interfaz.marca.destino = null if interfaz.enemigo.visible else {Mision.Paso.INICIO: herrero, Mision.Paso.CAZA: orco, Mision.Paso.VUELVE: herrero}.get(mision.paso)
	var p := jugador.global_position
	var arboles := 0.0            # el camino no cuenta como bosque: se mira a los lados
	for l: Vector2 in [Vector2(7, 0), Vector2(-7, 0), Vector2(0, 7), Vector2(0, -7)]:
		arboles = maxf(arboles, terreno.zona(p.x + l.x, p.z + l.y).b)
	particulas.hojas(p, arboles if jugando else 0.0)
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
	interfaz.marca.desde = jugador
	interfaz.frase.connect(func(): sonido.aviso("hablar", -12.0))
	mision.objetivo.connect(interfaz.objetivo)
	interfaz.objetivo(Mision.METAS[Mision.Paso.INICIO])
