class_name ValleQuieto
extends Node3D
## Lo que está parado en el valle y lo que lo pone en marcha: la cascada y su agua, el bosque en llamas y la torre del reloj.

const HORA := 4.62                     ## la que marca el reloj parado
const QUEMA := 1.15                    ## a esta distancia de una llama, duele

@export var terreno: Terreno
var jugador: Jugador                   ## a quien queman las llamas; lo pone el capítulo
var corre := false                     ## el agua ya se mueve
var arde := true
var _agua: Array[ShaderMaterial] = []
var _lamina: ShaderMaterial
var _placa: CollisionShape3D
var _canto: MeshInstance3D
var _gotas: MultiMeshInstance3D
var _bruma: CPUParticles3D
var _vapor: CPUParticles3D
var _hojas: Array[Node3D] = []         ## las de las compuertas
var _runas := []                       ## por Sello
var _llama := ShaderMaterial.new()
var _llamas: MultiMesh
var _fuegos: Array = []                ## [sitio, azar, tamaño, cuándo se apaga]
var _apaga := -1.0
var _agujas: Array[Node3D] = []
var _hora := HORA
var _linterna := OmniLight3D.new()
var _grieta: MeshInstance3D
var _golpe := 0.0

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Terreno.mar = -INF                 # de momento no hay agua que cubra: la poza aguanta y el cauce está seco
	_poner_agua()
	_cascada()
	for i in PlanoValle.SELLOS.size():
		var d: Array = PlanoValle.SELLOS[i]
		var n := _pieza("sello", d[0])
		n.rotation.y = d[1]
		_runas.append(Arco.runas(n))
		_poste(n.position, 1.2, 3.2)
	_compuertas()
	_bosque()
	_torre()

func _pieza(nombre: String, donde: Vector2, baja := 0.0) -> Node3D:
	var n: Node3D = load(Aldea.RUTA + nombre + ".glb").instantiate()
	GestorMateriales.vestir(n, true)
	n.position = Vector3(donde.x, terreno.altura(donde.x, donde.y) - baja, donde.y)
	add_child(n)
	return n

func _poste(donde: Vector3, radio: float, alto: float, capa := Aldea.CAPA_ESTORBO) -> CollisionShape3D:
	var c := CollisionShape3D.new()
	c.shape = CylinderShape3D.new()
	c.shape.radius = radio
	c.shape.height = alto
	var s := StaticBody3D.new()
	s.collision_layer = capa
	s.position = donde + Vector3.UP * alto / 2.0
	s.add_child(c)
	add_child(s)
	return c

func _malla(m: Mesh, mat: Material, donde := Vector3.ZERO) -> MeshInstance3D:
	var o := MeshInstance3D.new()
	o.mesh = m
	o.material_override = mat
	o.position = donde
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
	return o

# --- El agua ---

func _poner_agua() -> void:
	for lejano in [false, true]:
		var m := ShaderMaterial.new()
		m.shader = load("res://materiales/mar.gdshader")
		m.set_shader_parameter("agua", load("res://assets/materiales/agua.png"))
		m.set_shader_parameter("alturas", terreno.alturas)
		m.set_shader_parameter("alturas_lejos", terreno.alturas_lejos)
		m.set_shader_parameter("lejano", 1.0 if lejano else 0.0)
		m.set_shader_parameter("calma", 1.0)
		m.set_shader_parameter("cerca", Vector4(-64, -64, 64, 64))
		m.set_shader_parameter("quieta", 1.0)
		m.set_shader_parameter("frente", -17.6)
		m.set_shader_parameter("salto", Vector3(PlanoValle.SALTO.x, PlanoValle.SALTO.y, 0.0))
		for i in 3:
			var c: Array = PlanoValle.COMPUERTAS[i]
			m.set_shader_parameter("compuerta_%d" % i, Vector4(c[0], c[1], c[2], 0.0))
		var p := PlaneMesh.new()
		p.size = Vector2(80, 60) if lejano else Vector2(122, 52)
		p.subdivide_width = 7 if lejano else 60
		p.subdivide_depth = 5 if lejano else 25
		_malla(p, m, Vector3(104, 0, 0) if lejano else Vector3(3, 0, -4))
		_agua.append(m)
	var p := Vector3(PlanoValle.POZA.x, -1.0, PlanoValle.POZA.y)
	_placa = _poste(p, PlanoValle.RADIO, 1.0, Aldea.CAPA_MUNDO)
	var q := QuadMesh.new()              # el corte del agua donde empieza el cauce
	q.size = Vector2(9.0, 1.0)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.16, 0.42, 0.46, 0.82)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.05
	m.emission_enabled = true
	m.emission = Color(0.03, 0.10, 0.12)
	_canto = _malla(q, m, Vector3(-17.6, -0.5, -2.0))
	_canto.rotation.y = PI / 2

