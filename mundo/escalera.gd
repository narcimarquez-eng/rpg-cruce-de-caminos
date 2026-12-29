class_name Escalera
extends Obra
## La mazmorra de dentro de la grieta: levanta las salas sobre la niebla y mueve lo que se mueve en ellas
## (el pájaro de luz y la oscuridad, los prismas, las losas que van y vienen, y la puerta). Los sitios, en PlanoUmbral.

const NIEBLA := -15.0
const RITMO := 3.6                     ## segundos del ciclo de las losas
const FIRME := 2.15                    ## cuánto aguanta cada una
const DESFASE := 0.55                  ## la siguiente llega un poco después: hay que ir con ellas

var pajaro := Node3D.new()
var presa: Node3D                      ## a quien alimentan los prismas
var _alas: Array[Node3D] = []
var _luz := OmniLight3D.new()
var _oscuro := 0.0
var _entorno: Entorno
var _antes := {}
var _t := 0.0
var _vaiven := false
var _losas: Array = []                 ## [pieza, colisión, altura]
var _prismas: Array = []               ## [pieza, rayo]
var _hojas: Array[Node3D] = []
var _tranca: CollisionShape3D
var _runas: Array[StandardMaterial3D] = []
var _estatua: Node3D
var _brillo: OmniLight3D

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Terreno.mar = -6.0                 # más abajo ya no se sigue cayendo: se vuelve a donde se hacía pie
	var p := PlaneMesh.new()
	p.size = Vector2(900, 900)
	var m := ShaderMaterial.new()
	m.shader = load("res://materiales/niebla_umbral.gdshader")
	m.set_shader_parameter("ruido", load("res://assets/terreno/ruido.png"))
	_malla(p, m, Vector3(0, NIEBLA, 0))
	_entorno = get_parent().get_node("Entorno")
	_muros()
	_doce()
	_portal()
	_islas()
	_poner_losas()
	_poner_prismas()
	_poner_pajaro()

# --- La piedra ---

## Cada pieza se dibuja de dos veces, la mitad sur y la norte: menos órdenes que por salas, y la que queda detrás no cuesta.
func _muros() -> void:
	var mitades := {}
	var pon := func(pieza: String, t: Transform3D):
		var k := pieza + ("|sur" if t.origin.z > 0.0 else "|norte")
		mitades.get_or_add(k, []).append(t)
	for n in PlanoUmbral.SALAS:
		var s: Array = PlanoUmbral.SALAS[n]
		var caben: int = roundi(TAU * (s[1] + 0.1) / 4.0)
		var ancho: float = TAU * (s[1] + 0.1) / caben / 4.0
		for i in caben:
			var a := TAU * i / caben + PI / 2.0
			var u := Vector2.from_angle(a)
			var c: Vector2 = s[0] + u * (s[1] + 0.1)
			if not _hueco(n, c, 1.9):
				var fuera: bool = n in ["deuda", "canto", "color", "hora"] and u.dot((s[0] as Vector2).normalized()) > 0.25
				var alto: bool = fuera and i % 3 != 1
				pon.call("muro" if alto else "pretil", _de_pie(c, PI / 2.0 - a, s[2], Vector3(ancho, 1, 1)))
				_caja(c, PI / 2.0 - a, s[2], Vector3(4.0 * ancho, 4.5 if alto else 2.4, 0.7), alto)
			var e: Vector2 = s[0] + Vector2.from_angle(a + PI / caben) * (s[1] + 0.1)
			if i % 2 == 0 and not _hueco(n, e, 0.8) and n != "armeria":
				var rota: bool = (i * 7 + int(s[1])) % 5 < 2 or n == "cima" and i % 4 == 0
				pon.call("columna_rota" if rota else "columna", _de_pie(e, a + i, s[2], Vector3.ONE))
				_poste(Vector3(e.x, s[2] - 1.0, e.y), 0.6, 5.0)
	for l in PlanoUmbral.PASOS:
		var n := maxi(1, roundi(l[0].distance_to(l[1]) / 4.0))
		for k in n:
			var a: Vector2 = l[0].lerp(l[1], float(k) / n)
			var b: Vector2 = l[0].lerp(l[1], float(k + 1) / n)
			var a3 := Vector3(a.x, _piso(a), a.y)
			var b3 := Vector3(b.x, _piso(b), b.y)
			pon.call("pretil", Transform3D(Basis((b3 - a3) / 4.0, Vector3.UP, Vector3(-(b - a).y, 0, (b - a).x).normalized()), (a3 + b3) / 2.0))
			_caja((a + b) / 2.0, -(b - a).angle(), (a3.y + b3.y) / 2.0, Vector3(a.distance_to(b), 3.0, 0.5), false)
	for q in PlanoUmbral.TRAMOS:
		for k in q[2]:
			var c: Vector2 = q[0] + q[1] * (4.0 * k + 2.0)
			var abajo: Vector2 = q[0] + q[1] * 4.0 * k
			pon.call("peldanos", Transform3D(Basis(Vector3.UP, atan2(-q[1].x, -q[1].y)), Vector3(c.x, roundf(terreno.altura(abajo.x, abajo.y) / 2.0) * 2.0 + 0.07, c.y)))
	for k: String in mitades:
		_repetir(k.get_slice("|", 0), mitades[k])

