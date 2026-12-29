class_name Recados
## Encargos que empiezan en un pueblo y acaban en otro. Solo datos.

## `pasos`: con quién se habla, qué dice y, para el que lo lleva, qué toca después. «Gremio» es el maestro del héroe.
## `capitulo` (el II si no se dice): cuál lo abre. `desde`: 0 en cuanto se abre su camino; 1 con el pueblo ya arreglado. `premio`: "punto" para una dote, además de la experiencia.
const TODOS := {
	"sal": {"nombre": "Sal para la sopa", "desde": 0, "exp": 60, "premio": "punto", "pasos": [
		["Tabernero", ["¿Bajas a Calallave? Ginés, el pescador, me debe un saco de sal desde el verano.", "Dile que sin sal no hay sopa, y sin sopa no hay taberna."], "Pide la sal a Ginés, en Calallave"],
		["Ginés", ["¿La sal del tabernero? Se la iba a llevar, pero el camino daba miedo. Toma. Y dile que la próxima se la llevo yo."], "Lleva la sal al tabernero del cruce"],
		["Tabernero", ["¡Sal! Hoy la sopa sabrá a algo. Siéntate, que esta la he hecho pensando en quien la trae."], ""]]},
	"bisagra": {"nombre": "Una bisagra que no chirría", "desde": 0, "exp": 60, "premio": "", "pasos": [
		["Herrero", ["Si vas a la costa, enséñale esto a Marina, la cerrajera. Es una bisagra. Chirría, y no sé por qué.", "Ella hizo la cerradura de la fortaleza. No hay quien sepa más."], "Enseña la bisagra a Marina, en Calallave"],
		["Marina", ["Marina la abre, la cierra, la huele. Le da un golpecito con el nudillo y deja de chirriar.", "Te la devuelve envuelta en un papel: «Era orgullo. Dile que apriete menos»."], "Devuelve la bisagra al herrero del cruce"],
		["Herrero", ["«Que apriete menos»… Treinta años de oficio para esto. Tiene razón. Siempre tiene razón."], ""]]},
	"lente": {"nombre": "El cristal del faro", "desde": 1, "exp": 110, "premio": "punto", "pasos": [
		["Telmo", ["La luz ha vuelto, pero el cristal está rajado. Lo tallaron en un gremio del cruce, hace cien años.", "Pregunta en el tuyo. Si alguien sabe arreglarlo, estará allí."], "Pregunta en tu gremio por el cristal del faro"],
		["Gremio", ["¿El cristal del faro de Calallave? Lo tallaron los Doce, para encontrar el camino a casa.", "Hay uno igual guardado desde entonces. Llévatelo. Para eso estaba."], "Lleva el cristal a Telmo, en Calallave"],
		["Telmo", ["Encaja. Claro que encaja. Desde esta noche se verá la costa hasta desde vuestra cumbre.", "Y si te pierdes, mira hacia el sur. Para eso está."], ""]]},
	"pan": {"nombre": "Masa madre", "desde": 1, "exp": 90, "premio": "", "pasos": [
		["Rocío", ["He hecho pan riéndome y ha salido el doble de alto. ¡Tienes que llevarle masa al tabernero del cruce!", "Corre, que está viva y crece. ¡Ja! ¡Crece!"], "Lleva la masa madre al tabernero del cruce"],
		["Tabernero", ["¿Esto se mueve? … Se mueve. Dile a Rocío que le guardo la mejor mesa. Y que la llene de pan."], "Cuéntaselo a Rocío, en Calallave"],
		["Rocío", ["¿La mejor mesa? ¡Pero si es la única que no cojea! ¡Ja, ja! Iré. Hace un año que no salgo de aquí."], ""]]},
	# Altaguarda
	"abolladura": {"nombre": "Un yelmo que no cierra", "capitulo": 3, "desde": 0, "exp": 90, "premio": "", "pasos": [
		["Sancho", ["Este yelmo era de mi bisabuelo, y no cierra. Sin yelmo no me tomo en serio, y si no me tomo en serio no guardo nada.", "En el cruce hay un herrero. Dile que es para alguien con la cabeza normal."], "Lleva el yelmo de Sancho al herrero del cruce"],
		["Herrero", ["A ver… Esto no está abollado: está hecho para dormir con él puesto. ¿Quién manda hacer un yelmo para dormir?", "Ya cierra. Y le he puesto forro. Por si se queda dormido otra vez."], "Devuelve el yelmo a Sancho, en Altaguarda"],
		["Sancho", ["¡Cierra! ¿Y esto? ¿Forro? … Dile al herrero que es un artista. No, díselo mejor con otras palabras. Que no se lo crea."], ""]]},
	"hermano": {"nombre": "Doce años sin escribir", "capitulo": 3, "desde": 0, "exp": 110, "premio": "punto", "pasos": [
		["Tabernero", ["¿Altaguarda? Yo nací allí. Me fui la noche en que se llevaron a mi hermano, y no he vuelto a escribir.", "Dale esto a Justa, la panadera. Es mi cuñada. Si no lo lee, no pasa nada. Bueno. Sí pasa."], "Da la carta del tabernero a Justa, en Altaguarda"],
		["Justa", ["Reconozco la letra. Escribe igual que cocina: con demasiada sal.", "Dile que su silla sigue puesta. Y que la próxima vez venga la carta con él dentro."], "Cuéntale al tabernero lo que ha dicho Justa"],
		["Tabernero", ["¿La silla? ¿La de la pata corta? … Perdona. Es el humo de la cocina.", "En cuanto encuentre quien cuide la sopa, subo."], ""]]},
	"horno": {"nombre": "Dos hornos y un camino", "capitulo": 3, "desde": 1, "exp": 140, "premio": "punto", "pasos": [
		["Justa", ["Me han dicho que en la costa hay una panadera que se ríe. Quiero saber qué le pone a la masa.", "Llévale un pan de relevo. Aguanta el viaje, y dos inviernos si hace falta."], "Lleva el pan de relevo a Rocío, en Calallave"],
		["Rocío", ["¡Pero si esto es una piedra! ¡Ja! Una piedra riquísima. Toma: sal de mar y un puñado de anís.", "Que lo amase cantando. Y si no sabe cantar, mejor. ¡Sube más!"], "Lleva la sal y el anís a Justa, en Altaguarda"],
		["Justa", ["¿Cantando? En este pueblo no se canta desde… Bueno. Cierra la puerta, que me da vergüenza.", "Mira cómo sube. Mira cómo sube, por favor."], ""]]},
	# Cantalba
	"pico": {"nombre": "Una bisagra para una jaula", "capitulo": 4, "desde": 0, "exp": 130, "premio": "", "pasos": [
		["Breixo", ["Las jaulas de Oriana chirrían, y el chirrido es lo único que suena en este pueblo. La gente sale a escucharlo. Da pena.", "Dicen que en la costa hay una cerrajera que calla las bisagras con un nudillo."], "Lleva la bisagra de la jaula a Marina, en Calallave"],
		["Marina", ["Marina la escucha con los ojos cerrados. No la toca.", "Te la devuelve con un papel: «Esta no chirría. Está intentando cantar. No la arregléis»."], "Devuelve la bisagra a Breixo, en Cantalba"],
		["Breixo", ["«Está intentando cantar»… Pues la dejo como está. Y me voy a sentar un rato a su lado."], ""]]},
	"queso": {"nombre": "Pan que despierta", "capitulo": 4, "desde": 0, "exp": 140, "premio": "punto", "pasos": [
		["Maruxa", ["Sin mirlo no me despierto, y sin despertarme quemo el pan. En Altaguarda hay una panadera que se levanta antes que el sol. Pregúntale cómo."], "Pregunta a Justa, en Altaguarda, cómo se despierta"],
		["Justa", ["¿Que cómo me despierto? Con miedo, hija, veinte años. Ahora, con ganas. Se tarda más en levantarse, pero se llega mejor.", "Toma: masa que sube despacio. Que se duerma tranquila, que el pan la espera."], "Lleva la masa lenta a Maruxa, en Cantalba"],
		["Maruxa", ["¿Masa que espera? ¡Toda la vida corriendo detrás del horno, y resulta que se podía llegar tarde!"], ""]]},
	"correo": {"nombre": "Correo con plumas", "capitulo": 4, "desde": 1, "exp": 180, "premio": "punto", "pasos": [
		["Oriana", ["Tengo una paloma que no sabe volver: solo sabe ir. Llévasela al farero de Calallave. Con esa luz, hasta ella encontrará el camino."], "Lleva la paloma a Telmo, en Calallave"],
		["Telmo", ["Se ha posado en la lente y ha dicho que se queda. No lo ha dicho, pero se le nota.", "Dile a Oriana que cada noche giraré la luz hacia el bosque. Para que sepan que alguien mira."], "Cuéntaselo a Oriana, en Cantalba"],
		["Oriana", ["Anoche la vi. Una luz larga, por encima de los árboles. Los mirlos creyeron que amanecía y cantaron a las tres.", "Cuatro pueblos, y por fin nos hablamos. Falta uno. ¿Sabes algo de Claraluz?"], ""]]},
	# Claraluz
	"tinte": {"nombre": "Teñir de oído", "capitulo": 5, "desde": 0, "exp": 180, "premio": "", "pasos": [
		["Águeda", ["Sin colores tiño por el olor, y todo huele a vinagre. En Cantalba hay una mujer que guarda raíces de mil clases. Necesito una que huela a rojo.", "No me mires así. Tú pregúntaselo. Ella lo entenderá."], "Pide a Maruxa, en Cantalba, una raíz que huela a rojo"],
		["Maruxa", ["¿Que huela a rojo? Granza. Está clarísimo. Huele a rojo desde aquí.", "Llévale también esta. Huele a domingo. No sé de qué color sale."], "Lleva las raíces a Águeda, en Claraluz"],
		["Águeda", ["¡Rojo! ¡Es rojo! Y esta otra… Pues es verdad. Huele a domingo.", "Voy a teñir algo con las dos. Lo que salga, se lo mandas a esa mujer."], ""]]},
	"popa": {"nombre": "Un farol para el fondo", "capitulo": 5, "desde": 0, "exp": 190, "premio": "punto", "pasos": [
		["Casto", ["Quiero un farol que alumbre hacia abajo. Los hacen todos hacia arriba, y arriba ya está el sol.", "En la costa hay un farero. Si alguien sabe torcer una luz, es él."], "Pregunta a Telmo, en Calallave, por un farol que alumbre hacia abajo"],
		["Telmo", ["¿Hacia abajo? Cuarenta años alumbrando barcos, y nunca se me ocurrió alumbrar lo que hay debajo.", "Toma, un trozo de la lente vieja. Que lo ponga del revés. Y que me cuente quién contesta."], "Lleva la lente a Casto, en Claraluz"],
		["Casto", ["Del revés. Tan sencillo como eso. Esta noche salgo.", "Si algo contesta, le diré que es de parte de un farero."], ""]]},
	"canicas": {"nombre": "Una canica torcida", "capitulo": 5, "desde": 1, "exp": 240, "premio": "punto", "pasos": [
		["Mencía", ["He oído que en Cantalba hay un niño que estuvo mucho tiempo sin voz. Yo estuve cuatro lunas sin ver el verde. Le he hecho una canica.", "Está torcida: si la tiras, vuelve. Dile que es a propósito."], "Lleva la canica a Ivo, en Cantalba"],
		["Ivo", ["¡Vuelve! ¡La tiras y vuelve! ¿Cómo lo ha hecho?", "Dale esto. Es un silbato. Solo tiene una nota, pero es muy verde."], "Lleva el silbato a Mencía, en Claraluz"],
		["Mencía", ["¿Verde? A ver… … ¡Es verdad! ¡Suena verde!", "Cuando sea mayor voy a ir andando hasta allí. Y tú ya sabes el camino, así que me lo enseñas."], ""]]},
	# El Valle Quieto
	"semillas": {"nombre": "Para sembrar en la ceniza", "capitulo": 6, "desde": 0, "exp": 260, "premio": "", "pasos": [
		["Hilario", ["Cuando se apague ese fuego hará falta sembrar. Digo yo que se apagará. Llevo toda la tarde esperando.", "En Cantalba había una mujer que criaba pájaros. Los pájaros llevan semillas. Pregúntale."], "Pide semillas a Oriana, en Cantalba"],
		["Oriana", ["¿Hilario? ¿El del valle? Mi abuela me hablaba de él. Decía que hacía la mejor sopa, y que nunca acababa de estar.", "Toma. Es lo que sueltan los mirlos al volver del sur. No sé qué saldrá. Ellos sí."], "Lleva las semillas a Hilario, en el Valle Quieto"],
		["Hilario", ["¡Uy, si son de saúco! Y esta de fresno. Mira qué casualidad.", "Las plantaré en fila. No, en fila no. Que salgan donde quieran, que bastante quietos hemos estado."], ""]]},
	"reloj": {"nombre": "Un reloj que atrasa", "capitulo": 6, "desde": 1, "exp": 300, "premio": "punto", "pasos": [
		["Hilario", ["El reloj de la torre anda, pero le falta el muelle, y atrasa cien años. Bueno, noventa y nueve.", "¿No conocerás a alguien que entienda de cosas pequeñas y cabezotas?"], "Pide un muelle a Marina, en Calallave"],
		["Marina", ["Marina escucha el problema y se ríe sin hacer ruido. Rebusca en un cajón y saca un muelle que lleva una etiqueta: «Para cuando haga falta».", "Escribe: «Lo hice el día que nació mi hija. Que no se pare más»."], "Lleva el muelle a Hilario, en el Valle Quieto"],
		["Hilario", ["¿Lo oyes? Tic. … Tac. Es que entre uno y otro hay sitio para pensar.", "Dile que ya va en hora. Y que si quiere saber cuál es, que venga: se ve desde la olla."], ""]]},
	"hermana": {"nombre": "Una carta de hace cien años", "capitulo": 6, "desde": 1, "exp": 340, "premio": "punto", "pasos": [
		["Hilario", ["Le debo carta a mi hermana. Se fue a Claraluz a hacer vidrio. La escribí ayer… Bueno. La escribí.", "Ya sé que no la va a leer ella. Pero alguien tendrá su horno."], "Lleva la carta de Hilario a Violante, en Claraluz"],
		["Violante", ["Este horno era de mi abuela. Remedios. Tenía un hermano que no contestaba las cartas, y le guardó sitio en la mesa hasta el final. No por pena: por si venía.", "Espera. … Toma. Lo sopló ella para él. Es una cuchara de vidrio. Nunca entendimos por qué una cuchara."], "Lleva la cuchara de vidrio a Hilario, en el Valle Quieto"],
		["Hilario", ["Una cuchara. … Yo siempre quemaba las de madera. Las dejaba dentro de la olla.", "Me ha guardado sitio en la mesa. Entonces no llego tarde. Llego el último, que no es lo mismo."], ""]]},
	"farol": {"nombre": "Aceite para un farol", "capitulo": 7, "desde": 0, "exp": 380, "premio": "", "pasos": [
		["Orvan", ["Este farol lleva encendido desde que cerraron la puerta. No sé con qué arde. Creo que con las ganas.", "Si conocéis a alguien que entienda de luces que no se pueden apagar, preguntadle cómo se hace."], "Pregunta a Telmo, en Calallave, por el farol de Orvan"],
		["Telmo", ["¿Cien años sin relevo? Yo llevo doce y ya hablo con las gaviotas.", "Toma: aceite del faro. Y dile esto de mi parte: la luz no se cuida mirándola. Se cuida limpiando el cristal y yéndose a cenar."], "Lleva el aceite del faro a Orvan, en la Escalera"],
		["Orvan", ["Huele a mar. … ¿A cenar, dice? No se me había ocurrido que se pudiera.", "Mira cómo arde. Ahora sí. Se ve hasta el tercer escalón."], ""]]},
	"duodecima": {"nombre": "La silla número doce", "capitulo": 7, "desde": 1, "exp": 420, "premio": "punto", "pasos": [
		["Orvan", ["Vharek se sentaba en la doce. Siempre llegaba el último y siempre traía algo de comer.", "Su guante sigue en la silla. Yo no me atrevo a moverlo. Pero quizá los suyos quieran saber que está ahí."], "Habla del guante con Rodrigo, en Altaguarda"],
		["Rodrigo", ["Cinco generaciones pidiendo perdón por un hombre que traía la comida.", "Dejad el guante donde está. Y poned esto al lado: es pan de Altaguarda. Que alguien llegue con algo, por una vez."], "Lleva el pan de Rodrigo a Orvan, en la Escalera"],
		["Orvan", ["Lo he puesto junto al guante. He cortado una rebanada. Hacía mucho que no decía esa palabra.", "Sabe a gente."], ""]]},
	"canta": {"nombre": "Un mirlo de vuelta", "capitulo": 7, "desde": 1, "exp": 460, "premio": "punto", "pasos": [
		["Orvan", ["Ese mirlo que os guio se me ha posado en el hombro y no se va. Canta cosas que no conozco.", "No es de aquí. No debería quedarse donde nada cambia. ¿Sabéis de quién es?"], "Lleva el mirlo a Oriana, en Cantalba"],
		["Oriana", ["¡Tú! Tú eras el que desafinaba. Tres lunas… cien años… qué más da. Ven aquí, sinvergüenza.", "Dile al del farol que cuando oiga cantar al amanecer, ese es él dando las gracias. Desafina. Lo reconocerá."], "Cuéntale a Orvan lo del mirlo"],
		["Orvan", ["¿Al amanecer? Aquí no amanece. … Aunque hoy, hacia arriba, había una raya clara.", "He oído algo. Desafinaba mucho. Era él."], ""]]},
	# La Cumbre
	"sopa": {"nombre": "Un plato de más", "capitulo": 8, "desde": 0, "exp": 520, "premio": "punto", "pasos": [
		["Tabernero", ["¿Vas a subir a ver al gigante? Entonces no ha comido en cien años. Eso no puede ser.", "Pero para una boca así me falta olla. Hay un cocinero en el Valle Quieto que tiene una enorme. Pídesela."], "Pide la olla a Hilario, en el Valle Quieto"],
		["Hilario", ["¿Prestar la olla? ¿La mía? … ¿Para alguien que lleva cien años sin cenar? Toma. Llévatela. Y la cuchara de vidrio también.", "Que sople. Que siempre se queman por no soplar."], "Lleva la olla al tabernero del cruce"],
		["Tabernero", ["Ahora sí. Sal de Ginés, pan de Justa y la olla de Hilario. Esta sopa la ha hecho medio reino.", "Déjamela a mí: Orvan dice que la sube él. En cubos. De uno en uno."], ""]]},
	"etiquetas": {"nombre": "Cada cosa a su casa", "capitulo": 8, "desde": 1, "exp": 560, "premio": "punto", "pasos": [
		["Marina", ["Han vuelto las cosas, pero revueltas. Yo tengo un yelmo de Altaguarda y tres nidos. ¿A quién le falta una puerta azul?", "Empieza por el yelmo. Es de Sancho, seguro: huele a siesta."], "Lleva el yelmo a Sancho, en Altaguarda"],
		["Sancho", ["¡Mi segundo mejor yelmo! A mí me ha llegado un delantal granate. Precioso, pero no es de mi talla.", "¿Puedes llevárselo a su dueña? Dile que me lo he probado solo una vez."], "Lleva el delantal a Águeda, en Claraluz"],
		["Águeda", ["¡Mi delantal bueno! ¿Que se lo ha probado un guardia? ¿Y qué tal le quedaba?", "Pues aquí hay una puerta azul que no es de nadie. La he puesto en la tapia. No da a ningún sitio, pero alegra."], ""]]},
	"colgar": {"nombre": "Algo que mirar", "capitulo": 8, "desde": 1, "exp": 600, "premio": "punto", "pasos": [
		["El Coloso", ["«Está todo … muy … vacío. Me gusta. Pero no sé … qué mirar».", "«Había una niña … que hacía canicas. Pregúntale … qué se mira … cuando no se guarda nada»."], "Pregunta a Mencía, en Claraluz, qué puede mirar el Coloso"],
		["Mencía", ["¡Pues por la ventana! ¡Si vive en el sitio más alto del mundo!", "Dale esta. Es la más grande que me ha salido. No es para guardarla, ¿eh? Es para mirar a través."], "Lleva la canica al Coloso, en La Cumbre"],
		["El Coloso", ["Se la pone delante del ojo con dos dedos, con muchísimo cuidado, y mira hacia abajo.", "«Hay … gente». Se queda callado mucho rato. «Se mueven … todos. … Qué bien»."], ""]]},
}
