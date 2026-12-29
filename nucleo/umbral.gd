class_name Umbral
## Capítulo VII, «El que subió antes»: lo que se dice y se pelea en la Escalera, dentro de la grieta. Solo datos.

const PELEAS := {
	Mision.Paso.ECOS: {"donde": Vector2(0, 15), "exp": 520, "fin": "Las sillas vuelven a callar", "quien": [["eco", 0.0, -4.0], ["eco", 5.0, -1.0], ["eco", -5.0, -1.0]]},
	Mision.Paso.CANTO: {"donde": Vector2(-33, -16), "exp": 560, "fin": "Los zorros se deshacen en el aire", "quien": [["zorro", 0.0, 0.0], ["zorro", 3.5, 3.0], ["zorro", 3.5, -3.0], ["zorro", -3.0, 4.0]]},
	Mision.Paso.COLOR: {"donde": Vector2(33.5, -17), "exp": 900, "fin": "El color vuelve a su sitio", "quien": [["nocturna", 0.0, 0.0]]},
	Mision.Paso.RELEVO: {"donde": Vector2(33, 17), "exp": 640, "fin": "La guardia rompe filas", "quien": [["guardia", -2.6, 0.0, 3.6], ["guardia", 2.6, 0.0, 3.6], ["eco", 0.0, 4.0]]},
	Mision.Paso.VHAREK: {"donde": Vector2(0, -51), "exp": 1400, "fin": "Vharek suelta el martillo", "quien": [["vharek", 0.0, 0.0]]},
}
## Los que salen de las arcas que mienten, y los del paso oscuro.
const TRAMPA := [["zorro", 1.5, 3.0], ["zorro", -2.0, 2.5]]
const ACECHO := [0.16, -0.20]         ## los dos zorros del paso oscuro: a cuánto del pájaro, en partes de su vuelo
const REFUERZO := [["eco", 6.0, 2.0, 0.5], ["eco", -6.0, 2.0, 0.5]]
## Dónde se vuelve en sí en cada paso, para no repetir toda la subida.
const REVIVE := {Mision.Paso.ARCAS: Vector2(-26, 17), Mision.Paso.CANTO: Vector2(-35, 14), Mision.Paso.COLOR: Vector2(22, -16), Mision.Paso.HORAS: Vector2(33, -10), Mision.Paso.RELEVO: Vector2(33, 8.6),
	Mision.Paso.CERROJO: Vector2(0, -12), Mision.Paso.ARMERIA: Vector2(0, -12), Mision.Paso.VHAREK: Vector2(0, -30), Mision.Paso.JURAMENTO: Vector2(0, -42), Mision.Paso.BAJADA: Vector2(0, -42)}

const METAS := {
	Mision.Paso.ABISMO: "Entra en la grieta, en el prado del cruce",
	Mision.Paso.VELADOR: "Habla con quien guarda la entrada",
	Mision.Paso.ECOS: "Vence a los ecos de la sala de los Doce",
	Mision.Paso.DOCE: "Mira el círculo de las doce sillas",
	Mision.Paso.ARCAS: "Lee la lápida y abre el arca de la deuda",
	Mision.Paso.CANTO: "Sigue al pájaro de luz y no te alejes de él",
	Mision.Paso.COLOR: "Rompe los cuatro prismas que alimentan a Nocturna",
	Mision.Paso.HORAS: "Cruza las losas del reloj: van y vienen",
	Mision.Paso.RELEVO: "Releva a la guardia de la última sala",
	Mision.Paso.CERROJO: "Pon las cuatro esquirlas en la puerta",
	Mision.Paso.ARMERIA: "Alguien dejó una armadura en la peana",
	Mision.Paso.VHAREK: "Sube a la cima y habla con Vharek",
	Mision.Paso.JURAMENTO: "Recoge lo que Vharek ha dejado",
	Mision.Paso.BAJADA: "Vuelve por la grieta y cuéntaselo a tu gremio",
}

const CARTA := ["Desde que la torre da luz, la grieta baja un poco cada noche. Esta mañana ha tocado el suelo. Está en el prado, al lado del arco.",
	"Hemos echado una cuerda dentro. Ha vuelto con un nudo que no hicimos nosotros. Alguien ha subido antes que vosotros, y creo que sabemos quién."]

