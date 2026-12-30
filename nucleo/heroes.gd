class_name Heroes
## Los cuatro héroes de Crónicas del Umbral Roto: de dónde vienen, cómo pelean y qué ganan. Solo datos.

const ORDEN := ["darian", "aelis", "zuri", "lyra"]
const RUTA := "res://assets/modelos/heroes/%s.glb"

## Golpes. `golpes`: segundos desde que empieza hasta cada impacto; `enlace`: desde cuándo se puede encadenar.
## `desde` y `ritmo` recortan la animación. Con `tiro`, en vez de cortar lanza un proyectil.
const ARMAS := {
	"espada": {"alcance": 2.5, "busca": 3.6, "golpes": [
		{"clip": "golpe1", "golpes": [0.24], "enlace": 0.48, "fin": 0.95, "dano": 14.0},
		{"clip": "golpe2", "golpes": [0.40], "enlace": 0.72, "fin": 1.05, "dano": 24.0, "fuerte": true}]},
	"hojas": {"alcance": 2.2, "busca": 4.2, "espalda": 1.8, "golpes": [
		{"clip": "golpe1", "ritmo": 1.15, "golpes": [0.19], "enlace": 0.34, "fin": 0.75, "dano": 10.0},
		{"clip": "golpe2", "ritmo": 1.15, "golpes": [0.16, 0.46, 0.77], "enlace": 0.92, "fin": 1.25, "dano": 8.0}]},
	"arco": {"alcance": 24.0, "busca": 24.0, "golpes": [
		{"clip": "tiro", "desde": 1.75, "ritmo": 1.6, "golpes": [0.37], "enlace": 0.62, "fin": 0.95, "dano": 13.0, "tiro": "flecha"}]},
	"baston": {"alcance": 18.0, "busca": 18.0, "golpes": [
		{"clip": "golpe1", "golpes": [0.30], "enlace": 0.58, "fin": 0.95, "dano": 11.0, "tiro": "arcana"},
		{"clip": "golpe2", "golpes": [0.42], "enlace": 0.80, "fin": 1.10, "dano": 17.0, "tiro": "arcana", "fuerte": true}]},
}
## Tres por arma: la primera la despierta la esquirla; las otras llegan al ascender en el oficio (Oficio.HABILIDADES).
## `esquiva`: mientras golpea no le dan. `quema`: segundos que arde el enemigo. `zona`: magia que cae en un sitio (ver Arte).
const HABILIDADES := {
	"espada": [
		{"nombre": "Corte Relámpago", "breve": "Relámpago", "recarga": 7.0, "busca": 18.0,
			"clip": "h1", "desde": 0.35, "ritmo": 1.25, "golpes": [0.36], "enlace": 0.60, "fin": 0.90, "dano": 34.0, "tiro": "onda", "fuerte": true,
			"dice": "un tajo que vuela y atraviesa a todos los que encuentra"},
		{"nombre": "Asalto Relámpago", "breve": "Asalto", "recarga": 10.0, "busca": 12.0, "color": Color(0.13, 0.83, 0.93),
			"clip": "h2", "ritmo": 1.15, "golpes": [0.13, 0.41, 0.71], "enlace": 0.90, "fin": 1.15, "dano": 18.0, "embiste": 17.0, "esquiva": true, "alcance": 3.0, "arco": 0.2, "fuerte": true,
			"dice": "tres golpes a la carrera; mientras dura no te pueden dar"},
		{"nombre": "Espada Celestial", "breve": "Celestial", "recarga": 24.0, "busca": 14.0, "color": Color(0.99, 0.88, 0.28),
			"clip": "h3", "desde": 0.1, "ritmo": 1.25, "golpes": [0.92], "enlace": 1.15, "fin": 1.35, "dano": 86.0, "zona": "columna", "radio": 4.6, "delante": 3.4, "fuerte": true,
			"dice": "una espada de luz cae sobre el enemigo y quienes le rodean"}],
	"hojas": [
		{"nombre": "Paso de Sombra", "breve": "Sombra", "recarga": 6.0, "busca": 13.0,
			"clip": "h1", "desde": 0.2, "ritmo": 1.2, "golpes": [0.20, 0.50], "enlace": 0.68, "fin": 0.95, "dano": 17.0, "sombra": true, "esquiva": true, "fuerte": true,
			"dice": "apareces detrás del enemigo y le das dos puñaladas"},
		{"nombre": "Zigzag Relámpago", "breve": "Zigzag", "recarga": 11.0, "busca": 11.0, "color": Color(0.91, 0.47, 0.98),
			"clip": "h2", "ritmo": 1.05, "golpes": [0.15, 0.45, 0.78, 1.07], "enlace": 1.18, "fin": 1.40, "dano": 24.0, "zigzag": true, "esquiva": true, "alcance": 2.8, "arco": -1.0, "fuerte": true,
			"dice": "cuatro cortes saltando de un enemigo a otro"},
		{"nombre": "Ráfaga Sombría", "breve": "Ráfaga", "recarga": 23.0, "busca": 9.0, "color": Color(0.29, 0.87, 0.50),
			"clip": "h3", "ritmo": 1.4, "golpes": [0.09, 0.30, 0.54, 0.75, 0.93, 1.46], "enlace": 1.55, "fin": 1.75, "dano": 20.0, "embiste": 9.0, "esquiva": true, "alcance": 3.6, "arco": -1.0, "fuerte": true,
			"dice": "seis cortes a tu alrededor; mientras dura no te pueden dar"}],
	"arco": [
		{"nombre": "Flecha Glacial", "breve": "Glacial", "recarga": 8.0, "busca": 30.0,
			"clip": "h1", "desde": 1.35, "ritmo": 2.0, "golpes": [0.48], "enlace": 0.75, "fin": 0.95, "dano": 30.0, "tiro": "glacial", "fuerte": true,
			"dice": "estalla en hielo y deja lentos a los enemigos"},
		{"nombre": "Descarga de Meteoros", "breve": "Descarga", "recarga": 11.0, "busca": 26.0, "color": Color(0.98, 0.45, 0.09),
			"clip": "h2", "desde": 1.3, "ritmo": 2.0, "golpes": [0.45], "enlace": 0.72, "fin": 0.95, "dano": 15.0, "tiro": "fuego", "abanico": 5, "quema": 3.0, "fuerte": true,
			"dice": "cinco flechas de fuego en abanico; de cerca le dan todas al mismo"},
		{"nombre": "Lluvia Prisma", "breve": "Prisma", "recarga": 25.0, "busca": 30.0, "color": Color(0.96, 0.45, 0.71),
			"clip": "h3", "desde": 1.1, "ritmo": 1.9, "golpes": [0.58], "enlace": 0.90, "fin": 1.10, "dano": 18.0, "zona": "lluvia", "radio": 4.6, "delante": 9.0, "impactos": 12, "durante": 2.2, "alcanza": 2.1,
			"colores": [Color(0.96, 0.45, 0.71), Color(0.22, 0.74, 0.97), Color(0.99, 0.88, 0.28)],
			"dice": "una lluvia de flechas de colores sobre toda una zona"}],
	"baston": [
		{"nombre": "Cañón Solar", "breve": "Solar", "recarga": 9.0, "busca": 18.0,
			"clip": "h1", "desde": 0.4, "ritmo": 1.3, "golpes": [0.35], "enlace": 0.85, "fin": 1.15, "dano": 42.0, "tiro": "solar", "fuerte": true,
			"dice": "un rayo de sol que atraviesa todo lo que tienes delante"},
		{"nombre": "Lluvia de Meteoros", "breve": "Meteoros", "recarga": 13.0, "busca": 26.0, "color": Color(0.98, 0.45, 0.09),
			"clip": "h2", "desde": 0.4, "ritmo": 1.4, "golpes": [0.29], "enlace": 0.62, "fin": 0.85, "dano": 27.0, "zona": "lluvia", "radio": 3.2, "delante": 9.0, "impactos": 5, "durante": 1.4, "alcanza": 2.6, "quema": 3.0, "fuerte": true,
			"colores": [Color(0.98, 0.45, 0.09), Color(0.75, 0.52, 0.99), Color(0.99, 0.88, 0.28)],
			"dice": "cinco meteoros caen sobre el enemigo y los suyos, y queman"},
		{"nombre": "Supernova Astral", "breve": "Supernova", "recarga": 24.0, "busca": 7.0, "color": Color(0.75, 0.52, 0.99),
			"clip": "h3", "desde": 0.35, "ritmo": 1.3, "golpes": [0.67], "enlace": 0.95, "fin": 1.10, "dano": 84.0, "zona": "nova", "radio": 7.0, "esquiva": true, "fuerte": true,
			"dice": "estallas en luz y dañas a todos los que te rodean"}],
}

