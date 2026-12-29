class_name Altaguarda
## Capítulo III, «El relevo»: lo que se dice y se pelea en Altaguarda, y el prólogo de Darian. Solo datos.

const ESTELAS := [
	[Vector2(9.4, 39.4), -1.9, "«Aquí juró Vharek, capitán de los Doce: volveré antes del deshielo. Quien guarde esta puerta, que la guarde hasta que yo lo releve»."],
	[Vector2(13.6, 25.4), 1.5, "«Aquí juró su hijo. Subió con el relevo en la mano, oyó pasos detrás del portón y se dio la vuelta». Debajo, a cuchillo: «Cobarde». Es la misma letra."],
	[Vector2(-3.4, 12.4), 1.0, "Esta no tiene nombre. Solo una frase, repetida hasta gastar la piedra: «¿Quién releva?»."],
]
const TORNOS := [[Vector2(-18.5, -30.0), 0.9], [Vector2(20.0, -31.0), -0.8], [Vector2(17.5, -9.5), -2.2]]
const LIBRO := Vector2(0.0, -36.8)
const PUESTO_ALIADO := Vector2(2.2, 5.6)

const PELEAS := {
	Mision.Paso.GARGOLAS: {"donde": Vector2(0, 40), "exp": 110, "fin": "La plaza está a salvo", "quien": [["gargola", 0.0, 0.0], ["can", 3.6, 1.6], ["can", -3.6, 1.6]]},
	Mision.Paso.CAPITAN: {"donde": Vector2(0, -31.5), "exp": 280, "fin": "«Relevo… aceptado»", "quien": [["malrec", 0.0, 0.0]]},
	Mision.Paso.DA_PELEA: {"donde": Vector2(0, 40), "exp": 0, "fin": "Han alzado el vuelo", "quien": [["gargola", 0.0, 0.0, 0.14], ["gargola", 3.6, 1.0, 0.14]]},
}
## Quién salta al soltar cada torno: lo que se pone, respecto al torno.
const GUARDIAS := [
	[["guardia", 5.0, 3.0], ["guardia", 1.0, 6.5]],
	[["can", -5.0, 2.0], ["can", -4.5, 5.0], ["can", -1.0, 6.5]],
	[["gargola", -6.0, -2.0], ["guardia", -4.0, -6.0]],
]
const REFUERZO := [["guardia", 5.0, -2.0, 0.55], ["guardia", -5.0, -2.0, 0.55]]

const METAS := {
	Mision.Paso.SUBIDA: "Toma el camino del este hasta Altaguarda",
	Mision.Paso.PADRE: "Busca la casa de los Vharek, a las afueras",
	Mision.Paso.ESTELAS: "Lee las tres estelas de la cuesta",
	Mision.Paso.GARGOLAS: "¡Bajan a la plaza! Defiende el pueblo",
	Mision.Paso.PORTON: "Sube al portón de la Guarda",
	Mision.Paso.TORNOS: "Suelta los tres tornos del patio, en el orden que quieras",
	Mision.Paso.CAPITAN: "Releva al capitán Malrec, al pie de la torre",
	Mision.Paso.LIBRO: "Firma en el libro de guardia",
	Mision.Paso.CUERNO: "Vuelve a casa de los Vharek",
	Mision.Paso.VUELTA: "Vuelve al cruce y cuéntaselo a tu gremio",
	Mision.Paso.DA_PADRE: "Habla con tu padre",
	Mision.Paso.DA_ESTELAS: "Lee las tres estelas de la cuesta",
	Mision.Paso.DA_PELEA: "¡Bajan a la plaza! Defiende el pueblo",
	Mision.Paso.DA_SALIDA: "Sal del pueblo por el camino del sur",
}

const CARTA := ["¿Has mirado al este por la noche? La fortaleza del monte lleva doscientos años vacía. Y está encendida.",
	"Ha bajado una muchacha de Altaguarda. Dice que suena un cuerno, y que cada vez que suena falta un vecino por la mañana."]
