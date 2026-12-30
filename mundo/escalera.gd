class_name Escalera
extends Salas
## La mazmorra de dentro de la grieta: levanta las salas sobre la niebla y mueve lo que se mueve en ellas
## (el pájaro de luz y la oscuridad, los prismas, las losas que van y vienen, y la puerta). Los sitios, en PlanoUmbral.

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
	plano = PlanoUmbral
	_cimientos()
	_entorno = get_parent().get_node("Entorno")
	_doce()
	_portal()
	_sueltos()
	_poner_losas()
	_poner_prismas()
	_poner_pajaro()
	_subida()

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

func _sueltos() -> void:
	# Escalones sueltos, más allá de la cima: la Escalera seguía
	var sueltos := []
	for i in 7:
		sueltos.append(Transform3D(Basis(Vector3(0.3, 1, 0.1).normalized(), sin(i * 2.3) * 0.35), Vector3(sin(i * 1.7) * 2.5 + i * 0.6, 29.0 + i * 3.4, -128.0 - i * 7.5)))
	_repetir("peldanos", sueltos)

# --- La subida: las huellas, los cruces que giran y las piedras que flotan ---

var huellas: Huellas
var giros: Array[Giro] = []

func _subida() -> void:
	huellas = Huellas.new(randi())
	huellas.position = PlanoUmbral.HUELLAS
	add_child(huellas)
	for g in PlanoUmbral.GIROS:
		var n := Giro.new(g[1])
		n.position = g[0]
		add_child(n)
		giros.append(n)
	var sitios := []
	for i in PlanoUmbral.FLOTAN.size():
		var p: Vector3 = PlanoUmbral.FLOTAN[i]
		sitios.append(Transform3D(Basis(Vector3.UP, i * 1.3), p))
		_poste(p + Vector3.DOWN * 1.2, 1.48, 1.2, Aldea.CAPA_MUNDO)
		var h := Lucero.halo(Color(0.62, 0.38, 1.0), 4.4, true)
		h.position = p + Vector3.UP * 0.05
		add_child(h)
	_repetir("piedra_flota", sitios)

## Sobre qué piedra de las que flotan está, o -1.
func en_piedra(p: Vector3) -> int:
	for i in PlanoUmbral.FLOTAN.size():
		var q: Vector3 = PlanoUmbral.FLOTAN[i]
		if absf(p.y - q.y) < 0.4 and Vector2(p.x - q.x, p.z - q.z).length() < 1.8:
			return i
	return -1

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
	_mecer(t)
	_rayos()
