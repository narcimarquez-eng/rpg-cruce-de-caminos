extends Node3D
## Revisión del hito 1: vistas fijas, arrastrar para mirar y botón para avanzar. Aren sirve de escala.

# nombre: [x, altura sobre el suelo, z, giro en grados, inclinación]
const VISTAS := {
	"Cruce": [5.5, 1.9, 7.5, 30, -10],
	"Ras de suelo": [2.2, 0.45, 5.6, 20, -5],
	"Camino al bosque": [-9.5, 1.8, -16, 25, -4],
	"Hacia el sol": [15, 1.9, -9, 150, -4],
	"Aldea": [34, 1.9, -19, 2, 0],
	"Plaza": [38.5, 1.8, -28.5, 40, 3],
	"Bosque": [-19, 1.8, -33, 20, 4],
	"Cabaña": [-9, 1.8, -25, -40, 2],
	"Castillo": [3, 1.9, 5, -35, 6],
	"Al pie del cerro": [58, 1.9, -52, -26, 14],
	"Castillo a vuelo": [62, 48, -62, -26, -10],
	"Aérea": [14, 34, 44, 18, -42],
	"Cenital": [0, 60, 0, 0, -90],
}
@onready var terreno: Terreno = $Cruce/Terreno
var cam := Camera3D.new()
var rotulo := Label.new()
var avanza := false

func _ready() -> void:
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.fov = 60
	cam.far = 420
	cam.near = 0.1
	add_child(cam)
	var aren: Node3D = load("res://assets/modelos/heroes/centinela.glb").instantiate()
	add_child(aren)
	aren.position = Vector3(1.2, terreno.altura(1.2, 1.4), 1.4)
	aren.rotation.y = 0.5
	var ap: AnimationPlayer = aren.find_children("*", "AnimationPlayer", true, false)[0]
	ap.get_animation(ap.get_animation_list()[0]).loop_mode = Animation.LOOP_LINEAR
	ap.play(ap.get_animation_list()[0])
	_interfaz()
	ver("Cruce")

func ver(n: String) -> void:
	var v: Array = VISTAS[n]
	cam.position = Vector3(v[0], terreno.altura(v[0], v[2]) + v[1], v[2])
	cam.rotation_degrees = Vector3(v[4], v[3], 0)

func _process(d: float) -> void:
	rotulo.text = "%d fps" % Engine.get_frames_per_second()
	if avanza:
		cam.position -= cam.global_basis.z * 5.0 * d
		cam.position.x = clampf(cam.position.x, -62, 62)
		cam.position.z = clampf(cam.position.z, -62, 62)
		cam.position.y = maxf(cam.position.y, terreno.altura(cam.position.x, cam.position.z) + 0.4)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		cam.rotation.y += e.relative.x * 0.004
		cam.rotation.x = clampf(cam.rotation.x + e.relative.y * 0.004, -1.57, 1.0)

func _interfaz() -> void:
	var capa := CanvasLayer.new()
	capa.name = "Interfaz"
	add_child(capa)
	rotulo.position = Vector2(20, 14)
	rotulo.add_theme_font_size_override("font_size", 24)
	rotulo.add_theme_color_override("font_outline_color", Color.BLACK)
	rotulo.add_theme_constant_override("outline_size", 6)
	capa.add_child(rotulo)
	var f := HFlowContainer.new()
	f.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	f.offset_top = -78
	f.offset_left = 16
	f.offset_right = -16
	f.grow_vertical = Control.GROW_DIRECTION_BEGIN
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(f)
	for n in VISTAS:
		_boton(f, n).pressed.connect(ver.bind(n))
	var b := _boton(f, "Avanzar")
	b.button_down.connect(func(): avanza = true)
	b.button_up.connect(func(): avanza = false)

func _boton(f: Control, s: String) -> Button:
	var b := Button.new()
	b.text = s
	b.custom_minimum_size = Vector2(120, 58)
	b.add_theme_font_size_override("font_size", 21)
	f.add_child(b)
	return b
