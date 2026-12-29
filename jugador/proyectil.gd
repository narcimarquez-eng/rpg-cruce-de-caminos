class_name Proyectil
extends Node3D
## Flecha o magia en vuelo. Avisa a quien la lanzó cuando acierta.

signal da(e: Enemigo, donde: Vector3)
signal acaba(donde: Vector3)

## vel m/s · radio de impacto · atraviesa enemigos · estalla: radio al chocar · salta: a cuántos más · frio: segundos
const CLASES := {
	"flecha": {"vel": 34.0, "radio": 0.35, "lejos": 28.0},
	"glacial": {"vel": 30.0, "radio": 0.4, "lejos": 32.0, "estalla": 3.4, "frio": 4.0},
	"fuego": {"vel": 27.0, "radio": 0.4, "lejos": 26.0},
	"arcana": {"vel": 19.0, "radio": 0.45, "lejos": 20.0, "salta": 2},
	"onda": {"vel": 21.0, "radio": 1.2, "lejos": 20.0, "atraviesa": true},
	"solar": {"vel": 26.0, "radio": 1.0, "lejos": 18.0, "atraviesa": true},
}
const SALTO := 7.0             ## metros a los que la magia encuentra al siguiente

var c: Dictionary
var clase := ""
var color := Color.WHITE
var _rumbo := Vector3.FORWARD
var _hecho := 0.0
var _dados: Array = []
var _saltos := 0
var _estela: CPUParticles3D

func _init(que: String, tinte: Color, rumbo: Vector3) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	clase = que
	c = CLASES[que]
	color = tinte
	_rumbo = rumbo.normalized()
	_saltos = c.get("salta", 0)
	_forma()

func _ready() -> void:
	_orientar()

func _orientar() -> void:
	look_at(global_position + _rumbo, Vector3.UP if absf(_rumbo.y) < 0.98 else Vector3.RIGHT)

func _process(d: float) -> void:
	var paso: float = c["vel"] * d
	var a := global_position
	var b := a + _rumbo * paso
	var q := PhysicsRayQueryParameters3D.create(a, b, Aldea.CAPA_MUNDO)
	var muro := get_world_3d().direct_space_state.intersect_ray(q)
	if muro:
		b = muro["position"]
	for e: Enemigo in get_tree().get_nodes_in_group("enemigos"):
		if e in _dados or not _toca(e, a, b):
			continue
		_dados.append(e)
		var donde := e.centro() - _rumbo * float(e.f["radio"])
		if "estalla" in c:
			_estallar(donde)
			return
		da.emit(e, donde)
		if c.get("atraviesa", false):
			continue
		var otro := _siguiente(e) if _saltos > 0 else null
		if otro == null:
			_fin(donde)
			return
		_saltos -= 1
		global_position = donde
		_hecho = 0.0
		_rumbo = (otro.centro() - donde).normalized()
		_orientar()
		return
	global_position = b
	_hecho += paso
	if muro and not c.get("atraviesa", false) or _hecho > c["lejos"]:
		if "estalla" in c and muro:
			_estallar(b)
		else:
			_fin(b)

## Distancia del cuerpo del enemigo (una vertical) al tramo recorrido en este fotograma.
func _toca(e: Enemigo, a: Vector3, b: Vector3) -> bool:
	var pie := e.global_position + Vector3.UP * 0.2
	var par := Geometry3D.get_closest_points_between_segments(a, b, pie, pie + Vector3.UP * (float(e.f["alto"]) - 0.2))
	return par[0].distance_to(par[1]) < float(c["radio"]) + float(e.f["radio"])

func _siguiente(desde: Enemigo) -> Enemigo:
	var mejor: Enemigo = null
	var cerca := SALTO
	for e: Enemigo in get_tree().get_nodes_in_group("enemigos"):
		var l := e.global_position.distance_to(desde.global_position)
		if not e in _dados and l < cerca:
			cerca = l
			mejor = e
	return mejor

func _estallar(donde: Vector3) -> void:
	for e: Enemigo in get_tree().get_nodes_in_group("enemigos"):
		if e.centro().distance_to(donde) < c["estalla"]:
			e.helar(c.get("frio", 0.0))
			da.emit(e, e.centro())
	_fin(donde)

func _fin(donde: Vector3) -> void:
	acaba.emit(donde)
	set_process(false)
	for n in get_children():
		if n != _estela:
			n.visible = false
	if _estela:
		_estela.emitting = false
		await get_tree().create_timer(0.5).timeout
	queue_free()

func _forma() -> void:
	var luz := StandardMaterial3D.new()
	luz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	luz.albedo_color = color.lightened(0.45)
	match clase:
		"flecha", "glacial", "fuego":
			var madera := StandardMaterial3D.new()
			madera.albedo_color = Color(0.42, 0.27, 0.14)
			madera.roughness = 0.8
			_vara(0.011, 0.011, 0.74, 0.0, luz if clase != "flecha" else madera)
			_vara(0.0, 0.026, 0.09, -0.41, luz if clase != "flecha" else _acero())
			_vara(0.034, 0.006, 0.14, 0.31, luz)
			_rastro(0.09 if clase == "flecha" else 0.2, 0.35 if clase == "flecha" else 0.8)
		"arcana", "solar":
			var s := SphereMesh.new()
			s.radius = 0.13 if clase == "arcana" else 0.34
			s.height = s.radius * 2.0
			s.radial_segments = 12
			s.rings = 6
			_malla(s, luz)
			_rastro(0.34 if clase == "arcana" else 0.95, 0.9)
		"onda":
			var m := _media_luna()
			luz.cull_mode = BaseMaterial3D.CULL_DISABLED
			luz.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			luz.albedo_color.a = 0.8
			_malla(m, luz)
			_rastro(0.6, 0.7)

func _acero() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.6, 0.62, 0.66)
	m.metallic = 0.8
	m.roughness = 0.35
	return m

func _malla(m: Mesh, mat: Material) -> MeshInstance3D:
	var g := MeshInstance3D.new()
	g.mesh = m
	g.material_override = mat
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)
	return g

## Tramo cónico a lo largo del vuelo; `z` negativo = hacia la punta.
func _vara(punta: float, base: float, largo: float, z: float, mat: Material) -> void:
	var t := CylinderMesh.new()
	t.top_radius = punta
	t.bottom_radius = base
	t.height = largo
	t.radial_segments = 6
	t.rings = 1
	var g := _malla(t, mat)
	g.rotation.x = -PI / 2
	g.position.z = z

func _media_luna() -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 14
	for i in n:
		var p := []
		for k in [i, i + 1]:
			var a := lerpf(-1.25, 1.25, float(k) / n)
			var g := 0.42 * cos(a * 1.25)
			p.append(Vector3(sin(a) * 1.25, sin(a) * 0.35, 0.5 - cos(a) * 1.25))
			p.append(Vector3(sin(a) * 1.25, sin(a) * 0.35, 0.5 - cos(a) * 1.25 + maxf(g, 0.0)))
		for k in [0, 1, 2, 2, 1, 3]:
			s.add_vertex(p[k])
	return s.commit()

func _rastro(lado: float, alfa: float) -> void:
	_estela = Particulas.estela(lado, Color(color, alfa))
	add_child(_estela)
