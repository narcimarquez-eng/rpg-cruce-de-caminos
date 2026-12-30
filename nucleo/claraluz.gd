class_name Claraluz
## Capítulo V, «El color del agua»: lo que se dice y se pelea en Claraluz, y el prólogo de Lyra. Solo datos.

# --- Prólogo ---
const BANCO := Vector2(36.6, 7.2)              ## el del vidriero
const CANA := Vector2(37.0, 8.4)               ## y desde dónde se sopla
## Lo que tarda el vidrio en calentarse y enfriarse, con cada frasco.
const SOPLOS := [2.8, 2.3, 1.9]
## Las luces que se han soltado: por dónde andan, su color y su nombre.
const LUCES := [[Vector2(58, 21), "ambar", "Luz ámbar"], [Vector2(30, 43), "verde", "Luz verde"], [Vector2(-14, 30), "azul", "Luz azul"]]
const CEBO := Vector2(-38, 24.4)               ## donde se dejan los frascos

# --- Capítulo ---
const TINAS := [[Vector2(73.6, -36.4), "rojo", "Rojo"], [Vector2(77.4, -35.4), "amarillo", "Amarillo"], [Vector2(81.2, -36.4), "azul", "Azul"]]
const CALDERO := Vector2(77.4, -31.6)
const TINTES := {"rojo": Color(0.72, 0.04, 0.03), "amarillo": Color(1.0, 0.80, 0.02), "azul": Color(0.04, 0.16, 0.72),
	"naranja": Color(0.95, 0.32, 0.03), "verde": Color(0.06, 0.45, 0.10), "morado": Color(0.36, 0.05, 0.50)}
const MEZCLAS := {"amarillo+rojo": "naranja", "amarillo+azul": "verde", "azul+rojo": "morado"}
const ENCARGOS := ["naranja", "verde", "morado"]
const VIDRIO_VERDE := Vector2(-43.6, -63.6)
const VIDRIO_AZUL := Vector2(38.0, 71.4)
const PUESTO_ALIADO := Vector2(-10.6, 13.2)
const LENTE := Vector2(-26.3, -17.8)           ## desde dónde se mira cómo entra la luz
const ROSETON := Vector2(-17, -28.4)

const PELEAS := {
	Mision.Paso.ORILLA: {"donde": Vector2(37, 43), "exp": 190, "fin": "Vuelven al agua", "quien": [["nutria", 0.0, 0.0], ["ranita", 3.4, 1.4], ["ranita", -3.4, 1.6]]},
	Mision.Paso.NERTHUL: {"donde": Vector2(-41, -13), "exp": 460, "fin": "Nerthul se sienta en la orilla", "quien": [["nerthul", 0.0, 0.0]]},
	Mision.Paso.LY_PELEA: {"donde": Vector2(-33, 24.5), "exp": 0, "fin": "Vuelven al agua", "quien": [["ranita", 1.8, 0.0, 0.15], ["ranita", -1.8, 0.6, 0.15]]},
}
## Lo que acude cada vez que se enciende una vidriera.
const ACUDEN := [
	{"grito": "¡Las polillas vienen a la luz!", "quien": [["polilla", -2.4, 0.0], ["polilla", 2.4, 1.0]]},
	{"grito": "¡Algo sale del agua!", "quien": [["nutria", 0.0, 0.0], ["polilla", 3.4, 1.6], ["ranita", -3.4, 1.6]]},
]
const REFUERZO := [["ranita", 5.0, -2.0, 0.7], ["ranita", -5.0, -2.0, 0.7]]

