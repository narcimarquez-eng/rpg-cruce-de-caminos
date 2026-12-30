# Hoja de ruta: Crónicas en el cruce de caminos

Adaptación a Godot de *Crónicas del Umbral Roto* (`Mundos-2.0/apps/cronicas`), con el valle del cruce como centro.
La idea: un cruce tiene cuatro caminos y la historia, cuatro héroes. Cada uno llega por el suyo.

| Hito | Contenido | Estado |
|---|---|---|
| 1–6 | Valle, aldea, bosque, combate, encargo, sonido y menús | Hecho |
| 7 | Cuatro héroes con su arma, llegada, lobos, esquirla con la primera habilidad, armadura de grado D y partida guardada | Hecho |
| 8 | El oficio: gremio, experiencia, niveles, dotes, cuatro ascensos y las tres habilidades de cada héroe. Saqueadores, chamán y Aldric | Hecho |
| 9 | Calallave, la costa: viaje entre mapas, prólogo de Zuri, capítulo II para los cuatro con Varn el Fiador, un aliado que pelea contigo, armaduras de grado C y recados entre los dos pueblos | Hecho |
| 10a | Altaguarda, la montaña: prólogo de Darian, capítulo III para los cuatro con Malrec, guardias con escudo, tercer héroe y cambio de compañía, primera reliquia y recados entre tres pueblos | Hecho |
| 10b | Cantalba, el bosque del Árbol Madre: prólogo de Aelis, capítulo IV para los cuatro con Silvan, la melodía de las campanas, cuarto héroe, reliquia del mirlo y recados entre cuatro pueblos | Hecho |
| 10c | Claraluz, el lago de las vidrieras: prólogo de Lyra, capítulo V para los cuatro con Nerthul, colores que se apagan y vuelven, la luz de los seis espejos, reliquia del prisma y recados entre cinco pueblos. Los cuatro héroes empiezan ya en su pueblo | Hecho |
| 11 | El Valle Quieto, donde se paró el tiempo: capítulo VI para los cuatro, tres Sellos con sus Guardianes (Ondar, Fresno y Valdemar), un héroe más en cada uno hasta ir los cuatro juntos, armaduras de grado B y recados entre seis mapas. Pradera nueva con caminos de dos rodadas | Hecho |
| 12 | La Escalera, dentro de la grieta: capítulo VII para los cuatro héroes juntos, la sala de los Doce y cuatro salas (la deuda, el canto, el color y las horas) con reglas propias, Nocturna, Vharek en la cima, armaduras de grado A y recados que vuelven a los pueblos. | Hecho |
| 13 | Lo que guarda el Coloso: capítulo VIII y final para los cuatro. Una promesa en cada pueblo, la armadura de grado SR que forja el herrero con lo que dan entre todos, La Cumbre con su balanza y su puente, el Guardián Colosal (se arrodilla, encierra a los compañeros, sus ondas se saltan), el quinto ascenso a Guardián, un final propio para cada héroe y tres recados para después | Hecho |
| 14 | Historia más clara: introducción de un minuto, escenas cortas, «Mi misión» y textos sencillos. Calallave pasa a 256 × 256 m, con prólogo de Zuri y capítulo II nuevos: sigilo en el pecio, huellas en las salinas, la cerradura de Nerea y la hoguera del faro | Hecho (los otros mapas y héroes, pendientes) |
| 15 | Altaguarda pasa a 256 × 256 m, con prólogo de Darian y capítulo III nuevos: la espada entre las tumbas, la barrera, los vecinos dormidos, la llama de las almenaras y los guardias de piedra. Los árboles, rehechos a partir de los GLB originales | Hecho |
| 16 | Cantalba pasa a 256 × 256 m, con prólogo de Aelis y capítulo IV nuevos: los mirlos colgados, los polluelos en fila, la espesura que se cruza en silencio y el juego de la urraca | Hecho |
| 17 | Claraluz pasa a 256 × 256 m, con prólogo de Lyra y capítulo V nuevos: soplar vidrio, atrapar luces, mezclar tintes, cruzar el lago en barca y saltar por los nenúfares gigantes | Hecho |
| 18 | El Valle Quieto pasa a 256 × 256 m, con aldea y barranco: devolver a los vecinos parados lo suyo, poner entero el puente moviendo su tiempo y encender los faroles sin perder de vista a las sombras | Hecho |
| 19 | La Escalera pasa a 256 × 256 m, el doble de subida: cruzar pisando solo donde pisó Vharek, girar los cruces de piedra y saltar hasta la cima donde casi no se pesa; tres recuerdos de Vharek que ablandan su pelea | Hecho |
| 20 | La Cumbre pasa a 256 × 256 m: la calzada donde sopla el Coloso, las ventanas por las que se devuelve cada cosa a su pueblo y la costura de la grieta con un solo hilo; en dos pueblos hay que coger lo que se va volando en vez de pelear | Hecho |
| 21 | El cruce pasa a 256 × 256 m, con granja, molino y campamento: recoger el rebaño de Casilda, soltar los troncos sobre Drogath, acompañar la carreta de Fabián, arrancar los tótems de llamas del chamán y hacer la guardia de Aldric; Fabián lleva después en su carreta a donde siga la historia | Hecho |