## La altura en el eje del paso: junto al borde, el terreno ya cae.
func _piso(p: Vector2) -> float:
	return terreno.altura(0.0, p.y) if absf(p.x) < 5.0 else terreno.altura(p.x, 17.0 if p.y > 0.0 else -16.0)

func _de_pie(p: Vector2, giro: float, y: float, tam: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, giro) * Basis.from_scale(tam), Vector3(p.x, y, p.y))

func _hueco(sala: String, p: Vector2, margen: float) -> bool:
	var s: Array = PlanoUmbral.SALAS[sala]
	for h in PlanoUmbral.HUECOS[sala]:
		var u: Vector2 = (h[0] - s[0]).normalized()
		var v: Vector2 = p - s[0]
		if v.dot(u) > 0.0 and absf(v.dot(u.orthogonal())) < h[1] + margen * 0.62:
			return true
	return false

func _caja(p: Vector2, giro: float, y: float, tam: Vector3, tapa: bool) -> void:
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = tam
	var s := StaticBody3D.new()
	s.collision_layer = Aldea.CAPA_MUNDO if tapa else Aldea.CAPA_ESTORBO
	s.position = Vector3(p.x, y + tam.y / 2.0 - 0.6, p.y)
	s.rotation.y = giro
	s.add_child(c)
	add_child(s)

func _doce() -> void:
	var s: Array = PlanoUmbral.SALAS["doce"]
	_pieza("rosa", s[0], -0.02)
	var sitios := []
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0
		var p: Vector2 = s[0] + Vector2.from_angle(a) * PlanoUmbral.SILLAS
		if minf(absf(p.x), absf(p.y - s[0].y)) < 2.6:     # no tapan los pasos: se juntan de tres en tres
			a += 0.16 * signf(sin(4.0 * a))
			p = s[0] + Vector2.from_angle(a) * PlanoUmbral.SILLAS
		sitios.append(_de_pie(p, -PI / 2.0 - a, s[2], Vector3.ONE))
		_poste(Vector3(p.x, s[2], p.y), 0.75, 2.5)
	_repetir("silla", sitios, 80.0)
	_pieza("peana", PlanoUmbral.PEANA)

