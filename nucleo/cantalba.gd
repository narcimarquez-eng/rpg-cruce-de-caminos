class_name Cantalba
## Capítulo IV, «La canción prestada»: lo que se dice y se pelea en Cantalba, y el prólogo de Aelis. Solo datos.

# --- Prólogo: las jaulas del rastro, en orden (sitio, giro, lo que se ve) y las que cuelgan ---
const JAULAS := [
	[Vector2(4.6, 31.6), 2.4, "Una jaula vacía. La puerta está abierta desde dentro: el pájaro se fue andando. A lo lejos suena una flauta."],
	[Vector2(-25.4, 32.0), 0.9, "Otra jaula vacía. En el barro hay huellas de pájaro y, entre ellas, las de un niño descalzo. ¡Ivo!"],
	[Vector2(-34.4, 11.6), -0.6, "La última. La flauta ya no suena lejos. Suena aquí mismo… debajo de la tierra."],
]
const COLGADAS := [[Vector2(-81.0, 4.0), 0.9], [Vector2(-72.0, 0.6), -0.2], [Vector2(-78.0, 16.0), 2.2]]
# --- Capítulo ---
const POLLUELOS := [[Vector2(24.6, 45.0), "Pío"], [Vector2(5.0, 58.6), "Pía"], [Vector2(-12.6, 50.6), "Pipo"]]
const PAJARERA := Vector2(21.0, 5.6)          ## delante de la puerta
## Las plantas que duermen a los lados de la senda del corro, y alrededor de él.
const DORMIDAS := [Vector2(56.2, -17.0), Vector2(50.6, -22.6), Vector2(56.4, -28.0), Vector2(47.2, -33.0), Vector2(55.0, -38.6), Vector2(49.0, -43.4), Vector2(58.4, -47.2), Vector2(52.2, -52.4), Vector2(63.6, -53.4)]
const ATRIL := Vector2(58.0, -63.6)
const URRACA := Vector2(60.4, 62.4)            ## encima del tocón
const CESTAS := [Vector2(62.6, 57.6), Vector2(65.0, 57.6), Vector2(67.4, 57.6)]
## Cuántos cambios hace la urraca en cada ronda, y lo que tarda en cada uno.
const RONDAS_URRACA := [[3, 0.72], [5, 0.56], [7, 0.44]]
const PUESTO_ALIADO := Vector2(-2.6, -1.6)
const NIDO := Vector2(0.4, 1.2)                ## la raíz que asoma en el claro: desde ahí se ven las tres campanas
const FLAUTA := Vector2(-22.4, -29.0)
const PUESTO_IVO := Vector2(18.2, 6.4)

const PELEAS := {
	Mision.Paso.BANDADA: {"donde": Vector2(29, 13), "exp": 150, "fin": "Vuelven a ser pájaros", "quien": [["urogallo", 0.0, 0.0], ["cuervo", 3.4, 1.8], ["cuervo", -3.0, 2.2]]},
	Mision.Paso.SILVAN: {"donde": Vector2(-18.5, -26.5), "exp": 360, "fin": "Silvan deja caer la maza", "quien": [["silvan", 0.0, 0.0]]},
	Mision.Paso.AE_PELEA: {"donde": Vector2(-24, 5.2), "exp": 0, "fin": "Vuelven a ser pájaros", "quien": [["cuervo", 1.8, 0.0, 0.17], ["cuervo", -1.8, 0.6, 0.17]]},
}
## Lo que brota cuando el árbol acepta la primera respuesta.
const BROTAN := [["dionea", 0.0, 5.0], ["ciempies", 5.0, 3.0], ["ciempies", -2.0, 7.0]]
const REFUERZO := [["cuervo", 5.5, -2.0, 0.6], ["cuervo", -5.0, -3.0, 0.6]]

