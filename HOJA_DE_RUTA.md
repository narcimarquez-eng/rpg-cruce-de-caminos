# Hoja de ruta: Crónicas en el cruce de caminos

Adaptación a Godot de *Crónicas del Umbral Roto* (`Mundos-2.0/apps/cronicas`), con el valle del cruce como centro.
La idea: un cruce tiene cuatro caminos y la historia, cuatro héroes. Cada uno llega por el suyo.

| Hito | Contenido | Estado |
|---|---|---|
| 1–6 | Valle, aldea, bosque, combate, encargo, sonido y menús | Hecho |
| 7 | Cuatro héroes con su arma, llegada, lobos, esquirla con la primera habilidad, armadura de grado D y partida guardada | Hecho |
| 8 | El oficio: gremio, experiencia, niveles, dotes, cuatro ascensos y las tres habilidades de cada héroe. Saqueadores, chamán y Aldric | Hecho |
| 9 | Calallave, el pueblo de Zuri: la costa, el prólogo y el Fiador | Pendiente |
| 10 | Altaguarda, Cantalba y Claraluz, con su prólogo y su jefe | Pendiente |
| 11 | Los tres Sellos y sus jefes. En cada uno se une otro héroe. Armaduras de grado C y B | Pendiente |
| 12 | Mazmorra, grado A y los cuatro juntos | Pendiente |
| 13 | Quinto ascenso, a Guardián; grado SR y el Guardián Colosal | Pendiente |

## El oficio
Los Doce Guardianes empezaron de aprendices en los gremios, y el héroe sigue sus pasos.
- Cada enemigo y cada trabajo dan experiencia; cada nivel y cada ascenso, un punto para Fuerza, Vigor, Temple o Ingenio (5 como mucho en cada una).
- Cada rango tiene un nivel máximo: para seguir creciendo hay que ascender con un trabajo del gremio.
- La segunda habilidad llega con el segundo rango; la tercera, al ser maestro. Después hay trabajos que se repiten.

## Dónde se toca cada cosa
- Héroes, armas, habilidades, textos de llegada y armaduras: `nucleo/heroes.gd`.
- Niveles, dotes, rangos y sus topes: `nucleo/oficio.gd`. Maestros y trabajos: `nucleo/gremios.gd`.
- Enemigos: `entidades/bestiario.gd`.
- Encargos y diálogos: `nucleo/mision.gd`.
- Sumar animaciones de otro modelo con los mismos huesos: `node herramientas/sumar_clips.mjs`.
- Modelos de héroes y conjuntos: `node herramientas/convertir_glb.mjs <entrada.glb> assets/modelos/heroes/<id>.glb`.
