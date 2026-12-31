class_name Efectos
extends Node
## Traduce lo que hacen los personajes en sonido, polvo, chispas, temblor y pausa de impacto.

var _j: Juego

func unir(j: Juego) -> void:
	_j = j
	j.jugador.hace.connect(_heroe)
	j.jugador.acierto.connect(_acierto)
	j.jugador.herido.connect(_herido)
	j.jugador.lanza.connect(_vuela)
	j.jugador.invoca.connect(func(a: Arte): a.choca.connect(_estalla))

func enemigo(e: Enemigo) -> void:
	e.hace.connect(func(que: String): _enemigo(e, que))

func _vuela(p: Proyectil) -> void:
	p.acaba.connect(func(donde: Vector3):
		if p.clase != "flecha":
			_j.particulas.fulgor(donde, p.color, p.clase != "arcana")
		if p.clase == "glacial":
			_j.particulas.polvo(donde - Vector3.UP * 0.6, 1.6, Color(0.70, 0.88, 1.0))
			_j.sonido.en("poder", donde, -4.0, 1.5))

func _estalla(donde: Vector3, fuerte: bool, color: Color) -> void:
	_j.particulas.fulgor(donde + Vector3.UP * 0.4, color, true)
	_j.particulas.polvo(donde, 1.6 if fuerte else 0.8, color.lightened(0.5))
	_j.sonido.en("golpe", donde, 0.0 if fuerte else -7.0, 0.6 if fuerte else 0.9)
	_j.camara.sacudir(0.14 if fuerte else 0.04)

func _suelo(p: Vector3) -> String:
	return _j.terreno.suena(p.x, p.z)

func _heroe(que: String) -> void:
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
			s.en("aire", p + Vector3.UP, -3.0, 1.15 if _j.jugador.heroe["arma"] == "hojas" else 0.8)
		"tiro":
			s.en("arco", p + Vector3.UP, 0.0)
		"magia":
			s.en("magia", p + Vector3.UP, -3.0)
		"habilidad":
			s.en("poder", p + Vector3.UP, -2.0)
		"cuerno":
			s.aviso("cuerno", 0.0)
			_j.interfaz.aviso("¡El Cuerno de la Guardia!", 1.8)
			_j.particulas.fulgor(p + Vector3.UP, Color(1.0, 0.8, 0.4), true)
			for k in 8:
				_j.particulas.polvo(p + Vector3(3.0, 0, 0).rotated(Vector3.UP, k * PI / 4), 1.3, Color(1.0, 0.85, 0.55))
			_j.camara.sacudir(0.12)
		"mirlo":
			s.en("trino", p + Vector3.UP * 2.5, -4.0)
			_j.particulas.fulgor(p + Vector3.UP * 1.6, Color(0.55, 1.0, 0.6), false)
		"prisma":
			_j.particulas.fulgor(p + Vector3.UP * 1.2 + _j.jugador.mirada() * 0.9, Color.from_hsv(randf(), 0.55, 1.0), false)
		"sombra":
			_j.particulas.polvo(p, 1.5, Color(0.35, 0.22, 0.5))
			_j.particulas.fulgor(p + Vector3.UP, _j.jugador.heroe["color"], true)

func _acierto(fuerte: bool, donde: Vector3) -> void:
	_j.sonido.en("golpe", donde, 0.0, 0.85 if fuerte else 1.0)
	if _j.jugador.heroe["arma"] in ["espada", "hojas"]:
		_j.sonido.en("choque", donde, -9.0 if fuerte else -14.0)
	_j.particulas.chispas(donde, donde - _j.jugador.global_position - Vector3.UP, fuerte)
	_j.camara.sacudir(0.09 if fuerte else 0.05)
	_congelar(0.09 if fuerte else 0.05)

func _herido() -> void:
	var p := _j.jugador.global_position + Vector3.UP
	_j.sonido.en("golpe", p, 0.0, 0.8)
	_j.sonido.en("aren_duele" if _j.jugador.vida.viva() else "aren_muere", p, -3.0, _j.jugador.heroe["voz"])
	_j.camara.sacudir(0.13)
	_congelar(0.07)

func _enemigo(o: Enemigo, que: String) -> void:
	var tono: float = o.f["tono"]
	var peso: float = o.f["peso"]
	var p := o.global_position
	var s := _j.sonido
	match que:
		"ve":
			s.en("orco_ve", p, 2.0, tono)
		"amaga":
			s.en("orco", p, -4.0, tono)
		"tajo":
			var f := Vector3(sin(o.modelo.rotation.y), 0, cos(o.modelo.rotation.y))
			s.en("aire", p, linear_to_db(peso), 0.5 * tono)
			s.en("golpe", p, -8.0 + linear_to_db(peso), 0.6 * tono)
			_j.particulas.polvo(p + f * 1.5, peso)
		"para":
			s.en("choque", p + Vector3.UP, 0.0, 0.7)
			_j.particulas.chispas(p + Vector3.UP * 1.2 + Vector3(sin(o.modelo.rotation.y), 0, cos(o.modelo.rotation.y)) * 0.5, Vector3.UP, false)
		"lanza":
			s.en("magia", p, 0.0, 0.7)
		"arroja":
			s.en("aire", p + Vector3.UP, 2.0, 0.45)
		"arrasa":
			s.en("golpe", p, 2.0, 0.55)
			for k in 4:
				_j.particulas.polvo(p + Vector3(2.4, 0, 0).rotated(Vector3.UP, k * PI / 2), 1.4)
			_j.camara.sacudir(0.12)
		"paso":
			s.en("paso_" + _suelo(p), p, -2.0 + 1.4 * linear_to_db(peso), 0.6 * tono)
			_j.particulas.polvo(p, 0.35 * peso)
		"duele":
			s.en("orco_duele", p, 0.0, tono)
		"niebla":
			s.en("magia", p, -8.0, 0.5)
			for k in 5:
				_j.particulas.polvo(p + Vector3(0.7, 0.3 * k, 0).rotated(Vector3.UP, k * 2.4), 1.7, Color(0.80, 0.86, 0.92))
				await get_tree().create_timer(0.35).timeout
		"muere":
			s.en("orco_muere", p, 2.0, tono)
			await get_tree().create_timer(0.9).timeout
			if "libera" in o.f:            # se deshace el hechizo: lo de dentro echa a volar
				_j.particulas.fulgor(p + Vector3.UP, Color(0.7, 1.0, 0.75), true)
				_j.particulas.polvo(p, 1.4, Color(0.12, 0.10, 0.14))
				s.en("trino", p + Vector3.UP * 2.0, 2.0)
				Bandada.escapa(_j, p + Vector3.UP * 0.8)
				if is_instance_valid(o):
					o.deshacer()
				return
			_j.particulas.polvo(p, 1.6 * peso)
			_j.camara.sacudir(0.08 * peso)

## Los golpes se notan: el tiempo casi se detiene un instante.
func _congelar(t: float) -> void:
	Engine.time_scale = 0.08
	await get_tree().create_timer(t, true, false, true).timeout
	Engine.time_scale = 1.0
