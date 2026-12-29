shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, world_vertex_coords;
// Mar en y = 0. La hondura sale del mapa de alturas: clara y transparente en la orilla, oscura dentro.
// agua: R cáusticas · G espuma · BA normal de las ondas (herramientas/preparar_agua.py)
uniform sampler2D agua : filter_linear_mipmap_anisotropic, repeat_enable;
uniform highp sampler2D alturas : filter_nearest, repeat_disable;
uniform highp sampler2D alturas_lejos : filter_nearest, repeat_disable;
uniform float calma = 0.0;        // 1: un lago, sin olas que rompan
uniform float lejano = 0.0;       // la lámina grande deja sitio a la cercana
uniform vec4 cerca = vec4(-64.0, 0.0, 64.0, 64.0);
varying highp vec2 p;
varying float viva;

float lee(highp sampler2D t, highp vec2 u, float n) {
	u = clamp(u, vec2(0.0), vec2(n - 1.01));
	ivec2 i = ivec2(u);
	vec2 f = u - vec2(i);
	return mix(mix(texelFetch(t, i, 0).r, texelFetch(t, i + ivec2(1, 0), 0).r, f.x),
			mix(texelFetch(t, i + ivec2(0, 1), 0).r, texelFetch(t, i + ivec2(1, 1), 0).r, f.x), f.y);
}
float hondura(highp vec2 q) {
	return -(max(abs(q.x), abs(q.y)) < 63.9 ? lee(alturas, (q + 64.0) * 2.0, 257.0) : lee(alturas_lejos, q / 4.0 + 64.0, 129.0));
}

void vertex() {
	p = VERTEX.xz;
	viva = smoothstep(0.4, 3.0, hondura(p));
	VERTEX.y += viva * (1.0 - 0.8 * calma) * (0.10 * sin(p.y * 0.42 + p.x * 0.11 + TIME * 1.1) + 0.06 * sin(p.x * 0.63 - p.y * 0.27 + TIME * 1.5));
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	if (lejano > 0.5 && p.x > cerca.x && p.x < cerca.z && p.y > cerca.y && p.y < cerca.w) discard;
	float t = TIME;
	float prof = hondura(p) + 0.07 * sin(t * 0.7 + p.x * 0.09) + 0.04 * sin(t * 1.13 - p.x * 0.23);
	if (prof < 0.0) discard;
	float lejos = length(VERTEX);
	vec4 a = texture(agua, p / 7.0 + vec2(0.012, -0.03) * t);
	vec4 b = texture(agua, p.yx / 17.0 + vec2(-0.017, 0.008) * t);
	vec4 c = texture(agua, p / 3.1 + vec2(-0.03, -0.045) * t);
	vec2 n = (a.ba + b.ba + c.ba * 0.6 - 1.3) * mix(0.55, 0.16, smoothstep(10.0, 110.0, lejos)) * (1.0 - 0.6 * calma);

	vec3 col = mix(vec3(0.13, 0.36, 0.34), vec3(0.03, 0.17, 0.21), smoothstep(0.2, 2.2, prof));
	col = mix(col, vec3(0.012, 0.075, 0.12), smoothstep(1.8, 5.5, prof));
	float al = mix(0.10, 0.95, smoothstep(0.0, 1.9, prof));
	// Red de luz en el fondo claro
	float red = min(texture(agua, p / 3.4 + vec2(0.02, 0.013) * t).r, texture(agua, p / 2.6 - vec2(0.017, 0.022) * t).r + 0.25);
	red *= (1.0 - smoothstep(0.5, 1.9, prof)) * smoothstep(0.03, 0.3, prof);
	col += red * vec3(0.30, 0.36, 0.28);
	al = max(al, red * 0.55);
	// Olas que rompen: crestas que avanzan hacia menos fondo, a trozos
	float trozo = smoothstep(0.30, 0.52, textureLod(agua, p / 46.0 + vec2(t * 0.006, 0.0), 4.5).g);
	float fase = fract(prof * 0.62 + t * 0.115 + 0.10 * sin(p.x * 0.13 + t * 0.2));
	float cresta = smoothstep(0.0, 0.05, fase) * (1.0 - smoothstep(0.05, 0.42, fase));
	cresta *= (1.0 - calma) * smoothstep(0.10, 0.35, prof) * (1.0 - smoothstep(0.9, 2.1, prof)) * trozo;
	float espuma = cresta * smoothstep(0.08, 0.75, texture(agua, p / 4.7 + vec2(0.0, -0.05) * t).g + cresta * 0.25);
	float filo = 1.0 - smoothstep(0.02, 0.17, prof);
	espuma = max(espuma, filo * smoothstep(0.15, 0.7, texture(agua, p / 3.3).g + 0.25 * filo));
	// Borreguillos mar adentro
	espuma *= 1.0 - 0.75 * calma;
	espuma = max(espuma, (1.0 - calma) * 0.5 * viva * smoothstep(0.93, 1.25, texture(agua, p / 23.0 + vec2(0.01, -0.02) * t).g * 0.8 + b.g * 0.55));
	ALBEDO = mix(col, vec3(0.86, 0.90, 0.89), espuma);
	ALPHA = max(al * smoothstep(0.0, 0.05, prof), espuma * 0.92);
	vec3 nm = normalize(vec3(n.x, 1.0, n.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(nm, 0.0)).xyz);
	ROUGHNESS = mix(mix(0.07, 0.24, smoothstep(10.0, 140.0, lejos)), 0.8, espuma);
	SPECULAR = mix(0.55, 0.1, espuma);
}
