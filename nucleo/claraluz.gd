class_name Claraluz
## Capítulo V, «El color del agua»: lo que se dice y se pelea en Claraluz, y el prólogo de Lyra. Solo datos.

## Los vidrios caídos del rosetón: sitio, giro, lo que se ve, y qué color se llevan consigo.
const CRISTALES := [
	[Vector2(24.6, -8.6), 0.6, "Un vidrio ámbar, clavado junto a las telas. Al sacarlo de la arena, el ámbar se va detrás: las tejas, el pan, la cara de la gente. Todo a la bolsa.", "ambar"],
	[Vector2(-15.0, 21.4), 2.0, "Un vidrio verde, entre los juncos. Lo coges, y la vega entera se queda como un dibujo sin terminar.", "verde"],
	[Vector2(-45.6, 21.4), -0.5, "El azul. Es el que guardaba Varn en su arca: volvió solo, con las olas y río arriba. Lo levantas y se apaga el cielo.", "azul"],
]
const PUESTO_ALIADO := Vector2(-10.6, 13.2)
const LENTE := Vector2(-26.3, -17.8)           ## desde dónde se mira cómo entra la luz
const ROSETON := Vector2(-17, -28.4)

const PELEAS := {
	Mision.Paso.ORILLA: {"donde": Vector2(-33, 24.5), "exp": 190, "fin": "Vuelven al agua", "quien": [["nutria", 0.0, 0.0], ["ranita", 3.4, 1.4], ["ranita", -3.4, 1.6]]},
	Mision.Paso.NERTHUL: {"donde": Vector2(-41, -13), "exp": 460, "fin": "Nerthul se deja caer en la orilla", "quien": [["nerthul", 0.0, 0.0]]},
	Mision.Paso.LY_PELEA: {"donde": Vector2(-33, 24.5), "exp": 0, "fin": "Vuelven al agua", "quien": [["ranita", 1.8, 0.0, 0.15], ["ranita", -1.8, 0.6, 0.15]]},
}
## Lo que acude cada vez que se enciende una vidriera.
const ACUDEN := [
	{"grito": "Hacía años que no había una luz. Y no la has visto solo tú", "quien": [["polilla", -2.4, 0.0], ["polilla", 2.4, 1.0]]},
	{"grito": "Algo sale del agua, detrás del muro", "quien": [["nutria", 0.0, 0.0], ["polilla", 3.4, 1.6], ["ranita", -3.4, 1.6]]},
]
const REFUERZO := [["ranita", 5.0, -2.0, 0.7], ["ranita", -5.0, -2.0, 0.7]]

const METAS := {
	Mision.Paso.VEGA: "Toma el camino del oeste hasta Claraluz",
	Mision.Paso.VIOLANTE: "Habla con Violante, junto al horno de vidrio",
	Mision.Paso.CRISTALES: "Recoge los tres vidrios del rosetón",
	Mision.Paso.ORILLA: "Defiende los vidrios en la orilla",
	Mision.Paso.PASARELA: "Ve a la pasarela de la ermita",
	Mision.Paso.ESPEJOS: "Gira los espejos y lleva la luz a las tres vidrieras",
	Mision.Paso.NERTHUL: "Algo ha salido del lago, al oeste de la isla",
	Mision.Paso.ROSETON: "Pon tu esquirla en el centro del rosetón",
	Mision.Paso.PRISMA: "Vuelve con Violante",
	Mision.Paso.DESPEDIDA: "Vuelve al cruce y cuéntaselo a tu gremio",
	Mision.Paso.LY_VIOLANTE: "Habla con Violante, tu maestra",
	Mision.Paso.LY_CRISTALES: "Mira los tres vidrios caídos del rosetón",
	Mision.Paso.LY_PELEA: "Defiéndete de lo que sale del agua",
	Mision.Paso.LY_SALIDA: "Sal de Claraluz por el camino del este",
}

