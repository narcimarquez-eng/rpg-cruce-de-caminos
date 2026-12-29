class_name Barra
extends Control
## Barra de vida: la pérdida reciente se queda un instante en claro.

var color := Color(0.62, 0.13, 0.10)
var estela := true             ## la de experiencia no la lleva
var valor := 1.0
var _rastro := 1.0

func poner(actual: float, tope: float) -> void:
	valor = actual / tope
	_rastro = maxf(_rastro, valor) if estela else valor
	queue_redraw()

func _process(d: float) -> void:
	if _rastro > valor:
		_rastro = move_toward(_rastro, valor, d * 0.45)
		queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r.grow(3), Color(0.10, 0.08, 0.07, 0.75))
	draw_rect(Rect2(0, 0, size.x * _rastro, size.y), Color(0.93, 0.78, 0.50))
	draw_rect(Rect2(0, 0, size.x * valor, size.y), color)
	draw_rect(Rect2(0, 0, size.x * valor, size.y * 0.35), Color(1, 1, 1, 0.14))
	draw_rect(r.grow(3), Color(0.80, 0.66, 0.42, 0.85), false, 2.0)
