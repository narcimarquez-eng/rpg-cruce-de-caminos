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
## La primera habilidad de cada arma, la que despierta la esquirla.
const HABILIDADES := {
	"espada": {"nombre": "Corte Relámpago", "breve": "Relámpago", "recarga": 7.0, "busca": 18.0,
		"clip": "golpe2", "golpes": [0.40], "enlace": 0.75, "fin": 1.05, "dano": 34.0, "tiro": "onda", "fuerte": true,
		"dice": "un tajo que vuela y atraviesa a todos los que encuentra"},
	"hojas": {"nombre": "Paso de Sombra", "breve": "Sombra", "recarga": 6.0, "busca": 13.0,
		"clip": "golpe2", "ritmo": 1.15, "golpes": [0.16, 0.46], "enlace": 0.70, "fin": 1.0, "dano": 17.0, "sombra": true, "fuerte": true,
		"dice": "apareces detrás del enemigo y le das dos puñaladas"},
	"arco": {"nombre": "Flecha Glacial", "breve": "Glacial", "recarga": 8.0, "busca": 30.0,
		"clip": "tiro", "desde": 1.6, "ritmo": 1.5, "golpes": [0.50], "enlace": 0.80, "fin": 1.05, "dano": 30.0, "tiro": "glacial", "fuerte": true,
		"dice": "estalla en hielo y deja lentos a los enemigos"},
	"baston": {"nombre": "Cañón Solar", "breve": "Solar", "recarga": 9.0, "busca": 18.0,
		"clip": "ElementalShot", "desde": 0.2, "ritmo": 1.2, "golpes": [0.45], "enlace": 0.95, "fin": 1.25, "dano": 42.0, "tiro": "solar", "fuerte": true,
		"dice": "un rayo de sol que atraviesa todo lo que tienes delante"},
}

## `camino`: por dónde llega al cruce. `lobos`: dónde le esperan.
const DATOS := {
	"darian": {"nombre": "Darian", "de": "de Altaguarda", "arma": "espada", "gremio": "Yunque", "alto": 0.92, "voz": 1.0, "vida": 110.0,
		"camino": Vector2(56, -18.6), "lobos": Vector2(43, -16.2), "color": Color(0.35, 0.75, 1.0),
		"desc": "Una camisa remendada y la espada de su padre. Su antepasado abrió la grieta; él viene a cerrarla.",
		"estilo": "Espada. Golpes equilibrados y algo más de vida.",
		"armadura": {"modelo": "centinela", "nombre": "Centinela de Hierro"},
		"llega": ["El arco del este da al camino de la aldea. Sobre la cumbre, el cielo sigue abierto.",
			"«Ahí la tienes, Vharek. La herida que dejaste. Vamos a terminar esto.»"],
		"esquirla": ["Entre la hierba arde un trozo de cristal. Está caliente. Y late.",
			"«Es del Sello que rompió mi sangre. No voy a dejarlo aquí tirado.»"]},
	"aelis": {"nombre": "Aelis", "de": "de Cantalba", "arma": "arco", "gremio": "Halcón", "alto": 0.88, "voz": 1.42, "vida": 85.0,
		"camino": Vector2(-11.5, -26), "lobos": Vector2(-5.2, -7.5), "color": Color(0.45, 0.85, 1.0),
		"desc": "Cazadora de un pueblo donde callaron todos los pájaros. Quiere saber qué los asustó.",
		"estilo": "Arco. Dispara de lejos; de cerca es frágil.",
		"armadura": {"modelo": "lobo", "nombre": "Rastreador del Lobo"},
		"llega": ["Aelis ha bajado del bosque dando un rodeo: un orco enorme guarda el camino alto.",
			"«Un bosque no se calla porque sí. Lo de Cantalba ha salido de esa grieta.»"],
		"esquirla": ["Al levantar el cristal, la hierba entera parece sonar.",
			"«Eras tú. No los asustó nada: bajaron a escucharte.»"]},
	"zuri": {"nombre": "Zuri", "de": "de Calallave", "arma": "hojas", "gremio": "Halcón", "alto": 0.88, "voz": 1.32, "vida": 90.0,
		"camino": Vector2(18.2, 54.5), "lobos": Vector2(10.4, 37), "color": Color(0.72, 0.40, 1.0),
		"desc": "Robó para pagar una deuda que no acababa nunca. Ahora sabe qué puerta hay que cerrar.",
		"estilo": "Hojas gemelas. La más rápida; por la espalda hace casi el doble.",
		"armadura": {"modelo": "corsario", "nombre": "Corsario"},
		"llega": ["El camino del sur sube desde la cala. Zuri lo conoce bien: por aquí venía a cobrar.",
			"«Sé por dónde van a entrar. Se lo dije yo. Vamos a llegar antes que ellos.»"],
		"esquirla": ["Es la misma pieza que robó una vez, sin preguntar qué era.",
			"«Con ella pagaron mi final. Pues me la llevo otra vez.»"]},
	"lyra": {"nombre": "Lyra", "de": "de Claraluz", "arma": "baston", "gremio": "Velo", "alto": 0.88, "voz": 1.50, "vida": 90.0,
		"camino": Vector2(-56, 13.8), "lobos": Vector2(-39, 11.8), "color": Color(1.0, 0.72, 0.25),
		"desc": "Teje vidrieras en un pueblo que se queda sin color. Falta el que los une a todos.",
		"estilo": "Bastón. Su magia salta de un enemigo a otro.",
		"armadura": {"modelo": "herbolario", "nombre": "Herbolario"},
		"llega": ["El camino del oeste baja de la vega. Aquí el sol cae al suelo hecho pedazos, y nadie los recoge.",
			"«Así que era esto. El color no se lo bebía el lago: se lo está bebiendo el cielo.»"],
		"esquirla": ["Una esquirla violeta, tibia como una lámpara recién apagada.",
			"«Este es el color que faltaba. Y no está entero: es la cuarta parte de algo.»"]},
}