const METAS := {
	Mision.Paso.VEGA: "Toma el camino del oeste hasta Claraluz",
	Mision.Paso.VIOLANTE: "Habla con Violante, junto al horno de vidrio",
	Mision.Paso.CRISTALES: "Mezcla los tintes que pide Águeda",
	Mision.Paso.TINTES: "Mezcla los tintes que pide Águeda",
	Mision.Paso.BARCA: "Cruza el lago en la barca de Casto y trae el vidrio verde",
	Mision.Paso.NENUFARES: "Salta de hoja en hoja hasta el vidrio azul",
	Mision.Paso.ORILLA: "¡Defiende los tres vidrios!",
	Mision.Paso.PASARELA: "Ve a la pasarela de la ermita",
	Mision.Paso.ESPEJOS: "Gira los espejos y lleva la luz a las tres vidrieras",
	Mision.Paso.NERTHUL: "Algo ha salido del lago, al oeste de la isla",
	Mision.Paso.ROSETON: "Pon tu esquirla en el centro del rosetón",
	Mision.Paso.PRISMA: "Vuelve con Violante",
	Mision.Paso.DESPEDIDA: "Vuelve al cruce y cuéntaselo a tu gremio",
	Mision.Paso.LY_VIOLANTE: "Habla con Violante, tu maestra",
	Mision.Paso.LY_CRISTALES: "Sopla tres frascos de vidrio",
	Mision.Paso.LY_HORNO: "Sopla tres frascos de vidrio",
	Mision.Paso.LY_LUCES: "Atrapa las tres luces de color",
	Mision.Paso.LY_CEBO: "Deja los frascos a la orilla del lago",
	Mision.Paso.LY_PELEA: "Defiéndete de las ranas del fondo",
	Mision.Paso.LY_ADIOS: "Cuéntale a Violante lo que has visto",
	Mision.Paso.LY_SALIDA: "Ve al cruce por el camino del este",
}
## Por qué se hace cada cosa: lo enseña «Mi misión».
const PORQUES := {
	Mision.Paso.VEGA: "En Claraluz se están apagando los colores. Es el último de los cuatro pueblos que pidieron ayuda.",
	Mision.Paso.VIOLANTE: "Violante es la maestra del vidrio. Sabe por qué se van los colores.",
	Mision.Paso.TINTES: "Águeda tiene el vidrio ámbar. Te lo dará si la ayudas, porque ya no distingue un color de otro.",
	Mision.Paso.BARCA: "El vidrio verde cayó en el islote del fanal viejo. Solo se llega en barca, y el lago está tan oscuro que hay que ir encendiendo los faroles.",
	Mision.Paso.NENUFARES: "El vidrio azul volvió solo desde la caja de Varn y cayó en la laguna. Las hojas gigantes aguantan tu peso un momento, y luego se hunden.",
	Mision.Paso.ORILLA: "Los animales del lago también echan de menos la luz. Han olido los colores que llevas.",
	Mision.Paso.PASARELA: "Ya tienes los tres vidrios. Su sitio es la ermita, en la isla del lago.",
	Mision.Paso.ESPEJOS: "Los vidrios necesitan sol para despertar. Los espejos de la ermita lo llevan adonde quieras.",
	Mision.Paso.NERTHUL: "Es quien se bebe los colores. Ha visto la luz de la ermita y ha subido a por ella.",
	Mision.Paso.ROSETON: "En el centro del rosetón falta un vidrio violeta. Tu esquirla del Sello es del mismo color.",
	Mision.Paso.PRISMA: "Los colores han vuelto. Violante tiene algo para ti.",
	Mision.Paso.DESPEDIDA: "Has ayudado a los cuatro pueblos. Tu gremio te dirá qué falta para cerrar la grieta.",
	Mision.Paso.LY_VIOLANTE: "Cada mañana el pueblo amanece más pálido. Tu maestra ya no recuerda los nombres de los colores.",
	Mision.Paso.LY_HORNO: "Los colores se están soltando de las cosas y vuelan como luces. Para guardarlos hacen falta frascos.",
	Mision.Paso.LY_LUCES: "Con esas tres luces descubrirás quién se lleva los colores: vendrá a por ellas.",
	Mision.Paso.LY_CEBO: "Los colores siempre se pierden cerca del agua. Quien se los lleva tiene que vivir ahí.",
	Mision.Paso.LY_PELEA: "Han venido a por los frascos.",
	Mision.Paso.LY_ADIOS: "Ahora sabes que en el fondo del lago vive algo que se bebe los colores. Tu maestra tiene que saberlo.",
	Mision.Paso.LY_SALIDA: "Tú sola no puedes con lo del lago. Todo empezó con la grieta del cielo, que se abrió sobre el cruce. Allí empieza tu viaje.",
}

const CARTA := ["Ha llegado una carta del lago, de un pueblo que se llama Claraluz. El sello de cera no tiene color.",
	"«Nuestros colores se apagan. Algo sube del lago por la noche y se los bebe. Ya no sé cómo era el rojo. Ayudadnos»."]
