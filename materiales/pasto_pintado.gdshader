shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
// Aparte porque descarta píxeles: así lo demás conserva la prueba de profundidad temprana
#define PINTADA
#include "pasto.gdshaderinc"