## Lo de cada protagonista: lo que añade el maestro, lo que se cuenta al llegar, lo que se habla con el velador, lo que se le contesta a Vharek, lo que se piensa al final y lo que dice el gremio.
const HEROES := {
	"darian": {"carta": ["Tu antepasado no murió abriendo la grieta. Entró en ella. Ve a buscarlo, y que esta vez no suba nadie en solitario."],
		"llega": ["Dentro no hay cielo ni suelo, solo una escalera de piedra. Los escalones están gastados por el centro. Por aquí subió mucha gente.", "«Las cinco menos veintitrés. Aquí dentro sigue siendo aquella tarde.»"],
		"velador": ["Ese paso lo conozco. Pisa como él, con el talón. ¿Eres de los suyos? No bajes la vista. Aquí nadie cobra herencias."],
		"vharek": ["«Llevas mi espada. Entonces he tenido hijos, y los hijos de mis hijos han tenido que venir a esto».", "«He venido a relevarte, Vharek. No a perdonarte: eso lo haremos abajo, con calma y comiendo.»"],
		"juramento": ["Cierras el puño sobre el broche. Pesa muy poco. Toda la vida creíste que pesaría más."],
		"cierra": ["Cien años con su nombre tachado en la fragua. Mañana lo limpio. Lo que rompió, lo rompió; pero subió a arreglarlo, y eso también se graba."]},
	"aelis": {"carta": ["Lo que se llevó el canto de Cantalba está ahí dentro. Sube despacio y escucha. Si algo canta, síguelo."],
		"llega": ["Dentro no hay cielo ni suelo, solo una escalera de piedra. No corre el aire. Y sin embargo, algo respira.", "«Hay cuatro silencios distintos aquí. Uno es el de mi pueblo. Lo reconozco.»"],
		"velador": ["Tú no has hecho ruido en los escalones. Se agradece. El último que subió hacía mucho, y mira."],
		"vharek": ["«Una cazadora. ¿Me has seguido el rastro hasta aquí?»", "«Era fácil. Llevas cien años dando vueltas en el mismo sitio. Eso no es guardar: es tener miedo de salir.»"],
		"juramento": ["Te lo acercas al oído. No suena a nada. Es la primera cosa de aquí dentro que calla porque ha terminado."],
		"cierra": ["Los gansos han pasado por encima de la grieta sin torcer el vuelo. Hacía un siglo que daban un rodeo. No les hagas caso a los sabios; hazles caso a los gansos."]},
	"zuri": {"carta": ["Cuatro cerrojos y una puerta que no abrió nadie desde fuera. Si yo fuera a robar el cielo, te llevaría a ti."],
		"llega": ["Dentro no hay cielo ni suelo, solo una escalera de piedra. Y nada detrás donde esconderse. Eso no te gusta.", "«Así que aquí es donde acababa todo lo que nos quitaban. Debajo de una escalera. Como en cualquier casa.»"],
		"velador": ["Tienes manos de abrir cosas. Bien. Aquí todo está cerrado por alguien que creía hacer un favor."],
		"vharek": ["«Una ladrona. Tú me entenderás: la abrí para entrar, y no supe cerrarla al salir».", "«Te entiendo tanto que me da rabia. Yo también dije que era solo esta vez. Baja de ahí.»"],
		"juramento": ["Lo guardas en el bolsillo de lo que no se vende. Ya hay cuatro cosas en ese bolsillo."],
		"cierra": ["He oído que ha bajado una deuda de cien años, y que la has traído tú en el bolsillo. No la cobres. Enséñala."]},
	"lyra": {"carta": ["Pusimos una voz ahí arriba, hace mucho, y nunca volvimos a preguntar qué decía. Sube y escúchala por nosotros."],
		"llega": ["Dentro no hay cielo ni suelo, solo una escalera de piedra. La luz es violeta, y no viene de ninguna parte. Va hacia arriba.", "«La luz no hace eso. A la luz se la tienen que estar llevando.»"],
		"velador": ["Esa lámpara tuya alumbra de verdad. Acércala. … Gracias. Se me había olvidado de qué color tenía las manos."],
		"vharek": ["«Una tejedora. Los tuyos le dieron la voz. ¿Sabes qué dice cuando nadie escucha? Cuenta. Lo cuenta todo, para que no falte nada».", "«Entonces alguien tendrá que decirle que ya está completo. Y que tú también puedes dejar de contar.»"],
		"juramento": ["Lo miras a contraluz. Dentro del metal hay un hilo de luz, finísimo. Es de los nuestros. Sigue entero."],
		"cierra": ["Le dimos voz y no le enseñamos a preguntar. Ahora ya lo sabemos. Descansa esta noche: mañana hay que coser un cielo."]},
}

## Lo que dice en cada sala quien nació en el pueblo del que salió: si es el protagonista, lo piensa; si no, lo oye.
const PUEBLO := {
	Mision.Paso.ARCAS: ["zuri", "«Barcas, redes y una lápida con cuentas. Es Calallave», dice Zuri. «Aquí vinieron a parar las deudas. Pues hay una que voy a cobrar yo».", "Barcas, redes y una lápida con cuentas. Es Calallave. Aquí vinieron a parar todas las deudas, y hay una que lleva tu nombre."],
	Mision.Paso.CANTO: ["aelis", "«Es un mirlo de Cantalba», dice Aelis, muy bajito. «El primero que se calló. No os alejéis de él: lo que hay ahí fuera no soporta que cante».", "Es un mirlo de Cantalba. El primero que se calló. Te mira como si llevara mucho tiempo esperándote. Lo que hay ahí fuera no soporta que cante."],
	Mision.Paso.COLOR: ["lyra", "«Se está bebiendo el color de mi lago», dice Lyra. «Los prismas son la copa. Mientras haya uno en pie, no le haremos ni cosquillas».", "Se está bebiendo el color de tu lago. Los prismas son la copa. Mientras quede uno en pie, no le harás ni cosquillas."],
	Mision.Paso.HORAS: ["darian", "«Son las horas de guardia de Altaguarda», dice Darian. «Las que nadie relevó. Vienen y se van. Hay que pisarlas cuando tocan, ni antes ni después».", "Son las horas de guardia de Altaguarda, las que nadie relevó. Vienen y se van. Hay que pisarlas cuando tocan, ni antes ni después."],
}

