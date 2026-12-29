shader_type spatial;
// Cristal oscuro que se bebe la luz: cada cara con su tono, más encendido hacia la punta y en los bordes.
varying float alto;

void vertex() {
	alto = VERTEX.y;
}

void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	n *= sign(dot(n, VIEW) + 1e-4);
	vec3 w = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz;
	float cara = fract(sin(dot(floor(w * 6.0 + 0.5), vec3(12.99, 78.23, 37.72))) * 43758.5);
	float borde = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.0);
	float sube = smoothstep(0.7, 3.0, alto);
	NORMAL = n;
	ALBEDO = mix(vec3(0.05, 0.02, 0.12), vec3(0.22, 0.09, 0.42), cara);
	ROUGHNESS = 0.12;
	SPECULAR = 0.8;
	EMISSION = vec3(0.40, 0.13, 0.85) * (0.05 + 0.30 * sube * (0.4 + cara) + 0.7 * borde);
}
