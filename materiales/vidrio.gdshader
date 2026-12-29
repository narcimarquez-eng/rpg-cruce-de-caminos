shader_type spatial;
render_mode cull_disabled, depth_draw_always, blend_mix;
// Vidrio soplado de color: aguas, burbujas y el canto encendido. COLOR.rgb: tono de cada lámina; COLOR.a bajo: canto
uniform vec3 tono : source_color = vec3(1.0, 0.62, 0.16);
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float cuerpo = 0.66;
uniform float luz = 0.62;
varying vec3 p;
void vertex() {
	p = VERTEX;
}
void fragment() {
	vec3 n = NORMAL;
	float aguas = texture(ruido, p.xy * vec2(2.3, 0.7) + p.z * 1.7).r;
	float b = texture(ruido, p.xy * 9.0 + p.zz * 7.0).g;
	float burbuja = smoothstep(0.72, 0.80, b);
	float canto = 1.0 - COLOR.a;
	float roce = pow(1.0 - abs(dot(n, VIEW)), 3.0);
	vec3 t = pow(tono, vec3(1.1 + 0.5 * (1.0 - COLOR.g))) * COLOR.rgb;
	ALBEDO = t * t * (0.20 + 0.35 * aguas);
	EMISSION = t * luz * (0.45 + 1.1 * aguas + 1.6 * canto + 1.2 * roce + 0.5 * burbuja);
	ALPHA = clamp(cuerpo * (0.75 + 0.35 * aguas) + 0.5 * canto + 0.4 * roce, 0.0, 1.0);
	ROUGHNESS = 0.06 + 0.25 * canto;
	SPECULAR = 0.75;
}
