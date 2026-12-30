class_name Altaguarda
## Capítulo III, «El relevo»: lo que se dice y se pelea en Altaguarda, y el prólogo de Darian. Solo datos.

## Las tres tumbas que hablan, en el cementerio: sitio, giro, texto.
const TUMBAS := [
	[Vector2(70.0, 63.5), -1.57, "lapida_1", "«Vharek, capitán de la Guardia. Subió a cerrar la grieta del cielo y no volvió. Esta tumba está vacía. Aquí se quedó su espada».", "Debajo pone: «La reconoceréis: tiene el pomo redondo»."],
	[Vector2(65.0, 63.8), -1.57, "lapida_2", "«Inés, su mujer. Le ató un cordón rojo a la espada para que no se olvidara de volver».", ""],
	[Vector2(75.0, 63.2), -1.57, "lapida_3", "«Martín, su hijo. Guardó la espada de su padre. No tiene ni una mella, porque Vharek nunca pegaba primero».", ""],
]
## Las cinco espadas clavadas: sitio, giro, modelo, cómo es. La buena es la espada_4.
const ESPADAS := [
	[Vector2(63.6, 58.2), 0.3, "espada_1", "Pomo redondo, cordón azul y la hoja entera."],
	[Vector2(66.6, 57.2), -0.2, "espada_2", "Pomo cuadrado, cordón rojo y la hoja entera."],
	[Vector2(69.6, 58.4), 0.1, "espada_3", "Pomo redondo, cordón rojo y la hoja llena de mellas."],
	[Vector2(72.6, 57.2), -0.4, "espada_4", "Pomo redondo, cordón rojo y la hoja entera."],
	[Vector2(75.6, 58.4), 0.2, "espada_5", "Pomo cuadrado, cordón azul y la hoja llena de mellas."],
]
const LA_BUENA := "espada_4"
const TORNOS := [[Vector2(-18.5, -30.0), 0.9], [Vector2(20.0, -31.0), -0.8], [Vector2(17.5, -9.5), -2.2]]
const LIBRO := Vector2(0.0, -36.8)
const PUESTO_ALIADO := Vector2(2.2, 5.6)
const BARRERA_GUARDIAS := [[Vector2(0.4, 83.0), PI], [Vector2(4.0, 83.0), PI]]
## Por dónde suben los vecinos dormidos: de su casa al portón. Cada uno, con su modelo y lo que dice al despertar.
const SONAMBULOS := [
	{"nombre": "Elvira", "modelo": "violante", "ruta": [Vector2(9, 36), Vector2(18, 29), Vector2(16, 20), Vector2(4, 17), Vector2(0, 11), Vector2(0, 4.0)], "dice": "¿Eh? ¿Qué hago en camisón en medio de la cuesta? … ¡Ay, madre! ¡El cuerno!"},
	{"nombre": "Bruno", "modelo": "telmo", "ruta": [Vector2(-20, 39), Vector2(-8, 42), Vector2(0, 42), Vector2(9, 36), Vector2(18, 29), Vector2(16, 20), Vector2(4, 17), Vector2(0, 11), Vector2(0, 4.0)], "dice": "Estaba soñando que formaba en un patio. Hacía frío, y no se acababa nunca."},
	{"nombre": "Nuño", "modelo": "casto", "ruta": [Vector2(30, 48.5), Vector2(12, 44), Vector2(0, 42), Vector2(9, 36), Vector2(18, 29), Vector2(16, 20), Vector2(4, 17), Vector2(0, 11), Vector2(0, 4.0)], "dice": "Gracias. A mi hermano no le despertó nadie."},
]
## Los guardias de piedra del cuartel, y los tres trozos de la orden.
const FIRMES := [Vector2(-84.4, -36.4), Vector2(-75.6, -37.8), Vector2(-83.6, -32.6), Vector2(-76.6, -30.2), Vector2(-80.0, -34.6)]
const HOJAS := [[Vector2(-80, -38.2), "«Orden de relevo. Yo, Vharek, capitán de la Guardia…»"], [Vector2(-84.2, -27.5), "«…mando que, si no vuelvo antes del deshielo, la Guardia quede libre…»"], [Vector2(-75.8, -34.0), "«…y que cada uno se vaya a su casa. Gracias por esperarme»."]]
const PUERTA_CUARTEL := Vector2(-80, -16.5)

