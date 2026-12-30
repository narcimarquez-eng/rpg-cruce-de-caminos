class_name Valle
## Capítulo VI, «Las tres luces»: lo que se dice y se pelea en el Valle Quieto. Solo datos.

## Dónde espera cada héroe que se une, y quién es: si es el protagonista, su sitio lo ocupa Lyra.
const PUESTOS := {
	Mision.Paso.CASCADA: ["zuri", Vector2(-63.4, 12.6), 2.6],
	Mision.Paso.BOSQUE: ["aelis", Vector2(17.4, 20.6), -1.2],
	Mision.Paso.TORRE: ["darian", Vector2(0.4, -70.4), 0.4],
}
const PLAZA := Vector2(2, -79)
const PELEAS := {
	Mision.Paso.RENOS: {"donde": Vector2(-74, 2), "exp": 260, "fin": "El agua deja de temblar", "quien": [["reno", 0.0, 0.0], ["reno", 4.0, -2.0], ["reno", -4.0, -2.0]]},
	Mision.Paso.ONDAR: {"donde": Vector2(-76, -9), "exp": 520, "fin": "Ondar baja los brazos", "quien": [["ondar", 0.0, 0.0]]},
	Mision.Paso.FRESNO: {"donde": Vector2(33.5, 11.5), "exp": 600, "fin": "Fresno deja de arder", "quien": [["fresno", 0.0, 0.0]]},
	Mision.Paso.UMBRAS: {"donde": Vector2(2, -79), "exp": 380, "fin": "Las umbras se deshacen", "quien": [["umbra", 0.0, 0.0], ["umbra", 4.4, 1.4], ["umbra", -4.4, 1.4]]},
	Mision.Paso.VALDEMAR: {"donde": Vector2(2, -81.5), "exp": 800, "fin": "Valdemar suelta la hora", "quien": [["valdemar", 0.0, 0.0]]},
}
## Quién sale de entre los troncos al abrir cada compuerta, y lo que piden ayuda los Guardianes.
const ACUDEN := [
	{"grito": "El agua despierta a las ascuas", "quien": [["jabali", 4.5, 4.0], ["jabali", -4.0, 5.0]]},
	{"grito": "Más ascuas entre los troncos", "quien": [["jabali", 5.0, -5.0], ["jabali", -4.5, -5.0]]},
	{"grito": "El bosque entero gruñe", "quien": [["jabali", 0.0, 7.0], ["jabali", -6.0, 5.0], ["reno", 5.0, 5.0]]},
]
const REFUERZOS := {
	Mision.Paso.ONDAR: ["Ondar golpea el agua y el agua responde", [["reno", 6.0, 3.0, 0.6], ["reno", -6.0, 3.0, 0.6]]],
	Mision.Paso.FRESNO: ["Fresno llama a sus ascuas", [["jabali", 6.0, 0.0, 0.6], ["jabali", -6.0, 0.0, 0.6]]],
	Mision.Paso.VALDEMAR: ["Valdemar llama a quienes nunca llegaron", [["umbra", 5.5, 3.0, 0.6], ["umbra", -5.5, 3.0, 0.6]]],
}

