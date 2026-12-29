class_name Cantalba
## Capítulo IV, «La canción prestada»: lo que se dice y se pelea en Cantalba, y el prólogo de Aelis. Solo datos.

## Las jaulas del rastro, en orden: sitio, giro, lo que se ve.
const JAULAS := [
	[Vector2(4.6, 31.6), 2.4, "Una jaula abierta desde dentro. No hay ni una pluma rota: el que vivía aquí salió andando. A lo lejos, cinco notas de flauta."],
	[Vector2(-25.4, 32.0), 0.9, "Otra. En el barro hay huellas de pájaro, cientos, todas en la misma dirección. Entre ellas, las de unos pies descalzos y pequeños."],
	[Vector2(-34.4, 11.6), -0.6, "La última. La flauta ya no suena lejos: suena debajo. Y en las ramas, algo que tuvo canto vuelve la cabeza hacia ti."],
]
const PUESTO_ALIADO := Vector2(-2.6, -1.6)
const NIDO := Vector2(0.4, 1.2)                ## la raíz que asoma en el claro: desde ahí se ven las tres campanas
const FLAUTA := Vector2(-22.4, -29.0)
const PUESTO_IVO := Vector2(18.2, 6.4)

const PELEAS := {
	Mision.Paso.BANDADA: {"donde": Vector2(-24, 5.2), "exp": 150, "fin": "Vuelven a ser pájaros", "quien": [["urogallo", 0.0, 0.0], ["cuervo", 3.4, 1.8], ["cuervo", -3.0, 2.2]]},
	Mision.Paso.SILVAN: {"donde": Vector2(-18.5, -26.5), "exp": 360, "fin": "Silvan deja caer la maza", "quien": [["silvan", 0.0, 0.0]]},
	Mision.Paso.AE_PELEA: {"donde": Vector2(-24, 5.2), "exp": 0, "fin": "Vuelven a ser pájaros", "quien": [["cuervo", 1.8, 0.0, 0.17], ["cuervo", -1.8, 0.6, 0.17]]},
}
## Lo que brota cuando el árbol acepta la primera respuesta.
const BROTAN := [["dionea", 0.0, 5.0], ["ciempies", 5.0, 3.0], ["ciempies", -2.0, 7.0]]
const REFUERZO := [["cuervo", 5.5, -2.0, 0.6], ["cuervo", -5.0, -3.0, 0.6]]

const METAS := {
	Mision.Paso.UMBRIA: "Toma el camino del bosque hasta Cantalba",
	Mision.Paso.ORIANA: "Habla con Oriana, junto a la pajarera",
	Mision.Paso.JAULAS: "Sigue la flauta por la senda vieja",
	Mision.Paso.BANDADA: "Libera a los pájaros sin canto",
	Mision.Paso.RAICES: "Ve al claro de las campanas",
	Mision.Paso.CAMPANAS: "Escucha a las raíces y contesta con las campanas",
	Mision.Paso.SILVAN: "Baja a la hondonada, bajo el Árbol Madre",
	Mision.Paso.FLAUTA: "Toma la flauta y devuelve la canción",
	Mision.Paso.MIRLO: "Vuelve con Oriana",
	Mision.Paso.RETORNO: "Vuelve al cruce y cuéntaselo a tu gremio",
	Mision.Paso.AE_ORIANA: "Pregunta a Oriana por tu hermano",
	Mision.Paso.AE_JAULAS: "Sigue la flauta por la senda vieja",
	Mision.Paso.AE_PELEA: "Libera a los pájaros sin canto",
	Mision.Paso.AE_SALIDA: "Sal de Cantalba por el camino del este",
}

const CARTA := ["Ha llegado un hombre del bosque, de Cantalba, el pueblo de los pájaros. No ha dicho una palabra en toda la noche. Dice que se le ha olvidado cómo suena.",
	"Allí cada familia cuida un pájaro. Una mañana bajaron todos de los árboles y se fueron andando. Los que han vuelto no son pájaros."]