const VELADOR := ["Me llamo Orvan. Soy el último velador. Los Doce me dejaron en la puerta con un farol y me dijeron: «No tardamos».",
	"Arriba está la sala donde se sentaban. A los lados, lo que se ha ido llevando la grieta: una deuda, un canto, un color y unas horas. De cuatro pueblos. Vosotros sabréis cuáles.",
	"Y al final, una puerta con cuatro cerrojos. La cerró Vharek por dentro. … Subid. Y si veis a alguien que tarda mucho, decidle que sigo aquí."]
const VELADOR_ESPERA := ["La sala de los Doce está subiendo la primera escalera. A la izquierda, según se sube, la deuda; de ahí se pasa al canto. A la derecha, el color y las horas.", "Si te caes, no te asustes. Aquí caerse es volver a donde estabas. Duele igual."]
const DOCE := ["Doce sillas en corro. Once tienen polvo. En la número doce hay un guante, y no tiene polvo.",
	"En la piedra del centro pone: «Hicimos un Guardián para que nada se perdiera. Le dimos hierro, juntas y voz. Se nos olvidó decirle cuándo parar».",
	"Al leerlo, cuatro líneas de luz salen del círculo. Dos van hacia el ala izquierda y dos hacia la derecha. Las cuatro acaban en la puerta de arriba."]
const LAPIDA := ["«Cuatro arcas, una deuda. En las cuatro hay algo escrito, y solo una dice la verdad».",
	"El arca de la ola dice: «No está en esta arca».\nEl arca de la hoja dice: «Está en el arca de la muralla».",
	"El arca de la muralla dice: «Está en el arca de la vidriera».\nEl arca de la vidriera dice: «El arca de la muralla miente»."]
const ARCA := ["Dentro hay un papel doblado muchas veces. Pone: «Pagada». Y debajo, todos los nombres de Calallave, uno por uno, tachados con cuidado.",
	"Al fondo del pasillo, algo pequeño se enciende y aletea."]
const PAJARO := "En cuanto alza el vuelo, la oscuridad se cierra detrás. Dentro de su luz estarás a salvo. Fuera, el silencio hace daño."
const COLOR := ["Un caballo negro, alto como una puerta, bebe de cuatro hilos de luz. Donde pisa, la piedra se queda gris."]
const HORAS := "Cada losa tiembla antes de irse. La siguiente llega un poco después que la anterior: si vas a su paso, te llevan ellas."
const CERROJO := ["Cuatro huecos en el marco, y cuatro esquirlas. La deuda, el canto, el color y las horas. Cada cual pone la suya.",
	"La puerta no chirría. Se abre como si llevara cien años con ganas."]
const ARMERIA := ["Sobre la peana hay una armadura de pie, sin nadie dentro. No tiene ni una mota de polvo. En el cuello lleva cosida una nota.",
	"«Para quien suba acompañado. Nosotros fuimos doce, y aun así subimos de uno en uno. Que te quede mejor que a mí»."]
const DESPIDE := "«Pesaba. … Pesaba mucho»"
const JURAMENTO := ["Del yelmo sale una voz tranquila. «La abrí yo. El Coloso había empezado a guardarlo todo: los nombres, los cantos, la tarde. Quise entrar a pararlo. Subí sin decírselo a nadie. Ese fue el error, no la grieta».",
	"«Está ahí arriba, dormido, encima de todo lo que ha guardado. No es malo. Guarda. Es lo único que le enseñaron. Cuando despierte querrá guardaros también a vosotros».",
	"«Tomad mi broche. Para abrir la cumbre pide un juramento, y el mío está roto. Tendréis que hacer uno nuevo. … Entre todos. Así no pesa»."]

const CHARLA := {
	"Orvan": [["Yo no subo. Me dijeron que me quedara en la puerta. Pero hablad alto, que así parece que hay gente.", "Los ecos disparan de lejos. No los persigas: rodéalos."],
		["¿No tardan, entonces? ¿Se fueron? … Hace mucho. Ya. Lo sabía. Es que nadie había venido a decírmelo.", "Me quedo un poco más. No por ellos: es que ahora viene gente, y alguien tiene que alumbrar la escalera."]],
}
