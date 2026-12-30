class_name Cruce
## Lo que se dice en el cruce: el rebaño de Casilda, la carreta de Fabián, los tótems y la guardia de Aldric. Solo datos.

const LLEGADA := [
	{"de": [Vector3(9, 13, 21), Vector3(-2, 2, -6)], "a": [Vector3(7, 10, 15), Vector3(-2, 3, -8)], "titulo": "Capítulo I: El cruce de caminos", "texto": "El cruce de caminos. De aquí salen las sendas de los cuatro pueblos, y encima de él se abrió la grieta."},
	{"de": [Vector3(20, 9, -14), Vector3(33, 1, -38)], "a": [Vector3(23, 8, -18), Vector3(33, 2, -40)], "texto": "En la aldea están el herrero y los gremios que entrenaron a los doce Guardianes. Tu viaje empieza por ellos.", "dura": 5.5}]
const CAMPAMENTO := [
	{"de": [Vector3(-24, 9, -56), Vector3(-35, 1, -76)], "a": [Vector3(-27, 7, -60), Vector3(-36, 1, -78)], "texto": "Al fondo del bosque acampa Drogath. Cierra el camino, y espera el momento de bajar a la aldea.", "dura": 5.0},
	{"de": [Vector3(-23, 5, -57), Vector3(-36, 1, -63)], "a": [Vector3(-25, 4.4, -58.4), Vector3(-36, 1, -63)], "texto": "Encima del camino siguen los troncos de Casilda. Se sueltan tirando de la cuerda.", "dura": 5.0}]
const RELEVO := [
	{"de": [Vector3(-12, 5, -32), Vector3(-23, 1.5, -39)], "a": [Vector3(-15, 4, -34), Vector3(-23, 1.5, -39)], "texto": "Una garita vieja, en mitad del bosque. Alguien sigue de guardia, cien años después.", "dura": 5.0}]

const CHARLA := {
	"Casilda": [["Drogath sigue ahí arriba. Que te vea, corre hacia la cuerda y tira cuando pise el camino, delante de los troncos."],
		["Míralas, las cinco. Desde que no bajan lobos hasta Pepa duerme de noche.", "Si alguna vez tienes prisa, no empujes. Ponte detrás y anda despacio. Vale para las ovejas y para casi todo."]],
	"Fabián": [["Aquí me quedo, con Marqués. Cuando tengas que ir lejos, dímelo y te acerco."],
		["Marqués y yo estamos listos. En cuanto sepas adónde vas, te acercamos."]],
}
# --- El rebaño ---
const PIDE_OVEJAS := ["¿Drogath? Claro que sé cómo tumbarlo. Pero ahora no puedo ni pensar: los lobos me han espantado las ovejas.",
	"Son cinco, y están por el prado. Tráemelas al redil y te lo cuento.",
	"No corras hacia ellas, que se van para cualquier lado. Ponte detrás, y ellas andarán hacia delante."]
const FALTAN := ["Aún faltan ovejas. Ponte detrás de una, con el redil delante de ella, y acércate poco a poco."]
const LOBOS := "¡Vuelven los lobos!"
const CUENTA_TRONCOS := ["¡Las cinco! Hasta Pepa, la negra, que es la más cabezota. Gracias.",
	"Escucha. Antes yo era leñadora. Encima del camino del bosque dejé una pila de troncos, atada con una cuerda.",
	"Drogath ha acampado justo al lado, y no lo sabe. Haz que te siga. Cuando pase por delante de la pila, tira de la cuerda.",
	"Los troncos ruedan y se lo llevan por delante. No se morirá, pero se quedará sentado un buen rato."]
const ACIERTO := "¡Los troncos le han dado de lleno!"
const FALLO := "¡Por poco! Casilda volverá a atarlos"
const LISTA := "Los troncos vuelven a estar atados"
const MAPA := {
	"zuri": ["Es tu mapa. Encima, con letra torcida, alguien ha escrito «aldea», «taberna» y «cena».", "«Menos mal que no sabe leer las cuestas. Le habría salido bien.»"],
	"": ["Un mapa de la aldea, muy bien dibujado. Encima, con letra torcida, alguien ha escrito «taberna» y «cena».", "En una esquina hay una Z pequeña, tachada con rabia."],
}
# --- La carreta ---
const BLAS_PIDE := ["¿Te manda el gremio? ¡Por fin! Soy Fabián. Traigo harina, sal y un barril que no se puede agitar.",
	"Me torcí un pie, así que iré arriba. Tú ve andando al lado y que no se acerque nadie.",
	"Y otra cosa. Este es Marqués. Si se para a comer, dale una palmada. A mí no me hace caso."]
const PACE := ["Marqués se ha parado a comer: dale una palmada", "Marqués ha visto unas flores: dale otra palmada"]
const ARRE := ["Marqués te mira, mastica y echa a andar. Como si se le hubiera ocurrido a él.", "Marqués suspira. Nunca habías visto suspirar a un burro."]
const EMBOSCADA := ["¡Un saqueador! ¡Protege la carreta!", "¡Dos más! ¡Delante!"]
const LEJOS := "La carreta te espera"
const BLAS_LLEGA := ["¡Entera! Ni un saco menos. Y el barril, sin agitar. Bueno, casi.",
	"Te debo una. Me quedo aquí con Marqués: cuando tengas que ir a otro pueblo, dímelo y te acerco."]
const BLAS_LLEVA := "¿Vas a %s? Sube. Marqués se sabe el camino, y tú así descansas."
# --- Los tótems ---
const TOTEM := "Tótem arrancado: %d de 3"
const SIN_TOTEMS := "Los tambores se han callado. El chamán sale a buscarte"
# --- La guardia ---
const ALDRIC := ["«¡Alto! ¿Quién viene? … Ah. Llegas tarde. Cien años tarde, o me falla la cuenta.»",
	"«Yo soy Aldric. Vigilo este camino para que no pase nadie de noche hacia la aldea. Los lobos lo intentan siempre.»",
	"«Si vienes a relevarme, demuéstralo. Ponte en el camino. Si pasan tres, no me voy.»"]
const OTRA_VEZ := ["«Han pasado tres. No pasa nada: a mí, la primera noche, me pasaron once.»", "«Quédate en mitad del camino, que se vean bien los dos lados. ¿Otra vez?»"]
const PASA := "¡Ha pasado uno! Van %d de 3"
const QUEDAN := "Quedan %d lobos"
const BUENA_GUARDIA := ["«Bien hecho. No oía el camino tan callado desde que… No me acuerdo desde cuándo.»",
	"«Solo queda una cosa. El relevo se gana en combate: así lo hacíamos los de antes.»",
	"«Cuando veas encenderse el suelo a mi alrededor, sal del círculo. Te aviso porque me caes bien.»"]
const CORTADO := ["Camino cortado. La fortaleza vieja se cae a trozos.", "Debajo, con otra letra: «No hay nada arriba. Ya he mirado yo. Fabián.»"]