const PELEAS := {
	Mision.Paso.GARGOLAS: {"donde": Vector2(0, 40), "exp": 110, "fin": "La plaza está a salvo", "quien": [["gargola", 0.0, 0.0], ["can", 3.6, 1.6], ["can", -3.6, 1.6]]},
	Mision.Paso.CAPITAN: {"donde": Vector2(0, -31.5), "exp": 280, "fin": "«Relevo… aceptado»", "quien": [["malrec", 0.0, 0.0]]},
	Mision.Paso.DA_PELEA: {"donde": Vector2(66, 66), "exp": 0, "fin": "Las gárgolas han caído", "quien": [["gargola", 0.0, 0.0, 0.14], ["gargola", 3.6, 1.0, 0.14]]},
}
## Quién salta al soltar cada torno: lo que se pone, respecto al torno.
const GUARDIAS := [
	[["guardia", 5.0, 3.0], ["guardia", 1.0, 6.5]],
	[["can", -5.0, 2.0], ["can", -4.5, 5.0], ["can", -1.0, 6.5]],
	[["gargola", -6.0, -2.0], ["guardia", -4.0, -6.0]],
]
const REFUERZO := [["guardia", 5.0, -2.0, 0.55], ["guardia", -5.0, -2.0, 0.55]]
## Los canes que salen al paso de la llama: sitio y dureza.
const ACECHAN := [[Vector2(50, 12), 0.5], [Vector2(-57, 18), 0.5], [Vector2(76, -22), 0.5]]

