class_name Cumbre
extends Salas
## Lo alto de la Escalera, donde el Coloso guarda lo que recogió: los estantes, la balanza que tiende el puente,
## el aro de los doce sellos y las cárceles de cristal. Los sitios, en PlanoCumbre.

const DOCE := 12                       ## lo que tiene que pesar el paso

var prisiones: Array[Node3D] = []
var _entorno: Entorno
var _puente := Node3D.new()
var _tranca: CollisionShape3D
var _brazo: Node3D
var _platos: Array[Node3D] = []
var _pesas: Array[Node3D] = []
var _aro := Node3D.new()
var _ultimo: Node3D                    ## el sello que faltaba
var _runas: Array[StandardMaterial3D] = []
var _inclina := 0.0
var _hacia := 0.0
var viento := Viento.new()
var costura := Costura.new()
var cosas := {}                         ## nombre → lo que hay que devolver por una ventana
var _vistas: Array[StandardMaterial3D] = []

func _ready() -> void:
	plano = PlanoCumbre
	_cimientos()
	_entorno = get_parent().get_node("Entorno")
	niebla.set_shader_parameter("alba", _entorno.alba)
	_poner_puente()
	_poner_balanza()
	_poner_aro()
	var l := []
	for m in PlanoCumbre.MONTONES:
		l.append(Transform3D(Basis(Vector3.UP, deg_to_rad(m[1])).scaled(Vector3.ONE * m[2]), Vector3(m[0].x, terreno.altura(m[0].x, m[0].y) - 0.05, m[0].y)))
		_poste(l.back().origin, 1.6 * m[2], 3.0)
	_repetir("monton", l)
	_pieza("rosa", Vector2(PlanoCumbre.LECHO.x, PlanoCumbre.LECHO.y + 6.0), -0.02)
	for p in PlanoCumbre.PRISIONES:
		var n := _pieza("prision", p)
		n.visible = false
		prisiones.append(n)

	viento.terreno = terreno
	add_child(viento)
	add_child(costura)
	costura.poner(terreno)
	_poner_ventanas()

# --- Las ventanas ---

func _poner_ventanas() -> void:
	for i in PlanoCumbre.VENTANAS.size():
		var q: Array = PlanoCumbre.VENTANAS[i]
		var n := _pieza("ventana_umbral", q[1], 0.05)
		var al: Vector2 = Vector2(signf(q[1].x) * 33.0, -12.0) - q[1]
		n.rotation.y = atan2(al.x, al.y)
		_poste(n.position, 1.3, 4.0)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_texture = load("res://assets/ventanas/%s.jpg" % q[0])
		m.uv1_scale = Vector3(1.0 / 2.2, 1.0 / 3.35, 1.0)          # sus UV van en metros: el hueco mide 2,2 por 3,35
		m.uv1_offset = Vector3(0.5, 0.851, 0.0)
		m.albedo_color = Color(0.62, 0.56, 0.72)
		_vistas.append(m)
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			for k in mi.mesh.get_surface_count():
				if mi.mesh.surface_get_material(k).resource_name == "vista":
					mi.set_surface_override_material(k, m)
	for q in PlanoCumbre.COSAS:
		var b := _pieza("peana", q[3])
		b.scale = Vector3.ONE * 0.9
		_poste(b.position, 0.7, 1.4)
		var n := _pieza(q[1], q[3])
		n.scale = Vector3.ONE * float(q[2]) * 1.5
		n.position.y += 0.67
		n.set_meta("sitio", n.position)
		cosas[q[0]] = n

## La ventana se aclara cuando recupera lo suyo.
func aclarar(i: int, despacio := false) -> void:
	if despacio:
		create_tween().tween_property(_vistas[i], "albedo_color", Color(1.25, 1.2, 1.1), 1.2)
	else:
		_vistas[i].albedo_color = Color(1.25, 1.2, 1.1)

# --- El puente ---

