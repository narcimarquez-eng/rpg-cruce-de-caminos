class_name GestorMateriales
## Único punto donde se crean materiales compartidos.

const RUTA := "res://assets/terreno/"
static var _sombreador: Shader

static func terreno(alturas: Texture2D, celda: float, hueco: float) -> ShaderMaterial:
	if _sombreador == null:
		_sombreador = load("res://materiales/terreno.gdshader")
	var m := ShaderMaterial.new()
	m.shader = _sombreador
	m.set_shader_parameter("color_altura", load(RUTA + "color_altura.png"))
	m.set_shader_parameter("nra", load(RUTA + "nra.png"))
	m.set_shader_parameter("control", load(RUTA + "control.png"))
	m.set_shader_parameter("ruido", load(RUTA + "ruido.png"))
	m.set_shader_parameter("alturas", alturas)
	m.set_shader_parameter("celda", celda)
	m.set_shader_parameter("hueco", hueco)
	return m
