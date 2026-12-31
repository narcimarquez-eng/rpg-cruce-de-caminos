class_name Calallave
## Capítulo II, «La deuda»: lo que se dice y se pelea en Calallave, y el prólogo de Zuri. Solo datos.

## Los de la plaza y los caminos: se pueden leer cuando se quiera.
const AVISOS := [
	[Vector2(-3.4, -21.6), 0.5, "«Marina, cerrajera. No puede pagar. Me quedo con su voz. — Varn»"],
	[Vector2(3.0, 9.6), 0.3, "«Ginés, pescador. No puede pagar. Me quedo con el nombre de su barca. — Varn»"],
	[Vector2(35.4, 10.4), -0.9, "«Telmo, farero. No puede pagar. Me quedo con la luz del faro. — Varn»"],
]
const ARCA := Vector2(-50.5, 17.0)
const PUESTO_ALIADO := Vector2(61.0, -5.4)

const PELEAS := {
	Mision.Paso.COBRADORAS: {"donde": Vector2(107, 20.0), "exp": 60, "fin": "Ya tienes la llave de la sal: 1 de 3", "quien": [["cobradora", 0.0, 0.0], ["cobradora", 3.0, 1.2], ["cobradora", -3.0, 0.8]]},
	Mision.Paso.AHOGADOS: {"donde": Vector2(30.5, 25.0), "exp": 90, "fin": "Ya tienes la llave del faro: 3 de 3", "quien": [["ahogado", 1.6, 0.0, 0.42], ["ahogado", -1.8, 0.4, 0.42]]},
	Mision.Paso.FIADOR: {"donde": Vector2(-45, 20.5), "exp": 220, "fin": "Varn ha caído", "quien": [["varn", 0.0, 0.0]]},
	Mision.Paso.PRO_TORRE: {"donde": Vector2(67, -75), "exp": 0, "fin": "El campamento está vacío", "quien": [["saqueador", 0.0, 0.0, 0.29], ["saqueador", 3.4, 3.0, 0.29]]},
}
## La segunda y la tercera oleada de la hoguera. El último lleva la llave.
const OLEADAS := [["Vienen más", [["ahogado", 0.0, 1.0, 0.42], ["rata", 3.2, 0.0, 0.6], ["rata", -3.2, 0.4, 0.6]]],
	["El último lleva la llave", [["ahogado", 0.0, 0.0, 0.85], ["rata", 3.0, 0.6, 0.5]]]]
## Los que Varn llama cuando le queda media vida.
const REFUERZO := [["rata", 4.5, -3.0, 0.6], ["rata", -4.5, -3.0, 0.6]]

# --- Sitios de las misiones ---
const COBRADORA := Vector2(9.8, 12.6)                 ## la del muelle
const AL_MAR := Vector2(16.0, 40.0)                  ## por dónde se va con el dinero
const CUADERNO := Vector2(-97.4, 25.6)                ## dentro del pecio, por el lado del mar
const DESCUBIERTA := Vector2(-80.0, 5.0)              ## adonde se vuelve si te ven
const RONDAS := [[Vector2(-91.0, 16.5), Vector2(-98.0, 18.6), Vector2(-105.0, 17.0)], [Vector2(-88.0, 21.5), Vector2(-88.0, 28.0)], [Vector2(-91.5, 30.0), Vector2(-104.5, 28.4)]]
const MAPAS_ORCOS := [[Vector2(61.0, -71.0), 0.6, "Un mapa de Calallave, con tu casa marcada. Lo quemas."], [Vector2(71.5, -69.0), -0.4, "Un mapa de los otros pueblos: Altaguarda, Cantalba y Claraluz. Lo quemas también."],
	[Vector2(69.5, -80.0), 0.9, "Aquí falta un mapa: el del cruce de caminos. Hay una nota: «Drogath ya se lo ha llevado. Espera en el bosque del cruce»."]]
const HUELLAS := [Vector2(71, 0), Vector2(81, -0.5), Vector2(81, 8.5), Vector2(92, 8.5), Vector2(92, -0.5), Vector2(103, -0.5), Vector2(103, 8.5), Vector2(103, 17.4), Vector2(112.6, 17.6)]
const MONTON := Vector2(114.2, 17.6)

