class_name Guardado
## Capítulo VIII, «Lo que guarda el Coloso»: las cuatro promesas, la fragua, La Cumbre y el final. Solo datos.

## Lo que hay que arreglar en cada pueblo antes de hablar de promesas, y quién la hace. En dos hay que echar a alguien; en los otros dos, coger las cosas que se van: [pieza, tamaño, sitio].
const PUEBLOS := {
	"calallave": {"quien": "Marina", "donde": Vector2(-44, 20), "exp": 420, "suben": [["barril", 1.0, Vector2(0, 0)], ["cesta", 1.0, Vector2(4.5, 2.0)], ["caja", 1.3, Vector2(-4.0, 2.5)], ["sombrero", 1.8, Vector2(2.0, -4.0)], ["barril", 0.8, Vector2(-3.0, -3.0)], ["campanilla", 2.2, Vector2(7.0, -2.0)]], "meta": "Las cosas del puerto se caen hacia arriba: cógelas"},
	"altaguarda": {"quien": "Rodrigo", "donde": Vector2(0, 40), "exp": 420, "suben": [["hogaza", 2.0, Vector2(0, 0)], ["caja", 1.4, Vector2(4.0, 2.0)], ["hogaza", 2.0, Vector2(-4.0, 1.5)], ["cesta", 1.1, Vector2(2.0, -4.0)], ["hogaza", 2.0, Vector2(-2.5, -3.5)], ["barril", 1.0, Vector2(6.0, -2.0)]], "meta": "El desayuno de la guardia sale volando: cógelo"},
	"cantalba": {"quien": "Oriana", "donde": Vector2(-24, 5.2), "exp": 420, "tropa": [["urogallo", 0.0, 0.0, 2.4], ["zorro", 3.4, 1.4, 0.8], ["zorro", -3.4, 1.4, 0.8]], "meta": "Echa a los zorros del Umbral de la senda de Cantalba"},
	"claraluz": {"quien": "Violante", "donde": Vector2(-33, 24.5), "exp": 420, "tropa": [["ranita", 0.0, 0.0, 2.2], ["polilla", 3.6, 1.2, 2.2], ["zorro", -3.6, 1.2, 0.8]], "meta": "Los del Umbral se llevan la luz de Claraluz: échalos"},
}
const ANTES := ["Luego hablamos. ¿No ves la que hay montada? Arréglalo primero."]
const CUENTA_SUBEN := "Recogido: %d de %d"
const PROMESAS := {
	"Marina": ["Es el Coloso, que se despierta. Se nos llevaba las cosas del puerto. No rompe nada: las coge con cuidado, como quien recoge la mesa.",
		"¿Una promesa de Calallave? Yo estuve un año callada por una deuda. Pon esto: «En Calallave, lo que se deba se dirá en voz alta». Así no hará falta que nadie lo apunte.",
		"Y llévate este hierro. Es la primera cerradura que hice. No cierra nada. Por eso la guardé."],
	"Rodrigo": ["Has salvado el desayuno. Justa te hará una estatua de pan. ¿Una promesa, dices? La última que hizo esta casa fue la de Vharek, y salió como salió.",
		"Escribe esta: «En Altaguarda, quien esté cansado lo dirá, y otro ocupará su sitio». Lo hemos votado. Sancho votó dos veces.",
		"Toma una placa del portón viejo. Es de cuando cerraba. Que ahora sirva para que alguien pase."],
	"Oriana": ["El Coloso guarda todo lo que se pierde porque nadie le ha dicho que algunas cosas se van, y está bien.",
		"Esta es la promesa de Cantalba: «En Cantalba, lo que se vaya, se irá cantado». Los pájaros vuelven o no vuelven. Eso no es perderlos.",
		"Lleva estas plumas. Son de muchos. Las soltaron ellos."],
	"Violante": ["Una aprendiz me preguntó de qué color era el lago antes. Tardé una tarde entera en contárselo. Fue la mejor tarde del año.",
		"Esa es nuestra promesa: «En Claraluz, quien lo vio se lo contará a quien no lo vio». Un color contado no hay quien se lo lleve.",
		"Y este vidrio. Lo soplamos ayer entre todas. Tiene un defecto en cada esquina, uno de cada una."],
}
const PROMETIDO := "%s ya ha hecho su promesa"

