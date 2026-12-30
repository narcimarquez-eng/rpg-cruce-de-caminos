shader_type spatial;
// Fila de llamas violetas a ras de suelo
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
void fragment() {
	float alto = 1.0 - UV.y;
	float n = texture(ruido, vec2(UV.x * 0.9 + TIME * 0.05, UV.y * 0.16 + TIME * 0.45)).r * 0.65 + texture(ruido, vec2(UV.x * 2.1 - TIME * 0.08, UV.y * 0.3 + TIME * 0.8)).g * 0.35;
	float f = smoothstep(alto * 0.95 - 0.28, alto * 0.95, n) * smoothstep(0.0, 0.04, UV.x) * (1.0 - smoothstep(0.93, 1.0, UV.x));
	ALBEDO = mix(vec3(0.36, 0.05, 1.0), vec3(1.0, 0.72, 1.0), 1.0 - smoothstep(0.1, 0.65, alto + n * 0.2)) * f * 1.7;
}