func _islas() -> void:
	for f in PlanoUmbral.ISLAS:
		var n := Node3D.new()
		n.position = f[0]
		n.rotation.y = deg_to_rad(f[1])
		add_child(n)
		for q in [["isla_%d" % f[3], f[2]], [f[4], f[5]]]:
			if q[0] == "":
				continue
			var m: Node3D = load(Aldea.RUTA + q[0] + ".glb").instantiate()
			GestorMateriales.vestir(m, q[0] in Aldea.PROPIOS)
			m.scale = Vector3.ONE * float(q[1])
			n.add_child(m)
			for g: GeometryInstance3D in m.find_children("*", "GeometryInstance3D", true, false):
				g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.set_meta("fase", f[0].x)
		n.set_meta("alto", f[0].y)
		n.add_to_group("islas")
	# Escalones sueltos, más allá de la cima: la Escalera seguía
	var sueltos := []
	for i in 7:
		sueltos.append(Transform3D(Basis(Vector3(0.3, 1, 0.1).normalized(), sin(i * 2.3) * 0.35), Vector3(sin(i * 1.7) * 2.5 + i * 0.6, 17.0 + i * 3.4, -70.0 - i * 7.5)))
	_repetir("peldanos", sueltos)

# --- La puerta de los Doce ---

func _portal() -> void:
	var n := _pieza("portal", PlanoUmbral.PUERTA)
	_runas = Arco.runas(n)
	for m in _runas:
		m.emission_energy_multiplier = 0.2
	for lado in [-1.0, 1.0]:
		var gozne := Node3D.new()
		gozne.position = Vector3(-2.02 * lado, 0, 0)
		n.add_child(gozne)
		var h: Node3D = load(Aldea.RUTA + "portal_hoja.glb").instantiate()
		GestorMateriales.vestir(h, true)
		h.rotation.y = 0.0 if lado > 0 else PI
		gozne.add_child(h)
		_hojas.append(gozne)
		_poste(n.position + Vector3(2.7 * lado, -1, 0), 0.8, 6.0)
	_tranca = CollisionShape3D.new()
	_tranca.shape = BoxShape3D.new()
	_tranca.shape.size = Vector3(4.4, 7.0, 0.6)
	var s := StaticBody3D.new()
	s.position = n.position + Vector3.UP * 3.0
	s.add_child(_tranca)
	add_child(s)

func abrir(despacio := false) -> void:
	_tranca.set_deferred("disabled", true)
	for i in 2:
		var a := 1.75 * (1.0 if i == 0 else -1.0)
		if despacio:
			create_tween().tween_property(_hojas[i], "rotation:y", a, 3.4).set_trans(Tween.TRANS_SINE).set_delay(1.4)
		else:
			_hojas[i].rotation.y = a
	for m in _runas:
		if despacio:
			create_tween().tween_property(m, "emission_energy_multiplier", 1.8, 1.4)
		else:
			m.emission_energy_multiplier = 1.2

## La armadura que espera en su peana, vestida por nadie.
func exponer(heroe: Dictionary) -> void:
	_estatua = load(Heroes.RUTA % heroe["armadura_a"]["modelo"]).instantiate()
	_estatua.scale = Vector3.ONE * heroe["alto"]
	_estatua.position = Vector3(PlanoUmbral.PEANA.x, terreno.altura(PlanoUmbral.PEANA.x, PlanoUmbral.PEANA.y) + 0.72 + heroe["alto"], PlanoUmbral.PEANA.y)
	add_child(_estatua)
	var ap: AnimationPlayer = _estatua.find_children("*", "AnimationPlayer", true, false)[0]
	ap.play("Idle")
	ap.seek(0.4, true)
	ap.pause()
	_estatua.position.y -= _pies(_estatua)
	_brillo = OmniLight3D.new()
	_brillo.light_color = heroe["color"].lerp(Color(1.0, 0.85, 0.6), 0.5)
	_brillo.light_energy = 1.3
	_brillo.omni_range = 7.0
	_brillo.position = _estatua.position + Vector3(0, 2.2, 1.6)
	add_child(_brillo)