const PELEAS := {
	Mision.Paso.GUARDAS: {"donde": Vector2(0, 20), "exp": 900, "fin": "Los estantes vuelven a quedarse quietos", "quien": [["guardia", -4.0, 0.0, 3.4], ["guardia", 4.0, 0.0, 3.4], ["eco", 0.0, -5.0, 0.9], ["eco", 6.0, -5.0, 0.9]]},
	Mision.Paso.COLOSO: {"donde": Vector2(0, -36), "exp": 2400, "fin": "El Coloso no se levanta. Escucha", "quien": [["coloso", 0.0, 0.0]]},
}
const REVIVE := {Mision.Paso.ALIENTO: Vector2(0, 106), Mision.Paso.GUARDAS: Vector2(0, 45), Mision.Paso.VENTANAS: Vector2(0, 26), Mision.Paso.BALANZA: Vector2(0, 26), Mision.Paso.COLOSO: Vector2(0, -13.5), Mision.Paso.SOLTAR: Vector2(0, -20), Mision.Paso.COSER: Vector2(0, -13.5)}
const METAS := {
	Mision.Paso.PROMESAS: "Pide una promesa a cada uno de los cuatro pueblos",
	Mision.Paso.FORJA: "Lleva lo que te han dado al herrero del cruce",
	Mision.Paso.SUBE: "Vuelve a la grieta: el broche te dejará arriba",
	Mision.Paso.ALIENTO: "Cruza la calzada: cuando sople, ponte detrás de una losa",
	Mision.Paso.GUARDAS: "Ábrete paso en el almacén del Coloso",
	Mision.Paso.VENTANAS: "Devuelve cada cosa por la ventana de su pueblo",
	Mision.Paso.BALANZA: "Pon en la balanza lo que pese doce",
	Mision.Paso.COLOSO: "Cruza el puente y haz el juramento",
	Mision.Paso.SOLTAR: "Habla con el Coloso",
	Mision.Paso.COSER: "Cose la grieta: anda de piedra en piedra sin repetir hilo",
	Mision.Paso.CASA: "Vuelve a casa y cuéntaselo a tu gremio",
}
## Por qué se hace cada cosa: lo enseña «Mi misión».
const PORQUES := {
	Mision.Paso.PROMESAS: "El broche de Vharek pide un juramento nuevo. El de los Doce falló porque nadie preguntó a los pueblos. Esta vez, cada pueblo pone una promesa.",
	Mision.Paso.FORJA: "Cada pueblo te ha dado algo, además de su promesa. Con las cuatro cosas, el herrero puede hacerte la última armadura.",
	Mision.Paso.SUBE: "Tienes las cuatro promesas y la armadura. Ya puedes ir a hablar con el Coloso.",
	Mision.Paso.ALIENTO: "El Coloso duerme arriba, y su respiración llega hasta aquí. Cuando echa el aire no hay quien avance.",
	Mision.Paso.GUARDAS: "En este almacén guarda lo que se ha llevado en cien años. Hay quien lo vigila.",
	Mision.Paso.VENTANAS: "Las ventanas del almacén dan a los pueblos. Si devuelves algo y nadie lo pierde, el Coloso verá que devolver no es malo.",
	Mision.Paso.BALANZA: "El puente hasta el Coloso solo baja si en la balanza hay doce: uno por cada Guardián que lo hizo.",
	Mision.Paso.COLOSO: "Hay que despertarlo y leerle las cuatro promesas. Se asustará, y peleará para quedarse con vosotros también.",
	Mision.Paso.SOLTAR: "El Coloso ya no pelea. Falta pedirle que lo devuelva todo.",
	Mision.Paso.COSER: "Todo ha vuelto a su casa, pero la grieta sigue abierta. El Coloso junta los bordes; vosotros la coséis.",
	Mision.Paso.CASA: "La grieta está cosida y los pueblos tienen lo suyo. Queda contarlo.",
}

const CARTA := ["Anoche se nos cayó hacia arriba un cubo. Luego una silla. Y Justa jura que ha visto subir un pan. El Coloso está despertando, y ha empezado por lo pequeño.",
	"El broche de Vharek abre la cumbre, pero pide un juramento. El de los Doce no sirve: lo hicieron en una sala, sin preguntar a nadie.",
	"Esta vez hay que preguntar. Ve a Calallave, Altaguarda, Cantalba y Claraluz. Que cada pueblo prometa algo pequeño, algo que pueda cumplir."]
const FORJA := ["Un hierro que no cierra, una placa que deja pasar, plumas soltadas y un vidrio con defectos. ¿Y con esto quieres que haga una armadura?",
	"… Pues es lo mejor que me han traído en la vida. Dame la noche.",
	"¿Te acuerdas de la primera? Te dije que quedaban cuatro grados y que nadie los regalaba. Este tampoco. Lo han pagado cuatro pueblos.",
	"Grado SR. No sé qué quiere decir. El molde lo ponía mi abuelo, y nunca nadie lo usó. Yo creo que es «sin repuesto»."]

