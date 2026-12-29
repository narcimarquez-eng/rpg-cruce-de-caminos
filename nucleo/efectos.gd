class_name Efectos
extends Node
## Traduce lo que hacen los personajes en sonido, polvo, chispas, temblor y pausa de impacto.

var _j: Juego

func unir(j: Juego) -> void:
	_j = j
	j.jugador.hace.connect(_aren)
	j.jugador.acierto.connect(_acierto)
	j.jugador.herido.connect(_herido)
	j.orco.hace.connect(_drogath)

func _suelo(p: Vector3) -> String:
	var z := _j.terreno.zona(p.x, p.z)
	return "piedra" if z.r * 6.0 < 1.3 or z.a > 0.5 else "hierba"

func _aren(que: String) -> void:
	var p := _j.jugador.global_position
	var s := _j.sonido
	var piso := "paso_" + _suelo(p)
	match que:
		"paso":
			s.en(piso, p, -14.0)
		"carrera":
			s.en(piso, p, -8.0)
			s.en("armadura", p, -20.0)
			if piso == "paso_piedra":
				_j.particulas.polvo(p, 0.25)
		"salto":
			s.en("armadura", p, -12.0)
		"aterriza":
			s.en(piso, p, -3.0, 0.85)
			s.en("armadura", p, -9.0)
			_j.particulas.polvo(p, 0.7)
		"esquiva":
			s.en("aire", p, -9.0, 0.6)
			s.en("armadura", p, -9.0)
			_j.particulas.polvo(p, 0.8)
		"tajo":
			s.en("aire", p + Vector3.UP, -3.0, 0.8)

func _acierto(fuerte: bool, donde: Vector3) -> void:
	_j.sonido.en("golpe", donde, 0.0, 0.85 if fuerte else 1.0)
	_j.sonido.en("choque", donde, -9.0 if fuerte else -14.0)
	_j.particulas.chispas(donde, donde - _j.jugador.global_position - Vector3.UP, fuerte)
	_j.camara.sacudir(0.09 if fuerte else 0.05)
	_congelar(0.09 if fuerte else 0.05)

func _herido() -> void:
	var p := _j.jugador.global_position + Vector3.UP
	_j.sonido.en("golpe", p, 0.0, 0.8)
	_j.sonido.en("aren_duele" if _j.jugador.vida.viva() else "aren_muere", p, -3.0)
	_j.camara.sacudir(0.13)
	_congelar(0.07)

func _drogath(que: String) -> void:
	var o := _j.orco
	var p := o.global_position
	var s := _j.sonido
	match que:
		"ve":
			s.en("orco_ve", p, 2.0)
		"amaga":
			s.en("orco", p, -4.0)
		"tajo":
			var f := Vector3(sin(o.modelo.rotation.y), 0, cos(o.modelo.rotation.y))
			s.en("aire", p, 0.0, 0.5)
			s.en("golpe", p, -8.0, 0.6)
			_j.particulas.polvo(p + f * 1.5, 1.0)
		"paso":
			s.en("paso_" + _suelo(p), p, -2.0, 0.6)
			_j.particulas.polvo(p, 0.35)
		"duele":
			s.en("orco_duele", p)
		"muere":
			s.en("orco_muere", p, 2.0)
			await get_tree().create_timer(0.9).timeout
			_j.particulas.polvo(p, 1.6)
			_j.camara.sacudir(0.08)

## Los golpes se notan: el tiempo casi se detiene un instante.
func _congelar(t: float) -> void:
	Engine.time_scale = 0.08
	await get_tree().create_timer(t, true, false, true).timeout
	Engine.time_scale = 1.0
