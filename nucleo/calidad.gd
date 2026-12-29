class_name Calidad
extends Node
## Vigila la fluidez: si los fps se quedan bajos, baja un escalón la hierba y la resolución 3D.
## La interfaz sigue siempre nítida.

const ESCALONES := [[1.0, 1.0], [0.6, 0.9], [0.35, 0.8], [0.35, 0.68], [0.2, 0.58]]     ## [hierba, resolución]
const MINIMO := 38.0
const PERIODO := 2.5
var pasto: Pasto
var _nivel := 0
var modo := 0:                  ## 0 automática, 1 alta, 2 media, 3 baja
	set(v):
		if v != modo:
			modo = v
			_aplicar([0, 0, 2, 4][v])
			_t = 0.0
			_n = 0
var _t := -3.0          ## margen tras levantarse el velo de carga
var _n := 0

func _process(d: float) -> void:
	_t += d
	if _t < 0.0 or modo > 0:
		return
	_n += 1
	if _t >= PERIODO:
		if _n / _t < MINIMO and _nivel < ESCALONES.size() - 1:
			_aplicar(_nivel + 1)
		_t = 0.0
		_n = 0

func _aplicar(n: int) -> void:
	_nivel = n
	pasto.cantidad(ESCALONES[n][0])
	get_viewport().scaling_3d_scale = ESCALONES[n][1]
