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
	m.set_shader_parameter("mustio", suelo.mustio)
	m.set_shader_parameter("rodadas", 1.0 if suelo.rodadas else 0.0)
	m.set_shader_parameter("celda", celda)
	m.set_shader_parameter("hueco", hueco)
	m.set_shader_parameter("salina", suelo.salina)
	if suelo.lado > 128.0:
		m.set_shader_parameter("fin", Vector2(117.0, 127.0))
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
	"mMuro": ["piedra", 1.0, Color(0.47, 0.46, 0.46)], "ruina": ["piedra", 1.0, Color(0.60, 0.59, 0.55)], "ruina_talla": ["piedra", 1.0, Color(0.74, 0.70, 0.62)], "talla": ["revoco", 0.9, Color(0.56, 0.54, 0.49)], "mTrim": ["piedra", 1.0, Color(0.60, 0.57, 0.53)],
	"mTeja": ["pizarra", 0.75, Color(0.50, 0.46, 0.46)], "mMadera": ["madera", 1.0, Color(0.70, 0.55, 0.42)],
	"cal": ["revoco", 1.0, Color(0.93, 0.90, 0.84)], "teja": ["teja", 0.6, Color(0.95, 0.80, 0.70)],
	"casco": ["madera", 2.0, Color(1.7, 1.55, 1.35)], "pintura": ["madera", 2.0, Color(0.45, 0.85, 1.1)],
	"paja": ["paja", 0.9, Color(0.86, 0.74, 0.56)], "corteza": ["corteza", 2.0, Color(0.74, 0.64, 0.50)],
	"carbon": ["corteza", 2.0, Color(0.36, 0.30, 0.27)], "sillar": ["revoco", 1.1, Color(0.50, 0.48, 0.45)], "pena": ["roca", 0.8, Color(0.78, 0.80, 0.80)],
	"sillar_viejo": ["revoco", 1.1, Color(0.36, 0.34, 0.37)], "pena_umbral": ["roca", 0.5, Color(0.62, 0.50, 0.74)],
	"coloso_claro": ["roca", 0.9, Color(0.95, 0.90, 0.80)], "coloso": ["roca", 0.9, Color(0.60, 0.58, 0.62)],
	"sal": ["revoco", 1.0, Color(1.02, 1.0, 0.98)],
	"cTeja2": ["paja", 0.9, Color(1.0, 0.92, 0.78)],
}
const VIDRIOS := {"vid_ambar": Color(1.0, 0.62, 0.16), "vid_verde": Color(0.25, 0.85, 0.36), "vid_azul": Color(0.20, 0.48, 1.0)}
const TINTES := {"roja": Color(0.60, 0.07, 0.06), "rojo": Color(0.70, 0.06, 0.05), "ambar": Color(0.85, 0.46, 0.07), "verde": Color(0.10, 0.42, 0.16), "azul": Color(0.06, 0.18, 0.62), "violeta": Color(0.34, 0.12, 0.55)}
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
		o.uv1_triplanar = nombre.begins_with("pena")
		o.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		return o
	var m := StandardMaterial3D.new()
	if nombre == "cristal" or nombre.begins_with("vaso_"):
		return vidrio(TINTES.get(nombre.trim_prefix("vaso_"), Color(1.0, 0.62, 0.16)))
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
		"tela_roja":
			m.albedo_color = Color(0.52, 0.06, 0.05)
		"tela_azul":
			m.albedo_color = Color(0.07, 0.20, 0.62)
		"acero":
			m.albedo_color = Color(0.66, 0.69, 0.74)
			m.metallic = 0.85
			m.roughness = 0.32
		"cuero":
			m.albedo_color = Color(0.20, 0.12, 0.07)
		"mimbre":
			m.albedo_color = Color(0.52, 0.36, 0.19)
		"corteza_pan":
			m.albedo_color = Color(0.62, 0.34, 0.12)
		"carne_caracola":
			m.albedo_color = Color(0.95, 0.52, 0.46)
			m.roughness = 0.35
		"miga":
			m.albedo_color = Color(0.90, 0.76, 0.50)
		"oro_viejo":
			m.albedo_color = Color(0.80, 0.56, 0.10)
		"tinte":
			m.albedo_color = Color(0.55, 0.53, 0.50)
			m.roughness = 0.35
		"hoja_agua":
			m.albedo_color = Color(0.17, 0.40, 0.13)
			m.roughness = 0.42
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"nervio":
			m.albedo_color = Color(0.42, 0.55, 0.24)
		"vidrio_boya":
			m.albedo_color = Color(0.30, 0.33, 0.34)
			m.roughness = 0.12
			m.metallic = 0.2
		"pluma_negra":
			m.albedo_color = Color(0.045, 0.045, 0.06)
			m.roughness = 0.45
		"pluma_blanca":
			m.albedo_color = Color(0.86, 0.85, 0.82)
		"pluma_azul":
			m.albedo_color = Color(0.05, 0.22, 0.52)
			m.roughness = 0.4
		"pluma_pollo":
			m.albedo_color = Color(0.95, 0.70, 0.22)
		"pico":
			m.albedo_color = Color(0.90, 0.42, 0.08)
			m.roughness = 0.5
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
			m.emission = Color(1.0, 0.17, 0.02)
			m.emission_energy_multiplier = 0.9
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
		"cristal_umbra":
			var u := ShaderMaterial.new()
			u.shader = load("res://materiales/prisma.gdshader")
			return u
		"espejo":
			m.vertex_color_use_as_albedo = false
			m.albedo_color = Color(0.86, 0.90, 0.95)
			m.roughness = 0.06
			m.metallic = 1.0
		"lente":
			m.vertex_color_use_as_albedo = false
			m.albedo_color = Color(0.9, 0.8, 0.55)
			m.roughness = 0.08
			m.emission_enabled = true
			m.emission = Color(1.0, 0.84, 0.5)
			m.emission_energy_multiplier = 0.45
		"vid_rosa", "vid_ambar", "vid_verde", "vid_azul":       # vidrios emplomados: los enciende Lago
			m.vertex_color_use_as_albedo = false
			m.albedo_texture = load(_MAPAS + "vidriera.png")
			m.albedo_color = VIDRIOS.get(nombre, Color.WHITE) * 0.30
			m.emission_enabled = true
			m.emission_texture = m.albedo_texture
			m.emission = VIDRIOS.get(nombre, Color.WHITE)
			m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			m.emission_energy_multiplier = 0.06
			m.roughness = 0.12
		"tela":
			var t := ShaderMaterial.new()
			t.shader = load("res://materiales/tela.gdshader")
			t.set_shader_parameter("tinte", load(_MAPAS + "telas.png"))
			t.set_shader_parameter("tejido", load(_MAPAS + "lino_diff.jpg"))
			t.set_shader_parameter("relieve", load(_MAPAS + "lino_nor.jpg"))
			return t
		"runa":                                                  # la enciende quien la usa, con una copia suya
			m.vertex_color_use_as_albedo = false
			m.albedo_color = Color(0.16, 0.12, 0.20)
			m.emission_enabled = true
			m.emission = Color(0.66, 0.34, 1.0)
			m.emission_energy_multiplier = 0.25
		"corazon":                                               # lo que late dentro del Coloso
			m.vertex_color_use_as_albedo = false
			m.albedo_color = Color(0.55, 0.30, 0.10)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.62, 0.22)
			m.emission_energy_multiplier = 1.6
		"luz_torre":
			m.vertex_color_use_as_albedo = false
			m.albedo_color = Color(0.40, 0.40, 0.44)
			m.roughness = 0.15
			m.emission_enabled = true
			m.emission = Color(1.0, 0.82, 0.50)
			m.emission_energy_multiplier = 0.0
		"cascada":
			var c := ShaderMaterial.new()
			c.shader = load("res://materiales/cascada.gdshader")
			c.set_shader_parameter("agua", load(_MAPAS + "agua.png"))
			return c
		"sopa":
			m.albedo_color = Color(0.45, 0.22, 0.06)
			m.roughness = 0.2
		"polen":
			m.albedo_color = Color(0.95, 0.62, 0.08)
		"plomo":
			m.albedo_color = Color(0.20, 0.21, 0.23)
			m.roughness = 0.55
			m.metallic = 0.7
		"soga":
			m.albedo_color = Color(0.36, 0.27, 0.16)
			m.normal_enabled = true
			m.normal_texture = load(_MAPAS + "lino_nor.jpg")
			m.uv1_scale = Vector3(6, 6, 1)
		"vela", "lona":
			m.albedo_texture = load(_MAPAS + "lino_diff.jpg")
			m.albedo_color = Color(1.25, 1.2, 1.1) if nombre == "vela" else Color(0.62, 0.44, 0.30)
			m.normal_enabled = true
			m.normal_texture = load(_MAPAS + "lino_nor.jpg")
			m.uv1_scale = Vector3(2, 2, 1)
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"oro":
			m.albedo_color = Color(0.86, 0.62, 0.24)
			m.roughness = 0.3
			m.metallic = 0.6
		"runa_roja":
			m.albedo_color = Color(0.55, 0.06, 0.04)
		"corcho":
			m.albedo_color = Color(0.42, 0.28, 0.16)
		"junco", "espadana":
			var j := ShaderMaterial.new()
			j.shader = load("res://materiales/junco.gdshader")
			j.set_shader_parameter("tono", Color(0.40, 0.46, 0.17) if nombre == "junco" else Color(0.24, 0.13, 0.06))
			return j
		"nenufar":
			m.albedo_color = Color(0.13, 0.27, 0.08)
			m.roughness = 0.35
		"petalo":
			m.albedo_color = Color(0.85, 0.55, 0.68)
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"hierro", "mHierro":
			m.albedo_color = Color(0.05, 0.05, 0.055)
			m.roughness = 0.5
			m.metallic = 0.6
	return m

static func vidrio(tono: Color) -> ShaderMaterial:
	var v := ShaderMaterial.new()
	v.shader = load("res://materiales/vidrio.gdshader")
	v.set_shader_parameter("ruido", load(RUTA + "ruido.png"))
	v.set_shader_parameter("tono", tono)
	return v

## Cambia los materiales de un modelo importado por los compartidos.
## `cambios`: superficies que en este pueblo son otras (las tejas, por ejemplo).
static func vestir(nodo: Node, metros := false, cambios := {}) -> void:
	for mi: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var n := mi.mesh.surface_get_material(i).resource_name
			mi.set_surface_override_material(i, superficie(cambios.get(n, n), metros))
