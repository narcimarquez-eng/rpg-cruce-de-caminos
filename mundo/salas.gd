class_name Salas
extends Obra
## Un sitio de salas de piedra sobre un mar de niebla: levanta muros, pasos y peldaños según su plano, y las islas que flotan alrededor.

const NIEBLA := -15.0

var plano: GDScript                    ## PlanoUmbral, PlanoCumbre
var _p := {}                            ## sus constantes
var niebla := ShaderMaterial.new()

func _cimientos() -> void:
	_p = plano.get_script_constant_map()
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Terreno.mar = -6.0                 # más abajo ya no se sigue cayendo: se vuelve a donde se hacía pie
	var p := PlaneMesh.new()
	p.size = Vector2(900, 900)
	niebla.shader = load("res://materiales/niebla_umbral.gdshader")
	niebla.set_shader_parameter("ruido", load("res://assets/terreno/ruido.png"))
	_malla(p, niebla, Vector3(0, NIEBLA, 0))
	_muros()
	_islas()

func _mecer(t: float) -> void:
	for n: Node3D in get_tree().get_nodes_in_group("islas"):
		n.position.y = n.get_meta("alto") + 0.9 * sin(t * 0.16 + float(n.get_meta("fase")))

# --- La piedra ---

## Cada pieza se dibuja en tres veces, según lo al norte que esté: menos órdenes que por salas, y la que queda detrás no cuesta.
func _muros() -> void:
	var mitades := {}
	var pon := func(pieza: String, t: Transform3D):
		var k := pieza + (("|sur" if t.origin.z > 40.0 else "|medio" if t.origin.z > -30.0 else "|norte"))
		mitades.get_or_add(k, []).append(t)
	for n in _p["SALAS"]:
		var s: Array = _p["SALAS"][n]
		var caben: int = roundi(TAU * (s[1] + 0.1) / 4.0)
		var ancho: float = TAU * (s[1] + 0.1) / caben / 4.0
		for i in caben:
			var a := TAU * i / caben + PI / 2.0
			var u := Vector2.from_angle(a)
			var c: Vector2 = s[0] + u * (s[1] + 0.1)
			if n in _p["ESTANTES"]:
				if not _hueco(n, c, 2.3) and i % 3 != 2:
					pon.call("relicario", _de_pie(c, -PI / 2.0 - a, s[2], Vector3.ONE))
					_caja(c, PI / 2.0 - a, s[2], Vector3(3.6, 5.2, 1.0), true)
				elif not _hueco(n, c, 1.9):
					pon.call("pretil", _de_pie(c, PI / 2.0 - a, s[2], Vector3(ancho, 1, 1)))
					_caja(c, PI / 2.0 - a, s[2], Vector3(4.0 * ancho, 2.4, 0.7), false)
			elif not _hueco(n, c, 1.9):
				var fuera: bool = n in _p["ALTAS"] and u.dot((s[0] as Vector2).normalized()) > 0.25
				var alto: bool = fuera and i % 3 != 1
				pon.call("muro" if alto else "pretil", _de_pie(c, PI / 2.0 - a, s[2], Vector3(ancho, 1, 1)))
				_caja(c, PI / 2.0 - a, s[2], Vector3(4.0 * ancho, 4.5 if alto else 2.4, 0.7), alto)
			var e: Vector2 = s[0] + Vector2.from_angle(a + PI / caben) * (s[1] + 0.1)
			if i % 2 == 0 and not _hueco(n, e, 0.8) and not n in _p["SIN_COLUMNAS"]:
				var rota: bool = (i * 7 + int(s[1])) % 5 < 2 or n in _p["ROTAS"] and i % 4 == 0
				pon.call("columna_rota" if rota else "columna", _de_pie(e, a + i, s[2], Vector3.ONE))
				_poste(Vector3(e.x, s[2] - 1.0, e.y), 0.6, 5.0)
	for l in _p["PASOS"]:
		var n := maxi(1, roundi(l[0].distance_to(l[1]) / 4.0))
		for k in n:
			var a: Vector2 = l[0].lerp(l[1], float(k) / n)
			var b: Vector2 = l[0].lerp(l[1], float(k + 1) / n)
			var a3 := Vector3(a.x, _piso(a), a.y)
			var b3 := Vector3(b.x, _piso(b), b.y)
			pon.call("pretil", Transform3D(Basis((b3 - a3) / 4.0, Vector3.UP, Vector3(-(b - a).y, 0, (b - a).x).normalized()), (a3 + b3) / 2.0))
			_caja((a + b) / 2.0, -(b - a).angle(), (a3.y + b3.y) / 2.0, Vector3(a.distance_to(b), 3.0, 0.5), false)
	for q in _p["TRAMOS"]:
		for k in q[2]:
			var c: Vector2 = q[0] + q[1] * (4.0 * k + 2.0)
			var abajo: Vector2 = q[0] + q[1] * 4.0 * k
			pon.call("peldanos", Transform3D(Basis(Vector3.UP, atan2(-q[1].x, -q[1].y)), Vector3(c.x, roundf(terreno.altura(abajo.x, abajo.y) / 2.0) * 2.0 + 0.07, c.y)))
	for k: String in mitades:
		_repetir(k.get_slice("|", 0), mitades[k])

## La altura en el eje del paso: junto al borde, el terreno ya cae.
func _piso(p: Vector2) -> float:
	if absf(absf(p.x) - _p.get("LADO", INF)) < 4.0:
		return terreno.altura(signf(p.x) * _p["LADO"], p.y)
	return terreno.altura(0.0, p.y) if absf(p.x) < 5.0 else terreno.altura(p.x, _p["EJES"][0] if p.y > 0.0 else _p["EJES"][1])

func _de_pie(p: Vector2, giro: float, y: float, tam: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, giro) * Basis.from_scale(tam), Vector3(p.x, y, p.y))

func _hueco(sala: String, p: Vector2, margen: float) -> bool:
	var s: Array = _p["SALAS"][sala]
	for h in _p["HUECOS"][sala]:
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

func _islas() -> void:
	for f in _p["ISLAS"]:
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
