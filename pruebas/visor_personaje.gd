extends Node3D
## Prueba de personaje: arrastra para girar, toca los botones para cambiar de animación.

const MODELO := "res://assets/modelos/jugador/aren_centinela.glb"
const CLIPS := {
	"idle": "Quieto", "walk": "Andar", "run": "Correr", "normal_slash": "Tajo",
	"normal_combo": "Combo", "normal_heavy": "Golpe fuerte", "dodge": "Esquivar",
	"jump": "Saltar", "hit": "Herido", "death": "Caer",
}
const EN_BUCLE := ["idle", "walk", "run"]

var anim: AnimationPlayer
var pivote := Node3D.new()
var camara := Camera3D.new()

func _ready() -> void:
	_entorno()
	var m: Node3D = load(MODELO).instantiate()
	add_child(m)
	anim = m.find_children("*", "AnimationPlayer", true, false)[0]
	for c in EN_BUCLE:
		anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
	anim.animation_finished.connect(func(c): if c != "death": poner("idle"))
	print("CLIPS ", anim.get_animation_list().size())
	_botones()
	poner("idle")

func poner(clip: String) -> void:
	anim.stop()
	anim.play(clip)

func _entorno() -> void:
	pivote.position.y = 0.72
	add_child(pivote)
	pivote.rotation = Vector3(-0.08, 0.45, 0)
	camara.position.z = 3.7
	camara.fov = 42
	pivote.add_child(camara)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-38, 55, 0)
	sol.light_color = Color(1, 0.93, 0.82)
	sol.light_energy = 1.1
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 12
	add_child(sol)
	var cielo := ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color(0.30, 0.42, 0.58)
	cielo.sky_horizon_color = Color(0.78, 0.74, 0.68)
	cielo.ground_bottom_color = Color(0.16, 0.14, 0.12)
	cielo.ground_horizon_color = Color(0.6, 0.56, 0.5)
	var e := Environment.new()
	e.sky = Sky.new()
	e.sky.sky_material = cielo
	e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 1.5
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	var w := WorldEnvironment.new()
	w.environment = e
	add_child(w)
	var disco := CylinderMesh.new()
	disco.top_radius = 1.6
	disco.bottom_radius = 1.7
	disco.height = 0.1
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.30, 0.27)
	mat.roughness = 0.9
	disco.material = mat
	var s := MeshInstance3D.new()
	s.mesh = disco
	s.position.y = -0.05
	add_child(s)

func _botones() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	var f := HFlowContainer.new()
	f.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	f.offset_top = -160
	f.offset_bottom = -16
	f.offset_left = 16
	f.offset_right = -16
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(f)
	for c in CLIPS:
		var b := Button.new()
		b.text = CLIPS[c]
		b.custom_minimum_size = Vector2(130, 58)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(poner.bind(c))
		f.add_child(b)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		pivote.rotation.y -= e.relative.x * 0.008
		pivote.rotation.x = clampf(pivote.rotation.x - e.relative.y * 0.005, -0.9, 0.3)
	elif e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		camara.position.z = clampf(camara.position.z * (0.9 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1), 1.2, 6.0)
