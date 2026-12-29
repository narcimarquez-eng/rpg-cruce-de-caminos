class_name Valle
## Capítulo VI, «Las tres luces»: lo que se dice y se pelea en el Valle Quieto. Solo datos.

## Dónde espera cada héroe que se une, y quién es: si es el protagonista, su sitio lo ocupa Lyra.
const PUESTOS := {
	Mision.Paso.CASCADA: ["zuri", Vector2(-23.6, 12.2), 2.6],
	Mision.Paso.BOSQUE: ["aelis", Vector2(17.4, 20.6), -1.2],
	Mision.Paso.TORRE: ["darian", Vector2(0.4, -24.4), 0.4],
}
const PLAZA := Vector2(2, -33)
const PELEAS := {
	Mision.Paso.RENOS: {"donde": Vector2(-34, 2), "exp": 260, "fin": "El agua deja de temblar", "quien": [["reno", 0.0, 0.0], ["reno", 4.0, -2.0], ["reno", -4.0, -2.0]]},
	Mision.Paso.ONDAR: {"donde": Vector2(-36, -9), "exp": 520, "fin": "Ondar baja los brazos", "quien": [["ondar", 0.0, 0.0]]},
	Mision.Paso.FRESNO: {"donde": Vector2(33.5, 11.5), "exp": 600, "fin": "Fresno deja de arder", "quien": [["fresno", 0.0, 0.0]]},
	Mision.Paso.UMBRAS: {"donde": Vector2(2, -33), "exp": 380, "fin": "Las umbras se deshacen", "quien": [["umbra", 0.0, 0.0], ["umbra", 4.4, 1.4], ["umbra", -4.4, 1.4]]},
	Mision.Paso.VALDEMAR: {"donde": Vector2(2, -35.5), "exp": 800, "fin": "Valdemar suelta la hora", "quien": [["valdemar", 0.0, 0.0]]},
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
	Mision.Paso.CASCADA: "Busca a los tuyos: hay alguien junto a la poza",
	Mision.Paso.RENOS: "Defiéndete sobre el agua quieta",
	Mision.Paso.ONDAS: "Toca las cuatro piedras de la poza antes de que muera la onda",
	Mision.Paso.ONDAR: "Habla con el Guardián de la cascada",
	Mision.Paso.SELLO_1: "Pon tu esquirla en el Sello de la orilla",
	Mision.Paso.BOSQUE: "Sigue el agua: alguien espera donde empieza el fuego",
	Mision.Paso.COMPUERTAS: "Abre las tres compuertas del cauce",
	Mision.Paso.FRESNO: "Habla con el Guardián del bosque, en el claro",
	Mision.Paso.SELLO_2: "Pon tu esquirla en el Sello del claro",
	Mision.Paso.TORRE: "Sube a la torre: queda uno por encontrar",
	Mision.Paso.LOSAS: "Coloca a cada héroe en la losa de su pueblo, y tú en la tuya",
	Mision.Paso.UMBRAS: "Vence a las umbras de la plaza",
	Mision.Paso.VALDEMAR: "Habla con el Guardián de la torre",
	Mision.Paso.SELLO_3: "Pon tu esquirla en el Sello de la torre",
	Mision.Paso.SOPA: "Vuelve con Hilario",
	Mision.Paso.FRAGUA: "Lleva los tres regalos al herrero del cruce",
	Mision.Paso.CIERRE: "Cuéntaselo a tu gremio",
}

const CARTA := ["Esta vez no hay carta. Esta mañana se ha encendido el arco del prado. Lleva ahí desde antes que el cruce, y nadie sabía para qué servía. Ahora sí.",
	"Lo que viste en el agua de Claraluz está al otro lado: una cascada quieta, un bosque ardiendo y una torre. Son los tres Sellos. Los guardan tres de los Doce."]
const ENCARGO := ["Soy Hilario. Pasa, pasa, que la sopa está casi. Lleva casi toda la tarde. … Una tarde larga, ¿verdad? El sol no se decide.",
	"No sois los primeros que cruzáis hoy. El arco deja pasar de uno en uno, y a cada cual lo suelta donde quiere. Una persona está junto a la poza, otra donde el fuego, y otra subió a la torre.",
	"Id con cuidado con los Guardianes. No son malos. Una noche se rompió el cielo, y ellos pararon la tarde para que no se perdiera nadie. Solo que… nadie les ha dicho que ya pueden soltarla."]

