class_name Lago
extends Node3D
## El lago de Claraluz: agua, pasarela, juncos, la ermita con sus vidrieras, y la luz que se guía con espejos.

signal alcanza(color: String)          ## el rayo ha llegado a una vidriera apagada

const ALTO := 1.45                     ## a qué altura va el rayo sobre las losas
const FUERZA := 0.34                   ## la de los dibujos de luz en el suelo
const TONOS := {"ambar": Color(1.0, 0.62, 0.16), "verde": Color(0.25, 0.85, 0.36), "azul": Color(0.20, 0.48, 1.0)}

@export var terreno: Terreno
var espejos: Array[Node3D] = []
var encendidas: Array[String] = []
var estado: Array[int] = []
var _ermita: Node3D
var _losas := 0.0                      ## altura del suelo de la nave
var _tramo := Node3D.new()
var _tope := CollisionShape3D.new()
var _rayo := MeshInstance3D.new()
var _sol := MeshInstance3D.new()
var _vidrios := {}                     ## nombre → material
var _reflejos := {}
var _flotan: Array[Node3D] = []
var _t := 0.0

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_agua()
	_pasarela()
	_levantar_ermita()
	_plantas()
	var e: Array = PlanoClaraluz.EMBARCADERO                    # el de Casto, hacia el oeste
	for i in e[2]:
		var n := _pieza("muelle")
		n.position = Vector3(e[0] - 2.0 - i * 4.0, 0.62, e[1])
		n.rotation.y = PI / 2
	_solido(Vector3(e[0] - e[2] * 2.0, 0.42, e[1]), Vector3(e[2] * 4.0, 0.4, 2.7))
	for b in PlanoClaraluz.FLOTAN:
		var n := _pieza("barca")
		n.position = Vector3(b[0], -0.12, b[1])
		n.rotation.y = deg_to_rad(b[2])
		_flotan.append(n)

func _pieza(nombre: String, en: Node = self) -> Node3D:
	var n: Node3D = load(Aldea.RUTA + nombre + ".glb").instantiate()
	GestorMateriales.vestir(n, true)
	en.add_child(n)
	return n

func _solido(en: Vector3, t: Vector3, giro := 0.0, capa := Aldea.CAPA_MUNDO) -> CollisionShape3D:
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = t
	var s := StaticBody3D.new()
	s.collision_layer = capa
	s.position = en
	s.rotation.y = giro
	s.add_child(c)
	add_child(s)
	return c

func _agua() -> void:
	for lejano in [false, true]:
		var m := ShaderMaterial.new()
		m.shader = load("res://materiales/mar.gdshader")
		m.set_shader_parameter("agua", load("res://assets/materiales/agua.png"))
		m.set_shader_parameter("alturas", terreno.alturas)
		m.set_shader_parameter("alturas_lejos", terreno.alturas_lejos)
		m.set_shader_parameter("lejano", 1.0 if lejano else 0.0)
		m.set_shader_parameter("calma", 1.0)
		m.set_shader_parameter("media", terreno.media)
		m.set_shader_parameter("cerca", Vector4(-88, -96, 40, 40))
		var p := PlaneMesh.new()
		p.size = Vector2(360, 360) if lejano else Vector2(128, 136)
		p.subdivide_width = 23 if lejano else 47
		p.subdivide_depth = p.subdivide_width
		p.material = m
		var o := MeshInstance3D.new()
		o.mesh = p
		o.position = Vector3(0, 0, 0) if lejano else Vector3(-24, 0, -28)
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(o)

# --- La pasarela ---

func _pasarela() -> void:
	var d: Array = PlanoClaraluz.PASARELA
	var y := 0.62
	for i in d[2]:
		var z: float = d[1] - 2.0 - i * 4.0
		if i == PlanoClaraluz.TRAMO:
			_tramo.position = Vector3(d[0], y, z + 2.0)
			add_child(_tramo)
			_pieza("muelle", _tramo).position.z = -2.0
			_tramo.rotation.x = 1.15
			_tope.shape = null
			_tope = _solido(Vector3(d[0], y + 1.0, z), Vector3(3.4, 4.0, 3.6), 0.0, Aldea.CAPA_ESTORBO)
		else:
			_pieza("muelle").position = Vector3(d[0], y, z)
	_solido(Vector3(d[0], y - 0.2, d[1] - d[2] * 2.0), Vector3(2.7, 0.4, d[2] * 4.0))

