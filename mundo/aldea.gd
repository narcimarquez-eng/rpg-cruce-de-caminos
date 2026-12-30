class_name Aldea
extends Node3D
## Coloca las casas, las piezas y las cercas de un mapa. Casas: Creador de Pueblos (herramientas/exportar_pueblo.mjs).

const RUTA := "res://assets/modelos/aldea/"
const PROPIOS := ["taberna", "poste", "faro", "muelle", "barca", "aviso", "arca", "secadero", "porton", "estela", "brasero", "cadena", "libro", "campana", "jaula", "pajarera", "flauta", "raiz", "ermita", "espejo", "lente", "horno", "telas", "botellas", "cristal", "juncos", "nenufar", "arco", "sello", "compuerta", "compuerta_hoja", "quemado_1", "quemado_2", "quemado_3", "torre", "aguja", "losa_ola", "losa_hoja", "losa_muralla", "losa_vidriera", "salto", "olla", "peldanos", "pretil", "muro", "columna", "columna_rota", "silla", "rosa", "portal", "portal_hoja", "prisma", "losa_hora", "isla_1", "isla_2", "peana", "quicio", "relicario", "monton", "puente", "balanza", "balanza_brazo", "balanza_plato", "pesa", "prision", "aro_sello", "pecio", "molino", "molino_aspas", "taller", "taller_hoja", "rueda", "monton_sal", "mesa_mapa", "tienda", "hoguera", "torre_vieja", "barrera", "barrera_palo", "almenara", "lapida_1", "lapida_2", "lapida_3", "espada_1", "espada_2", "espada_3", "espada_4", "espada_5", "antorcha", "cuartel", "corro", "atril", "nido", "cesta", "horca", "jaula_colgada", "polluelo", "urraca", "tocon", "tina", "cobertizo", "pano", "hoja_gigante", "boya", "fanal", "frasco", "cana_vidrio", "remos", "rueda_hora", "puente_losa", "estribo", "farol_alto", "cometa", "hogaza", "sombrero", "campanilla", "huella_losa", "giro_centro", "giro_brazo", "piedra_flota", "petate", "escudo_roto", "rayas", "ventana_umbral", "abrigo", "nudo", "caracola", "nidito", "pincel", "troncos", "tronco", "totem", "garita", "carreta", "almiar", "espantapajaros", "cancela"]      ## sus UV van en metros
const CAPA_MUNDO := 1         ## frena a todos, también a la cámara
const CAPA_ESTORBO := 4       ## frena a los personajes, pero no acerca la cámara

@export var plano: GDScript           ## qué casas, piezas y cercas lleva (PlanoCruce, PlanoCalallave…)
@export var terreno: Terreno
var _cajas := {}
var _p := {}
var _sombras := {}             ## modelo → su silueta en una sola malla

func _ready() -> void:
	_p = plano.get_script_constant_map()
	_cajas = JSON.parse_string(FileAccess.get_file_as_string(RUTA + "indice.json"))
	for c in _p["CASAS"]:
		var casa := _poner(c, CAPA_MUNDO, 0.0)
		if c[0] == "cabana":
			_tenir(casa, {"madera": Color(0.55, 0.45, 0.36), "piedra": Color(0.6, 0.58, 0.55), "tejado": Color(0.62, 0.58, 0.52)})
	for l in _p.get("LEJOS", []):
		var f := _poner(l, CAPA_MUNDO, 0.0)
		f.position.y = terreno.altura_mundo(l[1], l[2])
		if f.has_node("Sombra"):
			f.get_node("Sombra").free()
		for g: GeometryInstance3D in f.find_children("*", "GeometryInstance3D", true, false):
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fuegos: Array[Vector3] = []
	for p in _p["PIEZAS"]:
		var n := _poner(p, CAPA_ESTORBO, 75.0)
		if p[0] == "farol":
			n.scale = Vector3.ONE * 0.85
			_tenir(n, {"muro": Color(0.42, 0.41, 0.40)})
			_luz(n)
		elif p[0] in ["brasero", "horno", "olla"]:
			_luz(n)
			if p[0] == "brasero":
				fuegos.append(n.position + Vector3(0, 1.02, 0))
		elif p[0] == "poste":
			_rotular(n, p[5] if p.size() > 5 else _p["RUMBOS"])
	for c in _p["CERCAS"]:
		_cerca(c[0], c[1])
	if not fuegos.is_empty():
		add_child(llamas(fuegos))