## Lo de cada protagonista: lo que añade el maestro, lo que se cuenta al llegar, lo que se habla con Hilario, con cada Guardián y ante el último Sello, y lo que dice el gremio al volver.
const HEROES := {
	"darian": {"carta": ["Uno de esos tres se llama Valdemar. Fue maestro de este gremio. En la torre solo queda su guardia. Ve a decirle que ha terminado."],
		"llega": ["El arco se cierra detrás de ti con un ruido de agua. Es por la tarde. Las hojas están a medio caer, y no acaban de caer.", "«Vharek abrió la grieta una tarde. Una como esta. … No, esta.»"],
		"hilario": ["Tienes la cara de alguien que conocí. No digas de quién. Entraba en la torre sin llamar."],
		"ondar": ["«Si suelto el agua, el agua se irá. Y con ella los que bebían aquí».", "«Mi pueblo guardó una puerta cien años por no preguntar la hora. Suéltala. No se va: baja.»"],
		"fresno": ["«No ardió. Paré el fuego antes. Si lo dejo seguir, arderá».", "«Ya ardió. Lo que guardas es el humo. Hay agua en el cauce; déjanos usarla.»"],
		"valdemar": ["«Llevas la sangre del que rompió el cielo. ¿Vienes a romper también la tarde?»", "«Vengo a decir que lo sentimos. Lo digo yo porque él no puede. Y a relevarte, maestro.»"],
		"sello": ["La esquirla entra sola. Es la tercera vez, y la primera que no te tiembla la mano."],
		"cierra": ["Valdemar me enseñó a templar. Decía que el hierro no se enfría: se decide. … Gracias por decírselo tú."]},
	"aelis": {"carta": ["En ese bosque vivía Fresno, que era de los nuestros. Enseñó a los mirlos a contar. Si puedes, no le hagas daño. Si no puedes, que sea rápido."],
		"llega": ["El arco se cierra detrás de ti. Hay un pájaro en el aire, con las alas abiertas. No vuela. No cae.", "«Creía que lo peor era un bosque callado. Esto no está callado. Está conteniendo la respiración.»"],
		"hilario": ["¿Eres cazadora? Aquí no hay nada que cazar. Todo está muy quieto. Demasiado fácil, ¿no?"],
		"ondar": ["«Si suelto el agua, el agua se irá. Y con ella los que bebían aquí».", "«Los que bebían aquí tienen sed. Llevan cien años mirando el agua sin poder beberla.»"],
		"fresno": ["«No ardió. Paré el fuego antes. Si lo dejo seguir, arderá».", "«En la ceniza crecen las flores más raras. Lo sabes tú mejor que yo. Déjalo acabar, y vendremos a sembrar.»"],
		"valdemar": ["«Una arquera sin cuerno ni bandera. ¿Quién te manda?»", "«Un pájaro que no puede terminar de volar. Sal de la hora, Valdemar. Fuera hay mañana.»"],
		"sello": ["Dejas la esquirla y retiras los dedos despacio. En alguna parte del valle, un pájaro cae medio metro y sigue volando."],
		"cierra": ["Han pasado gansos toda la tarde, y venían del arco. Muy sorprendidos. He contado hasta cien, y luego he dejado de contar y he mirado."]},
	"zuri": {"carta": ["Tres cerraduras, y detrás de cada una alguien que cree que hace bien en no abrir. Has estado a los dos lados de esa puerta. Por eso vas tú."],
		"llega": ["El arco se cierra detrás de ti. Tiras una piedra. Se queda en el aire, a un palmo de tu mano.", "«Quien haya hecho esto no quería robar nada. Quería que no se lo robaran. Conozco el gesto.»"],
		"hilario": ["Has mirado la olla, la puerta y la ventana, en ese orden. No hay nada que llevarse, pero siéntate igual."],
		"ondar": ["«Si suelto el agua, el agua se irá. Y con ella los que bebían aquí».", "«Yo también guardé cosas para que no me las quitaran. ¿Sabes qué pasa? Que tampoco las tienes tú.»"],
		"fresno": ["«No ardió. Paré el fuego antes. Si lo dejo seguir, arderá».", "«Una deuda que no se paga crece. Un fuego que no se apaga, también. Vamos a pagar esto hoy.»"],
		"valdemar": ["«Has entrado sin que se abriera ninguna puerta. Eso es de ladrones.»", "«Es de quien tiene prisa por ti. Llevas cien años cuidando un minuto. Dámelo, y sal a ver los demás.»"],
		"sello": ["Dejas la esquirla en su sitio. La primera vez que la robaste también encajaba. No quisiste darte cuenta."],
		"cierra": ["Dicen que alguien ha abierto tres cerraduras y no falta nada. En este oficio, eso no lo había hecho nadie. Voy a apuntarlo."]},
	"lyra": {"carta": ["Los Sellos los tejió este gremio. Pusimos la luz, y otros tuvieron que quedarse a sostenerla. Nunca les dimos las gracias. Dáselas tú."],
		"llega": ["El arco se cierra detrás de ti. La luz es de color miel, y cae siempre en el mismo sitio. En Claraluz pagarían por una tarde así.", "«Una luz que no se mueve no es luz. Es un vidrio pintado.»"],
		"hilario": ["¿Del pueblo de los cristales? Mi hermana se fue a vivir allí. Le debo carta desde ayer."],
		"ondar": ["«Si suelto el agua, el agua se irá. Y con ella los que bebían aquí».", "«En mi lago había alguien que solo quería ver la luz moverse. Ella también se mueve, Ondar. Es lo que la hace bonita.»"],
		"fresno": ["«No ardió. Paré el fuego antes. Si lo dejo seguir, arderá».", "«El vidrio también empieza así: con algo que se quema. Lo que importa es quién espera al otro lado, con agua.»"],
		"valdemar": ["«Tú hueles a horno y a rosetón. Los tuyos hicieron este Sello.»", "«Y os dejaron solos con él. Lo siento. He venido a quedarme yo un rato con la luz. Tú puedes irte a casa.»"],
		"sello": ["La esquirla violeta. La cuarta parte de algo. Las otras tres brillan a tu lado, en las manos de quien las encontró."],
		"cierra": ["Nuestros hilos llevaban un siglo tirantes. Esta tarde han aflojado los tres a la vez. Creo que he llorado, pero no se lo digas al Yunque."]},
}