const METAS := {
	Mision.Paso.SUBIDA: "Toma el camino del este hasta Altaguarda",
	Mision.Paso.PADRE: "Habla con Rodrigo Vharek, en su casa",
	Mision.Paso.ESTELAS: "Despierta a los tres vecinos antes de que lleguen al portón",
	Mision.Paso.SONAMBULOS: "Despierta a los tres vecinos antes de que lleguen al portón",
	Mision.Paso.GARGOLAS: "¡Gárgolas en la plaza! Defiende el pueblo",
	Mision.Paso.LLAMA: "Lleva la llama de la plaza a las tres almenaras",
	Mision.Paso.ORDEN: "Junta los tres trozos de la orden, en el cuartel viejo",
	Mision.Paso.PORTON: "Sube al portón de la Guarda",
	Mision.Paso.TORNOS: "Suelta los tres tornos del patio",
	Mision.Paso.CAPITAN: "Entrégale la orden al capitán Malrec",
	Mision.Paso.LIBRO: "Firma el relevo en el libro de guardia",
	Mision.Paso.CUERNO: "Vuelve a casa de Rodrigo",
	Mision.Paso.VUELTA: "Vuelve al cruce y cuéntaselo a tu gremio",
	Mision.Paso.DA_PADRE: "Habla con Rodrigo, tu padre",
	Mision.Paso.DA_ESTELAS: "Lee las tres tumbas de tu familia, en el cementerio",
	Mision.Paso.DA_ESPADA: "Encuentra la espada de Vharek entre las cinco",
	Mision.Paso.DA_PELEA: "Vence a las gárgolas del cementerio",
	Mision.Paso.DA_BARRERA: "Pide paso a los guardias de la barrera",
	Mision.Paso.DA_SALIDA: "Ve al cruce por el camino del sur",
}
## Por qué se hace cada cosa: lo enseña «Mi misión».
const PORQUES := {
	Mision.Paso.SUBIDA: "En Altaguarda hay una guardia que lleva cien años en su puesto. No deja salir a nadie del pueblo, y por las noches se lleva a los vecinos.",
	Mision.Paso.PADRE: "Rodrigo es de la familia de Vharek, el capitán que dejó a la guardia esperando. Nadie sabe más que él de esto.",
	Mision.Paso.SONAMBULOS: "Cuando suena el cuerno, los vecinos se levantan dormidos y suben a la fortaleza. Si cruzan el portón, se quedan allí de guardia.",
	Mision.Paso.GARGOLAS: "Has despertado a los vecinos que la guardia venía a buscar. Ahora baja a buscarlos por la fuerza.",
	Mision.Paso.LLAMA: "Tres fuegos encendidos en el monte son la señal de que llega el relevo. Es lo único que hará que los guardias abran el portón.",
	Mision.Paso.ORDEN: "La guardia solo obedece una orden escrita. Vharek la dejó firmada antes de irse, pero nadie llegó a leerla.",
	Mision.Paso.PORTON: "Ya tienes la señal y la orden. Falta que alguien diga las palabras delante del portón.",
	Mision.Paso.TORNOS: "Tres cadenas sujetan la puerta de la torre. Dentro está el capitán Malrec, el que manda en la guardia.",
	Mision.Paso.CAPITAN: "Malrec lleva cien años esperando a Vharek. Hasta que él no acepte el relevo, ningún guardia podrá descansar.",
	Mision.Paso.LIBRO: "La guardia termina cuando alguien firma en el libro. Falta una sola firma.",
	Mision.Paso.CUERNO: "Los vecinos han vuelto a casa. Rodrigo tiene algo para ti.",
	Mision.Paso.VUELTA: "Tu gremio querrá saber lo que ha pasado, y te dirá qué pueblo es el siguiente.",
	Mision.Paso.DA_PADRE: "Anoche volvió a sonar el cuerno de la fortaleza, y esta mañana falta otro vecino. Tu padre sabe por qué.",
	Mision.Paso.DA_ESTELAS: "Para cerrar la grieta hace falta una espada de verdad. La de Vharek está en el cementerio, y las tumbas dicen cómo es.",
	Mision.Paso.DA_ESPADA: "Hay cinco espadas clavadas y solo una es la de Vharek. Tiene que cumplir lo que dicen las tres tumbas.",
	Mision.Paso.DA_PELEA: "Las gárgolas son de la guardia. No quieren que nadie se lleve esa espada.",
	Mision.Paso.DA_BARRERA: "Nadie ha salido de Altaguarda en cien años. Los guardias no lo permiten. Pero nunca han visto a un Vharek con su espada.",
	Mision.Paso.DA_SALIDA: "La grieta se abrió sobre el cruce de caminos. Allí empieza tu viaje. Y has prometido volver.",
}

const CARTA := ["Ha llegado una carta del este, de un pueblo de montaña que se llama Altaguarda.",
	"«Los guardias de la fortaleza no dejan salir a nadie del pueblo. Y de noche suena un cuerno, y por la mañana falta un vecino. Ayudadnos»."]
const AYUDA := ["Se han llevado a once vecinos. Cuando suena el cuerno se levantan dormidos, suben a la fortaleza y se quedan allí, de guardia.",
	"La culpa es de mi familia. Hace cien años, el capitán Vharek les dijo a sus soldados: «Guardad esta puerta hasta que yo vuelva». Se fue a cerrar la grieta y no volvió. Ellos siguen esperando.",
	"¡El cuerno! ¿Lo oyes? Esta noche van tres. ¡Corre a la cuesta y despiértalos antes de que lleguen al portón!"]
