class_name Gremios
## Los tres gremios que armaron a los Doce: quién enseña el oficio, qué dice y qué trabajos encarga. Solo datos.

const MAESTROS := {
	"Yunque": {"nombre": "Tello, del Yunque", "modelo": "maestro_yunque",
		"saluda": ["Bonita chapa. La cerré yo, para alguien que no volvió. Soy Tello, del Gremio del Yunque.",
			"Aquí se armaron los Doce Guardianes. Y ninguno empezó de guardián: barrían la fragua, como todos.",
			"Llevas una esquirla de su Sello y no sabes usarla. Eso es un oficio, y se aprende trabajando. ¿Entras?"],
		"asciende": [
			["Has vuelto entero, y el camino también. Ya no eres escudero: levántate, caballero.", "Tu esquirla te ha enseñado otro golpe. Lo he visto antes en otra mano."],
			["Oí caer al chamán desde la fragua. Paladín: así llamamos a quien se pone delante de los demás."],
			["Aldric fue maestro de este gremio. Ahora descansa como tal, y su sitio en la fragua queda libre.", "Es tuyo. Maestro del Yunque. Los Doce llegaron hasta aquí antes de que el Umbral los llamara."]]},
	"Halcón": {"nombre": "Leandra, ojo del Halcón", "modelo": "maestro_halcon",
		"saluda": ["Te he oído llegar desde el poste. Eso habrá que arreglarlo. Soy Leandra, del Gremio del Halcón.",
			"Los Doce Guardianes aprendieron a cazar con nosotros. El primer día hacían tanto ruido como tú.",
			"Llevas una esquirla de su Sello y no sabes usarla. Eso es un oficio, y se aprende trabajando. ¿Entras?"],
		"asciende": [
			["Limpio y rápido. No te vieron hasta que ya era tarde. Has subido un escalón.", "Tu esquirla te ha enseñado otra cosa. Pruébala donde no haya casas."],
			["El chamán miraba al cielo, y tú venías por el suelo. Bien pensado. Otro escalón."],
			["Aldric era de los nuestros antes que de nadie. Mejor tú que yo. Gracias.", "No me queda nada que enseñarte. Los Doce llegaron hasta aquí antes de que el Umbral los llamara."]]},
	"Velo": {"nombre": "Isaura, guarda del Velo", "modelo": "maestro_velo",
		"saluda": ["He sentido encenderse una esquirla, y aquí estás. Soy Isaura, del Gremio del Velo.",
			"Nosotros tejimos los Sellos que guardaban los Doce. Ellos también empezaron ovillando hilo.",
			"Llevas un trozo de uno y no sabes usarlo. Eso es un oficio, y se aprende trabajando. ¿Entras?"],
		"asciende": [
			["El camino vuelve a sonar como debe. Ya no ovillas hilo: tejes luz.", "Tu esquirla ha soltado otra hebra. Cuidado: esta cae del cielo."],
			["He oído apagarse los cantos del chamán. Desde hoy, en Torrevela te llamarán hechicera."],
			["Morir y no saberlo es la peor de las magias. A Aldric se la has quitado tú.", "Guarda del Velo, como yo. Los Doce llegaron hasta aquí antes de que el Umbral los llamara."]]},
}