const METAS := {
	Mision.Paso.SENDA: "Cruza el arco del prado, junto al cruce",
	Mision.Paso.HILARIO: "Habla con el ermitaño, junto a la cabaña",
	Mision.Paso.VECINOS: "Devuelve a cada vecino parado lo que se le escapó",
	Mision.Paso.PUENTE: "Usa la rueda de la hora para poner entero el puente",
	Mision.Paso.CASCADA: "Cruza el puente: hay alguien junto a la poza",
	Mision.Paso.RENOS: "Defiéndete sobre el agua quieta",
	Mision.Paso.ONDAS: "Toca las cuatro piedras de la poza antes de que muera la onda",
	Mision.Paso.ONDAR: "Habla con Ondar, el Guardián de la cascada",
	Mision.Paso.SELLO_1: "Pon tu esquirla en el Sello de la orilla",
	Mision.Paso.BOSQUE: "Ve al bosque en llamas: alguien te espera allí",
	Mision.Paso.COMPUERTAS: "Abre las tres compuertas del cauce",
	Mision.Paso.FRESNO: "Habla con Fresno, el Guardián del bosque",
	Mision.Paso.SELLO_2: "Pon tu esquirla en el Sello del claro",
	Mision.Paso.SOMBRAS: "Enciende los tres faroles del camino de la torre",
	Mision.Paso.TORRE: "Sube a la torre: queda uno por encontrar",
	Mision.Paso.LOSAS: "Coloca a cada héroe en la losa de su pueblo, y tú en la tuya",
	Mision.Paso.UMBRAS: "Vence a las umbras de la plaza",
	Mision.Paso.VALDEMAR: "Habla con Valdemar, el Guardián de la torre",
	Mision.Paso.SELLO_3: "Pon tu esquirla en el Sello de la torre",
	Mision.Paso.SOPA: "Vuelve con Hilario",
	Mision.Paso.FRAGUA: "Lleva los tres regalos al herrero del cruce",
	Mision.Paso.CIERRE: "Cuéntaselo a tu gremio",
}
## Por qué se hace cada cosa: lo enseña «Mi misión».
const PORQUES := {
	Mision.Paso.SENDA: "Para cerrar la grieta hay que reparar los tres Sellos. Están al otro lado del arco.",
	Mision.Paso.HILARIO: "En este valle el tiempo está parado. El ermitaño es el único que se mueve, y sabrá decirte dónde están los Sellos.",
	Mision.Paso.VECINOS: "Los vecinos se quedaron parados la noche que se abrió la grieta. Vieron lo que pasó. Si recuperan lo que se les escapó, podrán contártelo.",
	Mision.Paso.PUENTE: "El primer Sello está al otro lado del tajo. El puente se paró cuando se caía, y la rueda mueve su tiempo adelante y atrás.",
	Mision.Paso.CASCADA: "Los otros tres héroes también han cruzado el arco. Los Sellos se reparan entre los cuatro.",
	Mision.Paso.RENOS: "Los renos llevan cien años a medio beber. Se han despertado de mal humor.",
	Mision.Paso.ONDAS: "La onda de las piedras despierta el agua. Si llega a la cascada, Ondar te escuchará.",
	Mision.Paso.ONDAR: "Ondar sujeta el agua para que no se pierda. Hay que convencerle de que la suelte.",
	Mision.Paso.SELLO_1: "Es el primero de los tres Sellos. Al repararlo, el agua volverá a correr.",
	Mision.Paso.BOSQUE: "El segundo Sello está en un bosque que arde sin moverse. El agua que has soltado pasa por allí.",
	Mision.Paso.COMPUERTAS: "Cuando el tiempo eche a andar, el fuego también. El agua tiene que estar ya entre los árboles.",
	Mision.Paso.FRESNO: "Fresno paró el fuego para salvar su bosque. Hay que decirle que ahora se puede apagar.",
	Mision.Paso.SELLO_2: "Es el segundo Sello. Con el agua lista, el fuego se apagará.",
	Mision.Paso.SOMBRAS: "Unas umbras vigilan la subida. Solo se mueven cuando no las miras, y la luz las espanta.",
	Mision.Paso.TORRE: "El último Sello está en la torre del reloj, que es donde se paró la hora.",
	Mision.Paso.LOSAS: "La plaza solo se abre a los cuatro pueblos juntos. Por eso habéis venido los cuatro.",
	Mision.Paso.UMBRAS: "Son lo que queda de quienes quisieron entrar solos.",
	Mision.Paso.VALDEMAR: "Valdemar sujeta la hora. Si la suelta, todo el valle despertará.",
	Mision.Paso.SELLO_3: "Es el último. Cuando brillen los tres, se verá el camino hasta la grieta.",
	Mision.Paso.SOPA: "El valle ha despertado. Hilario tiene algo que darte.",
	Mision.Paso.FRAGUA: "Con los regalos de los tres Guardianes, el herrero puede hacerte una armadura mejor. La necesitarás para subir.",
	Mision.Paso.CIERRE: "Los tres Sellos están reparados. Ya solo queda subir a la grieta.",
}

const CARTA := ["Esta vez no hay carta. Esta mañana se ha encendido el arco del prado. Nadie sabía para qué servía. Ahora sí.",
	"Lo que viste en el agua de Claraluz está al otro lado: una cascada quieta, un bosque ardiendo y una torre. Allí están los tres Sellos que cerraban la grieta. Repáralos."]
