class_name Calallave
## Capítulo II, «La deuda»: lo que se dice y se pelea en Calallave, y el prólogo de Zuri. Solo datos.

const AVISOS := [
	[Vector2(-3.4, -21.6), 0.5, "«Marina, cerrajera. Prenda: su voz. Vencida. Interés: la casa. — Varn, Fiador»"],
	[Vector2(3.0, 9.6), 0.3, "«Ginés, pescador. Prenda: el nombre de su barca. Vencida. No se devuelve. — Varn, Fiador»"],
	[Vector2(35.4, 10.4), -0.9, "«Telmo, farero. Prenda: la luz del faro. Vencida. No se devuelve. — Varn, Fiador»"],
]
const ARCA := Vector2(-50.5, 17.0)
const PUESTO_ALIADO := Vector2(-20.5, 1.6)

const PELEAS := {
	Mision.Paso.COBRADORAS: {"donde": Vector2(-7, 21.5), "exp": 60, "fin": "La playa queda libre", "quien": [["cobradora", 0.0, 0.0], ["cobradora", 3.0, 1.2], ["cobradora", -3.0, 0.8]]},
	Mision.Paso.AHOGADOS: {"donde": Vector2(29, 19.5), "exp": 90, "fin": "La llave de la Caja Honda es tuya", "quien": [["ahogado", 0.0, 0.0], ["ahogado", 3.4, 1.0], ["rata", -3.0, -1.5], ["rata", -2.6, 1.8]]},
	Mision.Paso.FIADOR: {"donde": Vector2(-45, 20.5), "exp": 220, "fin": "La deuda está saldada", "quien": [["varn", 0.0, 0.0]]},
	Mision.Paso.PRO_PELEA: {"donde": Vector2(-7, 20.5), "exp": 0, "fin": "Nadie te ha visto", "quien": [["cobradora", 0.0, 0.0, 0.3], ["cobradora", 3.0, 1.0, 0.3]]},
}
## Los que Varn llama cuando le queda media vida.
const REFUERZO := [["rata", 4.5, -3.0, 0.6], ["rata", -4.5, -3.0, 0.6]]

const METAS := {
	Mision.Paso.VIAJE: "Baja a Calallave por el camino del sur",
	Mision.Paso.MARINA: "Habla con Marina, la cerrajera, en la plaza",
	Mision.Paso.AVISOS: "Lee los avisos que ha clavado el Fiador",
	Mision.Paso.COBRADORAS: "Echa a las cobradoras de la playa",
	Mision.Paso.ALIADO: "Alguien te espera en el camino de la cala",
	Mision.Paso.AHOGADOS: "Quita la llave a los ahogados, bajo el faro",
	Mision.Paso.FIADOR: "Dile al Fiador que no vas a pagar",
	Mision.Paso.PRENDAS: "Abre el arca de las prendas, en la cala",
	Mision.Paso.VOZ: "Vuelve con Marina",
	Mision.Paso.REGRESO: "Vuelve al cruce y cuéntaselo a tu gremio",
	Mision.Paso.PRO_MADRE: "Habla con Marina, tu madre, en la plaza",
	Mision.Paso.PRO_AVISOS: "Lee los avisos que ha clavado el Fiador",
	Mision.Paso.PRO_PELEA: "Líbrate de las cobradoras de la playa",
	Mision.Paso.PRO_SALIDA: "Sal del pueblo por el camino del norte",
}

const CARTA := ["Ha llegado una carta para ti. La trae el camino del sur, y huele a mar.",
	"«En Calallave se hacen las llaves de todo el reino. Pero un prestamista se está quedando con el pueblo, y no cobra en monedas»."]
