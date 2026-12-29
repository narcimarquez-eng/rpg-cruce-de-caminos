class_name Terreno
extends Node3D
## Terreno de un mapa: 128 m jugables en trozos de 16 m, colinas lejanas y colisión.
## Los datos los genera herramientas/generar_terreno.py.

const LADO := 128.0
const N := 257
const CELDA := 0.5
const TROZO := 16.0

static var mar := -INF          ## nivel del agua; sin mar, ninguno

@export_dir var carpeta := "res://assets/terreno"
@export var arena := false      ## el canal alfa de la máscara es playa, y hay mar en y = 0
@export var rodadas := true     ## fuera de los pueblos, los caminos son dos rodadas entre la hierba
var placa := Vector3.ZERO       ## agua que se pisa: x, z, radio
var alturas: ImageTexture
var alturas_lejos: ImageTexture
var datos: PackedFloat32Array
var _lejos: PackedFloat32Array
var _control: Image

func _ready() -> void:
	mar = 0.0 if arena else -INF
	datos = _leer("altura_cerca.bin")
	_lejos = _leer("altura_lejos.bin")
	_control = (load(carpeta + "/control.png") as Texture2D).get_image()
	alturas = _textura(datos, N)
	var mat := GestorMateriales.terreno(self, alturas, CELDA, 0.0)
	var malla := PlaneMesh.new()
	malla.size = Vector2(TROZO, TROZO)
	malla.subdivide_width = int(TROZO / CELDA) - 1
	malla.subdivide_depth = malla.subdivide_width
	malla.material = mat
	var n := int(LADO / TROZO)
	for j in n:
		for i in n:
			var c := Vector3((i + 0.5) * TROZO - LADO / 2, 0, (j + 0.5) * TROZO - LADO / 2)
			_malla(malla, c, _caja(c))
	alturas_lejos = _textura(_lejos, 129)
	var lejos := PlaneMesh.new()
	lejos.size = Vector2(512, 512)
	lejos.subdivide_width = 127
	lejos.subdivide_depth = 127
	lejos.material = GestorMateriales.terreno(self, alturas_lejos, 4.0, LADO / 2)
	_malla(lejos, Vector3.ZERO, AABB(Vector3(-256, -20, -256), Vector3(512, 90, 512)))
	_colision()

## Altura del suelo en metros, interpolada.
func altura(x: float, z: float) -> float:
	var u := clampf((x + LADO / 2) / CELDA, 0, N - 1.001)
	var v := clampf((z + LADO / 2) / CELDA, 0, N - 1.001)
	var i := int(u)
	var j := int(v)
	var a := lerpf(datos[j * N + i], datos[j * N + i + 1], u - i)
	var b := lerpf(datos[(j + 1) * N + i], datos[(j + 1) * N + i + 1], u - i)
	return lerpf(a, b, v - j)

## Donde se pone algo de pie: el suelo o, en la poza parada, el agua.
func piso(x: float, z: float) -> float:
	return maxf(altura(x, z), 0.0) if placa.z > 0.0 and Vector2(x - placa.x, z - placa.y).length() < placa.z else altura(x, z)

## También fuera de la zona jugable, hasta 256 m del cruce.
func altura_mundo(x: float, z: float) -> float:
	if maxf(absf(x), absf(z)) < LADO / 2:
		return altura(x, z)
	var u := clampf(x / 4.0 + 64.0, 0, 127.99)
	var v := clampf(z / 4.0 + 64.0, 0, 127.99)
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

func _malla(m: Mesh, p: Vector3, caja: AABB) -> void:
	var o := MeshInstance3D.new()
	o.mesh = m
	o.position = p
	o.custom_aabb = caja
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)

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
	f.map_width = N
	f.map_depth = N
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