const FORASTERO := ["¿Vienes del cruce? ¡Menos mal! Soy Violante, y hago vidrio desde hace sesenta años. Esta mañana no me acordaba de cómo era el rojo."]
const LUZ := "«Había una luz. Cada tarde bajaba hasta el fondo, y yo la miraba. Una noche se apagó. ¿Por qué?»"
## Lo que añade el maestro, lo que se cuenta al llegar, lo que se habla con Violante, con Nerthul y ante el rosetón, y lo que dice el gremio al volver.
const HEROES := {
	"darian": {"carta": ["Has relevado a una guardia y has despertado a un bosque. Ahora hay que encender una luz. Ve, Darian."],
		"llega": ["«Está todo en su sitio, pero parece un dibujo sin pintar.»"],
		"violante": FORASTERO,
		"nerthul": [LUZ, "«Se rompió la ventana, y nadie bajó a decírtelo. Así estuvieron los míos cien años: esperando.»"],
		"roseton": ["Te pones de puntillas, con la armadura crujiendo. La esquirla entra en el hueco como una espada en su vaina."],
		"cierra": ["Has devuelto los colores a Claraluz. ¡Y ya son cuatro pueblos! Bien hecho, Darian."]},
	"aelis": {"carta": ["En tu pueblo faltaban las canciones, y en este faltan los colores. Tú ya sabes cómo se arregla. Ve, Aelis."],
		"llega": ["«Los pájaros cantan con los ojos cerrados. Aquí nadie quiere mirar.»"],
		"violante": FORASTERO,
		"nerthul": [LUZ, "«Silvan robaba voces por miedo. Tú robas colores por estar a oscuras. ¿Es que nadie sabe pedir las cosas?»"],
		"roseton": ["Cierras un ojo para medir la distancia, como con el arco. La esquirla entra a la primera."],
		"cierra": ["Has devuelto los colores a Claraluz. ¡Y ya son cuatro pueblos! Bien hecho, Aelis."]},
	"zuri": {"carta": ["En la caja de Varn había un color azul, y tú lo soltaste. Era de ese pueblo. Ahora hay que ponerlo en su sitio. Ve, Zuri."],
		"llega": ["«He visto pueblos a los que les robaron todo. A este le han robado cómo se ve.»"],
		"violante": FORASTERO,
		"nerthul": [LUZ, "«Se rompió, grandullón. Nadie quería dejarte a oscuras. Devuelve lo que te has bebido y la encendemos otra vez.»"],
		"roseton": ["Trepas por la pared sin hacer ruido y dejas la esquirla en su hueco. Es la primera vez que entras en un sitio de noche para dejar algo."],
		"cierra": ["Has devuelto los colores a Claraluz. ¡Y ya son cuatro pueblos! Me cuentan que trepaste a una ermita y no faltaba nada. Bien hecho, Zuri."]},
	"lyra": {"carta": ["Es tu casa, Lyra. Ya sabes usar la esquirla y ya sabes quién vive en el fondo. Esta vez puedes con él."],
		"llega": ["«He vuelto, maestra. Aguante un poco más. Me sé todos los colores de memoria.»"],
		"violante": ["¿Lyra? ¡Reconozco tus pasos! Perdona, no sé decirte de qué color es tu vestido. Tenía un nombre muy bonito."],
		"nerthul": [LUZ, "«Eras tú. La luz de aquella noche, en el agua. Encendíamos el rosetón para nosotros. Nunca pensamos que alguien lo miraba desde abajo. Lo siento.»"],
		"roseton": ["Has soñado con esto muchas noches. Pones la esquirla con dos dedos, sin apretar, como te enseñó tu maestra."],
		"cierra": ["Has devuelto los colores a tu casa. ¡Y ya son cuatro pueblos! Bien hecho, Lyra."]},
}
const AYUDA := ["Todo empezó con la grieta del cielo. Esa noche tembló la ermita del lago, y su gran ventana redonda, el rosetón, se rompió.",
	"Cayeron tres vidrios: el ámbar, el verde y el azul. Cada uno guarda un color. Desde entonces los colores se apagan, y algo sube del lago a beberse lo que queda.",
	"Hay que juntar los tres vidrios y ponerlos en su sitio. Pero cuidado: cuando cojas uno, su color se irá contigo. No lo verá nadie hasta que el vidrio vuelva a brillar.",
	"El ámbar lo tiene Águeda, en la tintorería. Está al noreste, por el camino del cruce. Dile que vas de mi parte."]
const AGUEDA := ["¿El vidrio ámbar? Lo tengo yo. Te lo cambio por un favor, porque estoy desesperada.",
	"Tengo que teñir tres telas: una naranja, una verde y una morada. ¡Y ya no distingo un color de otro!",
	"Solo hay tres tinas: rojo, amarillo y azul. Echa dos en el caldero y saldrá otro color. Empieza por el naranja, por favor."]