## Lo que añade el maestro, lo que se cuenta al llegar, lo que se habla con Rodrigo, con el capitán y ante el libro, y lo que dice el gremio al volver.
const HEROES := {
	"darian": {"carta": ["Es tu casa, y es tu apellido el que gritan desde arriba. No te lo pido. Te lo cuento."],
		"llega": ["El pueblo tiene todas las ventanas al sur. Nadie construye una ventana que mire a la Guarda.", "«Me fui para no oír el cuerno. Se oye igual en todas partes.»"],
		"padre": ["Has vuelto con otra cara. Y con otra chapa. Tu madre habría dicho algo; a mí solo me sale: «pasa».", "Se han llevado a once. Suben dormidos, con los ojos abiertos, y forman en el patio. La guardia está incompleta, Darian. Se está completando."],
		"capitan": ["«Sangre de Vharek. Doscientos años tarde. ¿Traes el relevo o traes otra promesa?»", "«Traigo las dos manos. Y se acabó la guardia, capitán.»"],
		"libro": ["Bajo la última firma de Vharek queda una línea en blanco. Alguien le ha quitado el polvo cada noche.", "«Darian Vharek. Relevo hecho. Podéis descansar.»"],
		"cierra": ["Doscientos años de guardia y la cierras tú, con una firma. Vharek abrió la grieta por correr solo. Tú has vuelto acompañado."]},
	"aelis": {"carta": ["Allí los pájaros no callan: huyen. Tú sabrás leer eso mejor que yo."],
		"llega": ["El pueblo tiene todas las ventanas al sur. Nadie construye una ventana que mire a la Guarda.", "«Ni un nido en toda la muralla. Las aves no se fían de lo que no duerme.»"],
		"padre": ["¿Vienes del cruce? Eres la primera persona que sube en años. Soy Rodrigo. Rodrigo Vharek. Sí, ese Vharek.", "Se han llevado a once vecinos. Suben dormidos, con los ojos abiertos, y forman en el patio. La guardia está incompleta. Se está completando."],
		"capitan": ["«Un arco. Faltaba una arquera en el adarve norte. Ocupa tu puesto.»", "«Mi puesto está fuera. Y el tuyo también, desde hace mucho.»"],
		"libro": ["El libro está abierto por el día en que Vharek se fue. Desde entonces, cada noche, la misma palabra: «Esperamos».", "Escribes una sola línea: «Relevo hecho. Podéis volar»."],
		"cierra": ["Han vuelto las cornejas a la torre. Eso lo has hecho tú, aunque no lo ponga en ningún libro."]},
	"zuri": {"carta": ["Una fortaleza cerrada por dentro. He pensado en ti, no sé por qué."],
		"llega": ["El pueblo tiene todas las ventanas al sur. Nadie construye una ventana que mire a la Guarda.", "«Una fortaleza llena y ni un ladrón que lo cuente. Mala señal.»"],
		"padre": ["¿Vienes del cruce? Eres la primera persona que sube en años. Soy Rodrigo. Rodrigo Vharek. Sí, ese Vharek.", "Se han llevado a once vecinos. Suben dormidos, con los ojos abiertos, y forman en el patio. La guardia está incompleta. Se está completando."],
		"capitan": ["«Alto. Has entrado sin dar el santo y seña.»", "«Es lo que mejor se me da. Venga, capitán: te cambio la guardia por un descanso.»"],
		"libro": ["El libro está abierto por el día en que Vharek se fue. Desde entonces, cada noche, la misma palabra: «Esperamos».", "Escribes con letra de tu madre, que es la buena: «Deuda saldada. Podéis iros»."],
		"cierra": ["Varn cobraba deudas y Malrec las pagaba. Tú has acabado con las dos cosas. Ya no sé si llamarte ladrona o jueza."]},
	"lyra": {"carta": ["Las luces de esa torre no gastan aceite. Llevan dos siglos ardiendo con otra cosa. Me gustaría que lo vieras tú."],
		"llega": ["El pueblo tiene todas las ventanas al sur. Nadie construye una ventana que mire a la Guarda.", "«Eso de ahí arriba no son velas. Son promesas. Arden peor.»"],
		"padre": ["¿Vienes del cruce? Eres la primera persona que sube en años. Soy Rodrigo. Rodrigo Vharek. Sí, ese Vharek.", "Se han llevado a once vecinos. Suben dormidos, con los ojos abiertos, y forman en el patio. La guardia está incompleta. Se está completando."],
		"capitan": ["«Apaga ese bastón. En la Guarda no entra más luz que la nuestra.»", "«La vuestra se acabó hace doscientos años, capitán. Yo solo vengo a soplar.»"],
		"libro": ["El libro está abierto por el día en que Vharek se fue. Desde entonces, cada noche, la misma palabra: «Esperamos».", "Escribes una línea y la tinta se enciende: «Ya es de día. Podéis dormir»."],
		"cierra": ["Has apagado una torre entera sin tocar una vela. Eso, en Torrevela, es un cuento para niñas. Hasta hoy."]},
}
const ENCARGO := ["Lee las estelas de la cuesta. Están todas las excusas de mi familia, en orden. Al final hay una pregunta.",
	"Llevamos dos siglos sin contestarla. Apréndetela, porque el portón solo se abre a quien la contesta."]
