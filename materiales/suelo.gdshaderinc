// Qué hay en cada punto del suelo. Lo comparten el terreno y la pradera: la hierba nace justo donde el suelo es de hierba.
// c: máscara de control; fino, medio: ruido a 9 y 41 m. Devuelve x hierba, y tierra (o arena), z roca, w empedrado.
// surco: 0-1 en las dos rodadas de los caminos de campo; borde: metros al centro del camino, con su ondulación.
uniform float arena = 0.0;        // 1: el alfa de la máscara es playa, y la capa de tierra es arena
uniform float mustio = 0.0;       // 1: hierba que no ha visto el sol
uniform float rodadas = 1.0;      // 1: fuera de los pueblos, los caminos son dos rodadas entre la hierba; 0: empedrados

vec4 reparto(vec4 c, vec4 fino, vec4 medio, out float surco, out float borde) {
	float d = c.r * 6.0 + (medio.g - 0.5) * 1.5 + (fino.a - 0.5) * 1.1;
	float campo = rodadas * (1.0 - smoothstep(0.15, 0.6, c.a * (1.0 - arena) + (fino.a - 0.5) * 0.3));
	vec4 w;
	w.w = (1.0 - smoothstep(0.9, 2.0, d)) * mix(0.35, 1.0, smoothstep(0.12, 0.42, medio.r + 0.3 * (fino.g - 0.5) + 0.06));
	w.w *= 1.0 - campo;
	float senda = 1.0 - smoothstep(1.5, 2.9, d);
	borde = c.r * 6.0 + (medio.g - 0.5) * 0.3;
	surco = campo * (1.0 - smoothstep(0.10, 0.42, abs(borde - 0.92) + (fino.a - 0.5) * 0.30));
	// Las rodadas van y vienen: aquí tierra pisada, más allá solo hierba tumbada
	senda = mix(senda, surco * mix(0.35, 0.80, smoothstep(0.30, 0.65, medio.b + 0.35 * (fino.r - 0.5))), campo);
	w.y = max(senda, 0.62 * smoothstep(0.80, 1.0, medio.b + 0.3 * (fino.a - 0.5)) * (1.0 - 0.6 * campo));
	w.y = max(w.y, 0.55 * c.a * smoothstep(0.35, 0.7, fino.r));
	w.y = mix(w.y, max(w.y, smoothstep(0.25, 0.75, c.a + (fino.r - 0.5) * 0.5)), arena);
	w.z = smoothstep(0.25, 0.75, c.g + (fino.a - 0.5) * 0.5);
	w.x = clamp(1.0 - max(w.y * 0.9, w.z), 0.0, 1.0);
	return w;
}

// Tono de la hierba según el bosque y las manchas grandes: verde fresco en el prado, más seca bajo los árboles
vec3 tono_hierba(float bosque, vec4 medio, vec4 macro) {
	vec3 t = mix(vec3(1.0), vec3(1.05, 0.80, 0.85), bosque * 0.8) * mix(0.74, 1.2, macro.r) * mix(0.85, 1.12, medio.r);
	t = mix(t, t * vec3(0.62, 0.44, 0.92), mustio);
	return mix(t, t * vec3(1.22, 1.02, 0.75), smoothstep(0.55, 1.0, macro.g));
}
