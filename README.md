# RPG del cruce de caminos

RPG medieval en tercera persona hecho con Godot 4.5 (renderizador Compatibility, para jugar en navegador y tablet).

- `assets/`: modelos, texturas y HDRI. Procedencia y licencias en `CREDITOS.md`.
- `herramientas/`: scripts que preparan los recursos; no se exportan con el juego.
- `nucleo/`: arranque y mandos (teclado, mando y táctil). `jugador/`: movimiento, animación y cámara. `ui/`: controles en pantalla.
- `entidades/`: vida, enemigos (`bestiario.gd`), vecinos y esquirla. `nucleo/mision.gd`: los pasos de la historia y sus diálogos.
- `nucleo/heroes.gd`: los cuatro héroes, sus armas, habilidades y armaduras. `nucleo/oficio.gd` y `nucleo/gremios.gd`: la profesión y sus trabajos. `nucleo/partida.gd`: la partida guardada. Rumbo en `HOJA_DE_RUTA.md`.
- `nucleo/mapas.gd` y `nucleo/cronica.gd`: los mapas, el paso de uno a otro y los capítulos. `nucleo/recados.gd`: encargos entre pueblos. `entidades/aliado.gd`: el héroe que acompaña.
- `mundo/`, `materiales/`, `render/`: terreno, sombreadores y luz.
- `nucleo/sonido.gd`, `nucleo/efectos.gd`, `render/particulas.gd`: música, efectos y partículas. `ui/menu.gd`, `nucleo/ajustes.gd`: portada, pausa y preferencias.
- `pruebas/`: escenas y comprobaciones para revisar cada parte por separado.
- `herramientas/web.sh`: exporta la versión web en `pagina/`.

Para abrirlo: importa `project.godot` con Godot 4.5.

Para traer de nuevo las casas cuando cambie el Creador de Pueblos:
`node herramientas/exportar_pueblo.mjs <Mundos-2.0> <paquete three> assets/modelos/aldea herramientas/aldea.json`