## Lo de cada protagonista: lo que añade el maestro, lo que se cuenta al llegar arriba, lo que le dice al Coloso dormido, lo que le dice al final, lo que dice el gremio y cómo acaba.
const HEROES := {
	"darian": {"carta": ["Tu casa juró en nombre de todos y no se lo dijo a nadie. Empieza por ahí, si quieres. O déjalo para el final. Yo lo dejaría para el final."],
		"llega": ["Por encima de la Escalera hay luz. No es violeta. Es de esa que hay justo antes de levantarse.", "«Estantes. Vharek decía que era una cárcel, y son estantes. Nadie pone etiquetas en una cárcel.»"],
		"jura": ["«Me llamo Darian Vharek. No vengo a cerrar nada en nombre de nadie. Vengo a leerte lo que han dicho.»"],
		"suelta": ["«Llevas cien años de guardia. Yo sé lo que es eso: lo sabe mi casa entera. Descansa. Te relevo. Mañana me relevará otro. Así funciona.»"],
		"cierra": ["He borrado la raya que tachaba tu apellido. Debajo se leía otra cosa. «Vharek, el que trae la comida». Lo escribió alguno de los once."],
		"fin": "Darian volvió a Altaguarda por el camino largo. En el portón hay una lista de turnos y su nombre sale los martes. Los demás días, duerme."},
	"aelis": {"carta": ["Dicen que está dormido. Tú sabes oír si alguien duerme o si finge. Ve a escuchar. Pero antes pasa por los pueblos."],
		"llega": ["Por encima de la Escalera hay luz. No es violeta. Es de esa que hay justo antes de que canten.", "«Respira. Muy despacio. Una vez cada trescientos pasos. Eso es lo que se oía desde abajo.»"],
		"jura": ["«Soy Aelis, de Cantalba. Los pájaros se posaban a escucharte. Ahora te toca a ti. Son cuatro frases, no te muevas.»"],
		"suelta": ["«Mi mirlo se fue una vez y volvió. Si lo hubieras guardado tú, no habría vuelto nunca: estaría aquí. Abre la mano. Ya verás cuántos vuelven.»"],
		"cierra": ["Esta mañana hemos contado los pájaros. Hemos perdido la cuenta. Es la mejor noticia que ha habido en este gremio."],
		"fin": "Aelis camina por los cuatro caminos sin hacer ruido. En Cantalba, Ivo le ha puesto su nombre a un gorrión que no calla. Ella dice que no se parecen."},
	"zuri": {"carta": ["Es el mayor ladrón que ha habido, y no lo sabe. Trátalo como te habría gustado que te trataran a ti."],
		"llega": ["Por encima de la Escalera hay luz. No es violeta. Es de esa que pilla a los ladrones volviendo a casa.", "«Todo colocado. Todo limpio. Quien robó esto no quería venderlo. Quería que no se perdiera.»"],
		"jura": ["«Soy Zuri. He abierto muchas cosas sin permiso. Esta vez traigo cuatro. Escucha.»"],
		"suelta": ["«Yo también guardaba lo que quitaba. Debajo de la cama. ¿Sabes qué pasó cuando lo devolví? Nada. No me quedé sin nada. Me quedé sin peso.»"],
		"cierra": ["Han aparecido dos mil cosas en dos mil sitios. Con nota de quién las tenía. Tú tuviste la idea de las notas, ¿verdad? No contestes."],
		"fin": "Zuri tiene una casa en Calallave, y la puerta no cierra. Marina se ofreció a arreglarla. Zuri dijo que así estaba bien."},
	"lyra": {"carta": ["Los nuestros le dieron voz y no le enseñaron a preguntar. Yo ya soy mayor para subir escaleras. Pregúntale tú qué quiere."],
		"llega": ["Por encima de la Escalera hay luz. No es violeta. Es de esa que entra por el taller antes de encender el horno.", "«Ha ordenado los tarros por color. Todos los rojos juntos, de claro a oscuro. A quien hace eso, le gustan de verdad.»"],
		"jura": ["«Soy Lyra. Mi gremio te dio la voz. Hoy te traigo cuatro voces más, y ninguna es mía.»"],
		"suelta": ["«Es la colección más bonita que he visto. ¿Y sabes qué le falta? Alguien mirándola. El color no está en el tarro. Está en quien lo ve.»"],
		"cierra": ["El cielo ya está cosido. Se nota la costura, un poco, hacia el norte, si sabes dónde mirar. Yo la dejaría. Es la mejor puntada que ha salido de este gremio."],
		"fin": "Lyra abrió un taller en Claraluz con la puerta hacia el lago. En el rosetón hay un vidrio que no es de ningún color. Cada cual dice uno, y todos aciertan."},
}
const JURAMENTO := ["El Coloso duerme sentado sobre todo lo que ha guardado, con la cabeza baja. En el pecho le late una luz, como una ventana de noche.",
	"«Lo que se deba se dirá en voz alta.»\n«Quien esté cansado lo dirá, y otro ocupará su sitio.»",
	"«Lo que se vaya, se irá cantado.»\n«Quien lo vio se lo contará a quien no lo vio.»",
	"En el aro de piedra, detrás de él, vuelve a su sitio el sello que faltaba. Doce. Y el Coloso abre los ojos."]