## Lo que añade el maestro, lo que se cuenta al llegar, lo que pregunta a Marina, la prenda de los suyos y lo que le dice a Varn.
const HEROES := {
	"darian": {"carta": ["En la lista de lo que guarda viene un apellido, Vharek. El tuyo. Alguien de tu casa le dejó algo en prenda."],
		"llega": ["El camino baja entre pinos hasta que se acaba la tierra. En Calallave no hay una sola puerta cerrada.", "«Mi abuelo hablaba de este pueblo. Bajaba la voz para hacerlo.»"],
		"marina": ["(Lee tu apellido en la espada y escribe) «Vharek. Él también empeñó algo aquí. Volvió sin ello»."],
		"varn": ["«Vharek… Tengo tu apellido en una caja. Tu abuelo me lo dejó para que nadie lo pronunciara. ¿Vienes a pagar?»", "«Vengo a llevármelo.»"],
		"prenda": ["En el fondo quedaba un sello de cera con tu apellido. Al romperse, sonó como si alguien lo dijera sin vergüenza.", "«Vharek. Darian Vharek. No era tan difícil.»"],
		"cierra": ["Conque tu apellido estaba en una caja. Pues en Altaguarda llevan cinco generaciones sin pronunciarlo.", "La guardia que mandaba Vharek sigue en su puesto, allá arriba. Nadie ha ido a relevarla. Cuando estés listo, hablaremos."]},
	"aelis": {"carta": ["En la lista de lo que guarda viene «un canto de mirlo, de Cantalba». Tu pueblo. Tus pájaros."],
		"llega": ["El camino baja entre pinos hasta que se acaba la tierra. Hay gaviotas, pero ninguna grita.", "«Aquí también. El mismo silencio que en casa.»"],
		"marina": ["(Mira tus plumas y escribe) «Vendió un canto en una jaula vacía. Se oía desde la cala, por las noches»."],
		"varn": ["«Una de Cantalba. Tu mirlo no me cantó ni una vez. Mercancía defectuosa. ¿Vienes a pagar?»", "«Vengo a por él. Y por las gaviotas.»"],
		"prenda": ["En el fondo había una jaula del tamaño de una nuez. Al abrirla, un mirlo cantó, desafinando mucho.", "«Es él. Es el de Maruxa. Nadie más desafina así.»"],
		"cierra": ["¿Un canto en una jaula? Entonces lo de Cantalba no fue la grieta sola: alguien los llamó, y alguien los vendió.", "Lo que toca esa flauta sigue bajo las raíces del Árbol Madre. Cuando estés lista, hablaremos."]},
	"zuri": {"carta": ["Va dirigida a «la Garra del Halcón», y la letra es de pizarra. Creo que sabes de quién es.", "Te fuiste debiendo. Vuelves con oficio. No es lo mismo."],
		"llega": ["El camino baja entre pinos hasta que se acaba la tierra. Esta vez no vienes de noche, ni con nada robado.", "«Ya estoy en casa, madre. Y esta vez no traigo dinero.»"],
		"marina": ["(Escribe deprisa) «Garra del Halcón. Mírate». (Borra y escribe) «Ahora quiere la casa. Y luego, la risa de Rocío»."],
		"varn": ["«Zuri. Un año robando para mí y me pagas con una visita. El interés ha subido, niña.»", "«El interés lo pones tú. La cuenta la cierro yo.»"],
		"prenda": ["En el fondo había un frasco pequeño, con la letra de tu madre. No te atreviste a abrirlo: lo llevaste en las dos manos.", "«Toda la vida abriendo cosas para otros. Esta la abre ella.»"],
		"cierra": ["Has cerrado tu propia deuda. Eso no lo enseña ningún gremio.", "Dice Aelis que en Cantalba callaron los pájaros el mismo año en que Varn se hizo rico. Cuando estéis listas, hablaremos."]},
	"lyra": {"carta": ["En la lista de lo que guarda viene «un azul, de Claraluz». Un color entero, metido en una caja."],
		"llega": ["El camino baja entre pinos hasta que se acaba la tierra. El mar tendría que ser más azul de lo que es.", "«Le falta el mismo color que a mis vidrieras.»"],
		"marina": ["(Toca el cristal de tu bastón y escribe) «Pasó por aquí un azul. Lo trajo alguien de Claraluz, llorando»."],
		"varn": ["«Una vidriera. Tengo un azul tuyo, sin estrenar. Lo miro cuando me aburro. ¿Vienes a pagar?»", "«Los colores no se guardan. Se gastan.»"],
		"prenda": ["En el fondo había un retal de luz doblado en cuatro. Al soltarlo se fue derecho al mar.", "«Ahí está bien. Que lo gasten las olas. Ya sé de dónde sacar más.»"],
		"cierra": ["Un azul entero… Eso no se empeña: se arranca. En Claraluz algo se los está bebiendo desde el fondo del lago.", "Y las vidrieras se apagan de una en una. Cuando estés lista, hablaremos."]},
}

const PIZARRA := ["Marina no dice nada. Empeñó la voz hace un año, por una deuda que no era suya. Habla con una pizarra.",
	"(Escribe) «El Fiador vive en la cala. No presta dinero: presta tiempo. Y cobra lo que más vas a echar de menos»."]