const METAS := {
	Mision.Paso.VIAJE: "Baja a Calallave por el camino del sur",
	Mision.Paso.MARINA: "Habla con Marina, la cerrajera, en la plaza",
	Mision.Paso.AVISOS: "Habla con Marina, la cerrajera, en la plaza",
	Mision.Paso.HUELLAS: "Llave 1 de 3: sigue las huellas en las salinas",
	Mision.Paso.COBRADORAS: "Llave 1 de 3: quítasela a las cobradoras",
	Mision.Paso.ALIADO: "Alguien te espera a la salida de las salinas",
	Mision.Paso.TALLER: "Llave 2 de 3: abre el taller de Nerea, en la colina",
	Mision.Paso.AHOGADOS: "Llave 3 de 3: enciende la hoguera junto al faro",
	Mision.Paso.FIADOR: "Ve a la cala y vence a Varn",
	Mision.Paso.PRENDAS: "Abre la Caja Honda con las tres llaves",
	Mision.Paso.VOZ: "Vuelve con Marina: ya puede hablar",
	Mision.Paso.REGRESO: "Vuelve al cruce y cuéntaselo a tu gremio",
	Mision.Paso.PRO_MADRE: "Habla con Marina, tu madre, en la plaza",
	Mision.Paso.PRO_AVISOS: "Paga a la cobradora, en el muelle",
	Mision.Paso.PRO_PAGA: "Paga a la cobradora, en el muelle",
	Mision.Paso.PRO_PECIO: "Coge el cuaderno del barco hundido sin que te vean",
	Mision.Paso.PRO_PELEA: "Vence a los dos vigilantes de la torre vieja",
	Mision.Paso.PRO_TORRE: "Vence a los dos vigilantes de la torre vieja",
	Mision.Paso.PRO_MAPAS: "Quema los mapas de los orcos",
	Mision.Paso.PRO_ADIOS: "Despídete de tu madre, en la plaza",
	Mision.Paso.PRO_SALIDA: "Ve al cruce por el camino del norte",
}
## Por qué se hace cada cosa: lo enseña «Mi misión».
const PORQUES := {
	Mision.Paso.VIAJE: "En Calallave hay un prestamista, Varn. Cuando alguien no puede pagarle, le quita algo suyo: la voz, la risa, un recuerdo. Hay que devolvérselo todo a la gente.",
	Mision.Paso.MARINA: "Marina hace las mejores cerraduras del reino. Si alguien sabe cómo abrir la caja de Varn, es ella.",
	Mision.Paso.HUELLAS: "La caja de Varn se abre con tres llaves. Sus cobradoras esconden la primera en las salinas, y han dejado huellas.",
	Mision.Paso.COBRADORAS: "Te han visto sacar la llave de la sal. Si se la llevan, no podrás abrir la caja de Varn.",
	Mision.Paso.ALIADO: "Alguien te ha ayudado desde lejos durante la pelea. Quiere hablar contigo.",
	Mision.Paso.TALLER: "Nerea, la madre de Marina, hizo la cerradura de la caja y guardó una copia de su llave en el taller. La puerta se abre poniendo bien tres ruedas.",
	Mision.Paso.AHOGADOS: "Los ahogados se perdieron cuando Varn quitó la luz del faro. Van hacia cualquier fuego. El que manda lleva la tercera llave.",
	Mision.Paso.FIADOR: "Ya tienes las tres llaves. Solo queda Varn entre tú y todo lo que le ha quitado al pueblo.",
	Mision.Paso.PRENDAS: "Dentro está todo lo que Varn se quedó. Al abrirla, cada cosa volverá con su dueño.",
	Mision.Paso.VOZ: "Marina llevaba un año sin poder hablar. Tiene algo para ti.",
	Mision.Paso.REGRESO: "Tu gremio querrá saber lo que ha pasado, y te dirá qué pueblo es el siguiente.",
	Mision.Paso.PRO_MADRE: "Varn, el prestamista, le quitó la voz a tu madre porque no podíais pagarle. Llevas un año robando para reunir el dinero, y ya lo tienes.",
	Mision.Paso.PRO_PAGA: "Si pagas la deuda, Varn tiene que devolverle la voz a tu madre.",
	Mision.Paso.PRO_PECIO: "La cobradora dice que ahora debéis el doble. En el cuaderno de Varn está apuntada la verdad.",
	Mision.Paso.PRO_TORRE: "Varn vendió a los orcos los mapas que tú dibujaste. Con ellos van a atacar los pueblos.",
	Mision.Paso.PRO_MAPAS: "Sin mapas, los orcos no sabrán por dónde entrar en los pueblos.",
	Mision.Paso.PRO_ADIOS: "Falta el mapa del cruce: lo tiene Drogath, el jefe de los orcos. Hay que pararlo, y puede que tardes en volver.",
	Mision.Paso.PRO_SALIDA: "Drogath va a atacar el cruce con el mapa que hiciste tú. Tienes que llegar antes.",
}