## Cuánto queda por debajo de su origen lo más bajo del cuerpo.
func _pies(n: Node3D) -> float:
	var y := INF
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		y = minf(y, (n.global_transform.affine_inverse() * m.global_transform * m.get_aabb()).position.y)
	return y * n.scale.y + n.scale.y

func recoger() -> void:
	if _estatua:
		_estatua.queue_free()
		_brillo.queue_free()
		_estatua = null

# --- El paso oscuro ---

func _poner_pajaro() -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.86, 0.52)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for lado in [-1.0, 1.0]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var ala := [Vector3(0, 0, -0.10), Vector3(0.20 * lado, 0.02, -0.14), Vector3(0, 0, 0.09), Vector3(0.20 * lado, 0.02, -0.14), Vector3(0.40 * lado, 0.0, 0.05), Vector3(0, 0, 0.09)]
		for v: Vector3 in ala:
			st.add_vertex(v)
		var a := MeshInstance3D.new()
		a.mesh = st.commit()
		a.material_override = m
		a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pajaro.add_child(a)
		_alas.append(a)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in [Vector3(0, 0, -0.24), Vector3(0.05, 0, 0), Vector3(-0.05, 0, 0), Vector3(0.05, 0, 0), Vector3(0.08, 0, 0.30), Vector3(-0.08, 0, 0.30), Vector3(0.05, 0, 0), Vector3(-0.08, 0, 0.30), Vector3(-0.05, 0, 0)]:
		st.add_vertex(v)
	var c := MeshInstance3D.new()
	c.mesh = st.commit()
	c.material_override = m
	pajaro.add_child(c)
	var halo := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2.2, 2.2)
	halo.mesh = q
	var b := StandardMaterial3D.new()
	b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	b.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	b.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	b.albedo_color = Color(1.0, 0.72, 0.36, 0.55)
	b.albedo_texture = Particulas._textura([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	halo.material_override = b
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pajaro.add_child(halo)
	_luz.light_color = Color(1.0, 0.80, 0.50)
	_luz.light_energy = 6.5
	_luz.omni_range = 11.0
	_luz.omni_attenuation = 0.9
	pajaro.add_child(_luz)
	pajaro.visible = false
	add_child(pajaro)

## Lleva el pájaro a un punto de su vuelo, de 0 a 1.
func volar(t: float) -> void:
	pajaro.visible = true
	var p := vuelo(t)
	var antes := pajaro.position
	pajaro.position = Vector3(p.x, terreno.altura(p.x, p.y) + 1.9, p.y)
	var v := pajaro.position - antes
	if Vector2(v.x, v.z).length() > 0.005:
		pajaro.rotation.y = atan2(-v.x, -v.z)

static func vuelo(t: float) -> Vector2:
	var l: Array = PlanoUmbral.VUELO
	var x := clampf(t, 0.0, 0.9999) * (l.size() - 1)
	var i := int(x)
	return (l[i] as Vector2).cubic_interpolate(l[i + 1], l[maxi(i - 1, 0)], l[mini(i + 2, l.size() - 1)], x - i)

static func largo() -> float:
	var s := 0.0
	for i in PlanoUmbral.VUELO.size() - 1:
		s += (PlanoUmbral.VUELO[i] as Vector2).distance_to(PlanoUmbral.VUELO[i + 1])
	return s

## De 0, la luz de siempre, a 1, casi nada.
func oscurecer(f: float, segundos := 1.5) -> void:
	if _antes.is_empty():
		var e := _entorno.ambiente
		_antes = {"ambiente": e.ambient_light_energy, "sol": _entorno.sol.light_energy, "niebla": e.fog_density, "tono": e.fog_light_color}
	create_tween().tween_method(_sombra, _oscuro, f, segundos)

func _sombra(f: float) -> void:
	_oscuro = f
	var e := _entorno.ambiente
	e.ambient_light_energy = _antes["ambiente"] * lerpf(1.0, 0.30, f)
	_entorno.sol.light_energy = _antes["sol"] * lerpf(1.0, 0.05, f)
	e.fog_density = lerpf(_antes["niebla"], 0.035, f)
	e.fog_light_color = (_antes["tono"] as Color).lerp(Color(0.035, 0.024, 0.06), f)

# --- Los prismas ---

func _poner_prismas() -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(0.55, 0.25, 1.0, 0.55)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var c := CylinderMesh.new()
	c.top_radius = 0.045
	c.bottom_radius = 0.045
	c.height = 1.0
	c.radial_segments = 6
	c.rings = 0
	for p in PlanoUmbral.PRISMAS:
		var n := _pieza("prisma", p)
		_poste(n.position, 0.7, 2.0)
		var r := _malla(c, m)
		r.visible = false
		_prismas.append([n, r])

## Sin luz que beber, el cristal se queda en polvo.
func romper(i: int) -> void:
	_prismas[i][0].visible = false
	_prismas[i][1].visible = false

func rehacer() -> void:
	for p in _prismas:
		p[0].visible = true

func _rayos() -> void:
	for p in _prismas:
		var si: bool = is_instance_valid(presa) and p[0].visible and presa.vivo()
		p[1].visible = si
		if si:
			var a: Vector3 = p[0].position + Vector3.UP * 1.7
			var b: Vector3 = presa.global_position + Vector3.UP * 1.4
			var y := (b - a)
			var x := y.cross(Vector3.UP).normalized()
			p[1].transform = Transform3D(Basis(x, y, x.cross(y).normalized()), (a + b) / 2.0)

# --- Las losas de la hora ---

func _poner_losas() -> void:
	var a := terreno.altura(33, -8)
	var b := terreno.altura(33, 8)
	for i in 4:
		var d: Vector2 = PlanoUmbral.LOSAS[i]
		var y := lerpf(a, b, (i + 0.5) / 4.0)
		var n: Node3D = load(Aldea.RUTA + "losa_hora.glb").instantiate()
		GestorMateriales.vestir(n, true)
		n.position = Vector3(d.x, y, d.y)
		add_child(n)
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		c.shape.size = Vector3(2.7, 0.6, 2.8)
		var s := StaticBody3D.new()
		s.position = n.position + Vector3.DOWN * 0.3
		s.add_child(c)
		add_child(s)
		_losas.append([n, c, y])

## Las losas empiezan a ir y venir, o se quedan quietas para siempre.
func vaiven(si: bool) -> void:
	_vaiven = si
	_t = 0.0
	if not si:
		for l in _losas:
			l[0].position.y = l[2]
			l[0].scale = Vector3.ONE
			l[0].visible = true
			l[1].set_deferred("disabled", false)

## Si la losa aguanta ahora, y cuánto le queda.
func aguanta(i: int) -> float:
	return FIRME - fposmod(_t - i * DESFASE, RITMO)

func _physics_process(d: float) -> void:
	if not _vaiven:
		return
	_t += d
	for i in 4:
		var q := aguanta(i)
		var l: Array = _losas[i]
		l[1].disabled = q <= 0.0
		var f := fposmod(_t - i * DESFASE, RITMO)
		var k := smoothstep(0.0, 0.25, f) if q > 0.0 else 1.0 - smoothstep(0.0, 0.45, -q)
		l[0].visible = k > 0.02
		l[0].scale = Vector3.ONE * maxf(k, 0.02)
		l[0].position.y = l[2] - (1.0 - k) * 1.6 + (0.03 * sin(_t * 60.0) if q > 0.0 and q < 0.6 else 0.0)      # tiembla antes de irse

func _process(d: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for i in 2:
		_alas[i].rotation.z = (0.75 * sin(t * 17.0)) * (1.0 if i else -1.0)
	for n: Node3D in get_tree().get_nodes_in_group("islas"):
		n.position.y = n.get_meta("alto") + 0.9 * sin(t * 0.16 + float(n.get_meta("fase")))
	_rayos()