const METAS := {
	Mision.Paso.UMBRIA: "Toma el camino del bosque hasta Cantalba",
	Mision.Paso.ORIANA: "Habla con Oriana, junto a la pajarera",
	Mision.Paso.JAULAS: "Trae a los tres polluelos a la pajarera",
	Mision.Paso.POLLUELOS: "Trae a los tres polluelos a la pajarera",
	Mision.Paso.BANDADA: "¡Defiende la pajarera!",
	Mision.Paso.ESPESURA: "Cruza la espesura sin hacer ruido, hasta el corro de los músicos",
	Mision.Paso.URRACA: "Gánale a la urraca el trozo que falta",
	Mision.Paso.RAICES: "Lleva la canción al claro de las campanas",
	Mision.Paso.CAMPANAS: "Escucha a las raíces y contesta con las campanas",
	Mision.Paso.SILVAN: "Baja a la hondonada, bajo el Árbol Madre",
	Mision.Paso.FLAUTA: "Toca la flauta para devolver las voces",
	Mision.Paso.MIRLO: "Vuelve con Oriana",
	Mision.Paso.RETORNO: "Vuelve al cruce y cuéntaselo a tu gremio",
	Mision.Paso.AE_ORIANA: "Pregunta a Oriana por tu hermano",
	Mision.Paso.AE_JAULAS: "Sigue el sonido de la flauta por la senda vieja",
	Mision.Paso.AE_PELEA: "Vence a los cuervos: debajo hay pájaros",
	Mision.Paso.AE_REDES: "Corta de un flechazo la cuerda de las tres jaulas",
	Mision.Paso.AE_ADIOS: "Lleva los mirlos a Oriana y despídete",
	Mision.Paso.AE_SALIDA: "Ve al cruce por el camino del este",
}
## Por qué se hace cada cosa: lo enseña «Mi misión».
const PORQUES := {
	Mision.Paso.UMBRIA: "En Cantalba los pájaros se han quedado callados y nadie recuerda ninguna canción. Y ha desaparecido un niño, Ivo.",
	Mision.Paso.ORIANA: "Oriana cuida los pájaros del pueblo. Ella escribió la carta.",
	Mision.Paso.POLLUELOS: "Ivo está bajo el Árbol Madre, y las raíces solo se abren con la canción del bosque. Los polluelos se saben la primera parte.",
	Mision.Paso.BANDADA: "Los cuervos son pájaros que perdieron su canto. Vienen a por los polluelos porque ellos aún lo tienen.",
	Mision.Paso.ESPESURA: "La segunda parte de la canción está escrita en el corro de los músicos. El camino está lleno de plantas con dientes que ahora duermen.",
	Mision.Paso.URRACA: "La tercera parte estaba en el atril, y una urraca la robó. Le gusta más jugar que comer: si le ganas, te la dará.",
	Mision.Paso.RAICES: "Ya tienes la canción entera. Las campanas del claro son la voz del Árbol Madre: con ellas se le habla.",
	Mision.Paso.CAMPANAS: "El árbol canta un trozo y espera que se lo devuelvas. Si aciertas, abrirá las raíces.",
	Mision.Paso.SILVAN: "Silvan se llevó a Ivo y las voces de los pájaros. Está ahí abajo, y no quiere devolverlas.",
	Mision.Paso.FLAUTA: "Las voces robadas están dentro de la flauta. Si la tocas, volverán con sus dueños.",
	Mision.Paso.MIRLO: "Los pájaros cantan e Ivo está en casa. Oriana tiene algo para ti.",
	Mision.Paso.RETORNO: "Tu gremio querrá saber lo que ha pasado, y te dirá qué pueblo es el siguiente.",
	Mision.Paso.AE_ORIANA: "Tu hermano Ivo no ha dormido en casa. Oriana se levanta antes que nadie: quizá lo haya visto.",
	Mision.Paso.AE_JAULAS: "Ivo se fue detrás de una flauta, como los pájaros. Si la sigues, llegarás hasta él.",
	Mision.Paso.AE_PELEA: "Son pájaros del pueblo. Al perder su canto se han llenado de sombra. Si los vences, volverán a ser ellos.",
	Mision.Paso.AE_REDES: "Los cuervos guardaban ahí a los tres últimos mirlos que aún saben cantar. Están demasiado altos para cogerlos con la mano.",
	Mision.Paso.AE_ADIOS: "Con esos tres mirlos, Cantalba no olvidará del todo sus canciones mientras tú estés fuera.",
	Mision.Paso.AE_SALIDA: "Las raíces no se abren, e Ivo está debajo. La culpa es de la grieta del cielo, que se abrió sobre el cruce. Allí empieza tu viaje.",
}