const CARTA := ["Ha llegado una carta del sur, de un pueblo de la costa que se llama Calallave.",
	"«Un prestamista, Varn, se está quedando con el pueblo. Si no puedes pagarle, te quita la voz, la risa o los recuerdos. Ayudadnos»."]
## Lo que añade el maestro, lo que se cuenta al llegar, lo que se dice con Marina, lo de los suyos que hay en la caja y lo que le dice a Varn.
const HEROES := {
	"darian": {"carta": ["En la lista de lo que guarda Varn hay un apellido: Vharek. El tuyo, Darian. Alguien de tu familia se lo dejó."],
		"llega": ["«Mi abuelo vino una vez a Calallave. Nunca quiso contar por qué.»"],
		"marina": ["(Lee tu apellido en la espada) «Vharek. Tu abuelo también le debía dinero a Varn. Le dejó su apellido, porque le daba vergüenza»."],
		"varn": ["«Vharek… Tu abuelo me dio su apellido para que nadie volviera a decirlo. ¿Vienes a pagar?»", "«No. Vengo a llevarme lo mío y lo de todos.»"],
		"prenda": ["En el fondo hay un sello con tu apellido. Lo rompes, y suena como si alguien lo dijera sin vergüenza.", "«Vharek. Me llamo Darian Vharek.»"],
		"cierra": ["Has devuelto a Calallave lo que era suyo. Bien hecho.", "En Altaguarda, tu pueblo, también pasa algo: los guardias llevan cien años en su puesto y no dejan salir a nadie. Cuando estés listo, hablamos."]},
	"aelis": {"carta": ["En la lista de lo que guarda Varn hay «un canto de mirlo, de Cantalba». Tu pueblo, Aelis. Tus pájaros."],
		"llega": ["«Aquí hay gaviotas, pero ninguna grita. Es el mismo silencio que en mi pueblo.»"],
		"marina": ["(Mira tus plumas) «Alguien le vendió a Varn el canto de un mirlo. De noche se oye, dentro de la caja»."],
		"varn": ["«Una chica de Cantalba. Compré tu mirlo y no ha cantado bien ni una vez. ¿Vienes a pagar?»", "«No. Vengo a por él, y a por lo de todos.»"],
		"prenda": ["En el fondo hay una jaula muy pequeña. La abres, y un mirlo canta desafinando mucho.", "«¡Es el de Maruxa! Nadie más desafina así.»"],
		"cierra": ["Has devuelto a Calallave lo que era suyo. Bien hecho.", "El mirlo que has soltado es de Cantalba, tu pueblo. Allí los pájaros siguen callados. Cuando estés lista, hablamos."]},
	"zuri": {"carta": ["La carta es de tu madre, Zuri. Hay algo más: «Varn quiere quitarnos la casa. Ya sabes pelear. Es la hora»."],
		"llega": ["«Me fui huyendo y vuelvo con un oficio. Esta vez no vengo a pagar, madre.»"],
		"marina": ["(Escribe deprisa) «¡Zuri! ¡Mírate! Has parado a Drogath. Lo sabe todo el pueblo»."],
		"varn": ["«Zuri. Un año robando para mí, y vuelves con las manos vacías. Ahora me debes el triple, niña.»", "«Leí tu cuaderno. La deuda no se acaba nunca, así que la acabo yo.»"],
		"prenda": ["En el fondo hay un frasco con el nombre de tu madre. Dentro se oye, muy bajito, a alguien cantando.", "«Es su voz. No la abro yo. La abre ella.»"],
		"cierra": ["Has devuelto a Calallave lo que era suyo, y a tu madre la voz. Bien hecho, Zuri.", "Aún quedan tres pueblos con problemas, y todos vienen de la grieta. El siguiente es Altaguarda: los guardias llevan cien años en su puesto y no dejan salir a nadie. Cuando estés lista, hablamos."]},
	"lyra": {"carta": ["En la lista de lo que guarda Varn hay «un azul, de Claraluz». Tu pueblo, Lyra. Se llevó un color entero."],
		"llega": ["«El mar tendría que ser más azul. Le falta el mismo color que a mis vidrieras.»"],
		"marina": ["(Toca el cristal de tu bastón) «Vino alguien de Claraluz, llorando, y le vendió un azul a Varn»."],
		"varn": ["«Una vidriera. Tengo un azul tuyo guardado. Lo miro cuando me aburro. ¿Vienes a pagar?»", "«No. Vengo a por él, y a por lo de todos.»"],
		"prenda": ["En el fondo hay un trozo de luz azul, doblado como un pañuelo. Lo sueltas y se va volando hacia el mar.", "«Vuelve a casa. Nos vemos en Claraluz.»"],
		"cierra": ["Has devuelto a Calallave lo que era suyo. Bien hecho.", "El azul que has soltado es de Claraluz, tu pueblo. Allí algo se está bebiendo los colores desde el fondo del lago. Cuando estés lista, hablamos."]},
}

