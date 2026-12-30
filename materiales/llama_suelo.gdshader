shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
void fragment() {
	float f = exp(-pow((UV.y - 0.5) * 5.0, 2.0)) * smoothstep(0.0, 0.05, UV.x) * (1.0 - smoothstep(0.9, 1.0, UV.x));
	ALBEDO = vec3(0.42, 0.12, 0.95) * f * 0.6;
}
