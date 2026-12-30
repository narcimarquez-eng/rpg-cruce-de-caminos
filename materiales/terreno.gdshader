shader_type spatial;
// Terreno: 4 capas PBR fundidas por altura. Capas: 0 hierba, 1 tierra (o arena, la 4), 2 roca, 3 empedrado.
// El relieve se aplica en el vértice desde un mapa de alturas (una sola malla repetida por trozos).

uniform sampler2DArray color_altura : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray nra : filter_linear_mipmap_anisotropic, repeat_enable;
uniform highp sampler2D alturas : filter_nearest, repeat_disable;
uniform sampler2D control : filter_linear, repeat_disable;      // R distancia al camino/6 m, G roca, B bosque, A aldea o playa
#include "suelo.gdshaderinc"
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float celda = 0.5;        // metros entre muestras del mapa de alturas
uniform vec2 fin = vec2(104.0, 122.0);      // dónde deja de mandar el mapa de control
uniform vec4 salina = vec4(0.0);            // x, z, medio ancho, medio fondo: ahí la arena es sal
uniform float hueco = 0.0;        // la malla lejana se hunde bajo la cercana
uniform vec4 tamano_m = vec4(2.0, 1.3, 3.0, 2.0);   // tamaño físico de cada textura
uniform float fundido : hint_range(0.02, 0.5) = 0.16;

varying highp vec3 pos;
varying vec3 normal_mundo;

float altura(ivec2 p, ivec2 n) {
	return texelFetch(alturas, clamp(p, ivec2(0), n - 1), 0).r;
}

void vertex() {
	highp vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ivec2 n = textureSize(alturas, 0);
	ivec2 p = ivec2(round(w.xz / celda)) + (n - 1) / 2;
	float h = altura(p, n);
	normal_mundo = normalize(vec3(altura(p - ivec2(1, 0), n) - altura(p + ivec2(1, 0), n), 2.0 * celda,
			altura(p - ivec2(0, 1), n) - altura(p + ivec2(0, 1), n)));
	if (max(abs(w.x), abs(w.z)) < hueco - 0.1) {
		h -= 6.0;
	}
	VERTEX.y += h;                    // el faldón de los trozos sencillos cuelga
	NORMAL = normal_mundo;
	pos = vec3(w.x, h, w.z);
}

// Dos lecturas con desplazamientos al azar según una zona de ruido: la textura deja de formar rejilla.
void capa(int i, vec2 xz, vec2 ddx, vec2 ddy, float zona, out vec4 a, out vec4 b) {
	float lam = i == 1 && arena > 0.5 ? 4.0 : float(i);
	vec2 uv = xz / tamano_m[i];
	vec2 dx = ddx / tamano_m[i], dy = ddy / tamano_m[i];
	float l = zona * 9.0;
	// Una copia para los números pares y otra para los impares: cada una cambia de sitio solo cuando no se ve
	float par = 2.0 * floor(l * 0.5 + 0.5);
	float impar = 2.0 * floor(l * 0.5) + 1.0;
	float f = abs(l - par);
	vec2 o1 = sin(vec2(3.0, 7.0) * (par + float(i) * 5.0));
	vec2 o2 = sin(vec2(3.0, 7.0) * (impar + float(i) * 5.0));
	vec4 a1 = textureGrad(color_altura, vec3(uv + o1, lam), dx, dy);
	vec4 a2 = textureGrad(color_altura, vec3(uv + o2, lam), dx, dy);
	float m = i == 3 ? 0.12 : 0.2;      // en el empedrado, franja estrecha: no parte los cantos
	f = smoothstep(0.5 - m, 0.5 + m, f + (i == 3 ? 0.22 : 0.28) * (a2.a - a1.a));
	a = mix(a1, a2, f);
	b = mix(textureGrad(nra, vec3(uv + o1, lam), dx, dy), textureGrad(nra, vec3(uv + o2, lam), dx, dy), f);
}