func _poner_puente() -> void:
	var a: Vector3 = PlanoCumbre.PUENTE[0]
	var b: Vector3 = PlanoCumbre.PUENTE[1]
	var n: Node3D = load(Aldea.RUTA + "puente.glb").instantiate()
	GestorMateriales.vestir(n, true)
	n.scale.z = a.distance_to(b) / 12.0
	_puente.add_child(n)
	_puente.position = (a + b) / 2.0
	_puente.rotation.x = atan2(b.y - a.y, a.z - b.z)
	add_child(_puente)
	var s := StaticBody3D.new()
	s.transform = _puente.transform
	for q in [[Vector3(6.0, 0.4, a.distance_to(b) + 0.3), Vector3(0, -0.2, 0), Aldea.CAPA_MUNDO], [Vector3(0.4, 3.0, 14.0), Vector3(-2.95, 1.2, 0), Aldea.CAPA_ESTORBO], [Vector3(0.4, 3.0, 14.0), Vector3(2.95, 1.2, 0), Aldea.CAPA_ESTORBO]]:
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		c.shape.size = q[0]
		c.position = q[1]
		var o := s if q[2] == Aldea.CAPA_MUNDO else StaticBody3D.new()
		if o != s:
			o.transform = s.transform
			o.collision_layer = q[2]
			add_child(o)
		o.add_child(c)
	add_child(s)
	# Sin puente, nadie se asoma al hueco
	_tranca = CollisionShape3D.new()
	_tranca.shape = BoxShape3D.new()
	_tranca.shape.size = Vector3(8.0, 6.0, 0.6)
	var t := StaticBody3D.new()
	t.collision_layer = Aldea.CAPA_ESTORBO
	t.position = Vector3(0, 6.0, -1.2)
	t.add_child(_tranca)
	add_child(t)
	_puente.visible = false
	_puente.position.y -= 14.0