## El oficio
Los Doce Guardianes empezaron de aprendices en los gremios, y el héroe sigue sus pasos.
- Cada enemigo y cada trabajo dan experiencia; cada nivel y cada ascenso, un punto para Fuerza, Vigor, Temple o Ingenio (10 como mucho en cada una).
- Cada rango tiene un nivel máximo: para seguir creciendo hay que ascender con un trabajo del gremio.
- La segunda habilidad llega con el segundo rango; la tercera, al ser maestro. Después hay trabajos que se repiten.

## Cómo se enlaza todo
- Cada pueblo es el origen de un héroe y un capítulo para los otros tres: el mismo mapa, contado desde fuera o desde dentro.
- Varn guarda una prenda de cada héroe. Al recuperarla se abre la pista del pueblo siguiente.
- Los recados empiezan en un pueblo y acaban en otro; los trabajos del gremio también llevan a los dos.
- Quien se une a ti te acompaña en todos los mapas. Los demás que ya conoces esperan en el cruce, y hablando con ellos se cambia. En el Valle Quieto, durante su capítulo, van todos.
- La trama de cada pueblo es propia: parte de *Crónicas del Umbral Roto*, pero no la copia.

## Dónde se toca cada cosa
- La Escalera y La Cumbre comparten la piedra, la niebla y las islas (`mundo/salas.gd`); lo propio de cada una está en `mundo/escalera.gd` y `mundo/cumbre.gd`, y sus medidas en `mundo/plano_*.gd` y `herramientas/generar_*.py`.
- El final: textos en `nucleo/guardado.gd`, lo que pasa en `nucleo/capitulos/cap_cumbre.gd` y la hoja del «Fin» en `ui/menu.gd`. El Coloso pelea en `entidades/coloso.gd`, con sus ondas (`onda.gd`) y lo que cae del cielo (`caida.gd`); se modela y anima en `herramientas/blender/coloso.py`.
- Las promesas de los pueblos se guardan en `Partida.promesas`.
- Versión Android: `GODOT=… LLAVE=… CLAVE=… bash herramientas/apk.sh` deja `apk/cruce-de-caminos.apk`. La llave de firma no está en el repositorio: sin la misma llave no se puede actualizar la app instalada. Icono: `herramientas/icono.py`.
- Versión web: `GODOT=… bash herramientas/web.sh` deja `pagina/`. `repartir_pck.py` separa lo común de las texturas de cada formato, para no subir el juego dos veces.
- Mapas, puertas y vecinos: `nucleo/mapas.gd`. Qué casas y piezas lleva cada uno: `mundo/plano_*.gd`.
- Capítulos y prólogos: textos y peleas en `nucleo/calallave.gd`, `nucleo/altaguarda.gd`, `nucleo/cantalba.gd`, `nucleo/claraluz.gd` y `nucleo/valle.gd`; lo que pasa, en `nucleo/capitulos/`. Un pueblo nuevo es otro archivo de cada, y se suma a `caps` en `nucleo/cronica.gd`.
- Lo que enlaza los mapas (puertas, compañía, recados): `nucleo/cronica.gd`, `nucleo/recados.gd`. Reliquias: `nucleo/reliquias.gd`.
- Los pasos de `Mision.Paso` se guardan por su número: los nuevos van siempre al final.
- Terreno de la costa: `herramientas/generar_calallave.py`; el de la montaña: `herramientas/generar_altaguarda.py`; el del bosque: `herramientas/generar_cantalba.py`, y su árbol: `herramientas/construir_arbol_madre.py`; el del lago: `herramientas/generar_claraluz.py`, y su vidriera: `herramientas/pintar_vidriera.py`; el del Valle Quieto: `herramientas/generar_valle.py`.
- La pradera (matas, flecos y suelo) se modela en `herramientas/blender/pradera.py` y se une con `herramientas/empaquetar_pradera.py`. Por dónde van la hierba y las dos rodadas de los caminos: `materiales/suelo.gdshaderinc`, común al suelo y al pasto; `rodadas = false` en el terreno de un mapa las quita.
- Los objetos nuevos se modelan con Blender: `herramientas/blender/` (`taller.py` es lo común; `suelto.py` saca un GLB con sus texturas para otros proyectos). `python3.11 -m venv` y `pip install bpy==4.5.18 numpy scipy shapely`.
- Agua, pasarela, ermita y espejos de Claraluz: `mundo/lago.gd`. Apagar o devolver un color en todo el mundo: `render/colores.gd`.
- Cascada, compuertas, fuego, Sellos y torre del Valle Quieto: `mundo/valle_quieto.gd`; sus piezas: `herramientas/blender/valle.py`. Los que van contigo allí se guardan en `Partida.juntos`.
- Héroes, armas, habilidades, textos de llegada y armaduras: `nucleo/heroes.gd`.
- Niveles, dotes, rangos y sus topes: `nucleo/oficio.gd`. Maestros y trabajos: `nucleo/gremios.gd`.
- Enemigos: `entidades/bestiario.gd`.
- Encargos y diálogos: `nucleo/mision.gd`.
- Sumar animaciones de otro modelo con los mismos huesos: `node herramientas/sumar_clips.mjs`.
- Modelos de héroes y conjuntos: `node herramientas/convertir_glb.mjs <entrada.glb> assets/modelos/heroes/<id>.glb`.
- La historia en claro (introducción, «Mi misión» y porqués): `nucleo/historia.gd` y `PORQUES` en cada capítulo. Escenas: `ui/cine.gd` y `escena()` en el capítulo. Sus fotos se hacen con `pruebas/fotos_intro.gd`.
- Objetos de Calallave hechos con Blender: `herramientas/blender/calallave.py`.
- Lo que cambia en el monte de Altaguarda (barrera y almenaras): `mundo/monte.gd`; la llama, los dormidos y los guardias de piedra: `entidades/antorcha.gd`, `sonambulo.gd` y `firme.gd`; sus piezas: `herramientas/blender/altaguarda.py`.
- Árboles: `herramientas/blender/arboles.py` saca de un GLB original sus cuatro distancias (cerca, medio, lejos y silueta); `mundo/bosque.gd` los reparte y solo dibuja los que tiene delante la cámara. `pruebas/arboles.gd` compara original y juego.
- Lo nuevo de Cantalba: `entidades/polluelo.gd`, `dormida.gd` y `colgada.gd`; el juego de la urraca, en `nucleo/capitulos/cap_cantalba.gd`; sus piezas: `herramientas/blender/cantalba.py`.
- Lo nuevo de Claraluz: `entidades/bote.gd`, `hoja_gigante.gd` y `lucero.gd`; el horno, los tintes y lo demás, en `nucleo/capitulos/cap_claraluz.gd`; sus piezas: `herramientas/blender/claraluz.py`. Fotos de lo que solo se ve jugando: `pruebas/fotos_lago.gd`.
- Lo nuevo del Valle Quieto: `entidades/puente_roto.gd` (el puente y su tiempo) y `acecho.gd` (las umbras que solo se mueven si no se las mira); la aldea parada y los faroles, en `nucleo/capitulos/cap_valle.gd`; sus piezas: `herramientas/blender/valle_quieto.py`.
- Lo nuevo de la Escalera: `entidades/huellas.gd` (el suelo que enseña el camino), `giro.gd` (los cruces que giran) y las piedras que flotan, en `mundo/escalera.gd`; `Jugador.peso` es cuánto tira de él el suelo. Sus piezas: `herramientas/blender/escalera2.py`.
- Lo nuevo de La Cumbre: `entidades/viento.gd` (la calzada), `suben.gd` (las cosas que se caen hacia arriba) y `costura.gd` (el dibujo de un solo hilo); las ventanas, en `mundo/cumbre.gd`, con sus vistas en `assets/ventanas` (fotos de cada mapa hechas con el propio juego). Sus piezas: `herramientas/blender/cumbre2.py`.
- Lo nuevo del cruce: `entidades/oveja.gd`, `troncos.gd`, `carreta.gd`, `totem.gd` y `relevo.gd` (los lobos que bajan sin pararse); lo que pasa, en `nucleo/capitulos/cap_cruce.gd`, y sus textos, en `nucleo/cruce.gd`; sus piezas: `herramientas/blender/cruce2.py`; sus sonidos: `herramientas/sonidos_cruce.py`. Se prueba con `pruebas/comprobar_cruce.gd`.
