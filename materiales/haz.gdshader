shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Haz del faro: UV.x a lo ancho, UV.y desde la lámpara
void fragment() {
	float ancho = 1.0 - abs(UV.x - 0.5) * 2.0;
	ALBEDO = vec3(1.0, 0.86, 0.58) * smoothstep(0.0, 1.0, ancho) * pow(1.0 - UV.y, 1.6) * 0.42;
}