const CARTA := ["La carta viene de Claraluz, el pueblo de las vidrieras. Mírala bien. ¿De qué color es el sello? … Eso me temía. No lo dice nadie.",
	"Allí hay una ermita con un rosetón. Una noche se cayeron los vidrios, y desde entonces algo sube del lago y se bebe los colores."]
## Lo que añade el maestro, lo que se cuenta al llegar, lo que se habla con Violante, con Nerthul y ante el rosetón, y lo que dice el gremio al volver.
const HEROES := {
	"darian": {"carta": ["Has relevado a una guardia y has despertado a un bosque. Ahora te piden que enciendas una luz. Se te está poniendo cara de farero."],
		"llega": ["La vega se abre y aparece el lago, con su pueblo de tejas. Tardas un poco en saber qué le pasa: parece un recuerdo.", "«Como la Guarda, cuando nadie subía. Está todo en su sitio y no hay nadie dentro.»"],
		"violante": ["Tú vienes de piedra, ¿verdad? Se nota en cómo pisas. Entonces entenderás que algo se rompa por estar quieto demasiado tiempo."],
		"nerthul": ["«Luz. Había una luz, cada tarde. Bajaba hasta mí. La apagasteis».", "«Se cayó. Nadie bajó a decírtelo. Eso también lo conozco.»"],
		"roseton": ["Te pones de puntillas, con la armadura crujiendo. La esquirla entra en el hueco como una espada en su vaina."],
		"cierra": ["Doce años llevo mirando ese camino, y esta tarde el oeste tenía otro color. He dicho a todo el mundo que era cosa de mi gremio."]},
	"aelis": {"carta": ["En tu pueblo faltaba un canto y en este falta un color. Ya sabes cómo termina: alguien, abajo, está más triste que enfadado. Ve con cuidado y ve pronto."],
		"llega": ["La vega se abre y aparece el lago, con su pueblo de tejas. Hay pájaros, y cantan. Pero lo hacen con los ojos cerrados.", "«Aquí no falta el oído. Falta lo otro. No sé cuál de las dos cosas da más miedo.»"],
		"violante": ["¿Eres la del bosque que volvió a sonar? Aquí lo oímos. Mencía lloró. Dijo que sonaba verde, y luego no supo explicar qué era verde."],
		"nerthul": ["«Luz. Había una luz, cada tarde. Bajaba hasta mí. La apagasteis».", "«Silvan robaba para dormir a alguien. Tú robas para no quedarte a oscuras. ¿Es que aquí nadie pide las cosas?»"],
		"roseton": ["Mides la distancia con un ojo cerrado, por costumbre. No hace falta: la esquirla sabe adónde va."],
		"cierra": ["Los mirlos de tu pueblo han llegado hasta el cruce esta mañana. Decían que venían a ver el color del agua. Bueno, lo digo yo por ellos."]},
	"zuri": {"carta": ["El azul que guardaba Varn salió de ese rosetón. Lo soltaste, y ha vuelto a su casa. Ahora hay que volver a ponerlo donde estaba. Eso no es robar. Es lo contrario, y es más difícil."],
		"llega": ["La vega se abre y aparece el lago, con su pueblo de tejas. Todo del color de la ceniza. Para no llamar la atención, es perfecto.", "«He visto pueblos a los que les robaron todo. A este le han robado cómo se ve.»"],
		"violante": ["Tú conociste al que compró el azul. Yo conocí a quien lo vendió. Tenía hambre, y yo no le pregunté. Las dos sabemos algo que pesa."],
		"nerthul": ["«Luz. Había una luz, cada tarde. Bajaba hasta mí. La apagasteis».", "«La vendieron por hambre. Y tú la buscas por lo mismo. Aquí el único que ganó fue Varn.»"],
		"roseton": ["Trepas por la tracería sin hacer ruido, dejas la esquirla en su hueco y bajas. Es la primera vez que entras en un sitio de noche para dejar algo."],
		"cierra": ["Me cuentan que alguien trepó a una ermita y no faltaba nada. Al revés: sobraba luz. Voy a tener que cambiar lo que digo de ti."]},
	"lyra": {"carta": ["Es tu casa. No hace falta que lo diga yo. Violante no ha escrito ella la carta, y eso es lo que me preocupa. Ve."],
		"llega": ["La vega se abre y aparece el lago. El camino es el mismo, las tejas son las mismas. Tú ya no.", "«He vuelto con el violeta, maestra. Aguantad un poco. Me sé los demás de memoria.»"],
		"violante": ["¿Lyra? Reconozco los pasos. No te enfades si no digo tu vestido. Era… Tenía un nombre muy bonito, el color de tu vestido."],
		"nerthul": ["«Luz. Había una luz, cada tarde. Bajaba hasta mí. La apagasteis».", "«La hacíamos para nosotros. Nunca pensamos que abajo hubiera alguien mirando. Lo siento. De verdad.»"],
		"roseton": ["Has soñado con esto muchas noches. Metes la esquirla con los dedos, como te enseñó ella, sin apretar: el vidrio se coloca, no se empuja."],
		"cierra": ["Has devuelto el color a quien te enseñó sus nombres. Yo no tengo nada que añadir. Bueno, sí: tienes ámbar en el pelo."]},
}
const ENCARGO := ["Soy Violante. Hago vidrio desde hace sesenta años y esta mañana no me acordaba de cómo era el rojo. Se me ha olvidado como se olvida un nombre.",
	"Los vidrios del rosetón cayeron por la orilla: uno junto a las telas, uno en los juncos y uno al final de la senda. Hay que traerlos. Los tres.",
	"Un aviso: el color se pega a quien lo lleva. Mientras los tengas tú, los demás no lo verán. Ni tú tampoco. Fíate de lo que recuerdes."]
