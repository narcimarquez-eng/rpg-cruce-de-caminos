class_name Aldea
extends Node3D
## Coloca la aldea, la cabaña del leñador y el poste del cruce. Casas: Creador de Pueblos (herramientas/exportar_pueblo.mjs).

const RUTA := "res://assets/modelos/aldea/"
const CAPA_MUNDO := 1         ## frena a todos, también a la cámara
const CAPA_ESTORBO := 4       ## frena a los personajes, pero no acerca la cámara

# modelo, x, z, giro en grados (0 = fachada al sur), cajas de choque propias [x, z, medio ancho, medio fondo, alto]
const CASAS := [
	["taberna", 33, -48.5, 0, [[0, 0, 4.15, 4.95, 9.0]]],
	["casa_entramado", 46.5, -39, -90, []],
	["casa_buhardilla", 20.5, -36, 90, []],
	["casa_en_ele", 22.5, -23.5, 130, []],
	["casa_paja", 45.5, -25, -122, []],
	["casa_piedra", 20, -49, 42, []],
	["cabana", 0, -36.5, -28, [[0, -0.6, 4.2, 3.2, 5.0]]],
]
# Referencia en el horizonte: queda fuera de la zona jugable, sin choque ni sombra propia
const FORTALEZA := ["fortaleza", 100, -140, -20, []]
const PIEZAS := [
	["pozo", 33, -35.5, 20, [[0, 0, 1.0, 1.0, 1.1]]],
	["carro", 27.3, -42.0, 150, [[0, 0, 0.9, 1.4, 1.2]]],
	["abrevadero", 39.2, -31.0, -35, [[0, 0, 1.1, 0.45, 0.8]]],
	["lena", 6.6, -34.0, -28, [[0, 0, 1.2, 0.4, 1.2]]],
	["barril", 37.6, -43.0, 0, [[0, 0, 0.4, 0.4, 0.9]]],
	["barril", 38.4, -42.7, 70, [[0, 0, 0.4, 0.4, 0.9]]],
	["barril", 37.9, -42.2, 200, []],
	["caja", 28.7, -43.4, 12, []],
	["caja", 28.9, -42.9, 80, []],
	["farol", 29.9, -23.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", 38.6, -37.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["farol", -4.6, -30.6, 0, [[0, 0, 0.4, 0.4, 2.0]]],
	["poste", -2.3, -2.6, 0, [[0, 0, 0.15, 0.15, 2.5]]],
]
# Cercas: modelo y recorrido. Se reparten en tramos de unos 4 m que siguen la cuesta.
const CERCAS := [
	["cerca", [[49.5, -19.5], [54, -23], [54.5, -31], [50.5, -32.5]]],
	["cerca", [[13.5, -20], [14.5, -29], [19, -30]]],
	["cerca", [[13.5, -20], [18, -16.5]]],
	["tapia", [[30, -20.5], [27, -18.2]]],
	["tapia", [[37.2, -20.5], [41, -20.8], [44, -19.4]]],
	["cerca", [[7, -5.0], [7, -10.5], [15, -12.5], [23, -14]]],
	["cerca", [[-5.5, -10], [-8.5, -4.5], [-14, -1.5]]],
]
const RUMBOS := [["Aldea", 2.35, 72], ["Camino real", 2.0, 165], ["Las lomas", 1.65, 262], ["Bosque", 1.3, 340]]

@export var terreno: Terreno
var _cajas := {}

func _ready() -> void:
	_cajas = JSON.parse_string(FileAccess.get_file_as_string(RUTA + "indice.json"))
	for c in CASAS:
		var casa := _poner(c, CAPA_MUNDO, 0.0)
		if c[0] == "cabana":
			_tenir(casa, {"madera": Color(0.55, 0.45, 0.36), "piedra": Color(0.6, 0.58, 0.55), "tejado": Color(0.62, 0.58, 0.52)})
	var f := _poner(FORTALEZA, CAPA_MUNDO, 0.0)
	f.position.y = terreno.altura_mundo(FORTALEZA[1], FORTALEZA[2])
	for g: GeometryInstance3D in f.find_children("*", "GeometryInstance3D", true, false):
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for p in PIEZAS:
		var n := _poner(p, CAPA_ESTORBO, 75.0)
		if p[0] == "farol":
			n.scale = Vector3.ONE * 0.85
			_tenir(n, {"muro": Color(0.42, 0.41, 0.40)})
			_luz(n)
		elif p[0] == "poste":
			_rotular(n)
	for c in CERCAS:
		_cerca(c[0], c[1])

func _modelo(nombre: String) -> Node3D:
	var n: Node3D = load(RUTA + nombre + ".glb").instantiate()
	if not nombre in ["cabana", "farol", "barril", "caja"]:     # estos traen sus propios materiales
		GestorMateriales.vestir(n, nombre in ["taberna", "poste"])
	return n

func _poner(d: Array, capa: int, alcance: float) -> Node3D:
	var n := _modelo(d[0])
	add_child(n)
	n.rotation.y = deg_to_rad(d[3])
	n.position = Vector3(d[1], terreno.altura(d[1], d[2]), d[2])
	if alcance > 0.0:
		_alcance(n, alcance)
	var cajas: Array = d[4]
	if _cajas.has(d[0]) and _cajas[d[0]].has("cajas"):
		cajas = _cajas[d[0]]["cajas"].map(func(q): return [q["x"], q["z"], q["hx"], q["hz"], q["h"]])
	if not cajas.is_empty():
		var s := StaticBody3D.new()
		s.collision_layer = capa
		for q in cajas:
			_caja(s, Vector3(q[2] * 2, q[4] + 1.0, q[3] * 2), Vector3(q[0], q[4] / 2 - 0.5, q[1]))
		n.add_child(s)
	return n

func _caja(s: StaticBody3D, t: Vector3, p: Vector3) -> void:
	var f := BoxShape3D.new()
	f.size = t
	var c := CollisionShape3D.new()
	c.shape = f
	c.position = p
	s.add_child(c)

func _alcance(n: Node, m: float) -> void:
	for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		g.visibility_range_end = m
		g.visibility_range_end_margin = 4.0

func _cerca(nombre: String, puntos: Array) -> void:
	for i in puntos.size() - 1:
		var a := Vector2(puntos[i][0], puntos[i][1])
		var b := Vector2(puntos[i + 1][0], puntos[i + 1][1])
		var n := maxi(1, roundi(a.distance_to(b) / 4.0))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			var p3 := Vector3(p.x, terreno.altura(p.x, p.y), p.y)
			var q3 := Vector3(q.x, terreno.altura(q.x, q.y), q.y)
			var o := _modelo(nombre)
			add_child(o)
			# Los postes siguen verticales: solo se inclina el eje largo
			var x := (q3 - p3) / 4.0
			o.transform = Transform3D(Basis(x, Vector3.UP, Vector3(-(q - p).y, 0, (q - p).x).normalized()), (p3 + q3) / 2)
			_alcance(o, 80.0)
			var s := StaticBody3D.new()
			s.collision_layer = CAPA_ESTORBO
			add_child(s)
			s.position = (p3 + q3) / 2
			s.rotation.y = -(q - p).angle()
			_caja(s, Vector3(p.distance_to(q), 2.0, 0.25), Vector3(0, 0.4, 0))

## Algunos modelos traen colores muy claros: se oscurecen por nombre de material. Lo que es luz, brilla.
func _tenir(n: Node3D, tonos: Dictionary) -> void:
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m: BaseMaterial3D = mi.mesh.surface_get_material(i).duplicate()
			for t in tonos:
				if t in m.resource_name:
					m.albedo_color = tonos[t]
			if "luz" in m.resource_name:
				m.albedo_color = Color(0.9, 0.5, 0.2)
				m.emission_enabled = true
				m.emission = Color(1.0, 0.55, 0.2)
				m.emission_energy_multiplier = 1.4
			mi.set_surface_override_material(i, m)

func _luz(n: Node3D) -> void:
	var l := OmniLight3D.new()
	l.position.y = 2.2
	l.light_color = Color(1.0, 0.62, 0.28)
	l.light_energy = 1.6
	l.omni_range = 7.0
	l.omni_attenuation = 1.4
	l.distance_fade_enabled = true
	l.distance_fade_begin = 40.0
	n.add_child(l)

func _rotular(n: Node3D) -> void:
	for r in RUMBOS:
		var a := deg_to_rad(r[2])
		var u := Vector3(sin(a), 0, -cos(a))
		for cara in [1.0, -1.0]:
			var t := Label3D.new()
			t.text = r[0]
			t.font_size = 64
			t.pixel_size = 0.0022
			t.outline_size = 0
			t.modulate = Color(0.10, 0.06, 0.04)
			t.shaded = true
			t.double_sided = false
			var z: Vector3 = Vector3(-u.z, 0, u.x) * float(cara)
			t.basis = Basis(Vector3.UP.cross(z), Vector3.UP, z)
			t.position = u * 0.55 + Vector3(0, r[1] + 0.01, 0) + z * 0.032
			t.visibility_range_end = 30.0
			n.add_child(t)
