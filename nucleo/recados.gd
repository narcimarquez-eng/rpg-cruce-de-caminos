class_name Recados
## Encargos que empiezan en un pueblo y acaban en otro. Solo datos.

## `pasos`: con quién se habla, qué dice y, para el que lo lleva, qué toca después. «Gremio» es el maestro del héroe.
## `desde`: 0 en cuanto se abre el camino del sur; 1 con las prendas devueltas. `premio`: "punto" para una dote, además de la experiencia.
const TODOS := {
	"sal": {"nombre": "Sal para la sopa", "desde": 0, "exp": 60, "premio": "punto", "pasos": [
		["Tabernero", ["¿Bajas a Calallave? Ginés, el pescador, me debe un saco de sal desde el verano.", "Dile que sin sal no hay sopa, y sin sopa no hay taberna."], "Pide la sal a Ginés, en Calallave"],
		["Ginés", ["¿La sal del tabernero? Se la iba a llevar, pero el camino daba miedo. Toma. Y dile que la próxima se la llevo yo."], "Lleva la sal al tabernero del cruce"],
		["Tabernero", ["¡Sal! Hoy la sopa sabrá a algo. Siéntate, que esta la he hecho pensando en quien la trae."], ""]]},
	"bisagra": {"nombre": "Una bisagra que no chirría", "desde": 0, "exp": 60, "premio": "", "pasos": [
		["Herrero", ["Si vas a la costa, enséñale esto a Marina, la cerrajera. Es una bisagra. Chirría, y no sé por qué.", "Ella hizo la cerradura de la fortaleza. No hay quien sepa más."], "Enseña la bisagra a Marina, en Calallave"],
		["Marina", ["Marina la abre, la cierra, la huele. Le da un golpecito con el nudillo y deja de chirriar.", "Te la devuelve envuelta en un papel: «Era orgullo. Dile que apriete menos»."], "Devuelve la bisagra al herrero del cruce"],
		["Herrero", ["«Que apriete menos»… Treinta años de oficio para esto. Tiene razón. Siempre tiene razón."], ""]]},
	"lente": {"nombre": "El cristal del faro", "desde": 1, "exp": 110, "premio": "punto", "pasos": [
		["Telmo", ["La luz ha vuelto, pero el cristal está rajado. Lo tallaron en un gremio del cruce, hace cien años.", "Pregunta en el tuyo. Si alguien sabe arreglarlo, estará allí."], "Pregunta en tu gremio por el cristal del faro"],
		["Gremio", ["¿El cristal del faro de Calallave? Lo tallaron los Doce, para encontrar el camino a casa.", "Hay uno igual guardado desde entonces. Llévatelo. Para eso estaba."], "Lleva el cristal a Telmo, en Calallave"],
		["Telmo", ["Encaja. Claro que encaja. Desde esta noche se verá la costa hasta desde vuestra cumbre.", "Y si te pierdes, mira hacia el sur. Para eso está."], ""]]},
	"pan": {"nombre": "Masa madre", "desde": 1, "exp": 90, "premio": "", "pasos": [
		["Rocío", ["He hecho pan riéndome y ha salido el doble de alto. ¡Tienes que llevarle masa al tabernero del cruce!", "Corre, que está viva y crece. ¡Ja! ¡Crece!"], "Lleva la masa madre al tabernero del cruce"],
		["Tabernero", ["¿Esto se mueve? … Se mueve. Dile a Rocío que le guardo la mejor mesa. Y que la llene de pan."], "Cuéntaselo a Rocío, en Calallave"],
		["Rocío", ["¿La mejor mesa? ¡Pero si es la única que no cojea! ¡Ja, ja! Iré. Hace un año que no salgo de aquí."], ""]]},
}