const PIDE := {"naranja": "Primero, una tela NARANJA", "verde": "Ahora, una tela VERDE", "morado": "La última: una tela MORADA"}
const MAL := "Ha salido %s. Esa no era. ¡Otra vez!"
const TENIDAS := ["¡Tres de tres! Yo no lo veo, pero huelen bien. Naranja huele a fruta, verde a hierba y morado a domingo.",
	"Un trato es un trato. Toma el vidrio ámbar. … Uy. Ahora sí que lo veo todo raro.",
	"El verde cayó en el islote, al otro lado del lago. Habla con Casto, en el embarcadero. Es el único que tiene barca."]
const CASTO := ["¿Al islote del fanal? De noche no voy, y ahora siempre parece de noche. Pero te dejo la barca.",
	"En el agua hay cuatro faroles, para no perderse. Pasa cerca de cada uno y se encenderá. Luego desembarca en el islote.",
	"Una cosa. Debajo de la barca suele ir una luz. No hace nada. Solo mira. Tú no la mires a ella."]
const BARCA_AYUDA := "Lleva la barca con la palanca"
const FALTAN := "Está demasiado oscuro. Enciende antes los cuatro faroles del agua."
const VERDE := ["Entre las piedras del fanal brilla un vidrio verde. Lo coges, y toda la hierba se vuelve gris.",
	"El fanal está lleno de dibujos hechos con el dedo mojado: una ventana redonda, muchas veces. Alguien ha subido del agua para dibujarla.",
	"Falta el azul. Está en la laguna de los nenúfares, al sur del pueblo. Vuelve en la barca."]
const SALTOS_AYUDA := "Salta de hoja en hoja, sin pararte: se hunden"
const AL_AGUA := "¡Al agua! Prueba otra vez."
const AZUL := ["El vidrio azul. Es el que estuvo encerrado en la caja de Varn. Lo coges, y se apaga el cielo.",
	"Ya tienes los tres. Las hojas se quedan quietas, como si supieran que tienes que volver."]
const TRAS_ORILLA := ["Los animales vuelven al agua. Desde allí te miran las manos: quieren la luz, como todos.",
	"Los tres vidrios van en la ermita de la isla. Se llega por la pasarela, al oeste del pueblo."]

## Quien espera en la pasarela: Lyra, si no es la protagonista ni va ya contigo; si no, otro de los que conoces.
const ALIADO := {
	"lyra": ["Lyra está en la pasarela, con la mano en la tabla levantada.",
		"«La levanté yo la noche que me fui, para que no cruzara nadie. Ahora hay que bajarla».",
		"«¿Tienes los tres vidrios? Dentro de la ermita hay seis espejos que llevan el sol adonde quieras. Voy contigo»."],
	"aelis": ["Aelis ha llegado antes. Tiene una flecha preparada y mira el agua.",
		"«Hay una luz ahí abajo que me sigue. No hace nada. Solo mira. Da más miedo así».",
		"«En la ermita hay seis espejos para llevar el sol a las ventanas. Bajamos la tabla y voy contigo, ¿vale?»"],
	"darian": ["Darian ha llegado antes, y ya ha limpiado las cadenas de la pasarela. Con la manga.",
		"«Quien levantó esta tabla quería proteger al pueblo. Lo entiendo. Pero ya es hora de bajarla».",
		"«En la ermita hay seis espejos para llevar el sol a las ventanas. Empuja tú, que yo aguanto el peso. Voy contigo»."],
	"zuri": ["Zuri ha llegado antes. Está sentada en lo alto de la tabla levantada, con los pies colgando.",
		"«Desde aquí se ve la ermita. Dentro hay seis espejos para llevar el sol a las ventanas. Y ni un candado. Qué raro».",
		"«Voy a saltar encima de esto para bajarlo, y me voy contigo. Aparta un poco. No, más»."],
}
const MIRA_LENTE := "El sol entra por aquí y rebota en los espejos. Cada toque gira un espejo. Lleva la luz a las tres ventanas del fondo, de una en una."
const SELLOS := ["Los colores vuelven de golpe: el rojo de los tejados, la hierba, el cielo. Y en el fondo del lago, Nerthul mira hacia arriba y sonríe.",
	"En el agua, donde cae la luz del rosetón, se ven tres sitios lejanos: un bosque ardiendo, una cascada quieta y una torre.",
	"Son los tres Sellos que cerraban la grieta. Ahora sabes dónde buscar."]