const FORASTERO := ["¿Vienes del cruce? Entonces han leído mi carta. Soy Rodrigo. Rodrigo Vharek."]
## Lo que añade el maestro, lo que se cuenta al llegar, lo que se habla con Rodrigo, con el capitán y ante el libro, y lo que dice el gremio al volver.
const HEROES := {
	"darian": {"carta": ["La carta es de tu padre, Darian. Hay algo más: «Hijo, dijiste que volverías. Es la hora»."],
		"llega": ["«Prometí volver. Y esta vez traigo una armadura y a alguien que me ayude.»"],
		"padre": ["¡Darian! Te fuiste con una espada vieja y vuelves con una armadura de Guardián. Pasa, hijo."],
		"capitan": ["«Un Vharek. Cien años tarde. ¿Traes el relevo, o traes otra promesa?»", "«Traigo la orden que él firmó. Se ha acabado la guardia, capitán.»"],
		"libro": ["En el libro, la última firma es la de Vharek. Debajo hay una línea vacía.", "Escribes: «Darian Vharek. Relevo hecho. Podéis descansar»."],
		"cierra": ["Has relevado a la guardia que dejó tu familia. Vharek quiso hacerlo todo solo; tú has pedido ayuda. Por eso te ha salido bien.", "El siguiente pueblo es Cantalba. Allí los pájaros se han quedado callados, y la gente ya no recuerda ninguna canción. Cuando estés listo, hablamos."]},
	"aelis": {"carta": ["Allí hace falta alguien que vea de noche y corra más que nadie. He pensado en ti, Aelis."],
		"llega": ["«Ni un nido en toda la muralla. Los pájaros no se fían de los que nunca duermen.»"],
		"padre": FORASTERO,
		"capitan": ["«Una arquera. Me falta una en la muralla norte. Ocupa tu puesto.»", "«No. Traigo una orden de Vharek: la guardia ha terminado.»"],
		"libro": ["En el libro, la última firma es la de Vharek. Debajo hay una línea vacía.", "Escribes: «Relevo hecho. Podéis volar». Y firmas: Aelis, de Cantalba."],
		"cierra": ["Has relevado a la guardia, y los pájaros han vuelto a la torre. Bien hecho.", "El siguiente pueblo es el tuyo, Aelis: Cantalba. Los pájaros siguen callados, y la gente ya no recuerda ninguna canción. Cuando estés lista, hablamos."]},
	"zuri": {"carta": ["Una puerta que lleva cien años cerrada. He pensado en ti, Zuri. No sé por qué."],
		"llega": ["«Una fortaleza llena de guardias y ni un ladrón. Mala señal.»"],
		"padre": FORASTERO,
		"capitan": ["«¡Alto! Has entrado sin permiso.»", "«Es lo que mejor se me da. Pero hoy traigo un papel firmado: la guardia ha terminado.»"],
		"libro": ["En el libro, la última firma es la de Vharek. Debajo hay una línea vacía.", "Escribes: «Deuda pagada. Podéis iros a casa». Y firmas: Zuri, de Calallave."],
		"cierra": ["Has relevado a la guardia. Varn cobraba deudas que no existían, y ellos pagaban una que nadie les pedía. Bien hecho.", "El siguiente pueblo es Cantalba. Allí los pájaros se han quedado callados, y la gente ya no recuerda ninguna canción. Cuando estés lista, hablamos."]},
	"lyra": {"carta": ["En esa torre hay luces que llevan cien años sin apagarse. Me gustaría que las vieras tú, Lyra."],
		"llega": ["«Esas luces no son velas. Son los guardias. Están cansados.»"],
		"padre": FORASTERO,
		"capitan": ["«Apaga ese bastón. Aquí no entra más luz que la nuestra.»", "«La vuestra ya puede apagarse, capitán. Traigo la orden: la guardia ha terminado.»"],
		"libro": ["En el libro, la última firma es la de Vharek. Debajo hay una línea vacía.", "Escribes: «Ya es de día. Podéis dormir». Y firmas: Lyra, de Claraluz."],
		"cierra": ["Has relevado a la guardia, y las luces de la torre por fin descansan. Bien hecho.", "El siguiente pueblo es Cantalba. Allí los pájaros se han quedado callados, y la gente ya no recuerda ninguna canción. Cuando estés lista, hablamos."]},
}
const CUERNO_SUENA := "Suena el cuerno. Tres vecinos salen dormidos de sus casas. ¡Tócalos para despertarlos!"
const SE_ESCAPA := "%s ha llegado al portón, y los guardias lo mandan otra vez al principio de la fila. ¡Prueba otra vez!"
const BAJAN := ["Los tres están despiertos. Arriba, en la muralla, algo se da cuenta de que falta gente en la fila.", "«¡Tres ausentes! ¡A buscarlos!». Una gárgola salta de la torre y baja hacia la plaza."]
const TRAS_GARGOLAS := ["Rodrigo llega corriendo con una antorcha. «¡Los has despertado! Nadie lo había conseguido nunca».",
	"«Escucha. La guardia tenía una señal: tres fuegos en el monte querían decir “llega el relevo”. Si los ven, abrirán el portón».",
	"«Hay tres almenaras: una al oeste, otra al este y la última al norte, más arriba. Coge fuego del brasero y corre: con este viento la llama dura poco»."]