const PIZARRA := ["Marina no puede hablar: Varn le quitó la voz. Escribe en una pizarra.",
	"(Escribe) «A Rocío le quitó la risa. A Ginés, el nombre de su barca. A Telmo, la luz del faro. Lo guarda todo en la Caja Honda, un cofre que tiene en la cala»."]
const PIZARRA_LLAVES := ["(Escribe) «La caja se abre con tres llaves. Una la esconden sus cobradoras en las salinas, al este. Otra está en el taller de mi madre, Nerea, en la colina. Y la tercera la lleva un ahogado, junto al faro»."]
const PIZARRA_AJENA := ["(Escribe) «Mi hija, Zuri, ha ido sola a buscarlas. Si la ves, ayudaos. Empieza por las salinas»."]
const PIZARRA_ZURI := ["(Escribe) «Empieza por las salinas. Y cuidado con las cobradoras»."]
const MUJER_ESPERA := ["(Escribe) «Tres llaves: las salinas, el taller de Nerea y la hoguera del faro. Ten cuidado»."]

const MONTON_ABRE := ["Las huellas acaban aquí. Escarbas en la sal y sacas una caja pequeña con una llave dentro.", "¡Es la llave de la sal! Pero las cobradoras han oído el ruido, y vienen a por ella."]
const INSCRIPCION := ["Encima de la puerta hay una frase: «Todas las mañanas hago lo mismo: miro salir el sol, oigo a la gaviota y cojo mi llave. — Nerea».", "Debajo hay tres ruedas con dibujos. Hay que ponerlas en el orden de la frase, de izquierda a derecha."]
const TALLER_ABRE := ["La puerta se abre. Sobre la mesa está la llave que hizo Nerea, envuelta en un trapo.", "Ya tienes dos llaves. Falta la del ahogado, junto al faro."]
const HOGUERA_PRENDE := ["Los ahogados son marineros que se perdieron cuando Varn quitó la luz del faro. Siguen cualquier luz que vean.", "El que los manda lleva una llave al cuello. Enciendes la hoguera… y algo sale del agua."]

## Quien se une: Zuri; y si la partida es suya, Aelis.
const ALIADO := {
	"zuri": ["Una chica con dos hojas cortas baja de la tapia. Ha estado ayudándote desde lejos.",
		"«Soy Zuri, la hija de Marina. Yo le pedí el dinero a Varn, y él se cobró con la voz de mi madre. Tengo que arreglarlo».",
		"«Y mira: tengo una esquirla como la tuya. Dicen que son trozos del Sello que cerraba la grieta del cielo».",
		"«Vamos juntos. La siguiente llave está en el taller de mi abuela»."],
	"aelis": ["Una arquera baja el arco. Ha estado cubriéndote durante la pelea.",
		"«Me llamo Aelis. En mi pueblo, Cantalba, los pájaros ya no cantan. Varn compró el canto de uno y lo tiene en esa caja. Quiero devolverlo».",
		"«Y mira: tengo una esquirla como la tuya. Dicen que son trozos del Sello que cerraba la grieta del cielo».",
		"«Vamos juntas. La siguiente llave está en el taller de tu abuela»."],
}
const ARCA_ABRE := ["Las tres llaves giran a la vez. Dentro no hay oro: hay una risa, una luz, el nombre de una barca, una voz.",
	"Todo sale volando hacia el pueblo. Cada cosa vuelve con su dueño."]
