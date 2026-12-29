shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
// Hierba, flores y guijarros alrededor de la cámara. Cada mata ocupa una casilla de una rejilla que se
// repite: al avanzar, las de atrás reaparecen delante. Todo se decide aquí; la CPU no mueve nada.
// COLOR de la malla: r = altura en la mata (0-1), g = azar de la brizna, b = 1 en pétalos.

uniform int tipo = 0;                 // 0 hierba, 1 flores, 2 guijarros
uniform int casillas = 90;            // por lado
uniform float paso = 0.4;             // metros
uniform highp vec2 centro;            // centro de la rejilla, por delante de la cámara
uniform highp vec3 pie;               // el jugador aplasta la hierba
uniform highp sampler2D alturas : filter_nearest, repeat_disable;
uniform sampler2D control : filter_linear, repeat_disable;
uniform float arena = 0.0;            // 1: el alfa de la máscara es playa
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray color_altura : source_color, filter_linear_mipmap, repeat_enable;

varying vec3 tinte;
varying vec3 normal_suelo;

float azar(int n, float k) {
	return fract(sin(float(n % 7919) * 12.9898 + k * 78.233) * 4375.85453);
}

float altura(vec2 p) {
	vec2 u = clamp((p + 64.0) * 2.0, vec2(0.0), vec2(255.99));
	ivec2 i = ivec2(u);
	vec2 f = u - vec2(i);
	return mix(mix(texelFetch(alturas, i, 0).r, texelFetch(alturas, i + ivec2(1, 0), 0).r, f.x),
			mix(texelFetch(alturas, i + ivec2(0, 1), 0).r, texelFetch(alturas, i + ivec2(1, 1), 0).r, f.x), f.y);
}

