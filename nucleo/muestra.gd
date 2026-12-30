class_name Muestra
## Ir derecho a un mapa desde la portada, para verlo y medir los fps. La partida guardada no se toca. Solo datos, y cómo se monta.

static var activa := false
static var quien := "darian"
static var donde := Vector2.INF        ## dónde se aparece, si no es la entrada del mapa

## `paso`: en qué momento de la historia (si falta, con todo hecho). `en`: dónde se aparece.
const SITIOS := {
	"plaza": {"nombre": "El cruce: la plaza", "mapa": "cruce", "en": Vector2(27, -31)},
	"bosque": {"nombre": "El cruce: el bosque", "mapa": "cruce", "en": Vector2(-18, -34)},
	"granja": {"nombre": "El cruce: la granja", "mapa": "cruce", "en": Vector2(56, 22)},
	"calallave": {"nombre": "Calallave: el puerto", "mapa": "calallave", "en": Vector2(2, 2)},
	"altaguarda": {"nombre": "Altaguarda: la fortaleza", "mapa": "altaguarda", "en": Vector2(0, 22)},
	"cantalba": {"nombre": "Cantalba: el Árbol Madre", "mapa": "cantalba", "en": Vector2(3, 3)},
	"claraluz": {"nombre": "Claraluz: el lago", "mapa": "claraluz", "en": Vector2(18, 15.5)},
	"cascada": {"nombre": "Valle: la cascada", "mapa": "valle", "en": Vector2(-59, 15)},
	"fuego": {"nombre": "Valle: el bosque en llamas", "mapa": "valle", "paso": Mision.Paso.COMPUERTAS, "van": 2, "en": Vector2(15, 19.5)},
	"torre": {"nombre": "Valle: pelea en la torre", "mapa": "valle", "paso": Mision.Paso.UMBRAS, "van": 3, "en": Vector2(1.5, -68)},
	"escalera": {"nombre": "La Escalera: la sala de los Doce", "mapa": "umbral", "paso": Mision.Paso.DOCE, "van": 3, "en": Vector2(0, 27)},
	"noche": {"nombre": "La Escalera: el paso oscuro", "mapa": "umbral", "paso": Mision.Paso.CANTO, "van": 3, "en": Vector2(-33, 17)},
	"vharek": {"nombre": "La Escalera: pelea final", "mapa": "umbral", "paso": Mision.Paso.VHAREK, "van": 3, "en": Vector2(0, -99)},
	"calzada": {"nombre": "La Cumbre: el viento", "mapa": "cumbre", "paso": Mision.Paso.ALIENTO, "van": 3, "en": Vector2(0, 104)},
	"almacen": {"nombre": "La Cumbre: el almacén", "mapa": "cumbre", "paso": Mision.Paso.BALANZA, "van": 3, "en": Vector2(0, 27)},
	"coloso": {"nombre": "La Cumbre: el Coloso", "mapa": "cumbre", "paso": Mision.Paso.COLOSO, "van": 3, "en": Vector2(0, -13.5)},
}

## Una partida que no se guarda, ya con oficio y armadura para lo que se va a ver.
static func montar(cual: String) -> Partida:
	var s: Dictionary = SITIOS[cual]
	var p := Partida.nueva(quien, s.get("paso", Mision.Paso.MAESTRIA), false)
	p.mapa = s["mapa"]
	p.capitulo = 8 if s["mapa"] == "cumbre" else 7 if s["mapa"] == "umbral" else 6 if "paso" in s else Mision.ULTIMO_CAPITULO
	p.grado = "SR" if s["mapa"] == "cumbre" or not "paso" in s else "A" if s["mapa"] == "umbral" else "B"
	p.conocidos = Heroes.ORDEN.filter(func(h): return h != quien)
	p.aliado = p.conocidos[0]
	p.juntos = p.conocidos.slice(0, s.get("van", 0))
	p.reliquias = Reliquias.TODAS.keys()
	for i in 4:
		p.oficio.ascender()
	p.oficio.ganar(12000)
	for i in 5:
		for d in Oficio.DOTES:
			p.oficio.mejorar(d)
	donde = s["en"]
	activa = true
	return p