const ENCARGO_LYRA := ["Los vidrios del rosetón siguen donde cayeron: junto a las telas, en los juncos y al final de la senda. Aquel día no los cogiste. Hiciste bien: no tenías con qué llevarlos.",
	"Ahora sí. Cuando los levantes, el color se irá contigo, y no lo verá nadie. Ni tú. Fíate de lo que recuerdes."]

## Quien espera en la pasarela: Lyra, si no es la protagonista ni va ya contigo; si no, otro de los que conoces.
const ALIADO := {
	"lyra": ["Lyra ha llegado antes. Está de pie en la pasarela, con la mano en la tabla levantada, sin tocarla.",
		"«La levanté yo, la noche que me fui. Para que no cruzara nadie. O para que no cruzara nada. Ya no me acuerdo».",
		"«Dentro hay seis espejos. Mi maestra los usaba para llevar el sol a donde hiciera falta. Ayúdame a bajar esto, y voy contigo»."],
	"aelis": ["Aelis se ha adelantado. Tiene una flecha puesta, sin tensar, y apunta al agua.",
		"«Hay algo ahí abajo que sigue la luz de los faroles. No me ha hecho nada. Solo mira. Es peor».",
		"«Al otro lado hay una ermita con seis espejos. Bajamos la tabla y entramos juntos, ¿vale? No quiero darle la espalda al lago»."],
	"darian": ["Darian se ha adelantado, y ya ha quitado el óxido a las cadenas de la pasarela. Con la manga.",
		"«Quien levantó esto sabía lo que hacía. Lo que no sé es si dejaba algo fuera o si lo dejaba dentro».",
		"«Al otro lado hay una ermita con seis espejos. Empuja tú, que yo aguanto el peso. A la de tres»."],
	"zuri": ["Zuri se ha adelantado. Está sentada en la tabla levantada, a tres metros del suelo, con los pies colgando.",
		"«Se ve todo desde aquí. Bueno, se veía. Hay una ermita con seis espejos y ni un candado. Eso es que dentro hay algo peor que un candado».",
		"«Voy a saltar encima de esto para bajarlo. Aparta un poco. No, más»."],
}
const MIRA_LENTE := "El sol entra por la lente, siempre por el mismo sitio, y rebota en cada espejo que encuentra. Cada toque gira un espejo un cuarto de vuelta. Las tres vidrieras están en el muro del norte: hay que llevarles la luz, de una en una."
const PREMIO := ["No me digas nada. Rojo. Eso es rojo. Y tu capa es… Espera, no me ayudes. Espera…",
	"Sesenta años mirando ese rosetón desde dentro, y a nadie se le ocurrió que también se veía desde abajo. Le poníamos luz a un vecino y no lo sabíamos. Desde hoy lo encenderemos a su hora.",
	"Toma. Lo he soplado esta tarde, con las manos temblando. Es un prisma: parte la luz de lo que haces y guarda un poco para lo que viene después. Tiene una burbuja dentro. Las burbujas son lo que respira."]