const ENCARGO := ["Soy Hilario. Pasa, que la sopa está casi. Lleva casi toda la tarde. … Una tarde larga, ¿verdad? El sol no se mueve.",
	"¿Los Sellos? Hay tres: uno en la cascada, otro en el bosque y otro en la torre. Cada uno lo cuida un Guardián. Tus tres amigos ya han pasado por aquí, cada uno por su lado.",
	"Antes, ve a la aldea, al este. Allí están todos parados, y a cuatro se les escapó algo de las manos. Devuélveselo. Ellos vieron lo que pasó aquella noche. Yo estaba removiendo la sopa."]

# --- La aldea parada ---
## Qué se le escapó a cada uno y dónde se quedó: [cosa, a qué altura, sitio, de quién es, cómo se llama]
const COSAS := [["cometa", 1.35, Vector2(43.4, 62.6), "Alba", "La cometa"], ["hogaza", 1.1, Vector2(61.0, 66.4), "Pilar", "El pan"], ["sombrero", 1.7, Vector2(69.6, 64.6), "Ramiro", "El sombrero"], ["campanilla", 0.9, Vector2(54.0, 65.2), "Blas", "La campanilla"]]
const LLEVA := "Llevas: %s. ¿De quién será?"
const PARADOS := {
	"Alba": ["Una niña quieta como una estatua. Corre con un brazo en alto. De la mano le cuelga un hilo roto."],
	"Pilar": ["Una mujer parada a mitad de un paso. Lleva el delantal lleno de harina y mira sus manos vacías."],
	"Ramiro": ["Un hombre mayor, quieto, con una mano en la cabeza. El viento le ha dejado el pelo de punta."],
	"Blas": ["Un hombre parado con el puño cerrado, como si agitara algo para avisar a todo el pueblo. No suena nada."],
}
const NO_ES := "No se mueve. Esto no es suyo."
const CUENTA := {
	"Alba": ["Los dedos se cierran sobre la cuerda, y la niña habla sin moverse:", "«¡Se ha abierto el cielo! ¡Se lleva las tejas, las gallinas y mi cometa! ¡Corred!»"],
	"Pilar": ["Huele a pan recién hecho. La mujer susurra:", "«Han venido tres de los Doce. Ondar ha ido al agua, Fresno al bosque y Valdemar a la torre. Nos han dicho que no tengamos miedo.»"],
	"Ramiro": ["Le pones el sombrero. Debajo del ala, una voz:", "«Han puesto tres Sellos y han parado la tarde. Así el cielo roto no puede llevarse a nadie más.»"],
	"Blas": ["La campanilla suena una vez, muy bajito:", "«Valdemar me dijo que alguien vendría a avisarles de que ya pueden soltar la hora. ¿Eres tú? … Has tardado mucho.»"],
}
const SABES := ["Ahora lo entiendes. Los Guardianes no son enemigos: pararon el tiempo para salvar a su gente. Llevan cien años sujetándolo, y nadie les ha dicho que pueden parar.",
	"El primero, Ondar, está en la cascada, al oeste. Para llegar hay que cruzar el tajo."]

# --- El puente ---
const RUEDA_AYUDA := "Palanca a los lados: mueve su tiempo. Busca el momento en que el tramo está entero"
const RUEDA_BIEN := "¡Ahí! Aguanta…"
const TRAMO_PUESTO := ["Primer tramo. El segundo va al revés", "Segundo tramo. ¡El tercero se escurre solo!", "¡El puente está entero!"]
const AL_TAJO := "Te sujetas a una raíz y vuelves a subir"

# --- Las sombras ---
const SOMBRAS_CUENTA := ["El camino de la torre está oscuro. Entre los árboles hay umbras. No se mueven. … ¿Esa no estaba más lejos?",
	"Solo se mueven cuando no las miras. Ponte junto a cada farol hasta que se encienda, y vigílalas girando la cámara. Tus compañeros esperan aquí: con tantos ojos no se acercan, pero tampoco se van."]