const CARTA := ["Ha llegado una carta del bosque, de un pueblo que se llama Cantalba.",
	"«Nuestros pájaros ya no cantan, y a nosotros se nos han olvidado todas las canciones. Y un niño, Ivo, se ha ido detrás de una flauta. Ayudadnos»."]
const FORASTERO := ["¿Vienes del cruce? Entonces han leído mi carta. Soy Oriana. Perdona que hable tan bajito: aquí ya no suena nada, y da vergüenza ser la única."]
## Lo que añade el maestro, lo que se cuenta al llegar, lo que se habla con Oriana, con Silvan y con la flauta en la mano, y lo que dice el gremio al volver.
const HEROES := {
	"darian": {"carta": ["En tu casa había una guardia que no sabía descansar. Allí hay un bosque que no sabe cantar. Ve tú, Darian."],
		"llega": ["«Todo el pueblo habla en voz baja. En mi casa también era así.»"],
		"oriana": FORASTERO,
		"silvan": ["«¡No hagas ruido! La vas a despertar. ¿Sabes lo que duerme debajo de este árbol?»", "«Una bestia de la grieta. Y tú le cantas para que no despierte. Pero esas voces no son tuyas, Silvan.»"],
		"flauta": ["Soplas con todas tus fuerzas. Sale una nota horrible, y luego otra, y luego la canción del bosque."],
		"cierra": ["Has devuelto las canciones a Cantalba. Silvan hacía guardia sin pedir ayuda, como los tuyos. Bien hecho.", "El siguiente pueblo es Claraluz, junto al lago. Allí se están apagando los colores. Cuando estés listo, hablamos."]},
	"aelis": {"carta": ["Es tu pueblo, Aelis, y es tu hermano. Ya sabes usar la esquirla: esta vez puedes traerlo."],
		"llega": ["«Ya estoy aquí, Ivo. Aguanta un poco más. Esta vez no me voy sin ti.»"],
		"oriana": ["¡Aelis! Has crecido. Tu hermano sigue ahí abajo. Algunas noches lo oigo cantar, muy lejos."],
		"silvan": ["«Tu hermano canta muy bien. Lo necesito. No me lo quites.»", "«No es una voz, Silvan. Es mi hermano, y tiene ocho años.»"],
		"flauta": ["Ivo te mira y te corrige los dedos. «Así no. Así». Y tocáis los dos la canción del bosque."],
		"cierra": ["Has traído a tu hermano a casa, y las canciones a todo el pueblo. Bien hecho, Aelis.", "El siguiente pueblo es Claraluz, junto al lago. Allí se están apagando los colores. Cuando estés lista, hablamos."]},
	"zuri": {"carta": ["Tú ya devolviste un canto de mirlo que Varn había comprado. Ahora falta devolver todos los demás."],
		"llega": ["«No me gusta. Cuando todo calla es porque alguien está escuchando.»"],
		"oriana": FORASTERO,
		"silvan": ["«No las he robado. Las he tomado prestadas.»", "«Eso decía yo también. Prestado es cuando lo pides y lo devuelves. Te toca devolver.»"],
		"flauta": ["No sabes tocar, pero sabes imitar. Imitas a un mirlo, y te sale entera la canción del bosque."],
		"cierra": ["Has devuelto las canciones a Cantalba. Una ladrona que devuelve cosas. Me gusta. Bien hecho.", "El siguiente pueblo es Claraluz, junto al lago. Allí se están apagando los colores. Cuando estés lista, hablamos."]},
	"lyra": {"carta": ["En tu pueblo se van los colores y en este se van las canciones. Es el mismo mal, Lyra. Ve y aprende cómo se cura."],
		"llega": ["«A este bosque le falta algo, igual que a mi lago. En mi casa empezó así.»"],
		"oriana": FORASTERO,
		"silvan": ["«Maga, tú lo entiendes. Si dejo de cantar, la bestia despierta. Necesito todas las voces.»", "«Lo entiendo. Pero no hacía falta quitárselas a nadie. ¿Has probado a pedir ayuda?»"],
		"flauta": ["Son cinco notas que vuelven, como un dibujo. Las tocas despacio, y sale la canción del bosque."],
		"cierra": ["Has devuelto las canciones a Cantalba. Ya sabes cómo se devuelve lo que se ha perdido. Bien hecho.", "El siguiente pueblo es el tuyo, Lyra: Claraluz. Los colores siguen apagándose. Cuando estés lista, hablamos."]},
}
const AYUDA := ["Todo empezó con la grieta del cielo. Se llevó nuestras canciones, y al día siguiente nadie recordaba ni una.",
	"Luego sonó una flauta. Los pájaros se fueron andando detrás de ella, y también Ivo, un niño del pueblo. Están bajo el Árbol Madre, y las raíces se han cerrado.",
	"Solo se abren con la canción del bosque. Tiene tres partes, y nadie la recuerda entera. Pero sé por dónde empezar.",
	"Los polluelos de mis mirlos aprendieron la primera parte antes de que todo callara. Se han escapado hacia la charca, al sur. Tráemelos, por favor. Te seguirán, pero son pequeños: no corras mucho."]