## Quien se une en cada sitio. El protagonista no puede ser quien espera, así que hay dos posibles.
const ALIADO := {
	Mision.Paso.CASCADA: {
		"zuri": ["Zuri está de pie en mitad de la orilla, con un pie sobre el agua. No se hunde.",
			"«Aguanta. He andado hasta el centro y he vuelto. Lo que no me gusta es que no me he visto los pies: me he visto la espalda».",
			"«Ahí dentro hay cuatro piedras que suenan si las tocas. Y unos renos que se han quedado a medio beber. Están deseando moverse. Yo que tú sacaría algo afilado»."],
		"lyra": ["Lyra está arrodillada en la orilla, con la palma sobre el agua. No se moja.",
			"«Es la misma cara que tenía el lago de mi pueblo. Pero aquello era tristeza, y esto es miedo».",
			"«He contado cuatro piedras que suenan. La onda se muere enseguida: hay que correr de una a otra. Y cuidado con los renos. Se han quedado a medio beber, y se les nota»."]},
	Mision.Paso.BOSQUE: {
		"aelis": ["Aelis está sentada frente a una llama que no se mueve, muy cerca, con las manos abiertas.",
			"«Quema igual. Está parada y quema igual. Hay un zorro ahí dentro, corriendo, y no llega».",
			"«El agua que habéis soltado pasa por aquí, pero las compuertas están cerradas. Son tres. Las abrimos, y cuando esto eche a andar, que le pille mojado. ¿Vamos? Por el zorro»."],
		"lyra": ["Lyra mira una llama parada a través de un vidrio. La gira, como si buscara el lado bueno.",
			"«Naranja, ámbar y un rojo que no tiene nombre. Es el fuego más bonito que he visto. Y hay un zorro ahí dentro, corriendo, y no llega».",
			"«Tenemos el agua. Está en el cauce, detrás de tres compuertas. Abrámoslas antes de soltar el fuego, y no después. Eso lo aprendí a base de quemarme»."]},
	Mision.Paso.TORRE: {
		"darian": ["Darian está en firmes delante de la torre, mirando el reloj. Lleva así un buen rato.",
			"«Las cinco menos veintitrés. Mi abuelo contaba que a esa hora se rompió el cielo. Creí que se lo inventaba».",
			"«En la plaza hay cuatro losas, una por pueblo. Con uno solo no pasa nada, ya lo he probado. Con cuatro… Bueno. Ahora somos cuatro»."],
		"lyra": ["Lyra ha dibujado las cuatro losas en la tierra, con un palo, y está de pie en medio.",
			"«Una ola, una hoja, una muralla y una vidriera. Es un mapa. Somos nosotros».",
			"«Quien hizo esto quería que llegáramos juntos. O no quería que llegara nadie. Me quedo con lo primero. ¿Probamos?»"]},
}
const PIEDRA := "Al tocarla suena el Cuerno, muy lejos, y del pie de la piedra sale una onda. Donde llega, el agua vive. Donde se acaba, se vuelve a dormir. Hay que llegar a la siguiente piedra antes."
const LOSA := "Un dibujo tallado en la losa. Cada toque manda a uno de los tuyos a esa losa, o la deja libre. En la que quede tienes que ponerte tú."
const SELLO := {
	Mision.Paso.SELLO_1: ["La esquirla entra en el Sello como en una cerradura. Durante un momento no pasa nada. Luego, una gota termina de caer."],
	Mision.Paso.SELLO_2: ["Pones la esquirla en el Sello. El fuego se acuerda de que es fuego. Y el agua, que llevaba un rato esperando, se acuerda de que es agua."],
}
const DESPIDE := {
	Mision.Paso.ONDAR: "«Se oye. Había olvidado que se oía»",
	Mision.Paso.FRESNO: "«Sembrad algo que dé sombra»",
	Mision.Paso.VALDEMAR: "«¿Qué hora es? … Qué bien. Es tarde»",
}
const GRIETA := ["El reloj da las siete. Es la primera vez en cien años que dan las siete. Las hojas terminan de caer, todas a la vez.",
	"La luz de la torre sube, y encima de los montes se ve lo que tapaba aquella tarde: la grieta. Es alta como una catedral, y está abierta. Dentro hay escaleras.",
	"«Ya solo queda subir», dice alguien. Y nadie dice que no."]