const SOMBRA_TOCA := "¡Te han tocado! El farol se apaga"
const FAROL_BIEN := "Farol encendido: %d de 3"
const SOMBRAS_FIN := "La luz deshace las sombras"

## Lo de cada protagonista: lo que añade el maestro, lo que se cuenta al llegar, lo que se habla con Hilario, con cada Guardián y ante el último Sello, y lo que dice el gremio al volver.
const HEROES := {
	"darian": {"carta": ["Uno de esos tres se llama Valdemar. Fue maestro de este gremio. En la torre solo queda su guardia. Ve a decirle que ha terminado."],
		"llega": ["El arco se cierra detrás de ti con un ruido de agua. Es por la tarde. Las hojas están quietas en el aire, a medio caer.", "«Vharek, mi antepasado, abrió la grieta una tarde como esta. … No. Fue esta.»"],
		"hilario": ["Tienes la cara de alguien que conocí. No digas de quién. Entraba en la torre sin llamar."],
		"ondar": ["«Si suelto el agua, el agua se irá. Y con ella los que bebían aquí».", "«Mi pueblo guardó una puerta cien años por no preguntar la hora. Suéltala. No se va: baja.»"],
		"fresno": ["«No ardió. Paré el fuego antes. Si lo dejo seguir, arderá».", "«Ya ardió. Lo que guardas es el humo. Hay agua en el cauce; déjanos usarla.»"],
		"valdemar": ["«Llevas la sangre del que rompió el cielo. ¿Vienes a romper también la tarde?»", "«Vengo a decir que lo sentimos. Lo digo yo porque él no puede. Y a relevarte, maestro.»"],
		"sello": ["La esquirla entra sola. Es la tercera vez, y la primera que no te tiembla la mano."],
		"cierra": ["Los tres Sellos, reparados. Valdemar fue mi maestro. Gracias por decirle que ya podía descansar."]},
	"aelis": {"carta": ["En ese bosque vivía Fresno, que era de los nuestros. Enseñó a los mirlos a contar. Si puedes, no le hagas daño. Si no puedes, que sea rápido."],
		"llega": ["El arco se cierra detrás de ti. Hay un pájaro en el aire, con las alas abiertas. No vuela. No cae.", "«El valle entero está aguantando la respiración.»"],
		"hilario": ["¿Eres cazadora? Aquí no hay nada que cazar. Todo está muy quieto. Demasiado fácil, ¿no?"],
		"ondar": ["«Si suelto el agua, el agua se irá. Y con ella los que bebían aquí».", "«Los que bebían aquí tienen sed. Llevan cien años mirando el agua sin poder beberla.»"],
		"fresno": ["«No ardió. Paré el fuego antes. Si lo dejo seguir, arderá».", "«En la ceniza crecen las flores más raras. Lo sabes tú mejor que yo. Déjalo acabar, y vendremos a sembrar.»"],
		"valdemar": ["«Una arquera sin cuerno ni bandera. ¿Quién te manda?»", "«Un pájaro que no puede terminar de volar. Sal de la hora, Valdemar. Fuera hay mañana.»"],
		"sello": ["Dejas la esquirla y retiras los dedos despacio. En alguna parte del valle, un pájaro cae medio metro y sigue volando."],
		"cierra": ["Los tres Sellos, reparados. Han pasado gansos toda la tarde, y venían del arco. Volaban como si acabaran de aprender."]},
	"zuri": {"carta": ["Tres Sellos son tres cerraduras, y detrás de cada una hay alguien que no quiere abrir. De eso sabes más que nadie. Por eso vas tú."],
		"llega": ["El arco se cierra detrás de ti. Tiras una piedra. Se queda en el aire, a un palmo de tu mano.", "«Quien ha parado esto no quería robar nada. Quería que no se lo robaran.»"],
		"hilario": ["Has mirado la olla, la puerta y la ventana, en ese orden. No hay nada que llevarse, pero siéntate igual."],
		"ondar": ["«Si suelto el agua, el agua se irá. Y con ella los que bebían aquí».", "«Yo también guardé cosas para que no me las quitaran. ¿Sabes qué pasa? Que tampoco las tienes tú.»"],
		"fresno": ["«No ardió. Paré el fuego antes. Si lo dejo seguir, arderá».", "«Una deuda que no se paga crece. Un fuego que no se apaga, también. Vamos a pagar esto hoy.»"],
		"valdemar": ["«Has entrado sin que se abriera ninguna puerta. Eso es de ladrones.»", "«Es de quien tiene prisa por ti. Llevas cien años cuidando un minuto. Dámelo, y sal a ver los demás.»"],
		"sello": ["Dejas la esquirla en su sitio. Encaja a la primera, como si siempre hubiera sido de aquí."],
		"cierra": ["Los tres Sellos, reparados. Has abierto tres cerraduras y no falta nada. Eso no lo había hecho nadie en este gremio."]},
	"lyra": {"carta": ["Los Sellos los tejió este gremio. Pusimos la luz, y otros tuvieron que quedarse a sostenerla. Nunca les dimos las gracias. Dáselas tú."],
		"llega": ["El arco se cierra detrás de ti. La luz es de color miel, y cae siempre en el mismo sitio. En Claraluz pagarían por una tarde así.", "«Una luz que no se mueve no es luz. Es un vidrio pintado.»"],
		"hilario": ["¿Del pueblo de los cristales? Mi hermana se fue a vivir allí. Le debo carta desde ayer."],
		"ondar": ["«Si suelto el agua, el agua se irá. Y con ella los que bebían aquí».", "«En mi lago había alguien que solo quería ver la luz moverse. Ella también se mueve, Ondar. Es lo que la hace bonita.»"],
		"fresno": ["«No ardió. Paré el fuego antes. Si lo dejo seguir, arderá».", "«El vidrio también empieza así: con algo que se quema. Lo que importa es quién espera al otro lado, con agua.»"],
		"valdemar": ["«Tú hueles a horno y a rosetón. Los tuyos hicieron este Sello.»", "«Y os dejaron solos con él. Lo siento. He venido a quedarme yo un rato con la luz. Tú puedes irte a casa.»"],
		"sello": ["Pones tu esquirla violeta. Las otras tres brillan a tu lado, en las manos de tus amigos."],
		"cierra": ["Los tres Sellos, reparados. Los he sentido desde aquí, los tres a la vez. Creo que he llorado, pero no se lo digas al Yunque."]},
}