const PIZARRA_AJENA := ["(Escribe) «La deuda era de mi hija, Zuri. Lee los avisos: está el pueblo entero»."]
const PIZARRA_ZURI := ["(Escribe) «Lee los avisos: está el pueblo entero»."]
const MUJER_ESPERA := ["(Escribe) «Ten cuidado»."]

## Quien se une: Zuri; y si la partida es suya, Aelis.
const ALIADO := {
	"zuri": ["Una sombra se separa de la roca. Llevaba un buen rato mirándote pelear.",
		"«Zuri, de aquí. La deuda era mía. Robé para pagarla, y cuanto más robaba, más debía».",
		"«La Caja Honda tiene una cerradura que hizo mi abuela. La llave la llevan los ahogados, al pie del faro».",
		"«No pido perdón: pido sitio. Y llevo una esquirla como la tuya. Voy contigo»."],
	"aelis": ["Una arquera baja el arco. Llevaba un buen rato apuntando, y no era a ti.",
		"«Me llamo Aelis. Vengo de Cantalba: allí callaron los pájaros, y he seguido el último canto hasta esta cala».",
		"«Los ahogados del faro llevan una llave colgada. Desde arriba les das a la primera. Yo, digo».",
		"«Esa esquirla que llevas… yo tengo otra. Voy contigo»."],
}
const ARCA_ABRE := ["No hay oro. Hay una risa, la luz de un faro, el nombre de una barca. Todo lo que aquí se dio por perdido.",
	"Al levantar la tapa salen todas a la vez, hacia arriba, cada una por su camino."]
const VOZ := ["«Has tardado».", "Marina se lleva la mano a la garganta, sorprendida. «La tenía más grave, creo. O es que he pasado mucho tiempo callada»."]
const VOZ_AJENA := ["«Mi hija no me ha contado nada, así que será peor de lo que imagino. Cuídala. Y que te cuide»."]
const VOZ_ZURI := ["«Come algo. Estás en los huesos. Y luego siéntate y me lo cuentas todo. Con palabras»."]
const VOZ_PREMIO := ["«Esto estaba en la Caja, sin dueño. Lo encargó uno de los Doce y no volvió a por ello. Grado C. Le he cambiado los cierres»."]

## Lo que dice cada vecino: con las prendas en la caja y con las prendas devueltas.
const CHARLA := {
	"Marina": [["(Escribe) «La puerta está abierta. Aquí siempre lo está»."], ["Se me hace raro oírme. Pero no pienso callarme en un mes.", "La próxima vez que abras una caja ajena, avísame y te enseño a hacerlo bien."]],
	"Rocío": [["Empeñé la risa un invierno, por harina. Creí que no la usaba tanto.", "Cuéntame algo gracioso. No, déjalo. Es peor."], ["¡Ay! Ja, ja… Perdona, llevo así desde anoche. ¡Se me ha caído el pan! ¡Ja!"]],
	"Ginés": [["Empeñé el nombre de mi barca. La llamo «eh, tú» y no se da por aludida.", "El Fiador no roba. Presta. Es lo que dice siempre, y nos reíamos. Antes."], ["¡Golondrina! ¡Se llamaba Golondrina! Esta noche salimos los dos."]],
	"Telmo": [["Le di la luz del faro por una medicina. Mi mujer vive. Las barcas, no todas.", "Subo cada noche a limpiar el cristal. Que esté limpio cuando vuelva."], ["Mírala. Da una vuelta cada quince segundos. Las he contado todas."]],
}

# --- Prólogo de Zuri ---
const PRO_LLEGA := ["En Calallave se hacen las llaves de todo el reino, y nadie cierra una puerta. Pero bajo la cala vive un prestamista que no quiere monedas.",
	"«He robado para los orcos un año entero. Con esto pagamos, madre. Mañana hablas.»"]
const PRO_MADRE := ["Marina no dice nada. Empeñó la voz hace un año, por una deuda que no era suya. Era de Zuri.",
	"(Escribe en la pizarra, con letra apretada) «Ha subido el interés. No llega. Lee los avisos: está el pueblo entero»."]
const PRO_VISTO := "Las cobradoras te han olido el dinero. Por la espalda, tus hojas hacen mucho más daño."
const PRO_SALE := ["«No se le puede pagar. Cuanto más pago, más debo.»",
	"«Los orcos tenían mapas del valle, con las casas marcadas. Se los dibujé yo. Primero cierro esa puerta. Y luego vuelvo a por la tuya, madre.»"]