## Lo que da cada grado de armadura: vida, daño que hace y daño que recibe.
const GRADOS := {"": [0.0, 1.0, 1.0], "D": [15.0, 1.3, 0.85], "C": [32.0, 1.5, 0.76], "B": [54.0, 1.74, 0.68], "A": [82.0, 2.05, 0.60], "SR": [120.0, 2.45, 0.52]}
const CLAVES := {"D": "armadura", "C": "armadura_c", "B": "armadura_b", "A": "armadura_a", "SR": "armadura_sr"}

## `camino`: por dónde llega al cruce. `lobos`: dónde le esperan.
const DATOS := {
	"darian": {"nombre": "Darian", "espera": "«El herrero me ha dejado ayudar. Dice que no toque nada. ¿Nos vamos?»", "de": "de Altaguarda", "arma": "espada", "gremio": "Yunque", "alto": 0.92, "voz": 1.0, "vida": 110.0,
		"camino": Vector2(56, -18.6), "lobos": Vector2(43, -16.2), "color": Color(0.35, 0.75, 1.0),
		"desc": "Una camisa remendada y la espada de su padre. Su antepasado abrió la grieta; él viene a cerrarla.",
		"estilo": "Espada. Golpes equilibrados y algo más de vida.",
		"armadura": {"modelo": "centinela", "nombre": "Centinela de Hierro"},
		"armadura_c": {"modelo": "legionario", "nombre": "Legionario de Bronce"},
		"armadura_b": {"modelo": "leon", "nombre": "Guardia del León"},
		"armadura_a": {"modelo": "fenix", "nombre": "Señorío del Fénix"},
		"armadura_sr": {"modelo": "dragon", "nombre": "Placas de Dragón"},
		"llega": ["El camino del este deja atrás el monte. Sobre la cumbre, el cielo sigue abierto.",
			"«Ahí la tienes, Vharek. La herida que dejaste. Vamos a terminar esto.»"],
		"esquirla": ["Entre la hierba arde un trozo de cristal. Está caliente. Y late.",
			"«Es del Sello que rompió mi sangre. No voy a dejarlo aquí tirado.»"]},
	"aelis": {"nombre": "Aelis", "espera": "«He contado diecinueve pájaros en el roble. Mañana serán veinte. ¿Voy contigo?»", "de": "de Cantalba", "arma": "arco", "gremio": "Halcón", "alto": 0.88, "voz": 1.42, "vida": 85.0,
		"camino": Vector2(-11.5, -26), "lobos": Vector2(-5.2, -7.5), "color": Color(0.45, 0.85, 1.0),
		"desc": "Cazadora de un pueblo donde callaron todos los pájaros. Quiere saber qué los asustó.",
		"estilo": "Arco. Dispara de lejos; de cerca es frágil.",
		"armadura": {"modelo": "lobo", "nombre": "Rastreador del Lobo"},
		"armadura_c": {"modelo": "vibora", "nombre": "Víbora"},
		"armadura_b": {"modelo": "halcon", "nombre": "Halcón Real"},
		"armadura_a": {"modelo": "alba", "nombre": "Alba Dorada"},
		"armadura_sr": {"modelo": "estelar", "nombre": "Arco Estelar"},
		"llega": ["Aelis ha bajado del bosque dando un rodeo: un orco enorme guarda el camino alto.",
			"«Un bosque no se calla porque sí. Lo de Cantalba ha salido de esa grieta.»"],
		"esquirla": ["Al levantar el cristal, la hierba entera parece sonar.",
			"«Eras tú. No los asustó nada: bajaron a escucharte.»"]},
	"zuri": {"nombre": "Zuri", "espera": "«No he robado nada. Casi nada. ¿Hay plan, o improvisamos como siempre?»", "de": "de Calallave", "arma": "hojas", "gremio": "Halcón", "alto": 0.88, "voz": 1.32, "vida": 90.0,
		"camino": Vector2(18.2, 54.5), "lobos": Vector2(10.4, 37), "color": Color(0.72, 0.40, 1.0),
		"desc": "Robó para pagar una deuda que no acababa nunca. Ahora sabe qué puerta hay que cerrar.",
		"estilo": "Hojas gemelas. La más rápida; por la espalda hace casi el doble.",
		"armadura": {"modelo": "corsario", "nombre": "Corsario"},
		"armadura_c": {"modelo": "escorpion", "nombre": "Escorpión"},
		"armadura_b": {"modelo": "kitsune", "nombre": "Kitsune"},
		"armadura_a": {"modelo": "jade", "nombre": "Tigre de Jade"},
		"armadura_sr": {"modelo": "carmesi", "nombre": "Sombra Carmesí"},
		"llega": ["El camino sube desde Calallave hasta el cruce. Más allá del prado está la aldea que los orcos quieren atacar.",
			"«Drogath tiene mi mapa, así que sé por dónde va a entrar. Tengo que avisar a la gente. … ¿Eso son lobos?»"],
		"esquirla": ["Es una piedra violeta que brilla. Un trozo del Sello, el que cerraba la grieta del cielo.",
			"«Se ha encendido al tocarla. He robado muchas cosas, pero esta me ha elegido ella a mí.»"]},
	"lyra": {"nombre": "Lyra", "espera": "«Le he arreglado los cristales a la taberna. Ahora la sopa se ve azul. ¿Nos vamos?»", "de": "de Claraluz", "arma": "baston", "gremio": "Velo", "alto": 0.88, "voz": 1.50, "vida": 90.0,
		"camino": Vector2(-56, 13.8), "lobos": Vector2(-39, 11.8), "color": Color(1.0, 0.72, 0.25),
		"desc": "Teje vidrieras en un pueblo que se queda sin color. Falta el que los une a todos.",
		"estilo": "Bastón. Su magia salta de un enemigo a otro.",
		"armadura": {"modelo": "herbolario", "nombre": "Herbolario"},
		"armadura_c": {"modelo": "escriba", "nombre": "Escriba Rúnico"},
		"armadura_b": {"modelo": "cerezo", "nombre": "Flor de Cerezo"},
		"armadura_a": {"modelo": "escarcha", "nombre": "Corona de Escarcha"},
		"armadura_sr": {"modelo": "serafin", "nombre": "Serafín"},
		"llega": ["El camino del oeste baja de la vega. Aquí el sol cae al suelo hecho pedazos, y nadie los recoge.",
			"«Así que no es solo el lago. Al color también se lo está bebiendo el cielo.»"],
		"esquirla": ["Una esquirla violeta, tibia como una lámpara recién apagada.",
			"«Este es el color que faltaba. Y no está entero: es la cuarta parte de algo.»"]},
}
