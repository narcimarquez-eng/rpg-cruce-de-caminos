class_name GestorMateriales
## Único punto donde se crean materiales compartidos.

const RUTA := "res://assets/terreno/"
static var _sombreador: Shader

static func terreno(suelo: Terreno, alturas: Texture2D, celda: float, hueco: float) -> ShaderMaterial:
	if _sombreador == null:
		_sombreador = load("res://materiales/terreno.gdshader")
	var m := ShaderMaterial.new()
	m.shader = _sombreador
	m.set_shader_parameter("color_altura", load(RUTA + "color_altura.png"))
	m.set_shader_parameter("nra", load(RUTA + "nra.png"))
	m.set_shader_parameter("control", load(suelo.carpeta + "/control.png"))
	m.set_shader_parameter("ruido", load(RUTA + "ruido.png"))
	m.set_shader_parameter("alturas", alturas)
	m.set_shader_parameter("arena", 1.0 if suelo.arena else 0.0)
	m.set_shader_parameter("celda", celda)
	m.set_shader_parameter("hueco", hueco)
	return m

# --- Edificios -------------------------------------------------------------
# El nombre del material en el GLB decide la superficie. Escala = repeticiones por unidad de UV.
# Creador de Pueblos: 1 UV son unos 2 m. Modelos propios (metros = true): 1 UV es 1 m.
const _SUPERFICIES := {
	"piedra": ["piedra", 1.0, Color(0.80, 0.79, 0.80)], "cPiedra": ["piedra", 1.0, Color(0.92, 0.91, 0.92)],
	"trim": ["piedra", 1.0, Color(0.95, 0.93, 0.90)],
	"cMuro": ["revoco", 1.0, Color(0.80, 0.82, 0.88)], "revoco": ["revoco", 1.0, Color(0.80, 0.74, 0.63)],
	"cMadera": ["madera", 2.0, Color(2.3, 2.2, 2.1)], "madera": ["madera", 2.0, Color(0.62, 0.46, 0.34)],
	"cTeja0": ["pizarra", 0.75, Color(0.80, 0.70, 0.66)], "cTeja1": ["pizarra", 0.75, Color(0.66, 0.70, 0.78)],
	"pizarra": ["pizarra", 0.75, Color(0.66, 0.70, 0.78)], "tejado": ["pizarra", 0.75, Color(0.8, 0.75, 0.72)],
	"mMuro": ["piedra", 1.0, Color(0.47, 0.46, 0.46)], "mTrim": ["piedra", 1.0, Color(0.60, 0.57, 0.53)],
	"mTeja": ["pizarra", 0.75, Color(0.50, 0.46, 0.46)], "mMadera": ["madera", 1.0, Color(0.70, 0.55, 0.42)],
	"cal": ["revoco", 1.0, Color(0.93, 0.90, 0.84)], "teja": ["teja", 0.6, Color(0.95, 0.80, 0.70)],
	"casco": ["madera", 2.0, Color(1.7, 1.55, 1.35)], "pintura": ["madera", 2.0, Color(0.45, 0.85, 1.1)],
	"paja": ["paja", 0.9, Color(0.86, 0.74, 0.56)], "corteza": ["corteza", 2.0, Color(0.74, 0.64, 0.50)],
	"cTeja2": ["paja", 0.9, Color(1.0, 0.92, 0.78)],
}
const _MAPAS := "res://assets/materiales/"
static var _hechos := {}

static func superficie(nombre: String, metros := false) -> Material:
	var clave := nombre + str(metros)
	if not _hechos.has(clave):
		_hechos[clave] = _crear(nombre, metros)
	return _hechos[clave]

static func _crear(nombre: String, metros: bool) -> Material:
	if _SUPERFICIES.has(nombre):
		var s: Array = _SUPERFICIES[nombre]
		var o := ORMMaterial3D.new()
		o.albedo_texture = load(_MAPAS + s[0] + "_diff.jpg")
		o.normal_enabled = true
		o.normal_texture = load(_MAPAS + s[0] + "_nor.jpg")
		o.orm_texture = load(_MAPAS + s[0] + "_arm.jpg")
		o.albedo_color = s[2]
		o.vertex_color_use_as_albedo = true
		o.uv1_scale = Vector3.ONE * s[1] * (0.5 if metros else 1.0)
		o.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		return o
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.85
	match nombre:
		"cCristal", "ventana":
			m.vertex_color_use_as_albedo = false
			m.albedo_texture = load(_MAPAS + "ventanas.png")
			m.emission_enabled = true
			m.emission_texture = load(_MAPAS + "ventanas_luz.png")
			m.emission_energy_multiplier = 0.9
			m.roughness = 0.4
			if nombre == "ventana":
				m.uv1_scale = Vector3(0.25, 0.5, 1)
				m.uv1_offset = Vector3(0, 0.5, 0)
		"cHoja":
			m.albedo_texture = load(_MAPAS + "enredadera.png")
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.4
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"agua":
			m.vertex_color_use_as_albedo = false
			m.albedo_color = Color(0.03, 0.05, 0.05)
			m.roughness = 0.06
		"mOscuro":
			m.albedo_color = Color(0.03, 0.03, 0.035)
		"brillo":
			m.albedo_color = Color(0.9, 0.55, 0.25)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.6, 0.25)
			m.emission_energy_multiplier = 1.2
		"papel":
			m.albedo_color = Color(0.86, 0.80, 0.66)
		"red":
			m.albedo_texture = load(_MAPAS + "red.png")
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.35
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"brasa":
			m.vertex_color_use_as_albedo = false
			m.albedo_color = Color(0.25, 0.06, 0.02)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.34, 0.08)
			m.emission_energy_multiplier = 2.2
		"luz_faro":
			m.vertex_color_use_as_albedo = false
			m.albedo_color = Color(0.55, 0.60, 0.60)
			m.roughness = 0.12
			m.emission_enabled = true
			m.emission = Color(1.0, 0.86, 0.55)
			m.emission_energy_multiplier = 0.0
		"bronce":
			m.albedo_color = Color(0.42, 0.29, 0.14)
			m.roughness = 0.38
			m.metallic = 0.75
		"hierro", "mHierro":
			m.albedo_color = Color(0.05, 0.05, 0.055)
			m.roughness = 0.5
			m.metallic = 0.6
	return m

## Cambia los materiales de un modelo importado por los compartidos.
## `cambios`: superficies que en este pueblo son otras (las tejas, por ejemplo).
static func vestir(nodo: Node, metros := false, cambios := {}) -> void:
	for mi: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var n := mi.mesh.surface_get_material(i).resource_name
			mi.set_surface_override_material(i, superficie(cambios.get(n, n), metros))
