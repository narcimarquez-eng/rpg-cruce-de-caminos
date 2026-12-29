class_name Ajustes
extends Node
## Preferencias del jugador. Se guardan en el dispositivo.

signal cambia

const ARCHIVO := "user://ajustes.cfg"
const DE_FABRICA := {"musica": 0.7, "efectos": 0.9, "camara": 1.0, "calidad": 0, "fps": false}
var _v := DE_FABRICA.duplicate()

func _init() -> void:
	var c := ConfigFile.new()
	if c.load(ARCHIVO) == OK:
		for k in DE_FABRICA:
			var v = c.get_value("ajustes", k, DE_FABRICA[k])
			if typeof(v) == typeof(DE_FABRICA[k]):
				_v[k] = v

func leer(k: String) -> Variant:
	return _v[k]

func poner(k: String, valor: Variant) -> void:
	_v[k] = valor
	cambia.emit()

func guardar() -> void:
	var c := ConfigFile.new()
	for k in _v:
		c.set_value("ajustes", k, _v[k])
	c.save(ARCHIVO)