## Lo que añade el maestro, lo que se cuenta al llegar, lo que se habla con Oriana, con Silvan y con la flauta en la mano, y lo que dice el gremio al volver.
const HEROES := {
	"darian": {"carta": ["En tu casa había una guardia que no sabía callarse. Allí hay un bosque que no sabe hablar. Ve tú, que ya sabes escuchar puertas."],
		"llega": ["El camino entra en el bosque y el ruido se queda fuera. No es silencio de paz. Es silencio de sala vacía.", "«Un pueblo entero hablando en voz baja. Conozco eso.»"],
		"oriana": ["¿Vienes del cruce? Habla bajo, por favor. No es que moleste: es que da vergüenza ser lo único que suena."],
		"silvan": ["«Pisas fuerte. La vas a despertar. ¿Sabes lo que hay debajo de este árbol, soldado?»", "«Algo a lo que le cantas para que no se levante. Pero con voces que no son tuyas.»"],
		"flauta": ["Soplas como quien sopla una fragua. Sale una nota horrible. Y en lo alto, un mirlo que desafina le contesta."],
		"cierra": ["Has vuelto silbando. Tú. Me voy a sentar un momento."]},
	"aelis": {"carta": ["Es tu casa. El mirlo que sacaste del arca de Varn ha llegado hasta aquí, y no quiere seguir solo. Dice que te toca volver."],
		"llega": ["El camino entra en el bosque y el ruido se queda fuera. Nadie sale a recibirte. Cuesta reconocer un sitio sin su música.", "«Ya estoy aquí, Ivo. Aguanta un poco más. He aprendido a dar en el blanco.»"],
		"oriana": ["Mírate. Has crecido hacia dentro, que es como crece la gente que se va. Tu hermano no ha vuelto. Pero canta. Algunas noches lo oigo, muy abajo, y no es él quien elige la canción."],
		"silvan": ["«Tu hermano tiene buen oído. Es el único que sostiene la segunda voz. No me lo quites.»", "«No es una voz, es mi hermano. Y tiene ocho años.»"],
		"flauta": ["Ivo te mira la boca y te corrige los dedos. «Así no. Así». Tocáis los dos, y arriba el mirlo de Maruxa entra tarde, como siempre."],
		"cierra": ["Dicen que esta mañana en Cantalba no se oía la campana de tantos que cantaban. Te fuiste de batidora y has vuelto con un bosque entero detrás."]},
	"zuri": {"carta": ["Varn vendió allí lo que no era suyo: un canto. Tú abriste el arca y se lo devolviste. Pero por el hueco que dejó se está colando algo."],
		"llega": ["El camino entra en el bosque y el ruido se queda fuera. Es el sitio perfecto para robar: se oiría caer una pluma.", "«No me gusta. Cuando todo calla es porque alguien está escuchando.»"],
		"oriana": ["Pisas sin ruido. Aquí eso antes daba miedo; ahora es buena educación. Pasa."],
		"silvan": ["«Me faltaba un canto. Uno solo. Lo vendieron en la costa, y desde entonces la nana cojea.»", "«Yo trabajaba para quien lo compró. Lo devolví. Ahora te toca devolver a ti.»"],
		"flauta": ["No sabes tocar, pero sabes imitar. Imitas a un mirlo que desafina. Y el mirlo, ofendido, te enseña cómo es."],
		"cierra": ["Una canción robada, y la devuelves sin que nadie te lo pida. Ya no me quedan dudas sobre ti. Me quedan sobre mi bolsa, pero esa es otra cosa."]},
	"lyra": {"carta": ["Un canto no se ve, pero pesa lo mismo que un color. Si se puede quitar uno, se puede quitar el otro. Ve, y fíjate bien en cómo se hace."],
		"llega": ["El camino entra en el bosque y el ruido se queda fuera. Los verdes siguen aquí, todos. Pero parecen pintados.", "«Le han quitado una cosa al mundo y las demás no saben dónde ponerse. En mi casa empezó igual.»"],
		"oriana": ["¿Eso es un bastón del Velo? Entonces no te asustará lo que voy a contarte. A mí sí."],
		"silvan": ["«Tejedora. Tú sabes que un nudo no se suelta sin que caiga algo. Déjame acabar la nana.»", "«Un nudo hecho con hilo ajeno siempre se suelta. Hay que pedirlo. ¿Se lo has pedido?»"],
		"flauta": ["La melodía es una cenefa: cinco notas que vuelven. La tejes despacio, y alguien, en lo alto, enhebra la sexta."],
		"cierra": ["Has aprendido cómo se le quita algo al mundo y cómo se devuelve. Guárdalo bien. Creo que muy pronto te hará falta en tu casa."]},
}
const ENCARGO := ["Primero callaron. Luego bajaron de las ramas y se fueron andando. ¡Andando! Detrás de una flauta. Hace unas noches se fue también un niño, Ivo, el de la cabaña.",
	"Un pájaro sin su canto no se queda vacío: se llena de otra cosa. Si te atacan, no los odies. Lo que hay debajo sigue siendo un pájaro.",
	"La senda vieja da la vuelta por el bosque. He dejado las jaulas puestas, por si querían volver. Síguelas, y escucha."]
