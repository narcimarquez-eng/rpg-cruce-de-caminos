shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// El velo del arco: remolino violeta que se apaga hacia el borde. `fuerza` 0: arco dormido.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float fuerza = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) / TAU;
	float g = texture(ruido, vec2(a * 2.0 + r * 0.5 - TIME * 0.03, r * 0.35 - TIME * 0.06)).r;
	float h = texture(ruido, vec2(a * 3.0 - r * 0.7 + TIME * 0.02, r * 0.7 + TIME * 0.04)).a;
	float v = smoothstep(0.35, 1.15, g * 0.65 + h * 0.5 + r * 0.25);
	vec3 col = mix(vec3(0.09, 0.03, 0.20), vec3(0.62, 0.32, 1.0), v);
	col += vec3(0.9, 0.7, 1.0) * smoothstep(0.80, 0.98, r + 0.10 * (g - 0.5)) * 0.35 * fuerza;
	ALBEDO = col;
	ALPHA = fuerza * mix(0.72, 0.95, v);
}
