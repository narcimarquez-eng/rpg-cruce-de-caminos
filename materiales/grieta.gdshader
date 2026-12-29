shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// La raja abierta: humo violeta que sube despacio y una luz fría en los bordes. UV en metros; UV2.x va de 0 en el centro a 1 en el borde.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float fuerza = 1.0;

void fragment() {
	vec2 p = UV;
	float tuerce = texture(ruido, p * 0.09 + vec2(0.0, TIME * 0.012)).r - 0.5;
	float g = texture(ruido, p * vec2(0.19, 0.11) + vec2(tuerce * 0.6, TIME * 0.035)).a;
	float h = texture(ruido, p * vec2(0.34, 0.20) - vec2(tuerce * 0.8, -TIME * 0.055)).r;
	float e = UV2.x;
	float v = smoothstep(0.32, 0.80, g * 0.6 + h * 0.45);
	vec3 col = mix(vec3(0.025, 0.012, 0.07), vec3(0.30, 0.13, 0.62), v);
	col += vec3(0.16, 0.10, 0.36) * smoothstep(0.75, 1.0, v);
	float borde = smoothstep(0.70, 1.0, e + 0.16 * (h - 0.5));
	col = mix(col, vec3(0.86, 0.70, 1.0), borde * 0.85);
	ALBEDO = col;
	ALPHA = fuerza * mix(0.93, 1.0, borde) * (1.0 - smoothstep(0.985, 1.0, e));
}