## `quien`: enemigo y dónde se pone respecto a `donde`. `pide`: lo que dice el maestro al encargarlo.
const TRABAJOS := [
	{"nombre": "La carreta de Fabián", "donde": Vector2(18.6, 63), "exp": 60,
		"quien": [["saqueador", -1.8, 0.4], ["saqueador", 1.8, -0.6], ["saqueador", 0.2, -3.0]],
		"meta": "Ve a por la carreta de Fabián, en el camino del sur",
		"pide": ["Primer trabajo: Fabián, el carretero, está parado en el camino del sur. Hay saqueadores y no se atreve a seguir.",
			"Acompáñalo hasta aquí. Trae la comida de todo el pueblo.",
			"Cada pelea te enseña algo. Mira tu Oficio, arriba a la derecha, y decide en qué quieres mejorar."]},
	{"nombre": "El que llama a los otros", "donde": Vector2(-80, 25.4), "exp": 90,
		"quien": [["chaman", 0.0, 0.0], ["saqueador", 2.4, 1.6], ["saqueador", 2.0, -2.0]],
		"meta": "Acaba con el chamán del camino del oeste",
		"pide": ["Los saqueadores no vinieron solos: los llama un chamán, en el camino del oeste. Lo protegen tres tótems.",
			"De cada tótem sale una llama que da vueltas a ras de suelo. Salta cuando llegue, acércate y arráncalo.",
			"Sin tótems, el chamán tendrá que salir. Lanza fuego frío: no te quedes en línea recta."]},
	{"nombre": "El caballero sin guerra", "donde": Vector2(-17.6, -37.2), "exp": 140,
		"quien": [["aldric", 0.0, 0.0]], "cuenta": ["«Buen golpe… Entonces, ¿ya no hace falta que vigile?»", "Aldric clava el mandoble junto a la garita, hinca la rodilla y mira el camino. Está vacío. Está tranquilo.", "«Relevo hecho. Dile a tu gremio que el camino es tuyo.» Y se va como se va la niebla."],
		"meta": "Da descanso a Aldric en el bosque",
		"pide": ["Queda el examen. Aldric peleó junto a los Doce y volvió para guardar el camino del bosque. No sabe que ha muerto.",
			"Lleva cien años esperando a que alguien le haga el relevo. Ve a su garita y hazlo bien."]},
]
const ESPERA := ["El trabajo sigue ahí fuera. Yo no me muevo de aquí."]
const LIBRE := ["El valle no se queda limpio solo. Hay trabajo para quien tiene oficio."]
## Trabajos que se repiten cuando ya se es maestro.
const RONDAS := [
	{"meta": "Limpia de lobos el camino del sur", "donde": Vector2(10.4, 37), "exp": 50, "quien": [["lobo", -1.6, 0.0], ["lobo", 1.6, 0.4], ["lobo", 0.0, -2.4]]},
	{"meta": "Limpia el camino del oeste", "donde": Vector2(-39, 11.8), "exp": 60, "quien": [["saqueador", 0.0, 1.8], ["saqueador", 0.0, -1.8], ["lobo", 2.4, 0.0]]},
	{"meta": "Un chamán ha vuelto al bosque: échalo", "donde": Vector2(-17.6, -37.2), "exp": 70, "quien": [["chaman", 0.0, 0.0], ["lobo", 2.0, 2.0], ["lobo", -2.0, 2.0]]},
	# Los de Calallave salen cuando el pueblo ya es amigo (capítulo II hecho)
	{"mapa": "calallave", "meta": "Hay ratas en la playa de Calallave", "donde": Vector2(20, 19.5), "exp": 90, "quien": [["rata", 0.0, 0.0], ["rata", 2.8, 0.6], ["rata", -2.8, 0.4], ["cobradora", 0.0, -3.0]]},
	{"mapa": "calallave", "meta": "Los ahogados han vuelto a la cala de Calallave", "donde": Vector2(-44, 20), "exp": 110, "quien": [["ahogado", 0.0, 0.0], ["ahogado", 3.2, 0.4], ["ahogado", -3.2, 0.6]]},
	{"mapa": "altaguarda", "desde": 3, "meta": "Han vuelto las gárgolas a la plaza de Altaguarda", "donde": Vector2(0, 40), "exp": 140, "quien": [["gargola", 0.0, 0.0], ["gargola", 4.0, 1.0]]},
	{"mapa": "altaguarda", "desde": 3, "meta": "Unos rezagados siguen de guardia en el patio de Altaguarda", "donde": Vector2(0, -20), "exp": 160, "quien": [["guardia", 0.0, 0.0], ["can", 3.6, 1.0], ["can", -3.6, 1.0]]},
	{"mapa": "cantalba", "desde": 4, "meta": "Quedan pájaros sin canto en la senda vieja de Cantalba", "donde": Vector2(-24, 5.2), "exp": 180, "quien": [["urogallo", 0.0, 0.0], ["cuervo", 3.4, 1.4], ["cuervo", -3.4, 1.4]]},
	{"mapa": "cantalba", "desde": 4, "meta": "La maleza ha echado dientes en la hondonada de Cantalba", "donde": Vector2(-17, -24), "exp": 200, "quien": [["dionea", 0.0, 0.0], ["dionea", 4.4, 1.0], ["ciempies", -4.0, 1.0]]},
	{"mapa": "claraluz", "desde": 5, "meta": "Las ranas del lago han subido a la senda de Claraluz", "donde": Vector2(-33, 24.5), "exp": 220, "quien": [["ranita", 0.0, 0.0], ["ranita", 3.2, 1.2], ["ranita", -3.2, 1.2]]},
	{"mapa": "claraluz", "desde": 5, "meta": "Las polillas rondan la luz de la ermita de Claraluz", "donde": Vector2(-38, -13), "exp": 240, "quien": [["polilla", 0.0, 0.0], ["polilla", 4.0, 1.4], ["nutria", -4.0, 1.4]]},
	{"mapa": "valle", "desde": 6, "meta": "Quedan ascuas con patas en el claro del Valle Quieto", "donde": Vector2(34, 11.5), "exp": 280, "quien": [["jabali", 0.0, 0.0], ["jabali", 4.0, 1.4], ["reno", -4.0, 1.4]]},
	{"mapa": "valle", "desde": 6, "meta": "Las umbras buscan la hora en la plaza de la torre", "donde": Vector2(2, -79), "exp": 300, "quien": [["umbra", 0.0, 0.0], ["umbra", 4.4, 1.4], ["umbra", -4.4, 1.4]]},
	{"mapa": "umbral", "desde": 7, "meta": "Han vuelto los ecos a la sala de los Doce", "donde": Vector2(0, 15), "exp": 360, "quien": [["eco", 0.0, -3.0, 0.65], ["eco", 5.0, 0.0, 0.65], ["zorro", -4.0, 1.0, 0.8]]},
	{"mapa": "umbral", "desde": 7, "meta": "Los zorros corren otra vez por la cima de la Escalera", "donde": Vector2(0, -108), "exp": 400, "quien": [["zorro", 0.0, 0.0, 0.8], ["zorro", 4.0, 2.0, 0.8], ["zorro", -4.0, 2.0, 0.8], ["eco", 0.0, -3.0, 0.65]]},
	{"mapa": "cumbre", "desde": 8, "meta": "Los ecos no se han enterado de que ya no hay nada que guardar", "donde": Vector2(0, 20), "exp": 460, "quien": [["eco", 0.0, -5.0, 0.8], ["guardia", -4.0, 0.0, 3.2], ["guardia", 4.0, 0.0, 3.2]]},
	{"mapa": "cumbre", "desde": 8, "meta": "El Coloso se aburre: sube a entrenar con él", "donde": Vector2(0, -36), "exp": 700, "quien": [["coloso", 0.0, 0.0, 0.25]]},
]