const POLLUELO_SIGUE := "%s te sigue. ¡No corras mucho!"
const POLLUELO_PIERDE := "%s se ha quedado atrás. Vuelve a por él."
const PIAN := ["Los tres polluelos entran en la pajarera, se aprietan y empiezan a piar. Uno, luego otro, luego el tercero. ¡Es una canción!",
	"«Esa es la primera parte», dice Oriana. «Pero no son los únicos que la han oído. ¡Mira arriba! ¡Cuervos!»"]
const TRAS_BANDADA := ["Las sombras se deshacen, y de cada cuervo sale un pájaro del pueblo. No cantan, pero están vivos.",
	"«La segunda parte está escrita en el corro de los músicos», dice Oriana. «Es un círculo de piedras, al norte. Antes tocábamos allí todas las noches».",
	"«Ahora el camino está lleno de dioneas, unas plantas con dientes. Están dormidas. Ve despacio, y no pelees ni saltes a su lado: el ruido las despierta»."]
const ESPESURA_AYUDA := "Camina despacio: mueve la palanca solo un poco. Si ves «?», para."
const DESPIERTA := "¡La has despertado!"
const ATRIL_LEE := ["En el atril hay una hoja de música. ¡Es la segunda parte! Pero falta la mitad de abajo: alguien la ha arrancado con el pico.",
	"En el suelo hay una pluma negra y azul. Es de urraca. Su árbol está al sudeste del pueblo."]
const URRACA_RETO := ["En un tocón hay una urraca muy gorda con un collar de oro. Te mira y habla. ¡Habla!",
	"«¿Buscas la hoja? Es mía. La robé yo solita. Pero me aburro. ¡Juega conmigo! Si ganas tres veces, te la doy».",
	"«La hoja va debajo de una cesta. Las muevo. Y tú me dices dónde está. ¡No parpadees!»"]
const URRACA_FALLO := "«¡No, no, no! ¡Ahí no está! ¡Ja!»"
const URRACA_ACIERTO := "«¡Sí! … ¡Más rápido!»"
const URRACA_PIERDE := ["«¡Tres de tres! Nadie me gana nunca. Bueno, nadie juega nunca conmigo».",
	"Te da la hoja. Es la tercera parte. Ya tienes la canción del bosque entera.",
	"«Llévasela al árbol. Y si el del sótano vuelve a tocar la flauta, dile que a mí no me engaña: yo sé hacer todos los ruidos»."]

## Quien se une: Aelis; y si ya se la conoce, Lyra.
const ALIADO := {
	"aelis": ["En el claro hay una arquera con la oreja pegada a una raíz. Levanta la mano para que no hagas ruido.",
		"«Soy Aelis, de aquí. Mi hermano Ivo está ahí abajo. Llevo tres noches buscando la manera de entrar, pero nadie recuerda la canción».",
		"«¿La tienes? ¿Entera? Entonces voy contigo. Mira, yo también tengo una esquirla del Sello. Toca tú las campanas, que yo te cubro»."],
	"lyra": ["En el claro hay una maga sentada delante de las campanas, con un bastón en las rodillas.",
		"«Soy Lyra, de Claraluz. En mi pueblo se van los colores; aquí, las canciones. Vine a ver si era el mismo ladrón. Creo que es la grieta».",
		"«¿Tienes la canción entera? Entonces voy contigo. Yo también tengo una esquirla del Sello. Toca tú las campanas, que yo te cubro»."],
}
const ESCUCHA := "Pones la mano en la raíz. El árbol canta despacio, y cada nota enciende una campana. Tócalas en el mismo orden."
const DEVUELTAS := ["La flauta se calla. Silvan se sienta en el suelo. «Ahora despertará», dice. «Yo solo no puedo cantarle».",
	"«No estás solo», dice Ivo. Y empieza a cantar, esta vez porque quiere. Arriba, en las ramas, un mirlo le contesta. Y luego otro. Y luego todos."]
