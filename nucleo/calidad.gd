class_name Calidad
extends Node
## Vigila la fluidez: si los fps se quedan bajos, baja un escalón la resolución 3D (la interfaz sigue nítida).

const ESCALONES: Array[float] = [1.0, 0.85, 0.7, 0.58]
const MINIMO := 38.0
const PERIODO := 2.5
var _nivel := 0
var _t := -8.0          ## margen para la carga inicial
var _n := 0

func _process(d: float) -> void:
	_t += d
	if _t < 0.0:
		return
	_n += 1
	if _t >= PERIODO:
		if _n / _t < MINIMO and _nivel < ESCALONES.size() - 1:
			_nivel += 1
			get_viewport().scaling_3d_scale = ESCALONES[_nivel]
		_t = 0.0
		_n = 0
