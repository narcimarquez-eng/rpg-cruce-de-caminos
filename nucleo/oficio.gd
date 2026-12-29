class_name Oficio
extends RefCounted
## La profesión del héroe: experiencia, niveles, dotes que mejora con sus puntos y rango en su gremio.

signal cambia
signal sube(nivel: int)

const DOTES := {
	"fuerza": {"nombre": "Fuerza", "dice": "+6 % de daño"},
	"vigor": {"nombre": "Vigor", "dice": "+10 de vida"},
	"temple": {"nombre": "Temple", "dice": "−5 % del daño que recibes"},
	"ingenio": {"nombre": "Ingenio", "dice": "Habilidades: +6 % de daño y −6 % de espera"},
}
const TOPE_DOTE := 10
const TOPES := [2, 5, 8, 11, 20, 30]              ## nivel máximo en cada rango: para seguir hay que ascender
const HABILIDADES := [1, 1, 2, 2, 3, 3]          ## cuántas se conocen en cada rango
const RANGOS := {
	"darian": ["Sin oficio", "Escudero", "Caballero", "Paladín", "Maestro del Yunque", "Guardián del Umbral"],
	"aelis": ["Sin oficio", "Batidora", "Cazadora", "Rastreadora mayor", "Ojo del Halcón", "Guardiana del Umbral"],
	"zuri": ["Sin oficio", "Acechadora", "Sombra", "Filo nocturno", "Garra del Halcón", "Guardiana del Umbral"],
	"lyra": ["Sin oficio", "Aprendiz del Velo", "Tejedora de luz", "Hechicera", "Guarda del Velo", "Guardiana del Umbral"],
}

var heroe := "darian"
var nivel := 1
var experiencia := 0
var puntos := 0
var rango := 0
var rondas := 0                ## trabajos hechos ya como maestro
var dotes := {"fuerza": 0, "vigor": 0, "temple": 0, "ingenio": 0}

func titulo() -> String:
	return RANGOS[heroe][rango]

func falta() -> int:
	return 30 + 20 * nivel

func en_tope() -> bool:
	return nivel >= TOPES[rango]

func ganar(cuanta: int) -> void:
	experiencia += cuanta
	_crecer()

func ascender() -> void:
	rango = mini(rango + 1, TOPES.size() - 1)
	puntos += 1
	_crecer()

func mejorar(dote: String) -> bool:
	if puntos <= 0 or dotes[dote] >= TOPE_DOTE:
		return false
	puntos -= 1
	dotes[dote] += 1
	cambia.emit()
	return true

func _crecer() -> void:
	while experiencia >= falta() and not en_tope():
		experiencia -= falta()
		nivel += 1
		puntos += 1
		sube.emit(nivel)
	if en_tope():
		experiencia = mini(experiencia, falta())      # lo ganado de más espera al ascenso
	cambia.emit()

# Lo que el oficio cambia en el héroe
func dano() -> float: return 1.0 + 0.06 * dotes["fuerza"] + 0.05 * rango
func vida() -> float: return 10.0 * dotes["vigor"] + 8.0 * rango
func aguante() -> float: return 1.0 - 0.05 * dotes["temple"]
func poder() -> float: return 1.0 + 0.06 * dotes["ingenio"]
func espera() -> float: return (1.0 - 0.06 * dotes["ingenio"]) * (0.8 if es_guardian() else 1.0)
## El último rango: todas sus habilidades vuelven antes.
func es_guardian() -> bool: return rango == TOPES.size() - 1

func guardar(c: ConfigFile) -> void:
	for n in ["nivel", "experiencia", "puntos", "rango", "rondas"]:
		c.set_value("oficio", n, get(n))
	for d in dotes:
		c.set_value("dotes", d, dotes[d])

## Lo que falte o no valga en el archivo se queda como al empezar.
func leer(c: ConfigFile) -> void:
	var topes := {"nivel": TOPES[-1], "experiencia": 9999, "puntos": 99, "rango": TOPES.size() - 1, "rondas": 9999}
	for n in topes:
		var v: Variant = c.get_value("oficio", n, get(n))
		if v is int:
			set(n, clampi(v, get(n) if n == "nivel" else 0, topes[n]))
	for d in dotes:
		var v: Variant = c.get_value("dotes", d, 0)
		dotes[d] = clampi(v, 0, TOPE_DOTE) if v is int else 0