## Tres lenguas de fuego por brasero, todas en un solo dibujo.
static func llamas(sitios: Array, tamano := 1.0) -> MultiMeshInstance3D:
	var m := ShaderMaterial.new()
	m.shader = load("res://materiales/llama.gdshader")
	m.set_shader_parameter("ruido", load("res://assets/terreno/ruido.png"))
	m.set_shader_parameter("anda", 1.0)
	var q := QuadMesh.new()
	q.center_offset = Vector3(0, 0.5, 0)
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = sitios.size() * 3
	for i in mm.instance_count:
		var k: float = [1.0, 0.72, 0.6][i % 3]
		var a := i * 2.4
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(0.62 * k, 0.95 * k, 1.0) * tamano), sitios[i / 3] + Vector3(cos(a), 0, sin(a)) * (0.0 if i % 3 == 0 else 0.15 * tamano)))
		mm.set_instance_custom_data(i, Color(fposmod(i * 0.618, 1.0), 1.0, 0, 0))
	var o := MultiMeshInstance3D.new()
	o.multimesh = mm
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o

func _modelo(nombre: String) -> Node3D:
	var n: Node3D = load(RUTA + nombre + ".glb").instantiate()
	if not nombre in ["cabana", "farol", "barril", "caja"]:     # estos traen sus propios materiales
		GestorMateriales.vestir(n, nombre in PROPIOS, _p.get("CAMBIOS", {}))
	return n

func _poner(d: Array, capa: int, alcance: float) -> Node3D:
	var n := _modelo(d[0])
	add_child(n)
	n.rotation.y = deg_to_rad(d[3])
	n.position = Vector3(d[1], terreno.altura(d[1], d[2]), d[2])
	_unir_sombra(n, d[0])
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

## Una casa son veinte trozos con su material, y cada uno se dibujaba otra vez para la sombra. Aquí la sombra
## la da una sola malla con todos juntos. Las macetas y cristales de una casa no
## hacen sombra; lo que es todo hojas sigue dando la suya.
func _unir_sombra(n: Node3D, nombre: String) -> void:
	var dan: Array[MeshInstance3D] = []
	var trozos := 0
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON or mi.mesh == null:
			continue
		if range(mi.mesh.get_surface_count()).any(_maciza.bind(mi)):
			dan.append(mi)
			trozos += mi.mesh.get_surface_count()
	if trozos < 3:
		return
	if not nombre in _sombras:
		var puntos := PackedVector3Array()
		var orden := PackedInt32Array()
		var tono := StandardMaterial3D.new()
		for mi in dan:
			var t := n.global_transform.affine_inverse() * mi.global_transform
			for i in mi.mesh.get_surface_count():
				if not _maciza(i, mi):
					continue
				var a := mi.mesh.surface_get_arrays(i)
				var desde := puntos.size()
				puntos.append_array(t * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array))
				if a[Mesh.ARRAY_INDEX] == null:
					for k in puntos.size() - desde:
						orden.append(desde + k)
				else:
					for k: int in a[Mesh.ARRAY_INDEX]:
						orden.append(desde + k)
				if (mi.get_active_material(i) as BaseMaterial3D).cull_mode == BaseMaterial3D.CULL_DISABLED:
					tono.cull_mode = BaseMaterial3D.CULL_DISABLED
		var todo := []
		todo.resize(Mesh.ARRAY_MAX)
		todo[Mesh.ARRAY_VERTEX] = puntos
		todo[Mesh.ARRAY_INDEX] = orden
		var junta := ArrayMesh.new()
		junta.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, todo)
		junta.surface_set_material(0, tono)
		_sombras[nombre] = junta
	for mi in dan:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := MeshInstance3D.new()
	s.name = "Sombra"
	s.mesh = _sombras[nombre]
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	n.add_child(s)

func _maciza(i: int, mi: MeshInstance3D) -> bool:
	var m := mi.get_active_material(i) as BaseMaterial3D
	return m != null and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED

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

func _rotular(n: Node3D, rumbos: Array) -> void:
	for r in rumbos:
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