func _parametro(nombre: String, v: Variant) -> void:
	for m in _agua:
		m.set_shader_parameter(nombre, v)

## La onda del cuerno: dentro de ella el agua vive un rato.
func onda(centro: Vector2, segundos: float) -> void:
	var t := create_tween()
	t.tween_method(func(r: float): _parametro("onda", Vector4(centro.x, centro.y, r, 1.0)), 0.0, 19.0, segundos * 0.55)
	t.tween_interval(segundos * 0.25)
	t.tween_method(func(f: float): _parametro("onda", Vector4(centro.x, centro.y, 19.0, f)), 1.0, 0.0, segundos * 0.2)

func _cascada() -> void:
	var n := _pieza("salto", PlanoValle.SALTO)
	n.position.y = 0.0
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i).resource_name == "cascada":
				_lamina = mi.get_surface_override_material(i)
	_lamina.set_shader_parameter("anda", 0.0)
	for x in [-4.6, 4.9]:
		_poste(n.position + Vector3(x, -1, -0.6), 1.7, 4.0)
	# Gotas que se quedaron a medio caer
	var e := SphereMesh.new()
	e.radius = 0.5
	e.height = 1.0
	e.radial_segments = 8
	e.rings = 4
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.72, 0.90, 0.96, 0.75)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.03
	m.emission_enabled = true
	m.emission = Color(0.10, 0.16, 0.18)
	e.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = e
	mm.instance_count = 230
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for i in mm.instance_count:
		var cerca := i < 160
		var a := r.randf_range(0.15, PI - 0.15)
		var l := r.randf_range(1.0, 6.5) if cerca else r.randf_range(6.0, 16.0)
		var k := r.randf_range(0.03, 0.10) * (1.0 if cerca else 0.7)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(k, k * r.randf_range(1.0, 1.9), k)), Vector3(cos(a) * l, r.randf_range(0.15, 5.5 if cerca else 2.6) * r.randf(), sin(a) * l)))
	_gotas = MultiMeshInstance3D.new()
	_gotas.multimesh = mm
	_gotas.position = n.position
	_gotas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_gotas)
	_bruma = _nube(26, 2.6, 1.6, Vector3(3.2, 0.3, 1.2), Color(0.90, 0.95, 0.97), 0.34)
	_bruma.position = n.position + Vector3(0, 0.4, 0.6)