const LLAMA_AYUDA := "La llama se gasta. Cada almenara que enciendes te da fuego nuevo."
const LLAMA_MUERE := "El viento apaga la llama. Coge fuego otra vez del brasero o de una almenara encendida."
const LLAMAS_LISTAS := ["Los tres fuegos arden en el monte. En la fortaleza se oye un murmullo: «¿Llega el relevo?».",
	"Pero la guardia solo obedece órdenes escritas. En el cuartel viejo, al oeste, está el despacho de Vharek. Si dejó alguna orden, estará allí."]
const CUARTEL := ["En la puerta del cuartel hay algo grabado: «La guardia solo descansa mientras alguien la mira».", "Dentro hay cinco guardias de piedra. ¿Ese no estaba antes más lejos?"]
const FIRMES_AYUDA := "Los guardias de piedra solo se mueven si les das la espalda. ¡Date la vuelta a menudo!"
const FIRME_TOCA := "¡Alto! El guardia te saca del cuartel. Los trozos que tienes no se pierden."
const ORDEN_ENTERA := ["Juntas los tres trozos: «Si no vuelvo antes del deshielo, la Guardia queda libre. Que cada uno se vaya a su casa. Gracias por esperarme. — Vharek».",
	"Vharek sí los relevó. Pero la orden se rompió y nadie la leyó. Llevan cien años de guardia por un papel roto.",
	"Los guardias de piedra bajan las lanzas. Uno hasta se sienta."]
const PORTON := ["Al otro lado del portón se oyen cien botas a la vez, y una voz: «¿Quién releva?»."]

## Quien se une: Darian; y si la partida es suya, Lyra.
const ALIADO := {
	"darian": ["Hay un chico con un escudo plantado delante del portón. Lleva tres noches ahí.",
		"«Soy Darian Vharek. Esos guardias esperan a mi familia. Vine a relevarlos, pero ellos quieren una señal y una orden, y yo no tenía ninguna de las dos».",
		"«¿Tú has encendido los fuegos? ¿Y esa es la orden? Entonces entro contigo. Y mira: también tengo una esquirla del Sello»."],
	"lyra": ["Hay una maga delante del portón, contando ventanas con el bastón. Lleva tres noches ahí.",
		"«Soy Lyra, de Claraluz. En mi pueblo se apagan los colores, y aquí hay luces que no pueden apagarse. Creo que es el mismo problema: la grieta».",
		"«Y mira: tengo una esquirla del Sello, como la tuya. Contesta tú, que es tu familia. Yo entro contigo»."],
}
const CONTESTA := "«¡Yo relevo!». El portón se abre muy despacio. Dentro hay un patio, once vecinos dormidos de pie y una torre cerrada con tres cadenas."
const TORNO := "Sueltas el torno y la cadena cae al suelo. Alguien, detrás de ti, saca la espada."
const PREMIO := ["Han bajado los once, y lo primero que han preguntado es qué hay para desayunar.",
	"El último traía esto: el cuerno de la Guardia. Lleva cien años llamando a gente dormida. Quédatelo tú.",
	"Cuando estés en peligro, sonará solo y te curará. Es su manera de dar las gracias."]

