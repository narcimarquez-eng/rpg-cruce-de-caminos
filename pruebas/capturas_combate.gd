extends SceneTree
## godot --fixed-fps 60 -s pruebas/capturas_combate.gd -- <carpeta> <portada|ajustes|creditos|pausa|charla|tabernero|amenaza|tajo|muerte> : escenas del encargo con la interfaz puesta.
var j: Juego

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var menu := a[1] in ["portada", "ajustes", "creditos", "mapas"] or a[1].begins_with("elige")
	var quien: String = a[2] if a.size() > 2 else "darian"
	Juego.partida = Partida.nueva(quien, 0 if a[1] in ["lobos", "esquirla", "llegada"] else Mision.Paso.INICIO, false)
	if a[1] in ["maestro", "hoja", "saqueadores", "chaman", "aldric", "arrasa", "poder2", "poder3"]:
		Juego.partida.paso = {"maestro": Mision.Paso.HECHA, "chaman": Mision.Paso.TRABAJO_2, "aldric": Mision.Paso.TRABAJO_3, "arrasa": Mision.Paso.TRABAJO_3}.get(a[1], Mision.Paso.TRABAJO_1)
		Juego.partida.grado = "D"
		var o := Juego.partida.oficio
		o.ganar(120)
		for i in (3 if a[1] == "hoja" else 4): o.ascender()
	if a[1].begins_with("cal_"):          # Calallave: cal_llega, cal_marina, cal_vecinos, cal_cobradoras, cal_aliado, cal_ahogados, cal_varn, cal_voz
		Juego.partida.paso = {"cal_marina": Mision.Paso.MARINA, "cal_cobradoras": Mision.Paso.COBRADORAS, "cal_aliado": Mision.Paso.ALIADO, "cal_ahogados": Mision.Paso.AHOGADOS,
			"cal_varn": Mision.Paso.FIADOR, "cal_voz": Mision.Paso.VOZ}.get(a[1], Mision.Paso.AVISOS)
		Juego.partida.mapa = "calallave"
		Juego.partida.capitulo = 2
		Juego.partida.grado = "C" if a[1] == "cal_voz" else "D"
		Juego.partida.aliado = ("aelis" if quien == "zuri" else "zuri") if Juego.partida.paso > Mision.Paso.ALIADO else ""
		for i in 4: Juego.partida.oficio.ascender()
	if a[1].begins_with("alt_"):          # Altaguarda: alt_padre, alt_justa, alt_sancho, alt_estela, alt_gargolas, alt_aliado, alt_torno, alt_guardias, alt_malrec, alt_libro, alt_relevado
		Juego.partida.paso = {"alt_padre": Mision.Paso.PADRE, "alt_gargolas": Mision.Paso.GARGOLAS, "alt_aliado": Mision.Paso.PORTON, "alt_torno": Mision.Paso.TORNOS, "alt_guardias": Mision.Paso.TORNOS,
			"alt_malrec": Mision.Paso.CAPITAN, "alt_libro": Mision.Paso.LIBRO, "alt_relevado": Mision.Paso.CUERNO}.get(a[1], Mision.Paso.ESTELAS)
		Juego.partida.mapa = "altaguarda"
		Juego.partida.capitulo = 3
		Juego.partida.grado = "C"
		Juego.partida.aliado = ("lyra" if quien == "darian" else "darian") if Juego.partida.paso > Mision.Paso.PORTON else ""
		for i in 4: Juego.partida.oficio.ascender()
	if a[1].begins_with("can_"):          # Cantalba: can_oriana, can_maruxa, can_breixo, can_ivo, can_jaula, can_bandada, can_aliado, can_campanas, can_brotan, can_silvan, can_flauta, can_cielo
		Juego.partida.paso = {"can_oriana": Mision.Paso.ORIANA, "can_jaula": Mision.Paso.JAULAS, "can_bandada": Mision.Paso.BANDADA, "can_aliado": Mision.Paso.RAICES, "can_campanas": Mision.Paso.CAMPANAS,
			"can_brotan": Mision.Paso.CAMPANAS, "can_silvan": Mision.Paso.SILVAN, "can_flauta": Mision.Paso.FLAUTA, "can_ivo": Mision.Paso.MIRLO, "can_cielo": Mision.Paso.MIRLO}.get(a[1], Mision.Paso.JAULAS)
		Juego.partida.mapa = "cantalba"
		Juego.partida.capitulo = 4
		Juego.partida.grado = "C"
		Juego.partida.aliado = "zuri" if Juego.partida.paso <= Mision.Paso.RAICES else "lyra" if quien == "aelis" else "aelis"
		Juego.partida.conocidos = [Juego.partida.aliado]
		for i in 4: Juego.partida.oficio.ascender()
	if a[1].begins_with("cla_"):          # Claraluz: cla_violante, cla_agueda, cla_casto, cla_mencia, cla_vidrio, cla_orilla, cla_aliado, cla_espejos, cla_polillas, cla_nerthul, cla_roseton, cla_luz, cla_pueblo
		Juego.partida.paso = {"cla_violante": Mision.Paso.VIOLANTE, "cla_vidrio": Mision.Paso.CRISTALES, "cla_verde": Mision.Paso.CRISTALES, "cla_orilla": Mision.Paso.ORILLA, "cla_aliado": Mision.Paso.PASARELA, "cla_espejos": Mision.Paso.ESPEJOS,
			"cla_polillas": Mision.Paso.ESPEJOS, "cla_nerthul": Mision.Paso.NERTHUL, "cla_roseton": Mision.Paso.ROSETON, "cla_palido": Mision.Paso.VIOLANTE}.get(a[1], Mision.Paso.PRISMA)
		Juego.partida.mapa = "claraluz"
		Juego.partida.capitulo = 5
		Juego.partida.grado = "C"
		Juego.partida.conocidos = Heroes.ORDEN.filter(func(h): return h != quien)
		Juego.partida.aliado = Juego.partida.conocidos[0 if Juego.partida.paso <= Mision.Paso.PASARELA else 2]
		for i in 4: Juego.partida.oficio.ascender()
	if a[1].begins_with("val_"):          # El Valle Quieto: val_llega, val_hilario, val_aliado, val_renos, val_piedra, val_ondar, val_cae, val_fuego, val_compuerta, val_fresno, val_apaga, val_losas, val_umbras, val_valdemar, val_grieta, val_fragua, val_arco
		Juego.partida.paso = {"val_hilario": Mision.Paso.HILARIO, "val_llega": Mision.Paso.CASCADA, "val_aliado": Mision.Paso.CASCADA, "val_renos": Mision.Paso.RENOS, "val_piedra": Mision.Paso.ONDAS, "val_ondar": Mision.Paso.ONDAR,
			"val_cae": Mision.Paso.SELLO_1, "val_fuego": Mision.Paso.BOSQUE, "val_compuerta": Mision.Paso.COMPUERTAS, "val_fresno": Mision.Paso.FRESNO, "val_apaga": Mision.Paso.SELLO_2, "val_losas": Mision.Paso.LOSAS,
			"val_umbras": Mision.Paso.UMBRAS, "val_valdemar": Mision.Paso.VALDEMAR, "val_grieta": Mision.Paso.SELLO_3, "val_fragua": Mision.Paso.FRAGUA, "val_arco": Mision.Paso.SENDA}[a[1]]
		Juego.partida.mapa = "cruce" if a[1] in ["val_fragua", "val_arco"] else "valle"
		Juego.partida.capitulo = 6
		Juego.partida.grado = "C"
		Juego.partida.conocidos = Heroes.ORDEN.filter(func(h): return h != quien)
		Juego.partida.aliado = Juego.partida.conocidos[0]
		var van := 0 if Juego.partida.paso <= Mision.Paso.CASCADA else 1 if Juego.partida.paso <= Mision.Paso.BOSQUE else 2 if Juego.partida.paso <= Mision.Paso.TORRE else 3
		Juego.partida.juntos = ["zuri" if quien != "zuri" else "lyra", "aelis" if quien != "aelis" else "lyra", "darian" if quien != "darian" else "lyra"].slice(0, van)
		for i in 4: Juego.partida.oficio.ascender()
	if a[1].begins_with("umb_"):          # La Escalera: umb_llega, umb_orvan, umb_ecos, umb_sala, umb_arcas, umb_canto, umb_nocturna, umb_losas, umb_puerta, umb_armadura, umb_vharek, umb_cima, umb_prado
		Juego.partida.paso = {"umb_orvan": Mision.Paso.VELADOR, "umb_llega": Mision.Paso.VELADOR, "umb_ecos": Mision.Paso.ECOS, "umb_sala": Mision.Paso.DOCE, "umb_arcas": Mision.Paso.ARCAS, "umb_canto": Mision.Paso.CANTO, "umb_nocturna": Mision.Paso.COLOR,
			"umb_losas": Mision.Paso.HORAS, "umb_puerta": Mision.Paso.CERROJO, "umb_armadura": Mision.Paso.ARMERIA, "umb_vharek": Mision.Paso.VHAREK, "umb_cima": Mision.Paso.JURAMENTO, "umb_prado": Mision.Paso.ABISMO}[a[1]]
		Juego.partida.mapa = "cruce" if a[1] == "umb_prado" else "umbral"
		Juego.partida.capitulo = 7
		Juego.partida.grado = "A" if Juego.partida.paso > Mision.Paso.ARMERIA else "B"
		Juego.partida.conocidos = Heroes.ORDEN.filter(func(h): return h != quien)
		for i in 4: Juego.partida.oficio.ascender()
	if a[1].begins_with("cum_"):          # La Cumbre: cum_llega, cum_almacen, cum_pesas, cum_puente, cum_duerme, cum_barrido, cum_suelo, cum_lluvia, cum_hincado, cum_encierra, cum_alba, cum_fin, cum_herrero
		Juego.partida.paso = {"cum_llega": Mision.Paso.GUARDAS, "cum_almacen": Mision.Paso.BALANZA, "cum_pesas": Mision.Paso.BALANZA, "cum_puente": Mision.Paso.BALANZA, "cum_alba": Mision.Paso.CASA, "cum_fin": Mision.Paso.CASA, "cum_herrero": Mision.Paso.FORJA}.get(a[1], Mision.Paso.COLOSO)
		Juego.partida.mapa = "cruce" if a[1] in ["cum_fin", "cum_herrero"] else "cumbre"
		Juego.partida.capitulo = 8
		Juego.partida.grado = "A" if a[1] == "cum_herrero" else "SR"
		Juego.partida.promesas = Guardado.PUEBLOS.keys()
		Juego.partida.conocidos = Heroes.ORDEN.filter(func(h): return h != quien)
		for i in 4: Juego.partida.oficio.ascender()
	Juego.directo = not menu
	j = load("res://nucleo/juego.tscn").instantiate()
	root.add_child(j)
	RenderingServer.render_loop_enabled = false
	await pasos(80)
	j.tactil.visible = true
	var p := j.jugador
	match a[1]:
		"cum_llega", "cum_almacen", "cum_pesas", "cum_puente", "cum_duerme", "cum_alba":
			await calla()
			var k: CapCumbre = j.cronica.caps[6]
			var d: Array = {"cum_llega": [0, 45, 0.0, -0.1], "cum_almacen": [0, 24, 0.0, -0.05], "cum_pesas": [2.6, 17, 0.35, 0.0], "cum_puente": [0, 5, 0.0, -0.1], "cum_duerme": [0, -23, 0.0, 0.12], "cum_alba": [3, -21, 0.2, 0.12]}[a[1]]
			p.position = j._suelo(Vector2(d[0], d[1]))
			p._firme = p.position
			p.modelo.rotation.y = d[2] + PI
			j.camara.giro = d[2]
			j.camara.inclinacion = d[3]
			if a[1] in ["cum_pesas", "cum_puente"]:
				for i in ([0, 1] if a[1] == "cum_pesas" else [0, 1, 3]): k._mover(j.cronica.puntos.filter(func(n): return n.nombre == "Pesa" and n.get_meta("cual") == i)[0])
			await pasos(230)
		"cum_barrido", "cum_suelo", "cum_lluvia", "cum_hincado", "cum_encierra":
			await calla()
			var k: CapCumbre = j.cronica.caps[6]
			var e: Coloso = j.cronica.jefe
			p.position = j._suelo(Vector2(1.5, -25))
			p._firme = p.position
			j.camara.giro = 0.15
			j.camara.inclinacion = 0.1
			j.camara.distancia = 6.5
			k._jurar()
			e._t = 4.0
			await pasos(80)
			match a[1]:
				"cum_hincado": e.hincar()
				"cum_encierra":
					e.fase = 2
					k._encerrar()
					j.camara.giro = 1.35
				_:
					e._golpe = Coloso.GOLPES[a[1].trim_prefix("cum_")]
					e._pega = false
					e._haz("golpea", e._golpe["clip"])
					e.estado = Enemigo.Estado.ATACA
					if e._golpe["radio"] > 0.0: e._aviso.mesh = Arte.tender(e.get_world_3d(), e._donde(), e._golpe["radio"])
			for i in {"cum_barrido": 70, "cum_suelo": 118, "cum_lluvia": 118, "cum_hincado": 100, "cum_encierra": 70}[a[1]]:
				p.vida.curar(99)
				await pasos(1)
		"cum_fin":
			await calla()
			junto(j.maestro, 2.0, -0.7)
			j._terminar(Guardado.FINAL + [Guardado.HEROES[quien]["fin"]])
			for i in 400:
				await process_frame
				if paused: break
		"cum_herrero":
			await calla()
			junto(j.herrero, 2.0, -0.6)
			await pasos(60)
			j.mandos.hablar.emit()
			await pasos(110)
		"umb_llega", "umb_sala", "umb_arcas", "umb_canto", "umb_losas", "umb_puerta", "umb_cima", "umb_prado", "umb_armadura":
			await calla()
			var k: CapUmbral = j.cronica.caps[5]
			var d: Array = {"umb_llega": [0, 46, 0.0], "umb_sala": [0, 26, 0.0], "umb_arcas": [-30, 13, 0.75], "umb_canto": [-38, 12, 1.0], "umb_losas": [33, -8, 3.14], "umb_puerta": [0, -14.5, 0.0], "umb_cima": [0, -44, 0.0], "umb_prado": [-21.6, 15.6, 2.66], "umb_armadura": [0.8, -24.6, 0.1]}[a[1]]
			p.position = j._suelo(Vector2(d[0], d[1]))
			p._firme = p.position
			p.modelo.rotation.y = d[2] + PI
			j.camara.giro = d[2]
			if a[1] == "umb_canto": k._echar_a_volar()
			if a[1] == "umb_puerta": k._abrir_puerta()
			if a[1] == "umb_armadura": k.escalera().abrir()
			if a[1] == "umb_cima": j.mundo.get_node("Cima").abrir()
			await pasos({"umb_canto": 200, "umb_puerta": 200, "umb_cima": 120}.get(a[1], 60))
		"umb_orvan":
			await calla()
			junto(j.vecino("Orvan"), 2.1, -0.6)
			p._firme = p.position
			await pasos(60)
			j.mandos.hablar.emit()
			await pasos(110)
		"umb_ecos", "umb_nocturna", "umb_vharek":
			await calla()
			var e: Enemigo = j.cronica.jefe if j.cronica.jefe else j.cuadrilla[0]
			junto(e, 5.0, 0.6)
			p._firme = p.position
			j.camara.distancia = 6.0
			if j.cronica.jefe: j.cronica.caps[5].responde()
			for i in 900:
				p.vida.curar(99)
				if i > 60 and e.estado == Enemigo.Estado.ATACA and e._t > e._a["impacto"] * 0.7: break
				await pasos(1)
		"val_llega", "val_cae", "val_fuego", "val_compuerta", "val_apaga", "val_losas", "val_grieta", "val_piedra", "val_arco":
			await calla()
			var k: CapValle = j.cronica.caps[4]
			var d: Array = {"val_llega": [2, 36, 0.0], "val_cae": [-22, 14, 0.75], "val_fuego": [13, 20.5, -1.2], "val_compuerta": [17.0, 9.5, -0.6], "val_apaga": [30, 17, -0.5], "val_losas": [2, -26.5, 0.0], "val_grieta": [2, -24.5, 0.15],
				"val_piedra": [-28.5, 11.0, 0.45], "val_arco": [-12.0, 14.6, -2.85]}[a[1]]
			p.position = j._suelo(Vector2(d[0], d[1]))
			p.modelo.rotation.y = d[2] + PI
			j.camara.giro = d[2]
			await pasos(30)
			match a[1]:
				"val_cae", "val_grieta", "val_apaga": k._sellar()
				"val_piedra":
					k._oidos["piedra"] = true
					k.tocar(0)
				"val_compuerta": k._abrir(k._punto("Compuerta", 0))
				"val_losas":
					for i in 4:
						if PlanoValle.LOSAS[i][2] in Juego.partida.juntos: k._en_losa[i] = PlanoValle.LOSAS[i][2]
					j.cronica.formar(k._en_losa)
			await pasos({"val_cae": 260, "val_apaga": 230, "val_losas": 200, "val_grieta": 330, "val_piedra": 100, "val_compuerta": 80}.get(a[1], 30))
		"val_hilario", "val_aliado", "val_fragua":
			await calla()
			var v: Node3D = j.vecino("Hilario") if a[1] == "val_hilario" else j.herrero if a[1] == "val_fragua" else j.cronica.quien_espera()
			junto(v, 1.9, -0.6)
			await pasos(60)
			j.mandos.hablar.emit()
			await pasos(110)
		"elige", "elige_gala":
			j._elegir()
			j.eleccion._gala = a[1] == "elige_gala"
			j.eleccion.mostrar(quien)
			await pasos(20)
		"llegada": await pasos(80)
		"lobos", "esquirla":
			while j.interfaz.hablando():
				j.interfaz._siguiente()
				await pasos(2)
			junto(j.lobos[0], 5.0, 0.5)
			if a[1] == "esquirla":
				for l in j.lobos: l.recibir(99, p.position)
				junto(j.esquirla, 2.4, 0.4)
				await pasos(100)
			else:
				await pasos(28)
		"tiro", "poder":
			var arma: Dictionary = p.arma["golpes"][0] if a[1] == "tiro" else p.habilidades[0]
			junto(j.orco, 6.5 if "tiro" in arma else 3.0, 0.8)
			j.camara.distancia = 4.6
			await pasos(3)
			(j.mandos.atacar if a[1] == "tiro" else j.mandos.habilidad).emit()
			await pasos(int((arma["golpes"][0] + 0.12) * 60))
		"hoja":
			j.partida.oficio.mejorar("fuerza")
			j.partida.oficio.mejorar("vigor")
			j._ver_oficio()
			await pasos(3)
		"maestro":
			junto(j.maestro, 2.0, -0.7)
			await pasos(60)
			j.mandos.hablar.emit()
			await pasos(130)
		"saqueadores", "chaman", "aldric", "arrasa":
			var e := j.cuadrilla[0]
			junto(e, 5.0 if a[1] != "chaman" else 7.0, 0.5)
			j.camara.distancia = 4.4
			while e.estado != Enemigo.Estado.ATACA or e._t < e._a["impacto"] * 0.9 or (a[1] == "arrasa") != ("area" in e._a):
				p.vida.curar(99)
				await pasos(1)
			if a[1] == "chaman": await pasos(14)
		"poder2", "poder3":
			var i := 1 if a[1] == "poder2" else 2
			junto(j.cuadrilla[0], 4.5, 0.6)
			j.camara.distancia = 5.5
			await pasos(3)
			j.mandos.emit_signal(["habilidad2", "habilidad3"][i - 1])
			var h: Dictionary = p.habilidades[i]
			await pasos(int((h["golpes"][-1 if "zona" in h else 1 if h["golpes"].size() > 1 else 0] + {"columna": 0.36, "lluvia": 0.75, "nova": 0.16}.get(h.get("zona", ""), 0.1)) * 60))
		"gala":
			junto(j.herrero, 2.2, 2.6)
			j.mision.paso = Mision.Paso.VUELVE
			j._con = j.herrero
			j._despedida()
			await pasos(50)
		"cal_marina", "cal_aliado", "cal_voz", "cal_vecinos", "alt_padre", "alt_aliado", "alt_justa", "alt_sancho":
			while j.interfaz.hablando():
				j.interfaz._siguiente()
				await pasos(2)
			var v: Node3D = j.cronica.quien_espera() if a[1] in ["cal_aliado", "alt_aliado"] else j.vecino({"cal_vecinos": "Rocío", "alt_padre": "Rodrigo", "alt_justa": "Justa", "alt_sancho": "Sancho"}.get(a[1], "Marina"))
			junto(v, 1.9, -0.6)
			await pasos(60)
			if a[1] != "cal_voz": j.mandos.hablar.emit()
			await pasos(110)
		"alt_torno", "alt_estela", "alt_libro":
			while j.interfaz.hablando():
				j.interfaz._siguiente()
				await pasos(2)
			for n in j.cronica.puntos:
				if n.nombre == {"alt_torno": "Torno", "alt_estela": "Estela"}.get(a[1], "El libro de guardia"):
					junto(n, 2.4, -0.7)
					j.camara.distancia = 4.2
					break
			await pasos(40)
		"cal_cobradoras", "cal_ahogados", "cal_varn", "alt_gargolas", "alt_malrec", "alt_guardias":
			if a[1] == "alt_guardias":
				junto(j.cronica.puntos[4], 2.4, 0.0)
				j.cronica.caps[1]._soltar(j.cronica.puntos[4])
				await pasos(4)
			var e := j.cuadrilla[0]
			junto(e, 5.0, 0.6)
			j.camara.distancia = 4.6
			if a[1] in ["cal_varn", "alt_malrec"]: e._alzarse()
			while e.estado != Enemigo.Estado.ATACA or e._t < e._a["impacto"] * 0.9 or (a[1] in ["cal_varn", "alt_malrec"]) != ("area" in e._a):
				p.vida.curar(99)
				await pasos(1)
		"can_oriana", "can_maruxa", "can_breixo", "can_ivo", "can_aliado":
			await calla()
			junto(j.cronica.quien_espera() if a[1] == "can_aliado" else j.vecino(a[1].trim_prefix("can_").capitalize()), 1.9, -0.6)
			await pasos(60)
			j.mandos.hablar.emit()
			await pasos(110)
		"can_jaula", "can_flauta":
			await calla()
			junto(j._meta(), 2.4, -0.6)
			j.camara.distancia = 4.2
			await pasos(40)
		"can_campanas":
			await calla()
			p.position = j._suelo(Vector2(2.2, 3.4))
			j.camara.giro = 0.55
			j.camara.distancia = 5.5
			await pasos(20)
			var arbol: ArbolMadre = j.mundo.get_node("ArbolMadre")
			j.interfaz.aviso("Ahora tú: 3 campanas", 9.0)
			arbol.destello(0)
			await pasos(8)
		"can_cielo":
			await calla()
			p.position = j._suelo(Vector2(4, 4))
			j.camara.giro = 0.75
			j.camara.inclinacion = -0.12
			await pasos(60)
		"can_bandada", "can_brotan", "can_silvan":
			await calla()
			if a[1] == "can_brotan":
				for r in Cantalba.BROTAN: j.cronica.acude(r, PlanoCantalba.RAICES[0] + Vector2(3.0, 2.0))
				await pasos(4)
			var e := j.cuadrilla[1 if a[1] == "can_bandada" else 0]
			junto(e, 5.0, 0.6)
			j.camara.distancia = 4.6
			e._alzarse()
			var n := 0
			while n < 1500 and (e.estado != Enemigo.Estado.ATACA or e._t < e._a["impacto"] * 0.9 or (a[1] == "can_silvan") != ("area" in e._a)):
				p.vida.curar(99)
				n += 1
				await pasos(1)
		"cla_violante", "cla_agueda", "cla_casto", "cla_mencia", "cla_aliado":
			await calla()
			var v: Node3D = j.cronica.quien_espera() if a[1] == "cla_aliado" else j.vecino({"agueda": "Águeda", "mencia": "Mencía"}.get(a[1].trim_prefix("cla_"), a[1].trim_prefix("cla_").capitalize()))
			junto(v, 1.9, -0.6)
			await pasos(60)
			j.mandos.hablar.emit()
			await pasos(110)
		"cla_vidrio", "cla_verde":
			await calla()
			if a[1] == "cla_verde":        # el segundo vidrio, con el mundo ya sin ámbar
				await j.cronica.caps[3].mirar(j._meta())[1].call()
				await pasos(120)
			junto(j._meta(), 2.4, -0.6)
			j.camara.distancia = 4.2
			await pasos(40)
		"cla_espejos", "cla_roseton", "cla_luz":
			await calla()
			p.position = j.mundo.get_node("Lago").casilla(3, 0) + Vector3(-0.9, 0.2, 1.6)
			j.camara.giro = 0.18
			j.camara.inclinacion = -0.02
			if a[1] == "cla_espejos":
				for i in [1, 3, 5]: j.cronica.caps[3].girar(i)
				await pasos(100)
			await pasos(30)
		"cla_pueblo", "cla_palido":
			await calla()
			p.position = j._suelo(Vector2(21, 14.5))
			j.camara.giro = 1.15
			j.camara.inclinacion = 0.02
			await pasos(60)
		"cla_orilla", "cla_polillas", "cla_nerthul", "val_renos", "val_ondar", "val_fresno", "val_umbras", "val_valdemar":
			await calla()
			if a[1] == "cla_polillas":
				for r in Claraluz.ACUDEN[0]["quien"]: j.cronica.acude(r, PlanoClaraluz.NAVE + Vector2(0, 5.0))
				await pasos(4)
			var e := j.cuadrilla[0]
			junto(e, 5.0, 0.6)
			j.camara.distancia = 4.8
			e._alzarse()
			var n := 0
			while n < 1500 and (e.estado != Enemigo.Estado.ATACA or e._t < e._a["impacto"] * 0.9 or (a[1] == "cla_nerthul") != ("area" in e._a)):
				p.vida.curar(99)
				n += 1
				await pasos(1)
		"ajustes": j.menu._ajustes()
		"creditos": j.menu._creditos()
		"mapas": j.menu._pruebas()
		"pausa": j._pausar()
		"humo", "hojas":
			var h := a[1] == "humo"
			j.jugador.position = j._suelo(Vector2(38, -30) if h else Vector2(-20, -40))
			j.camara.giro = 0.55 if h else 0.4
			j.camara.inclinacion = 0.12 if h else -0.05
			await pasos(20)
			j.particulas._hojas.speed_scale = 25.0      # se reparten en pocos fotogramas
		"charla", "tabernero":
			junto(j.herrero if a[1] == "charla" else j.tabernero, 1.9, -0.6 if a[1] == "charla" else 0.6)
			await pasos(60)
			j.mandos.hablar.emit()
			await pasos(120)
		"amenaza":
			junto(j.orco, 5.0, 0.5)
			while j.orco.estado != Enemigo.Estado.ATACA or j.orco._t < 0.45: await pasos(1)
		"tajo":
			junto(j.orco, 2.0, 0.9)
			await pasos(3)
			j.mandos.atacar.emit()
			await pasos(18)
		"muerte":
			junto(j.orco, 2.0, 0.9)
			j.orco.recibir(999, p.position)
			await pasos(110)
	RenderingServer.render_loop_enabled = true
	for i in (8 if a[1] in ["poder2", "poder3", "chaman", "humo", "hojas", "tajo", "tiro", "poder", "esquirla"] else 4): await process_frame
	root.get_texture().get_image().save_png("%s/%s%s.png" % [a[0], a[1], "_" + a[2] if a.size() > 2 else ""])
	quit()

func junto(quien: Node3D, dist: float, lado: float) -> void:
	var f: Vector3 = quien.global_basis.z if quien is Aldeano or quien is Esquirla or quien is Punto else quien.modelo.global_basis.z
	var q := quien.global_position + f * dist
	j.jugador.position = j._suelo(Vector2(q.x, q.z))
	j.jugador.modelo.rotation.y = atan2(-f.x, -f.z)
	j.jugador.reset_physics_interpolation()
	j.camara.giro = atan2(f.x, f.z) + lado
	j.camara.inclinacion = -0.2
	j.camara.distancia = 3.4

func pasos(n: int) -> void:
	for i in n: await physics_frame

func calla() -> void:
	while j.interfaz.hablando():
		j.interfaz._siguiente()
		await pasos(2)
