class_name Partida
extends RefCounted
## Lo que se guarda de la aventura: quién la vive, por dónde va y qué lleva puesto.

const ARCHIVO := "user://partida.cfg"
var heroe := "darian"
var paso := 0
var grado := ""                ## "" = ropa de casa; "D" = primera armadura
var oficio := Oficio.new()
var guarda := true             ## las pruebas no escriben en el disco

static func nueva(quien: String, desde := 0, en_disco := true) -> Partida:
	var p := Partida.new()
	p.heroe = quien
	p.oficio.heroe = quien
	p.paso = desde
	p.guarda = en_disco
	return p

## La partida guardada, o null si no hay ninguna que valga.
static func leer() -> Partida:
	var c := ConfigFile.new()
	if c.load(ARCHIVO) != OK:
		return null
	var quien := str(c.get_value("partida", "heroe", ""))
	var n: Variant = c.get_value("partida", "paso", -1)
	if not quien in Heroes.DATOS or not n is int or n < 0 or n >= Mision.Paso.size():
		return null
	var p := nueva(quien, n)
	p.grado = "D" if str(c.get_value("partida", "grado", "")) == "D" else ""
	p.oficio.leer(c)
	return p

func escribir() -> void:
	if not guarda:
		return
	var c := ConfigFile.new()
	c.set_value("partida", "heroe", heroe)
	c.set_value("partida", "paso", paso)
	c.set_value("partida", "grado", grado)
	oficio.guardar(c)
	c.save(ARCHIVO)
