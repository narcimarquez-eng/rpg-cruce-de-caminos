# Hoja de ruta: Crónicas en el cruce de caminos

Adaptación a Godot de *Crónicas del Umbral Roto* (`Mundos-2.0/apps/cronicas`), con el valle del cruce como centro.
La idea: un cruce tiene cuatro caminos y la historia, cuatro héroes. Cada uno llega por el suyo.

| Hito | Contenido | Estado |
|---|---|---|
| 1–6 | Valle, aldea, bosque, combate, encargo, sonido y menús | Hecho |
| 7 | Cuatro héroes con su arma, llegada, lobos, esquirla con la primera habilidad, armadura de grado D y partida guardada | Hecho |
| 8 | Pueblos natales: Altaguarda, Cantalba, Calallave y Claraluz, con su prólogo y su jefe | Pendiente |
| 9 | Gremios del Yunque, el Halcón y el Velo: contratos, monedas, trofeos y grado C | Pendiente |
| 10 | Los tres Sellos y sus jefes. En cada uno se une otro héroe | Pendiente |
| 11 | Mazmorra y grados B y A | Pendiente |
| 12 | Los cuatro juntos, grado SR y el Guardián Colosal | Pendiente |

## Dónde se toca cada cosa
- Héroes, armas, habilidades, textos de llegada y armaduras: `nucleo/heroes.gd`.
- Enemigos: `entidades/bestiario.gd`.
- Encargos y diálogos: `nucleo/mision.gd`.
- Modelos de héroes y conjuntos: `node herramientas/convertir_glb.mjs <entrada.glb> assets/modelos/heroes/<id>.glb`.