## Quien se une en cada sitio. El protagonista no puede ser quien espera, así que hay dos posibles.
const ALIADO := {
	Mision.Paso.CASCADA: {
		"zuri": ["Zuri está de pie en mitad de la orilla, con un pie sobre el agua. No se hunde.",
			"«El agua está tan parada que se puede andar por encima. He ido hasta el centro y he vuelto».",
			"«Hay cuatro piedras que suenan si las tocas. Y unos renos a medio beber, con cara de pocos amigos. Voy contigo. Saca algo afilado»."],
		"lyra": ["Lyra está arrodillada en la orilla, con la palma sobre el agua. No se moja.",
			"«El agua está tan parada que se puede andar por encima. Mi lago estaba triste. Este tiene miedo».",
			"«Hay cuatro piedras que suenan. La onda dura poco: hay que correr de una a otra. Y cuidado con los renos. Voy contigo»."]},
	Mision.Paso.BOSQUE: {
		"aelis": ["Aelis está sentada frente a una llama que no se mueve, muy cerca, con las manos abiertas.",
			"«Las llamas están paradas, pero queman igual. No las toques. Hay un zorro ahí dentro, corriendo, y no llega».",
			"«El agua que habéis soltado pasa por aquí, pero hay tres compuertas cerradas. Si las abrimos, el fuego se apagará en cuanto se mueva. ¿Vamos? Por el zorro»."],
		"lyra": ["Lyra mira una llama parada a través de un vidrio. La gira, como si buscara el lado bueno.",
			"«Es el fuego más bonito que he visto, y quema igual aunque esté parado. No lo toques. Hay un zorro ahí dentro, corriendo, y no llega».",
			"«El agua está detrás de tres compuertas. Hay que abrirlas antes de despertar el fuego, y no después. Eso lo aprendí en el horno, a base de quemarme. Voy contigo»."]},
	Mision.Paso.TORRE: {
		"darian": ["Darian está en firmes delante de la torre, mirando el reloj. Lleva así un buen rato.",
			"«Las cinco menos veintitrés. A esa hora se rompió el cielo, y ahí se quedó el reloj».",
			"«En la plaza hay cuatro losas, una por pueblo. Una persona sola no puede, ya lo he probado. Pero ahora somos cuatro»."],
		"lyra": ["Lyra ha dibujado las cuatro losas en la tierra, con un palo, y está de pie en medio.",
			"«Una ola, una hoja, una muralla y una vidriera. Es un mapa. Somos nosotros».",
			"«Hay que poner a cada uno en la losa de su pueblo. Quien hizo esto quería que viniéramos juntos. ¿Probamos?»"]},
}
const PIEDRA := "La piedra suena como un cuerno, y de ella sale una onda. Por donde pasa, el agua se despierta un momento. Corre a la siguiente piedra antes de que la onda se apague."
const LOSA := "Cada losa tiene un dibujo de un pueblo. Tócala para mandar allí a un compañero, o para dejarla libre. Tú tienes que ponerte en la tuya."
const SELLO := {
	Mision.Paso.SELLO_1: ["La esquirla entra en el Sello. Durante un momento no pasa nada. Luego, una gota termina de caer."],
	Mision.Paso.SELLO_2: ["La esquirla entra en el Sello. El fuego vuelve a moverse. Pero el agua ya lo estaba esperando."],
}
const DESPIDE := {
	Mision.Paso.ONDAR: "«Se oye el agua. Lo había olvidado»",
	Mision.Paso.FRESNO: "«Sembrad algo que dé sombra»",
	Mision.Paso.VALDEMAR: "«¿Qué hora es? … Qué bien. Es tarde»",
}
const GRIETA := ["El reloj da las siete por primera vez en cien años. En la aldea, una cometa sale volando y una niña corre detrás.",
	"Encima de los montes se ve lo que tapaba aquella tarde: la grieta. Está abierta, y dentro hay escaleras.",
	"«Los Sellos ya aguantan. Ahora hay que subir y cerrarla desde dentro», dice alguien. Y nadie dice que no."]