const SELLOS := ["La esquirla no quiere volver a la bolsa. En el agua, donde cae la luz del rosetón, se ven tres sitios que no son Claraluz: un bosque ardiendo, una cascada quieta y una torre.",
	"Tres luces que se apagan. Son los Sellos."]

## Lo que dice cada vecino: sin colores y con los colores de vuelta.
const CHARLA := {
	"Violante": [["He encendido el horno por costumbre. El vidrio sale. No sé de qué color sale, pero sale."], ["Hoy he hecho un rojo. Lo he puesto en la ventana. Que se canse de mirarlo quien quiera, que yo no pienso."]],
	"Águeda": [["Tiño una tela y sale gris. Tiño otra y sale gris. Lo raro es que se venden.", "Si te salpican las ranas, no te quedes delante: cuando hinchan el papo, van a saltar."], ["¡Mi delantal era granate! ¡Llevo cuatro lunas vestida de granate y no lo sabía!", "He tendido todas las telas a la vez. Que se vean desde el cruce."]],
	"Casto": [["De noche hay una luz debajo de la barca. Va a donde voy yo. No es la luna, que ya lo he mirado."], ["Anoche pasó por debajo de la barca y siguió. Despacio. Yo diría que contento. Le dejé un farol en la popa, por si acaso."]],
	"Mencía": [["Me sé los colores de memoria: rojo, azul, verde. Lo que no sé es cuál es cuál.", "Las polillas de la ermita son grandes como yo. Van a por la luz, no a por ti. Pero si estás en medio, les da igual."], ["¡El cielo es azul! ¿Siempre ha sido así de azul y nadie decía nada?", "He hecho una canica para cada uno de vosotros cuatro. La mía está torcida, pero es la más verde del mundo."]],
}

# --- Prólogo de Lyra ---
const PRO_LLEGA := ["En Claraluz se hacía el vidrio de medio mundo. Una noche cayeron los cristales de la ermita, y a la mañana siguiente el pueblo amaneció un poco más pálido.",
	"«Ayer mi maestra me pidió el frasco azul. Se lo di. Me dio las gracias, y me pidió el frasco azul.»"]
const PRO_VIOLANTE := ["¿Ya estás despierta? Ven, dime de qué color es esto. … ¿Ámbar? Qué palabra tan bonita. Repítemela.",
	"Baja a ver los vidrios del rosetón, junto a las telas, en los juncos y al final de la senda. No los cojas: el color se pega a quien lo lleva, y tú aún no tienes dónde guardarlo. Solo míralos. Alguien tiene que acordarse."]
const PRO_CRISTALES := ["El vidrio ámbar, clavado junto a las telas. Dentro aún se mueve algo, como miel al sol. Te acuerdas de todo lo que era de ese color. Lo dices en voz baja, por orden.",
	"El verde, entre los juncos. Es más verde que los juncos. Eso no puede ser buena señal.",
	"Al final de la senda debería estar el azul. Hay un hueco con su forma, y huellas de alguien que se lo llevó llorando. Y en la orilla, otras huellas. Con dedos largos."]
const PRO_SALE := ["Detrás de las ranas, en lo hondo, se ha encendido una luz pequeña. Te mira. Luego se apaga, y con ella se va un poco más el color de tu manga.",
	"«Falta el azul, y falta el que los une. Ese no lo hicimos nosotros. Voy a buscarlo, maestra. No se olvide usted de mí, que de eso me ocupo yo.»"]