## Vaho que sube: el de la cascada y el del bosque al apagarse.
func _nube(cuantas: int, dura: float, lado: float, caja: Vector3, tono: Color, alfa: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.preprocess = dura                # las partículas que aún no han nacido se pintan negras en el centro
	p.amount = cuantas
	p.lifetime = dura
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = caja
	p.direction = Vector3.UP
	p.spread = 35.0
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.5
	p.gravity = Vector3(0.1, 0.05, 0.1)
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.6
	p.color = tono
	var g := Gradient.new()
	g.offsets = [0.0, 0.25, 1.0]
	g.colors = [Color(1, 1, 1, 0), Color(1, 1, 1, alfa), Color(1, 1, 1, 0)]
	p.color_ramp = g
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var q := QuadMesh.new()
	q.size = Vector2.ONE * lado
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = Particulas._textura([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	q.material = m
	p.mesh = q
	add_child(p)
	return p

## Enciende una nube poco a poco.
func _echar(p: CPUParticles3D) -> void:
	var m: StandardMaterial3D = p.mesh.material
	m.albedo_color.a = 0.0
	p.emitting = true
	create_tween().tween_property(m, "albedo_color:a", 1.0, 1.8)

## El primer Sello: la cascada cae y el agua corre por el cauce hacia el bosque.
func soltar_agua(despacio := false) -> void:
	corre = true
	Terreno.mar = 0.0
	_placa.set_deferred("disabled", true)
	_canto.visible = false
	_parametro("quieta", 0.0)
	_parametro("corriente", 1.0)
	_parametro("salto", Vector3(PlanoValle.SALTO.x, PlanoValle.SALTO.y, 1.0))
	_lamina.set_shader_parameter("anda", 1.0)
	_echar(_bruma)
	if despacio:
		create_tween().tween_property(_gotas, "position:y", _gotas.position.y - 6.0, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).finished.connect(_gotas.hide)
		create_tween().tween_method(func(x: float): _parametro("frente", x), -17.6, 140.0, 17.0)
	else:
		_gotas.hide()
		_parametro("frente", 100000.0)
	sello(0, despacio)

func sello(i: int, despacio := false) -> void:
	for m: StandardMaterial3D in _runas[i]:
		if despacio:
			create_tween().tween_property(m, "emission_energy_multiplier", 1.3, 1.6)
		else:
			m.emission_energy_multiplier = 1.3

# --- Las compuertas ---

func _compuertas() -> void:
	for c in PlanoValle.COMPUERTAS:
		var n := _pieza("compuerta", Vector2(c[0], c[1]))
		n.position.y = 0.35
		var h: Node3D = load(Aldea.RUTA + "compuerta_hoja.glb").instantiate()
		GestorMateriales.vestir(h, true)
		h.position.y = -0.45
		n.add_child(h)
		_hojas.append(h)
		var s := StaticBody3D.new()
		s.collision_layer = Aldea.CAPA_ESTORBO
		s.position = n.position
		var f := CollisionShape3D.new()
		f.shape = BoxShape3D.new()
		f.shape.size = Vector3(3.9, 4.0, 0.7)
		s.add_child(f)
		add_child(s)

func abrir(i: int, despacio := false) -> void:
	var c: Array = PlanoValle.COMPUERTAS[i]
	var corre_a := func(m: float): _parametro("compuerta_%d" % i, Vector4(c[0], c[1], c[2], m))
	if despacio:
		create_tween().tween_property(_hojas[i], "position:y", 0.75, 2.2).set_trans(Tween.TRANS_SINE)
		create_tween().tween_method(corre_a, 0.0, 12.0, 4.0)
	else:
		_hojas[i].position.y = 0.75
		corre_a.call(100.0)

func cerrar(i: int) -> void:
	_hojas[i].position.y = -0.45
	var c: Array = PlanoValle.COMPUERTAS[i]
	_parametro("compuerta_%d" % i, Vector4(c[0], c[1], c[2], 0.0))

# --- El bosque que arde ---

func _bosque() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 31
	var z := PlanoValle.QUEMADO
	var arboles := [[], [], []]
	for i in 900:
		var p := Vector2(r.randf_range(z.position.x, z.end.x), r.randf_range(z.position.y, z.end.y))
		var h := terreno.altura(p.x, p.y)
		var c := terreno.zona(p.x, p.y)
		if h < 0.9 or c.r * 6.0 < 3.0 or p.distance_to(PlanoValle.CLARO) < 11.0 or c.g > 0.5 or PlanoValle.COMPUERTAS.any(func(q): return p.distance_to(Vector2(q[0], q[1])) < 5.2) \
				or arboles.any(func(l): return l.any(func(t: Transform3D): return Vector2(t.origin.x, t.origin.z).distance_to(p) < 4.0)):
			continue
		var cual: int = [0, 0, 1, 1, 2][r.randi() % 5]
		var k := r.randf_range(0.85, 1.3)
		arboles[cual].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).rotated(Vector3.RIGHT, r.randf_range(-0.06, 0.06)).scaled(Vector3.ONE * k), Vector3(p.x, h - 0.1, p.y)))
		_poste(Vector3(p.x, h - 0.3, p.y), 0.34 * k, 4.0)
		if r.randf() < 0.80:                 # casi todos tienen su hoguera al pie
			_hoguera(p + Vector2.from_angle(r.randf() * TAU) * 0.7, r)
	for i in 3:
		_repetir("quemado_%d" % (i + 1), arboles[i])
	_llama.shader = load("res://materiales/llama.gdshader")
	_llama.set_shader_parameter("ruido", load("res://assets/terreno/ruido.png"))
	var q := QuadMesh.new()
	q.center_offset = Vector3(0, 0.5, 0)
	q.material = _llama
	_llamas = MultiMesh.new()
	_llamas.transform_format = MultiMesh.TRANSFORM_3D
	_llamas.use_custom_data = true
	_llamas.mesh = q
	_llamas.instance_count = _fuegos.size()
	for i in _fuegos.size():
		var f: Array = _fuegos[i]
		_llamas.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(f[2] * 0.85, f[2] * 1.35, 1.0)), f[0]))
		_llamas.set_instance_custom_data(i, Color(f[1], 1.0, 0, 0))
	var o := MultiMeshInstance3D.new()
	o.multimesh = _llamas
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
	_vapor = _nube(70, 4.5, 5.0, Vector3(20, 0.6, 18), Color(0.86, 0.87, 0.90), 0.30)
	_vapor.position = Vector3(z.get_center().x, 2.6, z.get_center().y)