void vertex() {
	// Orden salteado: dibujar menos matas aclara el prado por igual
	int id = (INSTANCE_ID * 4177) % (casillas * casillas);
	float lado = float(casillas) * paso;
	vec2 b = (vec2(float(id % casillas), float(id / casillas)) + vec2(azar(id, 1.0), azar(id, 2.0))) * paso;
	highp vec2 p = b + lado * round((centro - b) / lado);

	// Las mismas cuentas que el terreno: solo crece donde manda la hierba
	vec4 c = textureLod(control, p / 256.0 + 0.5, 0.0);
	vec4 fino = textureLod(ruido, p / 9.0, 0.0);
	vec4 medio = textureLod(ruido, p / 41.0 + 0.37, 0.0);
	vec4 macro = textureLod(ruido, p.yx / 163.0 + 0.11, 0.0);
	float d = c.r * 6.0 + (medio.g - 0.5) * 1.5 + (fino.a - 0.5) * 1.1;
	float tierra = max(1.0 - smoothstep(1.5, 2.9, d), 0.62 * smoothstep(0.80, 1.0, medio.b + 0.3 * (fino.a - 0.5)));
	tierra = max(tierra, 0.55 * c.a * smoothstep(0.35, 0.7, fino.r));
	tierra = mix(tierra, max(tierra, smoothstep(0.1, 0.6, c.a)), arena);
	float roca = smoothstep(0.25, 0.75, c.g + (fino.a - 0.5) * 0.5);
	float hierba = clamp(1.0 - max(tierra * 1.1, roca * 1.3), 0.0, 1.0);

	float r = azar(id, 3.0);
	float talla;
	if (tipo == 0) {
		talla = step(r * 0.9 + 0.08, hierba) * mix(0.55, 1.25, azar(id, 4.0)) * mix(0.65, 1.35, macro.b);
		talla *= mix(1.0, 0.75, c.b) * mix(1.0, 0.65, c.a) * step(r, mix(1.0, 0.45, c.b));
		talla *= 1.0 + 0.35 * smoothstep(3.6, 2.6, d);           // más alta en la orilla, donde nadie pisa
	} else if (tipo == 1) {
		float corro = smoothstep(0.52, 0.8, medio.r + 0.4 * (fino.g - 0.5));
		talla = step(r + 0.02, hierba * corro * (1.0 - 0.8 * c.b)) * mix(0.7, 1.2, azar(id, 4.0));
	} else {
		float orilla = smoothstep(3.6, 2.2, d) * smoothstep(0.5, 1.4, d);
		talla = step(r + 0.02, max(orilla * 0.8, max(roca * mix(0.6, 0.08, arena), tierra * mix(0.35, 0.04, arena)))) * mix(0.35, 1.5, pow(azar(id, 4.0), 3.0));
	}
	vec2 orla = abs(p - centro) / (lado * 0.5);
	talla *= smoothstep(1.0, 0.75, max(orla.x, orla.y)) * step(max(abs(p.x), abs(p.y)), 63.0);

	float a = azar(id, 5.0) * TAU;
	vec3 v = VERTEX * talla;
	v.xz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v.xz;
	highp vec3 w = vec3(p.x + v.x, 0.0, p.y + v.z);
	w.y = altura(w.xz) + v.y - 0.02;
	normal_suelo = normalize(vec3(altura(p - vec2(0.5, 0.0)) - altura(p + vec2(0.5, 0.0)), 1.0,
			altura(p - vec2(0.0, 0.5)) - altura(p + vec2(0.0, 0.5))));

	if (tipo < 2) {
		float h = COLOR.r * COLOR.r;
		float racha = sin(TIME * 1.6 + p.x * 0.35 + p.y * 0.22) * 0.6 + sin(TIME * 3.7 + p.x * 1.1 + COLOR.g * 5.0) * 0.25;
		w.xz += vec2(0.8, 0.5) * (racha + 0.35) * h * 0.10 * talla;
		vec2 q = w.xz - pie.xz;
		float cerca = smoothstep(0.75, 0.15, length(q)) * smoothstep(0.8, 0.0, abs(w.y - pie.y)) * COLOR.r;
		w.xz += normalize(q + 0.001) * cerca * 0.22;
		w.y -= cerca * v.y * 0.65;
	}
	VERTEX = w;

	// La base toma el color del suelo que tiene debajo: la hierba nace de él, no está posada encima
	vec3 suelo = textureLod(color_altura, vec3(p / 2.0, 0.0), 4.0).rgb * mix(vec3(0.58, 0.70, 0.44), vec3(0.56, 0.52, 0.36), c.b * 0.8);
	float g = mix(0.74, 1.2, macro.r) * mix(0.88, 1.1, medio.r);
	suelo *= g;
	suelo = mix(suelo, suelo * vec3(1.16, 1.0, 0.72), smoothstep(0.45, 0.95, macro.g));
	if (tipo == 2) {
		tinte = mix(vec3(0.27, 0.245, 0.215), vec3(0.50, 0.46, 0.41), azar(id, 6.0)) * mix(0.55, 1.0, COLOR.r);
	} else {
		vec3 punta = suelo * mix(vec3(1.35, 1.5, 1.0), vec3(1.9, 1.65, 0.95), COLOR.g * 0.6 + 0.4 * azar(id, 7.0));
		tinte = mix(suelo * 0.75, punta, COLOR.r);
		if (tipo == 1 && COLOR.b > 0.5) {
			// Cada corro tiene su color dominante
			float q = fract(medio.a * 3.0 + azar(id, 8.0) * 0.25);
			tinte = q < 0.4 ? vec3(0.80, 0.78, 0.70) : (q < 0.7 ? vec3(0.78, 0.50, 0.06) : vec3(0.30, 0.20, 0.55));
			tinte *= 0.75 + 0.35 * COLOR.g;
		}
	}
	NORMAL = tipo == 2 ? normalize(vec3(cos(a) * NORMAL.x - sin(a) * NORMAL.z, NORMAL.y, sin(a) * NORMAL.x + cos(a) * NORMAL.z)) : normal_suelo;
	normal_suelo = NORMAL;
}

void fragment() {
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(normal_suelo), 0.0)).xyz);   // igual por las dos caras
	ALBEDO = tinte;
	ROUGHNESS = 0.9;
	SPECULAR = 0.15;
}
