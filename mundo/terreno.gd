class_name Terreno
extends Node3D
## Terreno de un mapa: 128 o 256 m jugables en trozos de 16 m, colinas lejanas y colisión.
## Los datos los genera herramientas/generar_terreno.py.

const CELDA := 0.5
const TROZO := 16.0
const DETALLE := 80.0          ## en los mapas grandes, más allá los trozos llevan una malla más sencilla

static var mar := -INF          ## nivel del agua; sin mar, ninguno

@export var lado := 128.0       ## 128 o 256: lo que se puede andar, de punta a punta
var media := 64.0
var n := 257                    ## muestras de altura por lado
var celda_lejos := 4.0
static var actual: Terreno       ## el del mapa en el que se está
@export var hondo := -INF       ## por debajo de aquí no se ve nada: lo tapa la niebla, y no hay campo lejano
@export var mustio := 0.0        ## cuánto le falta el sol a la hierba
@export_dir var carpeta := "res://assets/terreno"
@export var arena := false      ## el canal alfa de la máscara es playa, y hay mar en y = 0
@export var salina := Vector4.ZERO      ## x, z, medio ancho, medio fondo: ahí la arena está cubierta de sal
@export var rodadas := true     ## fuera de los pueblos, los caminos son dos rodadas entre la hierba
var placa := Vector3.ZERO       ## agua que se pisa: x, z, radio
var alturas: ImageTexture
var alturas_lejos: ImageTexture
var datos: PackedFloat32Array
var _lejos: PackedFloat32Array
var _control: Image

func _ready() -> void:
	actual = self
	media = lado / 2.0
	n = int(lado / CELDA) + 1
	celda_lejos = lado / 32.0
	mar = 0.0 if arena else -INF
	datos = _leer("altura_cerca.bin")
	_lejos = _leer("altura_lejos.bin")
	_control = (load(carpeta + "/control.png") as Texture2D).get_image()
	alturas = _textura(datos, n)
	var mat := GestorMateriales.terreno(self, alturas, CELDA, 0.0)
	var malla := PlaneMesh.new()
	malla.size = Vector2(TROZO, TROZO)
	malla.subdivide_width = int(TROZO / CELDA) - 1
	malla.subdivide_depth = malla.subdivide_width
	malla.material = mat
	var sencilla := _sencilla(mat) if lado > 128.0 else null
	var trozos := int(lado / TROZO)
	for j in trozos:
		for i in trozos:
			var c := Vector3((i + 0.5) * TROZO - media, 0, (j + 0.5) * TROZO - media)
			var caja := _caja(c)
			if caja.end.y > hondo:
				var o := _malla(malla, c, caja)
				if sencilla:
					o.visibility_range_end = DETALLE
					_malla(sencilla, c, caja).visibility_range_begin = DETALLE
	alturas_lejos = _textura(_lejos, 129)
	_colision()
	if hondo > -INF:
		return
	var lejos := PlaneMesh.new()
	lejos.size = Vector2.ONE * 128.0 * celda_lejos
	lejos.subdivide_width = 127
	lejos.subdivide_depth = 127
	lejos.material = GestorMateriales.terreno(self, alturas_lejos, celda_lejos, media)
	_malla(lejos, Vector3.ZERO, AABB(Vector3(-64 * celda_lejos, -20, -64 * celda_lejos), Vector3(128 * celda_lejos, 90, 128 * celda_lejos)))

## Altura del suelo en metros, interpolada.
func altura(x: float, z: float) -> float:
	var u := clampf((x + media) / CELDA, 0, n - 1.001)
	var v := clampf((z + media) / CELDA, 0, n - 1.001)
	var i := int(u)
	var j := int(v)
	var a := lerpf(datos[j * n + i], datos[j * n + i + 1], u - i)
	var b := lerpf(datos[(j + 1) * n + i], datos[(j + 1) * n + i + 1], u - i)
	return lerpf(a, b, v - j)

## Donde se pone algo de pie: el suelo o, en la poza parada, el agua.
func piso(x: float, z: float) -> float:
	return maxf(altura(x, z), 0.0) if placa.z > 0.0 and Vector2(x - placa.x, z - placa.y).length() < placa.z else altura(x, z)