func _hoguera(p: Vector2, r: RandomNumberGenerator) -> void:
	for k in 3:
		var q := p + Vector2(r.randf_range(-0.6, 0.6), r.randf_range(-0.6, 0.6)) * float(k > 0)
		if terreno.altura(q.x, q.y) < 0.35:  # nada arde sobre el cauce
			continue
		var cauce := absf(q.y + 1.0)
		_fuegos.append([Vector3(q.x, terreno.altura(q.x, q.y) - 0.12, q.y), r.randf(), r.randf_range(1.5, 2.3) if k == 0 else r.randf_range(0.8, 1.4), 2.4 + cauce * 0.13 + r.randf() * 0.8])

func _repetir(nombre: String, sitios: Array) -> void:
	var esc: Node = load(Aldea.RUTA + nombre + ".glb").instantiate()
	GestorMateriales.vestir(esc, true)
	var mi: MeshInstance3D = esc.find_children("*", "MeshInstance3D", true, false)[0]
	var malla: Mesh = mi.mesh.duplicate()
	for i in malla.get_surface_count():
		malla.surface_set_material(i, mi.get_surface_override_material(i))
	esc.free()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malla
	mm.instance_count = sitios.size()
	for i in sitios.size():
		mm.set_instance_transform(i, sitios[i])
	var o := MultiMeshInstance3D.new()
	o.multimesh = mm
	add_child(o)

## El segundo Sello: las llamas echan a andar, y el agua que ya corre por las acequias las apaga.
func apagar(despacio := false) -> void:
	arde = false
	sello(1, despacio)
	if despacio:
		_llama.set_shader_parameter("anda", 1.0)
		_apaga = 0.0
	else:
		_llamas.visible_instance_count = 0

func _apagandose(d: float) -> void:
	_apaga += d
	if _apaga > 2.6 and _apaga < 8.0:
		if not _vapor.emitting:
			_echar(_vapor)
	else:
		_vapor.emitting = false
	for i in _fuegos.size():
		_llamas.set_instance_custom_data(i, Color(_fuegos[i][1], 1.0 - smoothstep(float(_fuegos[i][3]), float(_fuegos[i][3]) + 1.3, _apaga), 0, 0))
	if _apaga > 9.0:
		_apaga = -1.0
		_llamas.visible_instance_count = 0

