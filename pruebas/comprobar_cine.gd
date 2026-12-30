extends SceneTree
## godot --headless --fixed-fps 60 -s pruebas/comprobar_cine.gd : las escenas y «Mi misión», con el cine encendido.

var j: Juego
var mal := 0

func _initialize() -> void:
	Juego.partida = Partida.comienzo("zuri")
	Juego.directo = false
	await abre()
	Cine.apagado = false
	Juego.partida = Partida.comienzo("zuri")
	j._presentar()
	await pasos(20)
	ver("empieza la introducción", j.cine.rodando and not j.interfaz.visible)
	var t := 0
	while is_instance_valid(j) and j.cine.rodando and t < 4000:
		await pasos(1)
		t += 1
	print("   la introducción dura %.0f s" % (t / 60.0))
	ver("pasa sola, en un minuto", t < 3900 and t > 1800)
	for i in 200:                              # y se monta el juego en Calallave
		await pasos(1)
		j = current_scene
		if j and j.cine.rodando: break
	await pasos(20)
	ver("detrás va la escena de Calallave", j.cine.rodando and not j.interfaz.visible and j.mandos.bloqueado)
	j.cine.saltar()
	await pasos(40)
	ver("se salta y habla Zuri", not j.cine.rodando and j.interfaz.visible and j.interfaz.hablando())
	await leer()
	ver("y se puede jugar", not j.mandos.bloqueado and j.mision.paso == Mision.Paso.PRO_MADRE)
	j._ver_mision()
	await pasos(10)
	ver("«Mi misión» para el juego y dice por qué", paused and j.menu.visible and "voz" in j.menu.mision["porque"])
	j.menu.continuar.emit()
	await pasos(20)
	ver("y se vuelve", not paused and not j.menu.visible and not j.mandos.bloqueado)
	for p: int in Mision.Paso.values():        # todos los pasos tienen su porqué
		for k in j.cronica.caps:
			if k.abarca(p) and k == j.cronica.caps[0] and k.porque(p) == "" and not p in CapCalallave.VIEJOS: ver("porqué de %s" % Mision.Paso.keys()[p], false)

	Juego.directo = true
	Juego.partida = Partida.nueva("zuri", Mision.Paso.FIADOR, false)
	Juego.partida.mapa = "calallave"
	Juego.partida.capitulo = 2
	Juego.partida.grado = "D"
	Cine.apagado = true
	await abre()
	await leer()
	Cine.apagado = false
	j.jugador.position = j._suelo(Vector2(-33, 22))
	await pasos(20)
	ver("Varn tiene su entrada", j.cine.rodando and j.mandos.bloqueado)
	j.cine.saltar()
	await pasos(40)
	ver("y habla", not j.cine.rodando and j.interfaz.hablando())
	await leer()
	await pasos(20)
	ver("y pelea", j.cronica.jefe.estado != Enemigo.Estado.GUARDIA and not j.mandos.bloqueado)
	for i in 40:
		for e in j.cuadrilla: e.recibir(9999, j.jugador.position)
		await pasos(20)
		if j.mision.paso == Mision.Paso.PRENDAS: break
	await leer()
	await pasos(60)
	j.jugador.position = j._suelo(Calallave.ARCA + Vector2(1.2, 1.2))
	await pasos(4)
	j.mandos.hablar.emit()
	await leer()
	await pasos(60)
	ver("la caja abre la escena del faro", j.cine.rodando)
	j.cine.saltar()
	await pasos(60)
	ver("y sigue la historia", j.mision.paso == Mision.Paso.VOZ and not j.mandos.bloqueado and j.interfaz.visible)
	print("TODO BIEN" if not mal else "%d FALLOS" % mal)
	quit(1 if mal else 0)

func abre() -> void:
	change_scene_to_file("res://nucleo/juego.tscn")
	await pasos(100)
	j = current_scene

func leer() -> void:
	for i in 60:
		if not j.interfaz.hablando(): return
		j.interfaz._siguiente()
		await pasos(3)

func pasos(n: int) -> void:
	for i in n: await physics_frame

func ver(que: String, bien: bool) -> void:
	print("%s  %s" % ["BIEN " if bien else "FALLO", que])
	if not bien: mal += 1
