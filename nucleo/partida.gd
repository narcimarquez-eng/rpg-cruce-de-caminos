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
var conocidos: Array = []      ## los que se han unido alguna vez
var juntos: Array = []         ## los que van con él en el Valle Quieto, donde caben todos
var reliquias: Array = []      ## ver Reliquias
var promesas: Array = []       ## los pueblos que ya han hecho la suya (capítulo VIII)
var recados := {}              ## cuántos pasos lleva de cada uno
var guarda := true             ## las pruebas no escriben en el disco

static func nueva(quien: String, desde := 0, en_disco := true) -> Partida:
	var p := Partida.new()
	p.heroe = quien
	p.oficio.heroe = quien
	p.paso = desde
	p.guarda = en_disco
	return p

## Una aventura desde el principio: cada héroe empieza en su pueblo.
static func comienzo(quien: String, en_disco := true) -> Partida:
	var p := nueva(quien, {"zuri": Mision.Paso.PRO_MADRE, "darian": Mision.Paso.DA_PADRE, "aelis": Mision.Paso.AE_ORIANA, "lyra": Mision.Paso.LY_VIOLANTE}.get(quien, Mision.Paso.LLEGADA), en_disco)
	p.mapa = {"zuri": "calallave", "darian": "altaguarda", "aelis": "cantalba", "lyra": "claraluz"}.get(quien, "cruce")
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
	p.grado = g if g in ["D", "C", "B", "A", "SR"] else ""
	var m := str(c.get_value("partida", "mapa", "cruce"))
	p.mapa = m if m in Mapas.TODOS else "cruce"
	var k: Variant = c.get_value("partida", "capitulo", 1)
	p.capitulo = clampi(k, 1, Mision.ULTIMO_CAPITULO) if k is int else 1
	var a := str(c.get_value("partida", "aliado", ""))
	p.aliado = a if a in Heroes.DATOS and a != quien else ""
	for h in _lista(c, "conocidos") + [p.aliado]:
		if h in Heroes.DATOS and h != quien and not h in p.conocidos:
			p.conocidos.append(h)
	for h in _lista(c, "juntos"):
		if h in Heroes.DATOS and h != quien and not h in p.juntos:
			p.juntos.append(h)
	for h in _lista(c, "reliquias"):
		if h in Reliquias.TODAS:
			p.reliquias.append(h)
	for m2 in _lista(c, "promesas"):
		if m2 in Guardado.PUEBLOS and not m2 in p.promesas:
			p.promesas.append(m2)
	for r in Recados.TODOS:
		var v: Variant = c.get_value("recados", r, 0)
		if v is int and v > 0:
			p.recados[r] = mini(v, Recados.TODOS[r]["pasos"].size())
	p.oficio.leer(c)
	return p

static func _lista(c: ConfigFile, clave: String) -> Array:
	var v: Variant = c.get_value("partida", clave, [])
	return v if v is Array else []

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
	c.set_value("partida", "conocidos", conocidos)
	c.set_value("partida", "juntos", juntos)
	c.set_value("partida", "reliquias", reliquias)
	c.set_value("partida", "promesas", promesas)
	for r in recados:
		c.set_value("recados", r, recados[r])
	oficio.guardar(c)
	c.save(ARCHIVO)
