class_name Historia
## La historia contada en claro: la introducción y lo que enseña «Mi misión». Solo datos.

const FOTOS := "res://assets/cine/"
const INTRO := [
	{"foto": FOTOS + "1.jpg", "dura": 7.0, "texto": "Hace cien años, los doce Guardianes construyeron un gigante, el Coloso, para que en el reino no se perdiera nada."},
	{"foto": FOTOS + "2.jpg", "dura": 7.0, "texto": "Pero el Coloso no supo parar. Empezó a guardarlo todo: objetos, canciones, recuerdos… y no lo devolvía."},
	{"foto": FOTOS + "3.jpg", "dura": 8.0, "texto": "Uno de los doce, Vharek, abrió una grieta en el cielo para entrar a detenerlo. No lo consiguió, y la grieta se quedó abierta."},
	{"foto": FOTOS + "4.jpg", "dura": 6.5, "texto": "Desde entonces bajan monstruos por ella, y a cada pueblo le falta algo que quería."},
	{"foto": FOTOS + "5.jpg", "dura": 8.0, "texto": "En Calallave, la voz y los recuerdos. En Altaguarda, los vecinos. En Cantalba, las canciones. En Claraluz, los colores."},
	{"foto": FOTOS + "6.jpg", "dura": 7.0, "texto": "El Sello que cerraba la grieta se rompió en trozos: las esquirlas. Cuatro personas van a encontrar una. Tú eres una de ellas."},
	{"foto": FOTOS + "7.jpg", "dura": 8.0, "titulo": "Tu misión: cerrar la grieta", "texto": "Ayuda a los cuatro pueblos, reúne a los cuatro héroes y sube por la grieta a convencer al Coloso."},
]
const GRAN_MISION := "Cerrar la grieta del cielo. Por ella bajan los monstruos, y por ella se fue todo lo que les falta a los pueblos."
const PLAN := "Ayuda a los cuatro pueblos, reúne a los otros tres héroes, repara los tres Sellos y sube por la grieta a convencer al Coloso de que lo devuelva todo."
## Un capítulo por fila: dónde, qué hay que hacer allí y cómo queda cuando se ha hecho.
const CAPITULOS := [
	["El cruce de caminos", "Vence a Drogath, el orco que cierra el camino, y gánate un sitio en tu gremio con tres trabajos.", "Venciste a Drogath, entraste en el gremio y aprendiste a usar tu esquirla del Sello."],
	["Calallave", "Varn, un prestamista, le quita a la gente la voz, la risa y los recuerdos. Consigue tres llaves y abre su caja.", "Abriste la caja de Varn, y cada vecino recuperó lo suyo."],
	["Altaguarda", "Los guardias llevan cien años en su puesto y no dejan salir a nadie. Hay que relevarlos.", "Relevaste a la guardia, y el pueblo volvió a abrir sus puertas."],
	["Cantalba", "Una flauta se ha llevado la voz de los pájaros y a un niño, Ivo. Junta las tres partes de la canción que abre el Árbol Madre.", "Encontraste la flauta, y volvieron las canciones."],
	["Claraluz", "Algo se bebe los colores desde el fondo del lago. Hay que rehacer el rosetón de la ermita.", "Rehiciste el rosetón, y volvieron los colores."],
	["El Valle Quieto", "Repara los tres Sellos con los otros tres héroes. Allí el tiempo se ha parado.", "Reparaste los tres Sellos, y el valle despertó."],
	["La Escalera", "Entra en la grieta y busca a Vharek, el Guardián que la abrió.", "Encontraste a Vharek, y por fin descansó. Te dejó su broche para llegar a la cumbre."],
	["La Cumbre", "Pide una promesa a cada pueblo, sube a la cumbre y convence al Coloso.", "El Coloso soltó todo lo que guardaba, y la grieta dejó de ser una herida."],
]
## Por qué se mete en esto cada héroe.
const YO := {
	"zuri": "Eres Zuri, de Calallave. Varn le quitó la voz a tu madre por una deuda, y tú dibujaste los mapas que usan los orcos. Vas a arreglar las dos cosas.",
	"darian": "Eres Darian Vharek, de Altaguarda. Tu antepasado abrió la grieta, y tu familia lleva cien años pidiendo perdón. Tú quieres cerrarla.",
	"aelis": "Eres Aelis, de Cantalba. Una flauta se llevó a tu hermano Ivo y la voz de los pájaros. Vas a traerlos de vuelta.",
	"lyra": "Eres Lyra, de Claraluz. Los colores de tu pueblo se apagan uno a uno. Vas a encontrar quién se los lleva.",
}
## Por qué hay que hacer lo que toca, en el cruce.
const PORQUES := {
	Mision.Paso.LLEGADA: "Unos lobos cortan el camino. Vienen huyendo de la grieta.",
	Mision.Paso.ESQUIRLA: "Los lobos guardaban algo que brilla. Podría ser un trozo del Sello.",
	Mision.Paso.INICIO: "El herrero conoce a todo el mundo en el cruce y sabe quién necesita ayuda.",
	Mision.Paso.REBANO: "Casilda sabe cómo tumbar a Drogath. Los lobos le han espantado las ovejas, y sin ellas no piensa en otra cosa.",
	Mision.Paso.CAZA: "Drogath, el jefe de los orcos, cierra el camino del bosque. Si no cae, atacará la aldea.",
	Mision.Paso.VUELVE: "El herrero prometió una armadura a quien venciera a Drogath.",
	Mision.Paso.HECHA: "El gremio entrenó a los doce Guardianes. Allí te enseñarán a usar tu esquirla.",
	Mision.Paso.TRABAJO_1: "Fabián trae la comida del pueblo. Es tu primer trabajo del gremio, y con cada uno aprendes a usar mejor tu esquirla.",
	Mision.Paso.TOTEMS: "Los tótems protegen al chamán que llama a los monstruos. Hay que arrancarlos para llegar hasta él.",
	Mision.Paso.GUARDIA: "Aldric murió hace cien años y sigue de guardia. Solo se irá si alguien le demuestra que el camino queda en buenas manos.",
	Mision.Paso.TRABAJO_2: "Un chamán llama a los monstruos que bajan de la grieta. Mientras siga, vendrán más.",
	Mision.Paso.TRABAJO_3: "Aldric peleó junto a los Guardianes y murió, pero no lo sabe. Vencerlo es dejarlo descansar, y es tu examen.",
	Mision.Paso.MAESTRIA: "Tu gremio recibe cartas de los pueblos que necesitan ayuda. Cada carta abre un capítulo.",
	Mision.Paso.RONDA: "Mientras llega la próxima aventura, el gremio paga por mantener seguros los caminos.",
}

static func porque(paso: int, del_capitulo: String, capitulo: int) -> String:
	if del_capitulo:
		return del_capitulo
	if paso in PORQUES:
		return PORQUES[paso]
	if paso in [Mision.Paso.VUELTA_1, Mision.Paso.VUELTA_2, Mision.Paso.VUELTA_3]:
		return "Cuenta en el gremio que has terminado el trabajo. Así subes de rango."
	return CAPITULOS[clampi(capitulo, 1, CAPITULOS.size()) - 1][1]
