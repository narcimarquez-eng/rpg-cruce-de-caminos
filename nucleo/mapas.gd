class_name Mapas
## Los mapas del reino y por dónde se pasa de uno a otro. Solo datos.

## `salida`: dónde se aparece al seguir una partida o al caer. `paradas`: lo que recorre el velo de carga, [posición, giro en grados].
## `vecinos`: modelo, nombre, sitio, hacia dónde mira. `puertas`: dónde está, a qué mapa lleva y dónde se aparece al venir de él; `desde`, qué capítulo la abre. `lee`: modelos que se cargan al entrar.
const TODOS := {
	"cruce": {"nombre": "El cruce", "escena": "res://mundo/cruce.tscn", "salida": Vector2(3, 10), "muestra": "lobo",
		"paradas": [[Vector2(3, 10), 0], [Vector2(3, 10), 180], [Vector2(33, -33), 0], [Vector2(33, -33), 180], [Vector2(-18, -34), 20], [Vector2(-18, -34), 200]],
		"vecinos": [["herrero", "Herrero", Vector2(29.6, -38.2), 0.5], ["tabernero", "Tabernero", Vector2(34.7, -41.7), -0.2]],
		"puertas": [{"a": "calallave", "en": Vector2(19.0, 60.0), "llega": Vector2(18.2, 53.5)}, {"a": "altaguarda", "desde": 3, "en": Vector2(60.0, -20.4), "llega": Vector2(53.0, -17.2)},
			{"a": "cantalba", "desde": 4, "en": Vector2(-24.3, -60.0), "llega": Vector2(-22.6, -52.6)},
			{"a": "claraluz", "desde": 5, "en": Vector2(-60.0, 14.3), "llega": Vector2(-53.0, 14.0)},
			{"a": "valle", "desde": 6, "cerrada": "El arco está dormido", "en": Vector2(-10.0, 22.0), "llega": Vector2(-12.4, 15.4)}]},
	"calallave": {"nombre": "Calallave", "escena": "res://mundo/calallave.tscn", "lee": ["rata", "ahogado", "varn", "cobradora"], "salida": Vector2(2.4, -16), "muestra": "rata",
		"paradas": [[Vector2(3, -40), 180], [Vector2(2, -12), 180], [Vector2(2, -12), 0], [Vector2(8, 17), 190], [Vector2(34, 10), 230], [Vector2(-34, 9), 170]],
		"vecinos": [["marina", "Marina", Vector2(-7.4, -13.6), 1.4], ["rocio", "Rocío", Vector2(9.6, -15.6), -1.5],
			["gines", "Ginés", Vector2(11.4, 18.6), 2.6], ["telmo", "Telmo", Vector2(42.6, 18.2), -1.9]],
		"puertas": [{"a": "cruce", "en": Vector2(2.6, -60.5), "llega": Vector2(1.6, -53)}]},
	"altaguarda": {"nombre": "Altaguarda", "escena": "res://mundo/altaguarda.tscn", "lee": ["gargola", "can", "guardia_firme", "malrec"], "salida": Vector2(1.5, 47), "muestra": "gargola",
		"paradas": [[Vector2(2, 53), 0], [Vector2(0, 42), 90], [Vector2(0, 42), 0], [Vector2(-33, 37), 90], [Vector2(0, 11), 0], [Vector2(0, -8), 0], [Vector2(0, -28), 180]],
		"vecinos": [["rodrigo", "Rodrigo", Vector2(-36.4, 36.0), 1.2], ["justa", "Justa", Vector2(-8.4, 48.6), 1.6], ["sancho", "Sancho", Vector2(7.6, 34.2), 0.3]],
		"puertas": [{"a": "cruce", "en": Vector2(1.2, 60.5), "llega": Vector2(2.6, 53.0)}]},
	"cantalba": {"nombre": "Cantalba", "escena": "res://mundo/cantalba.tscn", "lee": ["cuervo", "urogallo", "dionea", "ciempies", "silvan", "ivo"], "salida": Vector2(43, 12.8), "muestra": "cuervo",
		"paradas": [[Vector2(50, 12), 90], [Vector2(30, 12), 90], [Vector2(30, 12), 0], [Vector2(12, 28), 90], [Vector2(-30, 20), 0], [Vector2(3, 3), 45], [Vector2(-10, -14), 30], [Vector2(-22, -28), 230]],
		"vecinos": [["oriana", "Oriana", Vector2(23.2, 7.4), 0.5], ["maruxa", "Maruxa", Vector2(38.0, 15.6), -1.9], ["breixo", "Breixo", Vector2(47.4, 15.4), 1.7]],
		"puertas": [{"a": "cruce", "en": Vector2(60.5, 10.0), "llega": Vector2(53.0, 11.4)}]},
	"claraluz": {"nombre": "Claraluz", "escena": "res://mundo/claraluz.tscn", "lee": ["nerthul", "polilla", "nutria", "ranita"], "salida": Vector2(43, 11.8), "muestra": "ranita",
		"paradas": [[Vector2(50, 11.5), 90], [Vector2(31, 11), 0], [Vector2(18, 15.5), 60], [Vector2(-8, 13), 20], [Vector2(-28, 27), 60], [Vector2(-17, -16), 0], [Vector2(-38, -13), 90]],
		"vecinos": [["violante", "Violante", Vector2(32.6, 6.4), 0.2], ["agueda", "Águeda", Vector2(30.6, -7.6), 0.5], ["casto", "Casto", Vector2(-4.6, 13.0), 0.6], ["mencia", "Mencía", Vector2(38.0, 6.2), -0.5]],
		"puertas": [{"a": "cruce", "en": Vector2(60.5, 9.0), "llega": Vector2(53.0, 10.6)}]},
	"valle": {"nombre": "El Valle Quieto", "escena": "res://mundo/valle.tscn", "lee": ["reno", "jabali", "umbra", "ondar", "fresno", "valdemar"], "salida": Vector2(2.4, 37.6), "muestra": "reno",
		"paradas": [[Vector2(2, 38), 0], [Vector2(2, 38), 110], [Vector2(-18, 14), 60], [Vector2(-30, 4), 10], [Vector2(14, 18), -90], [Vector2(34, 12), 0], [Vector2(5, -10), 0], [Vector2(2, -28), 0], [Vector2(2, -33), 180]],
		"vecinos": [["hilario", "Hilario", Vector2(-5.6, 41.6), 1.6]],
		"puertas": [{"a": "cruce", "en": Vector2(1.0, 45.0), "llega": Vector2(2.4, 37.6)}]},
}
