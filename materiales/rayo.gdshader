shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Rayo de luz con polvo: UV.x a lo ancho, UV.y en metros desde donde sale
uniform vec3 tono : source_color = vec3(1.0, 0.86, 0.58);
uniform float fuerza = 1.0;
void fragment() {
	float ancho = 1.0 - abs(UV.x - 0.5) * 2.0;
	float polvo = 0.82 + 0.18 * sin(UV.y * 3.1 - TIME * 1.3 + sin(UV.x * 9.0 + TIME * 0.6));
	ALBEDO = tono * (0.26 * smoothstep(0.0, 1.0, ancho) + 0.45 * smoothstep(0.72, 1.0, ancho)) * polvo * fuerza;
}
