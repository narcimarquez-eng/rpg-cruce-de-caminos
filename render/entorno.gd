class_name Entorno
extends Node3D
## Cielo HDRI, luz ambiental, sol, niebla y tono. El sol se alinea con el del HDRI.

const HDRI := "res://assets/hdri/kloppenheim_06_puresky.hdr"
@export var sol_u := 0.613              ## posición horizontal del sol en el HDRI (0-1)
@export var sol_elevacion := 24.0     ## algo más alto que en la foto: sombras largas pero legibles

@export var giro := 0.0                ## grados que se gira el cielo entero, sol incluido
@export var cielo := 0.72              ## brillo del cielo
@export var sol_energia := 1.75
@export var sol_color := Color(1.0, 0.80, 0.58)
@export var niebla := Color(0.60, 0.63, 0.70)
@export var niebla_densidad := 0.0046
@export var umbral := false            ## el cielo de dentro de la grieta, teñido sobre el mismo HDRI
@export var alba := 0.0                ## dentro de la grieta: cuánto ha amanecido
var ambiente: Environment
var cielo_dentro: ShaderMaterial
var sol: DirectionalLight3D
@export var sombra := 1.0              ## cuánta luz del cielo llega a lo que está en sombra

func _ready() -> void:
	var p := PanoramaSkyMaterial.new()
	p.panorama = load(HDRI)
	p.energy_multiplier = cielo
	var e := Environment.new()
	ambiente = e
	e.sky = Sky.new()
	e.sky.sky_material = p
	if umbral:
		var u := ShaderMaterial.new()
		u.shader = load("res://materiales/cielo_umbral.gdshader")
		u.set_shader_parameter("hdri", p.panorama)
		u.set_shader_parameter("ruido", load("res://assets/terreno/ruido.png"))
		u.set_shader_parameter("energia", cielo)
		u.set_shader_parameter("alba", alba)
		cielo_dentro = u
		e.sky.sky_material = u
	e.sky.radiance_size = Sky.RADIANCE_SIZE_256
	e.sky_rotation.y = 0.0 if umbral else deg_to_rad(giro)
	e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.ambient_light_energy = 1.55 * sombra
	if umbral:                       # su cielo casi no alumbra: la mitad la pone un tono fijo
		e.ambient_light_color = Color(0.40, 0.35, 0.50)
		e.ambient_light_sky_contribution = 0.5
		e.ambient_light_energy = 1.7
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	# Con ajustes activos, Godot aplica el tono siempre al final. Sin ellos lo hace en cada material
	# mientras la resolución es 1.0, y al bajarla (Calidad) cambiaría la luz y recompilaría todo.
	e.adjustment_enabled = true
	e.adjustment_brightness = 1.13
	e.adjustment_contrast = 1.02
	e.adjustment_saturation = 0.84
	e.tonemap_exposure = 0.72
	e.tonemap_white = 6.0
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	e.fog_density = niebla_densidad
	e.fog_light_color = niebla
	e.fog_sun_scatter = 0.12
	e.fog_aerial_perspective = 0.35
	e.fog_sky_affect = 0.15
	var w := WorldEnvironment.new()
	w.environment = e
	add_child(w)

	var a := sol_u * TAU
	var el := deg_to_rad(sol_elevacion)
	var hacia_sol := Vector3(sin(a) * cos(el), sin(el), -cos(a) * cos(el)).rotated(Vector3.UP, deg_to_rad(giro))
	sol = DirectionalLight3D.new()
	add_child(sol)
	sol.look_at_from_position(hacia_sol, Vector3.ZERO)
	sol.light_color = sol_color
	sol.light_energy = sol_energia
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sol.directional_shadow_max_distance = 60
	sol.directional_shadow_blend_splits = true
	sol.directional_shadow_split_1 = 0.22       # dos tramos: la mitad de coste en el bosque
	sol.shadow_bias = 0.04
	sol.shadow_normal_bias = 1.2
	sol.shadow_blur = 1.3
	sol.shadow_opacity = 0.84            # la copa real deja pasar algo de luz