const VOZ := ["«Has tardado». Marina se lleva la mano a la garganta, sorprendida. ¡Ha hablado!"]
const VOZ_AJENA := ["«Gracias. Y gracias por cuidar de mi hija. Ella no te lo dirá, así que te lo digo yo»."]
const VOZ_ZURI := ["«No quería que robaras por mí, hija. Quería que volvieras. Y has vuelto»."]
const VOZ_PREMIO := ["«En la caja había una armadura sin dueño. Era de uno de los doce Guardianes, los que hicieron el Sello. Es de grado C, y ahora es tuya»."]

## Lo que dice cada vecino: antes y después de abrir la caja.
const CHARLA := {
	"Marina": [["(Escribe) «En este pueblo nadie cierra la puerta. Pasa cuando quieras»."], ["Se me hace raro oírme. ¡No pienso callarme en un mes!", "Si algún día hay que abrir otra caja, avísame y te enseño."]],
	"Rocío": [["Le debía dinero a Varn y me quitó la risa. Ahora hago pan y no me hace gracia nada.", "¿Sabes un chiste? No, déjalo. Es peor."], ["¡Ay! ¡Ja, ja! Perdona, llevo riéndome desde anoche. ¡Se me ha caído el pan! ¡Ja!"]],
	"Ginés": [["Varn se quedó con el nombre de mi barca. Sé que tenía uno, y no me acuerdo.", "La llamo «eh, tú», y no es lo mismo."], ["¡Golondrina! ¡Se llamaba Golondrina! Esta noche salimos a pescar los dos."]],
	"Telmo": [["Le di a Varn la luz del faro a cambio de una medicina para mi mujer. Ella vive, pero muchos barcos se han perdido.", "Cada noche limpio el cristal, por si la luz vuelve."], ["¡Mira cómo brilla! Da una vuelta cada quince segundos. Ya no se perderá nadie."]],
}

# --- Prólogo de Zuri ---
const PRO_LLEGA := ["«Un año robando para pagar a Varn, y por fin tengo todo el dinero. Voy a contárselo a mi madre.»"]
const PRO_MADRE := ["Marina, tu madre, es la mejor cerrajera del reino. Hace un año que no habla: escribe en una pizarra.",
	"«Ya está, madre. Aquí está todo lo que debemos. Hoy te devuelven la voz.»",
	"(Escribe) «Zuri, ¿de dónde lo has sacado?». (Lo borra.) «Luego hablamos. La cobradora de Varn está en el muelle»."]
const PRO_PAGA := ["«¡Zuri! Qué puntual». Cuenta las monedas una por una y se las guarda todas.",
	"«Aquí falta la mitad. Tu deuda ha subido esta mañana. Ahora debes el doble».",
	"«¿Quién lo dice?» «Lo dice el cuaderno de Varn. Está en el barco hundido, al oeste, y está bien vigilado. Así que paga y calla».",
	"«Bien vigilado. Eso ya lo veremos.»"]
const PRO_AYUDA := "Las vigilantes solo ven la zona roja del suelo. Pasa por detrás o escóndete tras las cajas."
const PRO_VISTA := "¡Te han visto! Vuelves al camino. Prueba otra vez."
const PRO_CUADERNO := ["El cuaderno de Varn. «Marina debía 100 y pagó 100: ahora debe 200. Pagó 200: ahora debe 400».",
	"«La deuda sube cada vez que pagamos. ¡No se puede acabar nunca!»",
	"En la última página pone: «Vendidos a los orcos los mapas que dibujó Zuri: los cuatro pueblos y el cruce de caminos».",
	"«Esos mapas eran para robar, no para la guerra. Los orcos acampan en la torre vieja, al norte. Tengo que quemarlos.»"]
const PRO_TORRE_AYUDA := "Zuri hace casi el doble de daño si ataca por la espalda."
const PRO_DROGATH := ["«Drogath, el jefe de los orcos. Va a atacar el cruce, y sabe por dónde entrar porque se lo dibujé yo.»",
	"«Tengo que avisarlos. Pero antes, mi madre.»"]
const PRO_ADIOS := ["Marina lee el cuaderno de Varn hasta el final y lo cierra muy despacio.",
	"(Escribe) «Entonces nunca nos iba a devolver nada».",
	"«Primero paro a Drogath, que es culpa mía. Luego aprenderé a pelear de verdad. Y volveré a por tu voz y a por lo de todos.»",
	"(Escribe, muy grande) «VE. Yo te espero»."]