## Si andar hacia ahí es caerse: el suelo baja más que una escalera. Solo donde hay vacío.
static func al_vacio(p: Vector3, hacia: Vector3) -> bool:
	return actual != null and actual.hondo > -INF and actual.altura(p.x + hacia.x * 1.5, p.z + hacia.z * 1.5) < p.y - 1.4

## Si ahí no se hace pie: es la ladera del vacío.
static func despena(p: Vector3) -> bool:
	if actual == null or actual.hondo == -INF:
		return false
	var a := actual.altura(p.x, p.z)
	return a < p.y - 1.4 or Vector2(actual.altura(p.x + 0.5, p.z) - actual.altura(p.x - 0.5, p.z), actual.altura(p.x, p.z + 0.5) - actual.altura(p.x, p.z - 0.5)).length() > 1.0

## También fuera de la zona jugable, hasta donde llegan las colinas.
func altura_mundo(x: float, z: float) -> float:
	if maxf(absf(x), absf(z)) < media:
		return altura(x, z)
	var u := clampf(x / celda_lejos + 64.0, 0, 127.99)
	var v := clampf(z / celda_lejos + 64.0, 0, 127.99)
	var i := int(u)
	var j := int(v)
	return lerpf(lerpf(_lejos[j * 129 + i], _lejos[j * 129 + i + 1], u - i),
			lerpf(_lejos[(j + 1) * 129 + i], _lejos[(j + 1) * 129 + i + 1], u - i), v - j)

## Máscaras del suelo: r = distancia al camino / 6 m, g = roca, b = bosque, a = explanada.
func zona(x: float, z: float) -> Color:
	return _control.get_pixel(clampi(int((x + 128) * 4), 0, 1023), clampi(int((z + 128) * 4), 0, 1023))

## Cómo suenan los pasos ahí.
func suena(x: float, z: float) -> String:
	var c := zona(x, z)
	return "piedra" if (c.r * 6.0 < 1.3 and not rodadas) or (c.a > 0.5 and not arena) else "hierba"

func _leer(nombre: String) -> PackedFloat32Array:
	return FileAccess.get_file_as_bytes(carpeta + "/" + nombre).to_float32_array()

func _textura(d: PackedFloat32Array, lado: int) -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(lado, lado, false, Image.FORMAT_RF, d.to_byte_array()))

func _malla(m: Mesh, p: Vector3, caja: AABB) -> MeshInstance3D:
	var o := MeshInstance3D.new()
	o.mesh = m
	o.position = p
	o.custom_aabb = caja
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
	return o

## Un trozo con celdas de 2 m y un faldón que tapa la rendija con el vecino detallado.
func _sencilla(mat: Material) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(-1, 10):
		for i in range(-1, 10):
			var p := Vector2(clampi(i, 0, 8), clampi(j, 0, 8)) * 2.0 - Vector2(8, 8)
			s.add_vertex(Vector3(p.x, -1.2 if i in [-1, 9] or j in [-1, 9] else 0.0, p.y))
	for j in 10:
		for i in 10:
			var a := j * 11 + i
			for k in [a, a + 1, a + 11, a + 1, a + 12, a + 11]:
				s.add_index(k)
	s.set_material(mat)
	return s.commit()

func _caja(c: Vector3) -> AABB:
	var lo := INF
	var hi := -INF
	for z in range(-8, 9, 2):
		for x in range(-8, 9, 2):
			var h := altura(c.x + x, c.z + z)
			lo = minf(lo, h)
			hi = maxf(hi, h)
	return AABB(Vector3(-TROZO / 2, lo - 1, -TROZO / 2), Vector3(TROZO, hi - lo + 2, TROZO))

func _colision() -> void:
	var f := HeightMapShape3D.new()
	f.map_width = n
	f.map_depth = n
	var esc := PackedFloat32Array(datos)   # la forma mide 1 m por celda: se escala entera
	for i in esc.size():
		esc[i] /= CELDA
	f.map_data = esc
	var c := CollisionShape3D.new()
	c.shape = f
	c.scale = Vector3.ONE * CELDA
	var s := StaticBody3D.new()
	s.add_child(c)
	add_child(s)