func _physics_process(d: float) -> void:
	_golpe -= d
	if not arde or jugador == null or _golpe > 0.0 or not jugador.vida.viva() or not PlanoValle.QUEMADO.has_point(Vector2(jugador.position.x, jugador.position.z)):
		return
	for f in _fuegos:
		if f[0].distance_to(jugador.position) < QUEMA * clampf(f[2] * 0.6, 0.6, 1.0):
			_golpe = 1.1
			jugador.recibir(14.0, f[0])
			return

# --- La torre ---

func _torre() -> void:
	var n := _pieza("torre", PlanoValle.TORRE)
	_poste(n.position + Vector3.DOWN, 4.3, 22.0, Aldea.CAPA_MUNDO)
	for k in 2:
		var a := _pieza("aguja", PlanoValle.TORRE)
		a.position = n.position + Vector3(0, 15.0, 3.34 + 0.05 * k)
		a.scale = Vector3(1.0, 1.0, 1.0) if k == 0 else Vector3(1.3, 0.66, 1.0)
		_agujas.append(a)
	_poner_hora()
	_linterna.position = n.position + Vector3.UP * 20.0
	_linterna.light_color = Color(1.0, 0.80, 0.48)
	_linterna.omni_range = 26.0
	_linterna.visible = false
	add_child(_linterna)
	for l in PlanoValle.LOSAS:
		var p := _pieza("losa_" + l[1], l[0])
		p.rotation.y = 0.0
	# La grieta, sobre los montes del norte: solo se ve cuando la torre vuelve a dar luz
	var m := ShaderMaterial.new()
	m.shader = load("res://materiales/umbral.gdshader")
	m.set_shader_parameter("ruido", load("res://assets/terreno/ruido.png"))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		for q: Vector2 in [Vector2.ZERO, _borde(i + 1), _borde(i)]:
			st.set_uv(q * 0.5 + Vector2(0.5, 0.5))
			st.add_vertex(Vector3(q.x * 9.0 + 5.0 * sin(q.y * 4.0), q.y * 62.0, 0))
	_grieta = _malla(st.commit(), m, Vector3(-52, 118, -240))
	_grieta.visible = false
	(GestorMateriales.superficie("luz_torre", true) as StandardMaterial3D).emission_energy_multiplier = 0.0

func _borde(i: int) -> Vector2:
	return Vector2.from_angle(TAU * i / 24)

func _poner_hora() -> void:
	_agujas[0].rotation.z = -fposmod(_hora, 1.0) * TAU
	_agujas[1].rotation.z = -_hora / 12.0 * TAU

## El tercer Sello: la torre da luz, el reloj anda y se ve la grieta.
func dar_hora(despacio := false) -> void:
	sello(2, despacio)
	_grieta.visible = true
	_linterna.visible = true
	var m: StandardMaterial3D = GestorMateriales.superficie("luz_torre", true)
	var g: ShaderMaterial = _grieta.material_override
	var pon := func(f: float):
		m.emission_energy_multiplier = 3.2 * f
		_linterna.light_energy = 2.2 * f
		g.set_shader_parameter("fuerza", 0.8 * f)
	if despacio:
		create_tween().tween_method(pon, 0.0, 1.0, 4.0)
		create_tween().tween_method(func(h: float):
			_hora = h
			_poner_hora(), HORA, HORA + 2.4, 5.0).set_trans(Tween.TRANS_SINE).finished.connect(func(): set_meta("anda", true))
	else:
		pon.call(1.0)
		_hora = HORA + 2.4
		set_meta("anda", true)

func _process(d: float) -> void:
	if _apaga >= 0.0:
		_apagandose(d)
	if has_meta("anda"):
		_hora += d / 600.0                  # una vuelta del minutero cada diez minutos
		_poner_hora()