const PREMIO := ["¿Lo habéis notado? Ha hecho «plof». ¡La sopa! ¡Hierve! … ¿Cómo que cien años? Con razón estaba tan espesa.",
	"Probadla. Y tomad esto, que no es mío. Lo ha dejado cada uno en mi puerta, al irse: una lágrima de Ondar, que no se seca. Un ascua de Fresno, que no quema. Y el muelle del reloj de Valdemar.",
	"Dijeron que era para las armaduras de los que vinieran después. Yo no entiendo de eso. Pero seguro que conocéis a un herrero."]
const FRAGUA := ["¿Qué traes ahí? … Quítate. Quítate, que lo vea con la luz. ¿Sabes lo que es esto? Con esto templaban los Doce.",
	"El ascua para el hierro. La lágrima para enfriarlo. Y el muelle… El muelle para que aguante un golpe y vuelva a su sitio. Mi maestro me lo contó, y creí que era un cuento.",
	"Dame un rato. … No, es igual, ya está. Con este fuego ha salido solo. Grado B. Hasta hoy, eso solo lo había visto en una estatua."]

const CHARLA := {
	"Hilario": [["La sopa ya casi está. Un hervor más. Siempre es un hervor más.", "Los renos esconden la cabeza antes de embestir. Los jabalíes patean el suelo, y entonces hay que apartarse."],
		["¡Ha anochecido! Anoche. ¡Y luego ha amanecido! Lo he visto entero, sentado aquí. No sabía que tardaba tanto.", "He tirado la sopa y he hecho otra. Esta sabe a hoy."]],
}