func tender(despacio := false) -> void:
	_tranca.set_deferred("disabled", true)
	_puente.visible = true
	var y: float = (PlanoCumbre.PUENTE[0].y + PlanoCumbre.PUENTE[1].y) / 2.0
	if despacio:
		create_tween().tween_property(_puente, "position:y", y, 3.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_puente.position.y = y

# --- La balanza ---

func _poner_balanza() -> void:
	var n := _pieza("balanza", PlanoCumbre.BALANZA)
	_poste(n.position, 1.3, 3.0)
	_brazo = load(Aldea.RUTA + "balanza_brazo.glb").instantiate()
	GestorMateriales.vestir(_brazo, true)
	_brazo.position = n.position + Vector3.UP * 4.2
	add_child(_brazo)
	for lado in 2:
		var p: Node3D = load(Aldea.RUTA + "balanza_plato.glb").instantiate()
		GestorMateriales.vestir(p, true)
		p.scale = Vector3.ONE * 0.9
		add_child(p)
		_platos.append(p)
	_platos[0].add_child(_pesa(1.5, Vector3(0, -2.64, 0)))                    # la que ya estaba: los Doce
	for q in PlanoCumbre.PESAS:
		var p := _pesa(tamano(q[1]), Vector3(q[2].x, terreno.altura(q[2].x, q[2].y), q[2].y))
		add_child(p)
		_pesas.append(p)
	_equilibrar()

static func tamano(pesa: int) -> float:
	return 0.75 + 0.085 * pesa

func _pesa(k: float, donde: Vector3) -> Node3D:
	var p: Node3D = load(Aldea.RUTA + "pesa.glb").instantiate()
	GestorMateriales.vestir(p, true)
	p.scale = Vector3.ONE * k
	p.position = donde
	return p

## Deja en el plato las cosas de la lista y devuelve lo que suman.
func pesar(cuales: Array) -> int:
	var suma := 0
	for i in _pesas.size():
		var q: Array = PlanoCumbre.PESAS[i]
		var arriba := i in cuales
		var padre: Node = _platos[1] if arriba else self
		if _pesas[i].get_parent() != padre:
			_pesas[i].reparent(padre, false)
		if arriba:
			suma += q[1]
			_pesas[i].position = Vector3(0.48, 0, 0).rotated(Vector3.UP, cuales.find(i) * TAU / maxi(cuales.size(), 3)) + Vector3(0, -2.60, 0)
		else:
			_pesas[i].position = Vector3(q[2].x, terreno.altura(q[2].x, q[2].y), q[2].y)
	_hacia = clampf((suma - DOCE) / 12.0, -1.0, 1.0) * 0.30
	return suma

func _equilibrar() -> void:
	_brazo.rotation.z = -_inclina
	for lado in 2:
		_platos[lado].position = _brazo.position + Vector3(2.3 if lado else -2.3, -0.22, 0).rotated(Vector3.BACK, -_inclina)

# --- El aro ---

func _poner_aro() -> void:
	_aro.position = PlanoCumbre.ARO
	add_child(_aro)
	var l := []
	for i in 11:
		l.append(Transform3D(Basis(Vector3.BACK, -TAU * i / 12.0), Vector3.ZERO))
	var m := _repetir("aro_sello", l)
	m.reparent(_aro, false)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var malla: Mesh = m.multimesh.mesh
	_ultimo = MeshInstance3D.new()
	(_ultimo as MeshInstance3D).mesh = malla
	_ultimo.rotation.z = -TAU * 11 / 12.0
	_ultimo.visible = false
	_aro.add_child(_ultimo)
	for i in malla.get_surface_count():
		var q := malla.surface_get_material(i)
		if q is StandardMaterial3D and (q as StandardMaterial3D).emission_enabled:
			var c: StandardMaterial3D = q.duplicate()
			malla.surface_set_material(i, c)
			_runas.append(c)

## Vuelve el sello que faltaba, y los doce se encienden.
func completar(despacio := false) -> void:
	_ultimo.visible = true
	for m in _runas:
		m.emission = Color(1.0, 0.72, 0.34)
		if despacio:
			create_tween().tween_property(m, "emission_energy_multiplier", 3.0, 2.0)
		else:
			m.emission_energy_multiplier = 3.0
	if despacio:
		_ultimo.position = Vector3(0, 0, 60)
		create_tween().tween_property(_ultimo, "position", Vector3.ZERO, 2.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

# --- Las cárceles ---

func encerrar(i: int, si: bool) -> void:
	var n := prisiones[i]
	n.visible = si
	if si:
		n.scale = Vector3(1, 0.05, 1)
		create_tween().tween_property(n, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# --- El amanecer ---

var _claro := 0.0

## `hasta`: 1 es de día; con la grieta aún abierta solo clarea.
func amanecer(despacio := false, hasta := 1.0) -> void:
	var de := _entorno.alba
	if despacio:
		create_tween().tween_method(_clarear.bind(de), _claro, hasta, 9.0 * (hasta - _claro))
	else:
		_clarear(hasta, de)
	_claro = hasta

func _clarear(f: float, de: float) -> void:
	var a := lerpf(de, 1.0, f)
	_entorno.cielo_dentro.set_shader_parameter("alba", a)
	niebla.set_shader_parameter("alba", a)
	var e := _entorno.ambiente
	e.ambient_light_color = Color(0.46, 0.38, 0.46).lerp(Color(0.66, 0.56, 0.52), f)
	e.fog_light_color = _entorno.niebla.lerp(Color(0.86, 0.60, 0.50), f)
	_entorno.sol.light_color = _entorno.sol_color.lerp(Color(1.0, 0.84, 0.62), f)
	_entorno.sol.light_energy = _entorno.sol_energia * lerpf(1.0, 1.25, f)

## Lo guardado echa a volar hacia abajo, a sus casas.
func soltar() -> void:
	for y in [[-14.0, 9.0], [14.0, 9.0], [0.0, 9.0], [0.0, 4.5]]:
		var p := _nube(26, 5.0, 0.22, Vector3(9.0, 0.6, 7.0), Color(1.0, 0.82, 0.48), 1.0)
		p.position = Vector3(y[0], y[1], -34.0 if y[1] > 5.0 else 17.0)
		p.gravity = Vector3(0, 0.9, 0.5)
		p.initial_velocity_max = 2.6
		p.emitting = true

func _process(d: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	_mecer(t)
	_aro.rotation.z = t * 0.006
	if absf(_inclina - _hacia) > 0.0005:
		_inclina = lerpf(_inclina, _hacia, 1.0 - exp(-2.2 * d))
		_equilibrar()
