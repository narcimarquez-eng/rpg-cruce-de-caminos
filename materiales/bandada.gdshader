shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Cada pájaro da vueltas por su cuenta. INSTANCE_CUSTOM: radio, fase, altura, brío (todo de 0 a 1).
uniform float radio = 20.0;
uniform float alto = 10.0;
uniform float suelta = 1.0;          // 0 = juntos en el centro; 1 = cada uno en su vuelo
uniform vec3 tono : source_color = vec3(0.08, 0.07, 0.08);
void vertex() {
	vec4 q = INSTANCE_CUSTOM;
	float brio = mix(0.75, 1.3, q.w);
	float s = clamp(suelta * 1.6 - q.y * 0.6, 0.0, 1.0);
	s = s * s * (3.0 - 2.0 * s);
	float a = q.y * 6.2832 + TIME * brio * 5.5 / max(radio, 4.0) * (q.x > 0.5 ? 1.0 : -1.0) + (1.0 - s) * 4.0;
	float r = radio * mix(0.35, 1.0, q.x) * s;
	float bate = sin(TIME * 13.0 * brio + q.y * 40.0) * (0.55 + 0.45 * sin(TIME * 0.9 + q.y * 20.0));
	vec3 v = VERTEX;
	v.y += abs(v.x) * bate * 0.9;
	float lado = q.x > 0.5 ? 1.0 : -1.0;
	vec3 u = vec3(-sin(a), 0.0, cos(a)) * lado;               // hacia dónde vuela
	vec3 w = vec3(u.z, 0.0, -u.x);
	vec3 c = vec3(cos(a) * r, (q.z * alto + sin(TIME * 0.6 + q.y * 17.0) * 1.2) * s, sin(a) * r);
	VERTEX = c + w * v.x + vec3(0.0, v.y, 0.0) + u * v.z;
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	ALBEDO = tono;
	ROUGHNESS = 0.8;
}