const PREMIO := ["¡Rojo! ¡Eso es rojo! Y eso es azul, y eso… no me ayudes. ¡Verde!",
	"Así que Nerthul solo quería ver nuestra ventana. Tantos años dándole luz a un vecino, y no lo sabíamos. Desde hoy la encenderemos cada tarde, a su hora.",
	"Toma este prisma. Lo he soplado esta tarde, con las manos temblando. Después de usar una habilidad, tus golpes llevarán su luz."]

## Lo que dice cada vecino: sin colores y con los colores de vuelta.
const CHARLA := {
	"Violante": [["He encendido el horno por costumbre. El vidrio sale. No sé de qué color, pero sale."], ["Hoy he hecho un vidrio rojo y lo he puesto en la ventana. Y pienso mirarlo toda la tarde."]],
	"Águeda": [["Tiño una tela y sale gris. Tiño otra y sale gris. Lo raro es que se venden.", "Un consejo: cuando una rana hincha el papo, va a saltar. Apártate."], ["¡Mi delantal era granate! ¡Llevo cuatro meses vestida de granate y no lo sabía!"]],
	"Casto": [["De noche hay una luz debajo de la barca. Va adonde voy yo. No es la luna, que ya lo he mirado."], ["Anoche pasó por debajo de la barca y siguió, despacio. Yo diría que contento. Coge la barca cuando quieras."]],
	"Mencía": [["¿Ves ese brillo en medio de la laguna? Cayó del cielo. Yo he llegado hasta la tercera hoja. ¡Hay que saltar rápido!", "Y si ves polillas grandes, no te pongas delante de la luz. Van a por ella, no a por ti."], ["¡El cielo es azul! ¿Siempre ha sido así de azul y nadie decía nada?", "He hecho una canica para cada uno de vosotros. La mía está torcida, pero es la más verde del mundo."]],
}

# --- Prólogo de Lyra ---
const PRO_LLEGA := ["«Ayer mi maestra me pidió el frasco azul. Se lo di. Me dio las gracias… y me pidió el frasco azul.»"]
const PRO_VIOLANTE := ["Lyra, ven. Dime de qué color es esto. … ¿Ámbar? Qué palabra tan bonita. Ya no me acordaba.",
	"«Maestra, los colores se están soltando de las cosas. Esta mañana los he visto volar, como luces pequeñas. Y todas van hacia el lago.»",
	"Entonces alguien los llama. Si guardas unas pocas en un frasco, vendrá a buscarlas, y sabrás quién es.",
	"El horno está caliente. Sopla tres frascos: tú tienes mejores pulmones que yo."]
const SOPLA_AYUDA := "Espera a que el vidrio esté AMARILLO y brille. Entonces, sopla."
const SOPLA_BIEN := ["¡Buen frasco!", "¡Otro!", "¡Y tres!"]
const SOPLA_FRIO := "Estaba frío. Espera al amarillo."
const PRO_FRASCOS := ["Tres frascos sin una burbuja. «Mejor que los míos», dice Violante, que nunca dice esas cosas.",
	"«Ahora, a por las luces. Se asustan y dan saltos, pero se cansan enseguida.»"]
const LUZ_COGIDA := "%s, al frasco. %d de 3"
const PRO_LUCES := ["Tres frascos y tres colores. Brillan tanto que calientan las manos.", "«Y ahora, a la orilla. A ver quién viene.»"]
const PRO_CEBO := ["Dejas los frascos en la arena y te escondes. El agua se queda quieta.", "Primero salen unas ranas. ¡Van derechas a los frascos!"]
const PRO_SALE := ["Las ranas huyen. Pero los frascos están vacíos: algo se ha bebido los tres colores desde el agua.",
	"Muy abajo se enciende una luz grande. Te mira. Y se apaga.", "«Ahí vives, entonces. Mi magia no llega tan hondo. Todavía.»"]
const PRO_ADIOS := ["¿Una luz que mira? Mi abuela contaba algo así: un gigante que vivía en el fondo y nunca hizo daño a nadie.",
	"«Pues ahora se bebe los colores, maestra. Y yo sola no puedo con él. Necesito ayuda, y un poco más de magia.»",
	"Todo empezó la noche de la grieta. Dicen que se abrió sobre el cruce de caminos. Ve allí, Lyra.",
	"«Volveré con los colores. Y si se le olvida cuál es el ámbar, es el del pan recién hecho.»"]
