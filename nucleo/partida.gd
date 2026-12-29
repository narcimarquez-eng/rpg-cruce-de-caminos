class_name Partida
extends RefCounted
## Lo que se guarda de la aventura: quién la vive, por dónde va y qué lleva puesto.

const ARCHIVO := "user://partida.cfg"
var heroe := "darian"
var paso := 0
var grado := ""                ## "" = ropa de casa; "D" = primera armadura
var oficio := Oficio.new()
var mapa := "cruce"
var capitulo := 1              ## el que se está viviendo; el II es Calallave
var aliado := ""               ## qué otro héroe le acompaña
var recados := {}              ## cuántos pasos lleva de cada uno
var guarda := true             ## las pruebas no escriben en el disco

static func nueva(quien: String, desde := 0, en_disco := true) -> Partida:
	var p := Partida.new()
	p.heroe = quien
	p.oficio.heroe = quien
	p.paso = desde
	p.guarda = en_disco
	return p

## Una aventura desde el principio: quien ya tiene su pueblo hecho empieza en él.
static func comienzo(quien: String, en_disco := true) -> Partida:
	var p := nueva(quien, Mision.Paso.PRO_MADRE if quien == "zuri" else Mision.Paso.LLEGADA, en_disco)
	p.mapa = "calallave" if quien == "zuri" else "cruce"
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
	var g := str(c.get_value("partida", "grado", ""))
	p.grado = g if g in ["D", "C"] else ""
	var m := str(c.get_value("partida", "mapa", "cruce"))
	p.mapa = m if m in Mapas.TODOS else "cruce"
	var k: Variant = c.get_value("partida", "capitulo", 1)
	p.capitulo = clampi(k, 1, 2) if k is int else 1
	var a := str(c.get_value("partida", "aliado", ""))
	p.aliado = a if a in Calallave.ALIADO and a != quien else ""
	for r in Recados.TODOS:
		var v: Variant = c.get_value("recados", r, 0)
		if v is int and v > 0:
			p.recados[r] = mini(v, Recados.TODOS[r]["pasos"].size())
	p.oficio.leer(c)
	return p

func escribir() -> void:
	if not guarda:
		return
	var c := ConfigFile.new()
	c.set_value("partida", "heroe", heroe)
	c.set_value("partida", "paso", paso)
	c.set_value("partida", "grado", grado)
	c.set_value("partida", "mapa", mapa)
	c.set_value("partida", "capitulo", capitulo)
	c.set_value("partida", "aliado", aliado)
	for r in recados:
		c.set_value("recados", r, recados[r])
	oficio.guardar(c)
	c.save(ARCHIVO)