const PREMIO := ["Escucha… Ese es el mirlo de Maruxa. Desafina desde que nació. ¡Qué alegría!",
	"La bestia de ahí abajo sigue dormida. No hacía falta robar voces: bastaba con pedir ayuda. Ahora le cantamos entre todos, por turnos. A Silvan le toca los jueves.",
	"Este mirlo no quiere quedarse en la rama. Quiere ir contigo. Cuando venzas a un enemigo cantará, y su canto te quitará el cansancio."]

## Lo que dice cada vecino: con el bosque callado y con los pájaros de vuelta.
const CHARLA := {
	"Oriana": [["Pongo agua limpia en la pajarera cada mañana. Aunque no canten, tienen sed."], ["Esta mañana me han despertado a las cinco. ¡A las cinco! Qué maravilla."]],
	"Maruxa": [["Sin pájaros no hay quien se despierte. Llevo semanas quemando el pan.", "Mi mirlo no cantaba bien. Pero cantaba."], ["¡Mi mirlo ha vuelto! Y sigue sin afinar. He llorado encima de la masa, y ha salido más rica."]],
	"Breixo": [["Guardo el camino. Aunque lo que se fue, se fue hacia dentro.", "Un consejo: si una planta con dientes se encoge, va a girar. Apártate. Y a los ciempiés, por la espalda."], ["Esta mañana me ha cagado encima un gorrión. Llevo sonriendo todo el día."]],
	"Ivo": [[], ["Abajo no hacía frío. Silvan me daba castañas. Cantaba muy bonito y estaba muy triste.", "He puesto nombre a los mirlos nuevos. Uno se llama como tú: el que más chilla."]],
}

# --- Prólogo de Aelis ---
const PRO_LLEGA := ["«La cama de Ivo está hecha. Ivo no ha hecho su cama en la vida. Oriana tiene que haberlo visto.»"]
const PRO_ORIANA := ["Aelis, lo vi anoche. Iba descalzo y con los ojos cerrados, detrás de una flauta. Lo llamé y no me oyó.",
	"Es la misma flauta que se llevó a los pájaros. Primero la grieta nos quitó las canciones, y luego llegó ella.",
	"«Entonces voy detrás de la flauta. Y vuelvo con mi hermano.»",
	"Entra por la senda vieja, junto a tu casa. No busques con los ojos: escucha. Y llévate el arco."]
const PRO_RAICES := ["«¡Ivo! ¡IVO!»", "Las raíces no se mueven. Y entre las ramas, algo que antes era un pájaro vuelve la cabeza hacia ti."]
const PRO_SALE := ["Las sombras se deshacen. Son Mota y Garbanzo, dos gorriones del pueblo. Vuelan hacia el oeste y te miran, como diciendo «ven».",
	"Al oeste se oye algo increíble: un mirlo. ¡Un mirlo que canta!"]
const PRO_COLGADAS := "Los tres mirlos están colgados muy alto. Mira hacia una jaula y dispara a la cuerda."
const PRO_SUELTOS := ["Los tres mirlos se te posan en los hombros. Todavía cantan. Muy bajito, pero cantan.", "«Con vosotros no se perderá todo. Venga, a casa.»"]
const PRO_ADIOS := ["¡Mis mirlos! ¡Y cantan! Entonces no está todo perdido. Los cuidaré, y cuidaré de sus polluelos.",
	"«Ivo está bajo el Árbol Madre, y las raíces no se abren. Necesito ayuda, Oriana. Aquí nadie sabe cómo pararlo.»",
	"Todo esto lo empezó la grieta del cielo. Dicen que se abrió sobre el cruce de caminos. Si hay ayuda, estará allí.",
	"«Entonces voy. Voy a cerrar esa grieta, y volveré a por mi hermano. Díselo a las raíces, por si me oye.»"]