const ESTA_TODO := ["El Coloso baja la cabeza hasta ponerla a vuestra altura. La voz sale por la rejilla, muy despacio. «¿Está … todo?»",
	"«No. Falta quien lo use», contesta alguien. No sabes quién de los cuatro ha sido."]
const SOLTAR := ["El Coloso mira sus manos. Son enormes. Las abre. Dentro, durante cien años, ha habido una canica torcida.",
	"«Contaba … para que no … faltara nada». La luz del pecho sube y baja. «¿Puedo … dejar … de contar?»",
	"Los cuatro decís que sí. Y todo lo que hay en los estantes echa a volar, cada cosa a su casa."]
# --- Lo nuevo de La Cumbre ---
const ALIENTO_CUENTA := ["Al fondo duerme el Coloso. Cada vez que echa el aire, llega un vendaval por la calzada.",
	"Primero avisa: el polvo empieza a moverse. Luego sopla. Corre en la calma, y cuando avise, ponte detrás de una losa. Los demás cruzarán cuando tú llegues."]
const AVISA_SOPLO := "Va a soplar. ¡Detrás de la losa!"
const ALIENTO_FIN := "Aquí ya no llega el viento"
const VENTANAS_CUENTA := ["Detrás de los dos balcones hay ventanas. Cada una da a un pueblo, y por ellas se llevaba el Coloso las cosas.",
	"Hay cuatro cosas apartadas, cada una en su peana. Coge una, mira de dónde puede ser y devuélvela por su ventana."]
## Lo que se lee al coger cada cosa.
const COSAS := {
	"Hogaza": "Un pan redondo, todavía caliente. Huele a mantequilla. Alguien iba a comérselo en mitad de una guardia.",
	"Pincel": "Un pincel con la punta granate. La pintura sigue fresca, como si acabaran de mojarlo.",
	"Caracola": "Una caracola. Te la acercas al oído: suenan las olas y, muy al fondo, una niña que se ríe.",
	"Nido pequeño": "Un nido con tres huevos. Aún están tibios. Alguien los estará buscando de rama en rama.",
}
const LLEVAS := "Ya llevas algo. Devuélvelo primero"
## Lo que se ve por cada ventana, y lo que pasa al devolver lo suyo.
const VISTAS := {
	"altaguarda": ["Al otro lado se ve una fortaleza con dos torres. Hay guardias bostezando en la muralla.", "«¡Mi pan!», grita Justa al otro lado. Lo parte en dos, le da la mitad al guardia de al lado y saluda con la mano llena."],
	"claraluz": ["Al otro lado se ve un lago entre abetos. En la orilla, alguien busca algo en una caja de pinturas.", "Águeda recoge el pincel, lo mira y pinta un punto granate en la ventana. «¡Gracias, quien seas!»"],
	"calallave": ["Al otro lado se ve un muelle y una barca en la arena. Huele a sal.", "Rocío se lleva la caracola al oído. Se oye reír a sí misma, y le da la risa otra vez."],
	"cantalba": ["Al otro lado se ve un árbol enorme, con campanas debajo. Un pájaro va y viene sin parar.", "Una rama se acerca a la ventana. El pájaro da dos vueltas al nido, se sienta encima y empieza a cantar."],
}
const NO_ES := "Eso no es de aquí"
const VAN := "Devuelto: %d de 4"
const VENTANAS_FIN := ["Desde lo alto llega un ruido grave. El Coloso, dormido, ha sonreído.", "En medio del almacén, la balanza se ha encendido."]
const COSER_CUENTA := ["Los estantes están vacíos, pero en el cielo la grieta sigue abierta. El Coloso levanta los brazos y agarra los dos bordes.",
	"«Yo … sujeto. Vosotros … coséis». En el suelo se encienden cinco piedras y ocho hilos. Juntos dibujan una casa.",
	"Empieza en una piedra y anda hasta otra: el hilo te sigue. Hay que pasar por los ocho hilos sin repetir ninguno."]
