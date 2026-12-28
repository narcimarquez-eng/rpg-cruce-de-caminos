// Balanceo común a hojas y corteza, para que nunca se separen. w: posición en el mundo; h: altura sobre la base.
vec3 viento(vec3 w, float h) {
	float f = TIME * 0.9 + (w.x + w.z) * 0.08;
	float k = 0.0011 * h * h;
	return vec3(sin(f) + 0.4 * sin(f * 2.3 + 1.0), 0.0, 0.6 * cos(f * 0.8)) * min(k, 0.35);
}
// Fundido de un nivel de detalle a otro con una trama de puntos. tramo: aparece x-y, desaparece z-w (metros)
bool oculto(vec4 tramo, float d, vec2 px) {
	float r = fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715))));
	return r >= smoothstep(tramo.x, tramo.y, d) && tramo.y > 0.0 || r < smoothstep(tramo.z, tramo.w, d);
}
