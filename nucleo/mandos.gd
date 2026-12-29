class_name Mandos
extends Node
## Une teclado, mando y pantalla táctil en una sola intención. El jugador y la cámara solo leen de aquí.

signal saltar
signal esquivar
signal atacar
signal habilidad
signal habilidad2
signal habilidad3
signal oficio                     ## abrir o cerrar la hoja del oficio
signal hablar
signal pausar
signal mirar(delta: Vector2)      ## radianes
signal acercar(factor: float)     ## >1 aleja la cámara

const TECLAS := {
	"mover_izq": [KEY_A, KEY_LEFT], "mover_der": [KEY_D, KEY_RIGHT],
	"mover_adelante": [KEY_W, KEY_UP], "mover_atras": [KEY_S, KEY_DOWN],
	"caminar": [KEY_SHIFT], "saltar": [KEY_SPACE], "esquivar": [KEY_C, KEY_CTRL],
	"atacar": [KEY_J, KEY_F], "habilidad": [KEY_Q, KEY_1], "habilidad2": [KEY_R, KEY_2], "habilidad3": [KEY_T, KEY_3], "oficio": [KEY_O, KEY_TAB], "hablar": [KEY_E, KEY_ENTER], "pausar": [KEY_ESCAPE, KEY_P],
}
const EJES := {
	"mover_izq": [JOY_AXIS_LEFT_X, -1.0], "mover_der": [JOY_AXIS_LEFT_X, 1.0],
	"mover_adelante": [JOY_AXIS_LEFT_Y, -1.0], "mover_atras": [JOY_AXIS_LEFT_Y, 1.0],
}
const BOTONES := {"saltar": JOY_BUTTON_A, "esquivar": JOY_BUTTON_B, "atacar": JOY_BUTTON_X, "hablar": JOY_BUTTON_Y, "habilidad": JOY_BUTTON_RIGHT_SHOULDER, "habilidad2": JOY_BUTTON_LEFT_SHOULDER, "habilidad3": JOY_BUTTON_RIGHT_STICK, "oficio": JOY_BUTTON_BACK, "pausar": JOY_BUTTON_START}
const RATON := 0.005

var tactil := Vector2.ZERO        ## palanca en pantalla; y negativa = adelante
var bloqueado := false            ## durante un diálogo no se mueve
var _clic := 0                    ## un clic corto y quieto ataca; mantener y arrastrar mira
var mirando := false              ## hay un dedo o el ratón moviendo la cámara

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS      # la pausa también se quita desde aquí
	for a in TECLAS:
		if InputMap.has_action(a):
			continue
		InputMap.add_action(a, 0.2)
		for k in TECLAS[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
		if a in EJES:
			var j := InputEventJoypadMotion.new()
			j.axis = EJES[a][0]
			j.axis_value = EJES[a][1]
			InputMap.action_add_event(a, j)
		if a in BOTONES:
			var b := InputEventJoypadButton.new()
			b.button_index = BOTONES[a]
			InputMap.action_add_event(a, b)

## Dirección pedida: longitud 0-1. Poco recorrido es caminar, mucho es correr.
func direccion() -> Vector2:
	if bloqueado:
		return Vector2.ZERO
	var v := Input.get_vector("mover_izq", "mover_der", "mover_adelante", "mover_atras")
	if Input.is_action_pressed("caminar"):
		v *= 0.4
	return (v + tactil).limit_length()

func _process(d: float) -> void:
	var v := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if v.length() > 0.2 and not bloqueado and not get_tree().paused:
		mirar.emit(v * 2.6 * d)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pausar"):
		pausar.emit()
	elif e.is_action_pressed("oficio"):
		oficio.emit()
	if bloqueado or get_tree().paused:
		return
	if e.is_action_pressed("atacar"):
		atacar.emit()
	elif e.is_action_pressed("habilidad"):
		habilidad.emit()
	elif e.is_action_pressed("habilidad2"):
		habilidad2.emit()
	elif e.is_action_pressed("habilidad3"):
		habilidad3.emit()
	elif e.is_action_pressed("hablar"):
		hablar.emit()
	elif e.is_action_pressed("saltar"):
		saltar.emit()
	elif e.is_action_pressed("esquivar"):
		esquivar.emit()
	elif e.device == InputEvent.DEVICE_ID_EMULATION:
		return                    # el dedo ya lo atienden los mandos táctiles
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT or e.button_index == MOUSE_BUTTON_RIGHT:
			mirando = e.pressed
			if e.pressed:
				_clic = Time.get_ticks_msec()
			elif e.button_index == MOUSE_BUTTON_LEFT and Time.get_ticks_msec() - _clic < 220:
				atacar.emit()
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
			acercar.emit(0.9)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			acercar.emit(1.1)
	elif e is InputEventMouseMotion and mirando:
		mirar.emit(e.relative * RATON)
		if e.relative.length() > 6.0:
			_clic = 0
