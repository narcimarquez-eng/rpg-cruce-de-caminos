class_name Sonido
extends Node
## Música que cambia con el combate, ambiente y efectos situados en el mundo.

const RUTA := "res://assets/sonido/%s.ogg"
## Cuántas variantes hay de cada efecto; se alternan para que no canse.
const BANCO := {
	"paso_hierba": 6, "paso_piedra": 6, "armadura": 4, "aire": 4, "golpe": 3, "choque": 3,
	"balido": 3, "rebuzno": 1, "tambor": 1, "troncos": 1,
	"orco": 3, "orco_ve": 1, "orco_duele": 2, "orco_muere": 1, "aren_duele": 3, "aren_muere": 1,
	"arco": 3, "magia": 3, "poder": 1, "esquirla": 1,
	"toque": 1, "hablar": 1, "logro": 1, "caida": 1, "cuerno": 1,
	"flauta": 1, "campana_a": 1, "campana_b": 1, "campana_c": 1, "trino": 1, "vidrio": 1, "luz": 1,
}
const VOCES := 12
const CALLADA := -50.0

var _tomas := {}
var _ultima := {}
var _voces: Array[AudioStreamPlayer3D] = []
var _turno := 0
var _aviso := AudioStreamPlayer.new()
var _calma := AudioStreamPlayer.new()
var _lucha := AudioStreamPlayer.new()
var _ambiente := AudioStreamPlayer.new()
var _olas := AudioStreamPlayer.new()
var _mezcla: Tween
var mudo := false              ## un bosque sin pájaros: del ambiente solo queda el viento

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Musica", "Efectos"]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	for n in BANCO:
		_tomas[n] = range(1, BANCO[n] + 1).map(func(i: int): return load(RUTA % ("%s_%d" % [n, i])))
	for i in VOCES:
		var v := AudioStreamPlayer3D.new()
		v.bus = "Efectos"
		v.unit_size = 7.0
		v.max_distance = 45.0
		v.panning_strength = 0.7
		add_child(v)
		_voces.append(v)
	_aviso.bus = "Efectos"
	add_child(_aviso)
	for m in [[_calma, "musica_calma", "Musica"], [_lucha, "musica_lucha", "Musica"], [_ambiente, "ambiente", "Efectos"], [_olas, "olas", "Efectos"]]:
		m[0].stream = load(RUTA % m[1])
		m[0].stream.loop = true
		m[0].bus = m[2]
		m[0].volume_db = CALLADA
		add_child(m[0])

func volumen(musica: float, efectos: float) -> void:
	for b in [["Musica", musica], ["Efectos", efectos]]:
		var i := AudioServer.get_bus_index(b[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(b[1], 0.0001)))
		AudioServer.set_bus_mute(i, b[1] < 0.01)

func empezar() -> void:
	if not _calma.playing:
		_calma.play()
		if mudo:
			_ambiente.stream = load(RUTA % "viento")
			_ambiente.stream.loop = true
		_ambiente.play()
	combate(false)
	create_tween().tween_property(_ambiente, "volume_db", -9.0, 2.0)

## Vuelven los pájaros.
func despertar() -> void:
	mudo = false
	var t := create_tween()
	t.tween_property(_ambiente, "volume_db", CALLADA, 1.2)
	t.tween_callback(func():
		_ambiente.stream = load(RUTA % "ambiente")
		_ambiente.play())
	t.tween_property(_ambiente, "volume_db", -3.0, 3.0)

## El mar, de 0 (no se oye) a 1 (en la orilla).
func olas(cerca: float) -> void:
	if cerca > 0.0 and not _olas.playing:
		_olas.play()
	elif cerca <= 0.0 and _olas.playing:
		_olas.stop()
	_olas.volume_db = linear_to_db(maxf(0.55 * cerca * cerca, 0.0001))

func combate(si: bool) -> void:
	if _mezcla:
		_mezcla.kill()
	if si and not _lucha.playing:
		_lucha.play()
	_mezcla = create_tween().set_parallel()
	_mezcla.tween_property(_lucha, "volume_db", -8.0 if si else CALLADA, 0.6 if si else 3.0)
	_mezcla.tween_property(_calma, "volume_db", CALLADA if si else -10.0, 1.2 if si else 3.5)
	if not si:
		_mezcla.chain().tween_callback(_lucha.stop)

## Efecto en un punto del mundo.
func en(nombre: String, donde: Vector3, db := 0.0, tono := 1.0) -> void:
	var v := _voces[_turno]
	_turno = (_turno + 1) % VOCES
	v.stream = _toma(nombre)
	v.position = donde
	v.volume_db = db
	v.pitch_scale = tono * randf_range(0.94, 1.06)
	v.play()

## Aviso de la interfaz, sin posición.
func aviso(nombre: String, db := -6.0) -> void:
	_aviso.stream = _toma(nombre)
	_aviso.volume_db = db
	_aviso.play()

func _toma(nombre: String) -> AudioStream:
	var l: Array = _tomas[nombre]
	var i := randi() % l.size()
	if i == _ultima.get(nombre, -1):
		i = (i + 1) % l.size()
	_ultima[nombre] = i
	return l[i]