## Lo que dice cada vecino: con la guardia en pie y con la guardia relevada.
const CHARLA := {
	"Rodrigo": [["Cien años de guardia por una promesa. Si ves a mi antepasado por ahí arriba, dile que hay gente esperándolo."], ["Esta mañana un vecino me ha dado los buenos días. Hacía años. Dije «igualmente», y creo que acerté."]],
	"Justa": [["Mi marido, Tomé, subió anteanoche. Dormido y descalzo. Le dejo la puerta abierta y el pan tapado."], ["Ahí está Tomé, durmiendo otra vez. Pero en su cama. Así da gusto."]],
	"Sancho": [["De noche me ato a la cama, por si me toca.", "Un consejo: los guardias firmes paran con el escudo lo que les llega de frente. Búscales la espalda, o espera a que ataquen."], ["Anoche no me até. Dormí fatal, de lo contento que estaba."]],
	"Guardia de la barrera": [["¡Alto! ¿Eres del pueblo? … No estás en la lista. Entonces puedes entrar y salir. Los de aquí, no: órdenes del capitán."], [""]],
}
const GUARDIA_DARIAN := ["¡Alto! … Vharek. Has vuelto. El último que lo prometió no lo hizo.", "Llevamos cien años de pie. Date prisa, por favor."]

# --- Prólogo de Darian ---
const PRO_LLEGA := ["«Anoche volvió a sonar el cuerno. Hoy falta Tomé, el marido de la panadera. Ya van once. Tengo que hablar con mi padre.»"]
const PRO_PADRE := ["Lo has oído, ¿verdad? Se han llevado a Tomé. Y todo empezó con nuestra familia, Darian.",
	"Vharek mandaba la guardia de esa fortaleza. Les dijo: «No os mováis hasta que yo vuelva». Subió a cerrar la grieta y no volvió. Llevan cien años esperando.",
	"«Entonces hay que cerrar la grieta, padre. Todo viene de ahí. Voy a ir yo.»",
	"Con un palo no vas a ninguna parte. La espada de Vharek está en el cementerio, al este, entre otras cuatro. Lee las tumbas de la familia: dicen cuál es."]
const PRO_ESPADAS := ["«Pomo redondo. Cordón rojo. Y ni una mella.»", "«Hay cinco espadas clavadas junto a las tumbas. Tengo que encontrar la que cumple las tres cosas.»"]
const PRO_NO := "Tiras con fuerza y no se mueve. No es esta."
const PRO_SI := ["Pomo redondo, cordón rojo y la hoja entera. Tiras… y sale de la piedra sin ningún esfuerzo.", "«Es ligera. Como si hubiera estado esperando.»", "Se oye un batir de alas de piedra. Dos gárgolas de la fortaleza bajan sobre el cementerio."]
const PRO_TRAS := ["«La espada de Vharek. Ahora solo falta lo más difícil: salir de este pueblo.»", "«Los guardias de la barrera, en el camino del sur, no han dejado pasar a nadie en cien años.»"]
const PRO_BARRERA := ["«¡Alto! Nadie sale de Altaguarda. Órdenes del capitán».",
	"«Soy Darian Vharek. Esta es la espada de Vharek.»",
	"Los dos guardias se miran. «Un Vharek nos dijo que volvería. Todavía lo estamos esperando».",
	"«Lo sé. Voy a cerrar la grieta que él dejó abierta. Y luego volveré a relevaros. Os lo prometo.»",
	"El palo de la barrera se levanta, por primera vez en cien años. «Pasa, Vharek. Pero esta vez… vuelve»."]