const SUENA := "Tres toques de cuerno, largos, desde la torre. En el pueblo se cierran todas las puertas a la vez. Algo salta del adarve y no cae: planea."
const PORTON := ["Al otro lado del portón, cien botas se ponen firmes. Una sola voz, que son muchas: «¿Quién releva?»."]

## Quien se une: Darian; y si la partida es suya, Lyra.
const ALIADO := {
	"darian": ["Hay alguien plantado ante el portón, con el escudo en el brazo y sin llamar. Lleva tres noches ahí.",
		"«Darian. Vharek, sí. Vine a relevarlos y no me salió la voz. Es curioso: uno practica una frase toda la vida».",
		"«Tú y yo llevamos lo mismo en la bolsa. Lo oigo latir desde aquí. Contigo delante creo que me sale»."],
	"lyra": ["Hay alguien contando ventanas, con un bastón apoyado en la muralla. Lleva tres noches ahí.",
		"«Lyra, de Claraluz. Allí las vidrieras se apagan; aquí hay luces que no saben apagarse. Pensé que podríamos cambiarnos el problema».",
		"«Tú y yo llevamos lo mismo en la bolsa. Lo oigo latir desde aquí. Contesta tú, que es tu apellido. Yo te alumbro»."],
}
const CONTESTA := "«¡Yo relevo!». El portón se queja, y se abre. Detrás hay un patio, once vecinos dormidos en formación y una torre sujeta con tres cadenas."
const TORNO := "La cadena tira de la torre como si pudiera escaparse. Al soltar el torno, el hierro corre entero… y alguien, detrás de ti, desenvaina."
const PREMIO := ["Han bajado los once. Preguntaban por el desayuno. Justa los ha regañado a todos, y no veas qué bien sonaba.",
	"Esto lo traía el último. Es el cuerno de la Guardia. Doscientos años llamando a alguien. Ahora, que llame por ti.",
	"Cuando las cosas se pongan feas, sonará solo. No me preguntes cómo lo sé. Es que lo estoy oyendo callarse."]

## Lo que dice cada vecino: con la guardia en pie y con la guardia relevada.
const CHARLA := {
	"Rodrigo": [["Vivimos aquí fuera por no dar conversación. Cinco generaciones sin dar conversación."], ["Esta mañana me han dado los buenos días. No supe qué contestar. Creo que dije «igualmente»."]],
	"Justa": [["Mi marido subió anteanoche. Descalzo. Le dejo la puerta abierta y el pan tapado.", "Si lo ves en la fila, dile que se ponga las botas."], ["Ahí lo tienes, durmiendo otra vez. Pero en la cama. Así da gusto.", "A este pan le he puesto nombre: relevo. Se lo comen los que llegan tarde."]],
	"Sancho": [["De día guardo la cuesta. De noche me ato a la cama, por si acaso me toca.", "Sus escudos paran cualquier cosa que venga de frente. Si te sale un guardia firme, búscale la espalda, o espera a que ataque."], ["Anoche no me até. Dormí fatal, de lo bien que estaba."]],
}

# --- Prólogo de Darian ---
const PRO_LLEGA := ["Altaguarda vive de espaldas a su montaña. A quien pregunta por la fortaleza, le hablan del tiempo.",
	"«Anoche volvió a sonar el cuerno. Tres veces. Padre hizo como que dormía. Yo también.»"]
const PRO_PADRE := ["Lo oíste. No pongas esa cara, tienes la de tu abuelo. Es el toque de relevo, Darian. Llaman a un Vharek.",
	"El primero se fue a cerrar una grieta y la dejó abierta. Dejó también a cien hombres esperando. Eso no lo contamos.",
	"Está escrito en la cuesta, en tres piedras. Léelas antes de juzgarme."]
const PRO_SALE := ["El portón no se ha abierto. Al otro lado, cien botas se pusieron firmes, y una voz preguntó: «¿Quién releva?». No te salió ninguna palabra.",
	"«Aún no. No así, con una espada prestada. Primero cierro lo que abrió Vharek. Y cuando vuelva, contesto.»"]