const ENCARGO_AELIS := ["Un pájaro sin su canto se llena de otra cosa, y muerde. Pero lo que hay debajo sigue siendo un pájaro: suéltalo, y volará.",
	"La senda vieja da la vuelta por el bosque. Las jaulas siguen puestas. Ya conoces el camino: es el mismo que hizo él."]

## Quien se une: Aelis; y si ya se la conoce, Lyra.
const ALIADO := {
	"aelis": ["Hay una arquera con la oreja pegada a una raíz. Levanta una mano para que no hables.",
		"«Aelis. De aquí. Ahí abajo está mi hermano, y canta una canción que no es suya. Llevo tres noches buscando por dónde se entra».",
		"«El árbol pregunta, y hay que contestarle con las campanas. Yo nunca tuve oído. Tú llevas una esquirla como la mía: prueba tú, que yo te cubro»."],
	"lyra": ["Hay alguien sentada ante las campanas, con un bastón en las rodillas, dibujando notas en el suelo.",
		"«Lyra, de Claraluz. Allí se van los colores; aquí, los cantos. Vine a ver si era el mismo ladrón. Y no lo es: este pide perdón mientras lo hace».",
		"«El árbol pregunta, y hay que contestarle con las campanas. Llevas una esquirla como la mía; entre dos se oye mejor. ¿Pruebas tú?»"],
}
const ESCUCHA := "Apoyas la mano en la raíz. El árbol canta despacio, y cada nota enciende una campana. Quiere que se la devuelvas igual."
const PREMIO := ["Escucha. No, no digas nada. Escucha… Ese es el de Maruxa. Desafina desde que nació. Qué alegría.",
	"Lo de ahí abajo sigue dormido. Resulta que no hacía falta robar la nana: bastaba con pedirla. Ahora le cantamos todos, por turnos. A Silvan le toca los jueves.",
	"Este no quiere volver a la jaula, ni a la rama. Quiere ir contigo. Cuando ganes, cantará; y su canto quita el cansancio. No le des queso."]

## Lo que dice cada vecino: con el bosque callado y con los pájaros de vuelta.
const CHARLA := {
	"Oriana": [["Tres lunas sin oírlos, y aún pongo agua limpia cada mañana. Manías de vieja."], ["Hoy no he puesto el despertador. Bueno, nunca he tenido. Tenía mirlos."]],
	"Maruxa": [["Sin pájaros no hay quien se despierte. Llevo tres lunas quemando el pan.", "Mi mirlo no es que cantara bien. Pero cantaba."], ["¡Ha vuelto! Y sigue sin afinar. He llorado encima de la masa. Sale más rica, la verdad."]],
	"Breixo": [["Guardo el camino, pero no sé de qué. Lo que se fue, se fue hacia dentro.", "Si te sale una planta con dientes, no te quedes a su lado: cuando se encoge, va a girar. Y los ciempiés, por la espalda."], ["Esta mañana me ha cagado encima un gorrión. Llevo sonriendo todo el día."]],
	"Ivo": [[], ["Abajo no hacía frío. Silvan me daba castañas. Cantaba muy bonito y estaba muy triste.", "He puesto nombre a los mirlos nuevos. Uno se llama como tú, el que más chilla."]],
}

# --- Prólogo de Aelis ---
const PRO_LLEGA := ["En Cantalba cada familia cuida un pájaro, y las estaciones se cuentan por lo que cantan. Hace tres lunas que no se sabe en qué estación viven.",
	"«La cama de Ivo está hecha. Ivo no ha hecho su cama en la vida.»"]
const PRO_ORIANA := ["Lo oí pasar anoche. Descalzo. Iba tarareando cinco notas, siempre las mismas, y no eran suyas.",
	"Tiene el oído de tu madre. Los demás oímos viento; él oye que lo llaman."]
const PRO_SALE := ["Las huellas de Ivo acaban en las raíces del Árbol Madre. Se han cerrado detrás de él. Desde abajo, muy lejos, una voz de niño lleva la segunda voz.",
	"«Yo no oigo la canción, Ivo. Oigo que falta una nota. Voy a buscarla. Y luego voy a por ti.»"]
