shader_type sky;
// Dentro de la grieta: las nubes del HDRI teñidas de violeta, estrellas y, sobre la cima, el remolino por el que entra la luz.
uniform sampler2D hdri : filter_linear, source_color, repeat_enable;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float energia = 0.7;
uniform float alba = 0.0;            // de noche violeta a amanecer
const vec3 OJO = vec3(0.10, 0.37, -0.92);

float azar(vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void sky() {
	vec3 d = EYEDIR;
	vec2 uv = vec2(atan(d.x, -d.z) / TAU + 0.5, acos(d.y) / PI);
	float nube = dot(textureLod(hdri, vec2(uv.x * 2.0, clamp(uv.y * 0.9, 0.0, 0.47)), 0.0).rgb, vec3(0.3, 0.5, 0.2));
	nube = clamp(nube, 0.0, 1.5) * smoothstep(-0.03, 0.16, d.y);
	float alto = smoothstep(-0.25, 0.75, d.y);
	vec3 col = mix(vec3(0.26, 0.17, 0.36), vec3(0.055, 0.045, 0.14), alto);
	col += mix(vec3(0.30, 0.13, 0.30), vec3(0.14, 0.13, 0.34), alto) * nube * 0.42;
	// El remolino
	vec3 o = normalize(OJO);
	vec3 x = normalize(cross(o, vec3(0.0, 1.0, 0.0)));
	vec3 y = cross(x, o);
	vec2 q = vec2(dot(d, x), dot(d, y)) * vec2(2.5, 1.35);
	float r = length(q) + (dot(d, o) < 0.0 ? 4.0 : 0.0);
	float a = atan(q.y, q.x) / TAU;
	float g = textureLod(ruido, vec2(a * 2.0 + r * 1.3, r * 0.5), 0.0).r * 0.6 + textureLod(ruido, vec2(a * 3.0 + r * 2.4, r * 1.1 + 0.3), 0.0).a * 0.4;
	float brazos = smoothstep(0.38, 0.72, g) * smoothstep(0.95, 0.12, r);
	col += vec3(0.62, 0.34, 1.0) * brazos * 0.75;
	col += vec3(1.0, 0.82, 0.95) * (pow(smoothstep(0.36, 0.0, r), 2.0) * 1.5 + smoothstep(0.9, 0.0, r) * 0.14);
	vec3 c = floor(d * 170.0);
	float e = azar(c);
	col += vec3(0.85, 0.85, 1.0) * step(0.9965, e) * smoothstep(0.0, 0.35, d.y) * (1.0 - clamp(brazos * 2.0, 0.0, 1.0)) * fract(e * 971.0);
	if (alba > 0.0) {                    // clarea por el norte: rosa abajo, oro donde estaba el ojo y azul arriba
		float norte = 0.5 - 0.5 * d.z / max(length(d.xz), 0.001);
		vec3 dia = mix(vec3(1.05, 0.56, 0.36), vec3(0.20, 0.27, 0.52), smoothstep(-0.05, 0.62, d.y));
		dia = mix(vec3(0.42, 0.33, 0.52), dia, 0.35 + 0.65 * norte) + vec3(0.95, 0.62, 0.42) * nube * 0.34 * (0.4 + norte);
		dia = dia * 0.84 + vec3(1.0, 0.72, 0.38) * pow(smoothstep(1.3, 0.0, r), 3.0) * 1.1;
		col = mix(col, dia, alba);
	}
	COLOR = col * energia;
}