func tender(despacio := false) -> void:
	_tope.set_deferred("disabled", true)
	if despacio:
		create_tween().tween_property(_tramo, "rotation:x", 0.0, 1.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	else:
		_tramo.rotation.x = 0.0

# --- La ermita ---

func _levantar_ermita() -> void:
	var c := PlanoClaraluz.NAVE
	_losas = terreno.altura(c.x, c.y) + 0.10
	_ermita = _pieza("ermita")
	GestorMateriales.vestir(_ermita, true, {"piedra": "ruina", "trim": "ruina_talla"})
	_ermita.position = Vector3(c.x, _losas, c.y)
	for mi: MeshInstance3D in _ermita.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var n := mi.mesh.surface_get_material(i).resource_name
			if n.begins_with("vid_"):
				_vidrios[n.trim_prefix("vid_")] = mi.get_surface_override_material(i).duplicate()
				mi.set_surface_override_material(i, _vidrios[n.trim_prefix("vid_")])
	var o := _ermita.position
	_solido(o + Vector3(0, 0, 0) + Vector3.DOWN * 0.27, Vector3(17.4, 0.5, 19.0))              # las losas
	_solido(o + Vector3(0, 5.0, -9.7), Vector3(18.2, 11.0, 0.9))
	_solido(o + Vector3(8.7, 2.5, -0.2), Vector3(0.9, 6.0, 19.0))
	_solido(o + Vector3(-8.7, 2.5, -4.8), Vector3(0.9, 6.0, 9.8))
	_solido(o + Vector3(-8.7, 2.5, 8.3), Vector3(0.9, 6.0, 1.8))
	for s in [-1.0, 1.0]:
		_solido(o + Vector3(5.6 * s, 1.0, 9.2), Vector3(6.6, 3.0, 0.9), 0.0, Aldea.CAPA_ESTORBO)
	for q in PlanoClaraluz.COLUMNAS:
		_solido(casilla(q[0], q[1]) + Vector3.UP * 1.2, Vector3(0.9, 3.0, 0.9), 0.0, Aldea.CAPA_ESTORBO)
	for e in PlanoClaraluz.ESPEJOS:
		var n := _pieza("espejo")
		n.position = casilla(e[0], e[1])
		n.rotation.y = _giro(e[2])
		_solido(n.position + Vector3.UP * 0.9, Vector3(0.8, 2.0, 0.8), 0.0, Aldea.CAPA_ESTORBO)
		espejos.append(n)
		estado.append(e[2])
	var l := _pieza("lente")
	l.position = _borde()
	_solido(l.position + Vector3.UP, Vector3(0.7, 2.4, 0.9), 0.0, Aldea.CAPA_ESTORBO)
	for r in [_rayo, _sol]:
		var m := ShaderMaterial.new()
		m.shader = load("res://materiales/rayo.gdshader")
		r.material_override = m
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(r)
	(_sol.material_override as ShaderMaterial).set_shader_parameter("fuerza", 0.35)
	_sol.mesh = _tubo([l.position + Vector3(-16.0, 13.0, 9.0), l.position + Vector3.UP * ALTO], 0.42)
	for v in PlanoClaraluz.VENTANAS:
		var color: String = PlanoClaraluz.VENTANAS[v]
		_reflejo(color, casilla(v, 4) + Vector3(0, 0.05, 0.6), Vector2(2.0, 4.6), Vector4(0.5, 0, 0.5, 1), TONOS[color], 0.0)
	_reflejo("rosa", casilla(2, 2) + Vector3(0, 0.055, -0.4), Vector2(6.4, 7.6), Vector4(0, 0, 0.5, 1), Color.WHITE, 0.0)
	_reflejo("agua", Vector3(o.x, 0.16, o.z - 21.0), Vector2(15.0, 13.0), Vector4(0, 0, 0.5, 1), Color.WHITE, 1.0)
	_trazar()

func casilla(col: int, fila: int) -> Vector3:
	return _ermita.position + Vector3((col - 2) * PlanoClaraluz.PASO, 0, (2 - fila) * PlanoClaraluz.PASO)

## Donde está la lente, en el hueco del muro del oeste.
func _borde() -> Vector3:
	return casilla(0, PlanoClaraluz.ENTRA) + Vector3(-2.9, 0, 0)

func _giro(e: int) -> float:
	return PI / 4 if e == 1 else -PI / 4

func _reflejo(nombre: String, donde: Vector3, t: Vector2, trozo: Vector4, tono: Color, ondas: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://materiales/luz_vidriera.gdshader")
	m.set_shader_parameter("dibujo", load("res://assets/materiales/vidriera.png"))
	m.set_shader_parameter("trozo", trozo)
	m.set_shader_parameter("tono", tono)
	m.set_shader_parameter("ondas", ondas)
	var p := PlaneMesh.new()
	p.size = t
	p.material = m
	var o := MeshInstance3D.new()
	o.mesh = p
	o.position = donde
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.visible = false
	add_child(o)
	_reflejos[nombre] = o

# --- La luz ---

## Gira un espejo un cuarto de vuelta y vuelve a trazar el rayo.
func girar(i: int) -> void:
	estado[i] = 1 - estado[i]
	var t := create_tween()
	t.tween_property(espejos[i], "rotation:y", espejos[i].rotation.y + PI / 2, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_trazar()

## Sigue el rayo de casilla en casilla. Devuelve la vidriera a la que llega, o "".
func seguir_rayo() -> Array:
	var p := Vector2i(-1, PlanoClaraluz.ENTRA)
	var d := Vector2i.RIGHT
	var ruta: Array[Vector3] = [_borde()]
	for paso in 60:
		p += d
		if p.x < 0 or p.x > 4 or p.y < 0 or p.y > 4:
			var fin := casilla(p.x, p.y) - Vector3(d.x, 0, -d.y) * (1.0 if d.x else 1.5)      # hasta el muro
			ruta.append(fin)
			return [ruta, PlanoClaraluz.VENTANAS.get(p.x, "") if p.y > 4 else ""]
		if [p.x, p.y] in PlanoClaraluz.COLUMNAS:
			ruta.append(casilla(p.x, p.y))
			return [ruta, ""]
		for i in PlanoClaraluz.ESPEJOS.size():
			if PlanoClaraluz.ESPEJOS[i][0] == p.x and PlanoClaraluz.ESPEJOS[i][1] == p.y:
				ruta.append(casilla(p.x, p.y))
				d = Vector2i(d.y, d.x) if estado[i] == 1 else Vector2i(-d.y, -d.x)
	return [ruta, ""]

func _trazar() -> void:
	var r := seguir_rayo()
	_rayo.mesh = _tubo(r[0].map(func(p: Vector3): return p + Vector3.UP * ALTO), 0.17)
	if r[1] != "" and not r[1] in encendidas:
		alcanza.emit(r[1])

## Dos láminas cruzadas por tramo.
func _tubo(puntos: Array, radio: float) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var largo := 0.0
	for i in puntos.size() - 1:
		var a: Vector3 = puntos[i]
		var b: Vector3 = puntos[i + 1]
		var eje := (b - a).normalized()
		var lado := eje.cross(Vector3.UP).normalized()
		var l := a.distance_to(b)
		for n: Vector3 in [lado, lado.cross(eje)]:
			var q := [[a - n * radio, Vector2(0, largo)], [a + n * radio, Vector2(1, largo)], [b + n * radio, Vector2(1, largo + l)], [b - n * radio, Vector2(0, largo + l)]]
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_uv(q[k][1])
				st.add_vertex(q[k][0])
		largo += l
	return st.commit()

## Enciende una vidriera («rosa» es el rosetón) con su dibujo en el suelo.
func encender(cual: String, segundos := 0.0) -> void:
	if not cual in encendidas:
		encendidas.append(cual)
	var m: StandardMaterial3D = _vidrios[cual]
	var brillo := 1.15 if cual == "rosa" else 1.0
	for r in [cual] + (["agua"] if cual == "rosa" else []):
		var o: MeshInstance3D = _reflejos[r]
		o.visible = true
		var mr: ShaderMaterial = (o.mesh as PlaneMesh).material
		if segundos > 0.0:
			create_tween().tween_method(func(f: float): mr.set_shader_parameter("fuerza", f), 0.0, FUERZA, segundos)
		else:
			mr.set_shader_parameter("fuerza", FUERZA)
	if segundos > 0.0:
		create_tween().tween_property(m, "emission_energy_multiplier", brillo, segundos)
	else:
		m.emission_energy_multiplier = brillo

func apagar() -> void:
	encendidas.clear()
	for v in _vidrios:
		create_tween().tween_property(_vidrios[v], "emission_energy_multiplier", 0.06, 0.8)
	for r in _reflejos:
		_reflejos[r].visible = false

func rayo(si: bool) -> void:
	_rayo.visible = si
	_sol.visible = si

# --- Juncos y nenúfares ---

func _plantas() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 12
	var juncos: Array[Transform3D] = []
	var hojas: Array[Transform3D] = []
	for i in 17000:
		var p := Vector2(r.randf_range(-84, 62), r.randf_range(-92, 95))
		var h := terreno.altura(p.x, p.y)
		if h > 0.1 or h < -1.5 or absf(p.x + 8.0) < 3.6 or p.distance_to(Vector2(-40, -13)) < 15.0 or p.distance_to(PlanoClaraluz.BARCA) < 9.0 or (absf(p.x - PlanoClaraluz.LAGUNA.x) < 6.0 and p.y > 48.0 and p.y < PlanoClaraluz.LAGUNA.y):
			continue
		var mancha := sin(p.x * 0.31 + 1.0) * sin(p.y * 0.27) + 0.5 * sin(p.x * 0.13 - p.y * 0.17)      # crecen a manchas
		var b := Basis(Vector3.UP, r.randf() * TAU)
		if h > -0.6 and mancha > 0.05 and juncos.size() < 420:
			juncos.append(Transform3D(b.scaled(Vector3.ONE * r.randf_range(0.75, 1.25)), Vector3(p.x, h, p.y)))
		elif h < -0.5 and mancha < -0.15 and hojas.size() < 110:
			hojas.append(Transform3D(b.scaled(Vector3.ONE * r.randf_range(0.9, 1.6)), Vector3(p.x, 0.03, p.y)))
	_sembrar("juncos", juncos, 60.0)
	_sembrar("nenufar", hojas, 48.0)

func _sembrar(nombre: String, sitios: Array[Transform3D], alcance: float) -> void:
	var esc: Node = load(Aldea.RUTA + nombre + ".glb").instantiate()
	GestorMateriales.vestir(esc, true)
	var mi: MeshInstance3D = esc.find_children("*", "MeshInstance3D", true, false)[0]
	var malla: Mesh = mi.mesh.duplicate()
	for i in malla.get_surface_count():
		malla.surface_set_material(i, mi.get_surface_override_material(i))
	esc.free()
	# Por trozos de 32 m, para no dibujar los que quedan detrás
	var trozos := {}
	for t in sitios:
		trozos.get_or_add(Vector2i((Vector2(t.origin.x, t.origin.z) / 32.0).floor()), []).append(t)
	for k: Vector2i in trozos:
		var centro := Vector3(k.x * 32.0 + 16.0, 0, k.y * 32.0 + 16.0)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = malla
		mm.instance_count = trozos[k].size()
		for i in trozos[k].size():
			mm.set_instance_transform(i, trozos[k][i].translated(-centro))
		var o := MultiMeshInstance3D.new()
		o.multimesh = mm
		o.position = centro
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o.visibility_range_end = alcance + 16.0
		add_child(o)

func _process(d: float) -> void:
	_t += d
	for i in _flotan.size():
		_flotan[i].position.y = -0.12 + 0.03 * sin(_t * 0.9 + i * 2.0)
		_flotan[i].rotation.z = 0.025 * sin(_t * 0.7 + i)