const PREMIO := ["¿Lo habéis notado? Ha hecho «plof». ¡La sopa! ¡Hierve! … ¿Cómo que cien años? Con razón estaba tan espesa.",
	"Tomad, que esto no es mío. Lo han dejado los tres Guardianes en mi puerta, al irse: una lágrima de Ondar, un ascua de Fresno que no quema y el muelle del reloj de Valdemar.",
	"Son para vuestras armaduras. Yo no entiendo de eso, pero seguro que conocéis a un herrero."]
const FRAGUA := ["¿Qué traes ahí? … Déjame verlo con luz. ¿Sabes lo que es esto? ¡Con esto hacían sus armaduras los Doce!",
	"El ascua para calentar el hierro. La lágrima para enfriarlo. Y el muelle, para que aguante un golpe y vuelva a su sitio.",
	"Dame un rato. … Ya está. Con este fuego ha salido solo. Grado B. Hasta hoy, esto solo lo había visto en una estatua."]

const CHARLA := {
	"Hilario": [["La sopa ya casi está. Un hervor más. Siempre es un hervor más.", "Los renos esconden la cabeza antes de embestir. Los jabalíes patean el suelo, y entonces hay que apartarse."],
		["¡Ha anochecido! Anoche. ¡Y luego ha amanecido! Lo he visto entero, sentado aquí. No sabía que tardaba tanto.", "He tirado la sopa y he hecho otra. Esta sabe a hoy."]],
	"Alba": [["La niña sigue quieta. El hilo ya no está roto."], ["¡Mírala! ¡Vuela! Mi madre dice que ha estado cien años parada, pero yo solo he parpadeado."]],
	"Pilar": [["La mujer sigue quieta. El pan aún está caliente."], ["Cien años, y el pan no se ha puesto duro. Eso no lo vuelvo a conseguir."]],
	"Ramiro": [["El hombre sigue quieto, con el sombrero bien puesto."], ["Me he despertado con más años que mi abuelo. Y el sombrero, como nuevo."]],
	"Blas": [["El hombre sigue quieto. La campanilla brilla en su mano."], ["¡Las siete! ¡Y todo bien! … Llevaba cien años queriendo decir eso."]],
}