void fragment() {
	vec4 c = texture(control, pos.xz / 256.0 + 0.5);
	// Fuera del mapa de control (más de 128 m) manda solo la pendiente
	float lejos = smoothstep(fin.x, fin.y, max(abs(pos.x), abs(pos.z)));
	c = mix(c, vec4(1.0, 0.9 * smoothstep(0.55, 0.95, length(normal_mundo.xz) / max(normal_mundo.y, 0.1)), 0.0, 0.0), lejos);
	vec4 fino = texture(ruido, pos.xz / 9.0);
	vec4 medio = texture(ruido, pos.xz / 41.0 + 0.37);
	vec4 macro = texture(ruido, pos.zx / 163.0 + 0.11);

	float surco, borde_camino;
	vec4 w = reparto(c, fino, medio, surco, borde_camino);
	float sal = 0.0;
	if (salina.z > 0.0) {
		vec2 q_sal = abs(pos.xz - salina.xy) - salina.zw + 5.0 * (medio.r - 0.5);
		sal = 1.0 - smoothstep(-1.0, 3.0, max(q_sal.x, q_sal.y));
		w = mix(w, vec4(0.0, 1.0, 0.0, 0.0), sal);
	}
	// Filo de un cortado: el triángulo cae a plomo aunque la normal suavizada aún mire arriba. Ahí también va roca, de lado
	vec3 cara = abs(normalize(cross(dFdx(pos), dFdy(pos)) + vec3(0.0, 1e-9, 0.0)));
	float filo = (1.0 - smoothstep(0.50, 0.64, cara.y)) * step(sal, 0.5);
	w = mix(w, vec4(0.0, 0.0, 1.0, 0.0), filo);
	w.y *= 1.0 - 0.85 * w.w;
	w.y *= 1.0 - w.z;
	w.w *= 1.0 - w.z;

	// En los cortados la roca se proyecta de lado, para que no se estire
	vec2 px = dFdx(pos.xz), py = dFdy(pos.xz);
	vec2 q = pos.xz, qx = px, qy = py;
	vec3 giro = abs(normalize(normal_mundo)) + vec3(0.0, 0.10 * (fino.r - 0.5), 0.12 * (fino.g - 0.5));
	bool pared = (giro.y < 0.68 && sal < 0.5) || filo > 0.0;
	bool lateral = filo > 0.0 ? cara.x > cara.z : giro.x > giro.z;
	vec2 qa = vec2(pos.z, -pos.y), qb = vec2(pos.x, -pos.y);
	vec2 qax = dFdx(qa), qay = dFdy(qa), qbx = dFdx(qb), qby = dFdy(qb);
	if (pared) {
		q = lateral ? qa : qb;
		qx = lateral ? qax : qbx;
		qy = lateral ? qay : qby;
	}

	// Fundido por altura: las piedras asoman y la tierra rellena las juntas.
	vec4 col[4];
	vec4 det[4];
	vec4 h = vec4(-1.0);
	for (int i = 0; i < 4; i++) {
		col[i] = vec4(0.0);
		det[i] = vec4(0.5, 0.5, 1.0, 1.0);
		if (w[i] > 0.02) {
			capa(i, i == 2 ? q : pos.xz, i == 2 ? qx : px, i == 2 ? qy : py, i == 3 ? medio.a : macro.a * 0.5 + medio.r * 0.5, col[i], det[i]);
			h[i] = w[i] + col[i].a * 0.55 * smoothstep(0.0, 0.25, w[i]);
		}
	}
	float tope = max(max(h.x, h.y), max(h.z, h.w)) - fundido;
	vec4 p = max(h - tope, 0.0);
	p /= p.x + p.y + p.z + p.w;

	// Tono por capa y zona de bosque
	col[0].rgb *= tono_hierba(c.b, medio, macro) * mix(1.0, 0.72, surco);     // en la rodada, hierba baja y en sombra
	col[1].rgb = arena > 0.5 ? col[1].rgb * vec3(0.98, 0.93, 0.86) * mix(vec3(1.0), vec3(0.40, 0.37, 0.30), surco)
			: mix(vec3(dot(col[1].rgb, vec3(0.33))), col[1].rgb, 0.5) * mix(vec3(0.92, 0.88, 0.78), vec3(0.62, 0.64, 0.50), surco);
	if (sal > 0.0) {      // costra blanca con vetas rosadas; en el fondo de las balsas, más arena
		vec3 costra = mix(vec3(0.60, 0.575, 0.55), vec3(0.56, 0.44, 0.41), smoothstep(0.55, 0.85, medio.b)) * (0.35 + 1.1 * dot(col[1].rgb, vec3(0.6)));
		col[1].rgb = mix(col[1].rgb, costra, sal * mix(0.35, 0.90, smoothstep(0.32, 0.62, fino.r)) * mix(0.55, 1.0, smoothstep(-0.10, 0.25, pos.y)));
	}
	col[2].rgb = mix(vec3(dot(col[2].rgb, vec3(0.33))), col[2].rgb, 0.7) * 0.72;
	col[3].rgb *= vec3(0.76, 0.735, 0.69);
	vec3 alb = col[0].rgb * p.x + col[1].rgb * p.y + col[2].rgb * p.z + col[3].rgb * p.w;
	det[3].rg = mix(vec2(0.5), det[3].rg, 0.6);     // relieve sacado de la foto: más suave
	vec4 n = det[0] * p.x + det[1] * p.y + det[2] * p.z + det[3] * p.w;

	// Variación grande: rompe la uniformidad vista de lejos
	alb *= mix(mix(0.74, 1.2, macro.r) * mix(0.88, 1.1, medio.r), 1.0, p.x);

	// Lo que moja la ola queda oscuro y brilla
	float mojado = arena * (1.0 - smoothstep(0.02, 0.24 + 0.16 * medio.g, pos.y));
	alb *= mix(1.0, 0.56, mojado);

	// De lejos el detalle ya no se distingue y solo produciría destellos
	float cerca = 1.0 - smoothstep(18.0, 75.0, length(VERTEX));
	vec2 nt = (n.rg * 2.0 - 1.0) * 0.95 * mix(0.15, 1.0, cerca);
	vec3 N = normalize(normal_mundo);
	vec3 T = normalize(vec3(1.0, 0.0, 0.0) - N * N.x);
	vec3 B = cross(T, N);             // -Z: la "V" de la textura baja hacia +Z y la normal OpenGL sube
	if (pared && p.z > 0.5) {
		T = normalize(vec3(lateral ? 0.0 : 1.0, 0.0, lateral ? 1.0 : 0.0) - N * (lateral ? N.z : N.x));
		B = vec3(0.0, -1.0, 0.0);
	}
	vec3 nm = normalize(T * nt.x - B * nt.y * (pared && p.z > 0.5 ? 1.0 : sign(B.z)) + N * sqrt(max(1.0 - dot(nt, nt), 0.05)));
	NORMAL = normalize((VIEW_MATRIX * vec4(nm, 0.0)).xyz);
	ALBEDO = alb;
	ROUGHNESS = clamp(n.b + (macro.b - 0.5) * 0.14, 0.6, 1.0);
	ROUGHNESS = mix(ROUGHNESS, 0.28, mojado);
	SPECULAR = mix(0.12 * cerca, 0.45, mojado);
	AO = n.a;
	AO_LIGHT_AFFECT = 0.25;
}
