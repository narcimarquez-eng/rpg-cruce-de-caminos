class_name Vida
extends Node
## Puntos de vida de cualquier personaje.

signal cambia(actual: float, tope: float)
signal agotada

@export var tope := 100.0
var actual := 100.0

func _ready() -> void:
	actual = tope

func viva() -> bool:
	return actual > 0.0

func quitar(n: float) -> void:
	if not viva():
		return
	actual = maxf(actual - n, 0.0)
	cambia.emit(actual, tope)
	if actual <= 0.0:
		agotada.emit()

func curar(n: float) -> void:
	actual = minf(actual + n, tope)
	cambia.emit(actual, tope)
