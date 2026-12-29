class_name Calidad
extends Node
## Vigila la fluidez: si los fps se quedan bajos, baja un escalón la hierba y la resolución 3D;
## si sobran un buen rato, lo recupera. El escalón que no aguanta no se vuelve a probar.
## La interfaz sigue siempre nítida.

const ESCALONES := [[1.0, 1.0], [0.6, 0.9], [0.35, 0.8], [0.35, 0.68], [0.2, 0.58]]     ## [hierba, resolución]
const MINIMO := 38.0
const PERIODO := 2.5
const SOBRA := 55.0           ## con estos fps…
const PACIENCIA := 4          ## …durante estos periodos seguidos, sube
var pasto: Pasto
var _nivel := 0
var _techo := 0         ## hasta dónde se puede subir
var _buenos := 0
var _subio := false
var modo := 0:                  ## 0 automática, 1 alta, 2 media, 3 baja
	set(v):
		if v != modo:
			modo = v
			_aplicar([0, 0, 2, 4][v])
			_techo = 0
			_buenos = 0
			_subio = false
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
		medir(_n / _t)
		_t = 0.0
		_n = 0

func medir(fps: float) -> void:
	_buenos = _buenos + 1 if fps >= SOBRA else 0
	if fps < MINIMO and _nivel < ESCALONES.size() - 1:
		if _subio:
			_techo = _nivel + 1
		_subio = false
		_aplicar(_nivel + 1)
	elif _buenos >= PACIENCIA and _nivel > _techo:
		_buenos = 0
		_subio = true
		_aplicar(_nivel - 1)

func _aplicar(n: int) -> void:
	_nivel = n
	pasto.cantidad(ESCALONES[n][0])
	get_viewport().scaling_3d_scale = ESCALONES[n][1]