const COSER_REPITE := "Por ahí ya no hay hilo"
const COSER_SUELTA := "El hilo se ha soltado. Prueba a empezar por otra piedra"
const COSER_VAN := "Hilos: %d de 8"
const COSER_PISTA := "Pista: empieza por una de las dos piedras de abajo"
const COSER_FIN := ["El último hilo se tensa y los dos bordes del cielo se juntan. Queda una costura, muy fina, en forma de casa.", "El Coloso baja los brazos. «Se nota … un poco», dice. «Me … gusta»."]
const ATAJO := ["Junto a la entrada hay una losa que brilla. Al pisarla, el Coloso te sube hasta donde está él."]

const ESPEJO := ["Una placa, al pie de la balanza: «Doce éramos. Doce pesa el paso. Ni uno más, ni uno menos»."]
const CABINA := ["El Coloso sigue sentado en la cumbre. Alguien le ha puesto un cojín.", "«Hoy … no he contado … nada». Lo dice como quien cuenta una hazaña."]
const FINAL := ["El Umbral ya no es una herida. Es una puerta más, y se abre desde los dos lados.",
	"Orvan recogió su farol y bajó a cenar. El Coloso no guarda nada. A veces, si se lo piden, sujeta algo un rato y luego lo devuelve."]

## Lo que se cuenta en cada sitio cuando todo ha acabado.
const TRAS := {
	"Herrero": ["He colgado el molde en la pared. No para usarlo: para verlo.", "Hay carros en los cuatro caminos. ¿Sabes cuántas herraduras son esas? Yo tampoco. No pienso contarlas."],
	"Tabernero": ["Ayer cenaron aquí gentes de cuatro pueblos y un señor con farol que no había probado la sopa en cien años. Repitió tres veces."],
	"Marina": ["Han devuelto mi primera cerradura. Con una nota que dice «gracias, no cerraba». La voy a enmarcar.", "Y tú, cuando quieras hablar, aquí se habla en voz alta."],
	"Rocío": ["¡Me ha vuelto una risa que ni me acordaba! ¡De cuando tenía seis años! ¡Es buenísima! ¡Ja!"],
	"Ginés": ["La Golondrina ha dormido dos noches seguidas en la mar. Yo también, pero en la cama."],
	"Telmo": ["Desde aquí se ve la cumbre encendida. Le contesto con el faro. Una vuelta larga, dos cortas. Creo que nos estamos haciendo amigos."],
	"Rodrigo": ["Hoy me relevan a las cinco menos veintitrés. En punto. Y pienso irme."],
	"Justa": ["Bajó un pan del cielo. El mío. Todavía templado. Me lo comí de pie, llorando y con mantequilla."],
	"Sancho": ["Me toca la guardia de los jueves. ¡De los jueves! He invitado a todo el mundo a verme."],
	"Oriana": ["Ha vuelto uno que se fue el año en que nací. No sé cómo lo sé. Él sí lo sabe."],
	"Maruxa": ["Mi mirlo y el de Orvan desafinan a la vez. Han inventado una canción. Es horrible. Me encanta."],
	"Breixo": ["Ahora guardo el camino para que la gente no se pierda, no para que no pase. Es mucho más trabajo. Mejor."],
	"Ivo": ["Me ha bajado una pluma del cielo y ponía mi nombre. ¿Quién escribe en una pluma? Con unos dedos muy grandes, creo."],
	"Violante": ["Mis aprendices quieren hacerle una ventana al Coloso. De doce metros. Les he dicho que sí. Que Dios nos ayude."],
	"Águeda": ["¡Me han devuelto un granate de hace cuarenta años! ¡Era más bonito que el de ahora! Bueno, igual. ¡Los dos!"],
	"Casto": ["Ya no hay luz debajo de la barca. Hay una encima. Y a la gente le da por saludar."],
	"Mencía": ["Mi canica torcida ha vuelto. Estaba en la mano del gigante. ¡Cien años no, que la hice en primavera! Pero dice que la notó desde el principio."],
	"Hilario": ["La sopa está. ¿Me oyes? Está. Ayer fue ayer. Hoy es hoy. Y mañana hago lentejas."],
	"Orvan": ["He bajado a cenar. He vuelto a subir. ¿Sabes lo que es subir una escalera porque te apetece?", "Al grandullón le llevo sopa en un cubo. Dice que está … muy … buena."],
}
