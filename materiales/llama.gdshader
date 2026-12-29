shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
// Llamas en láminas que miran a la cámara. `anda` 0: paradas, como de vidrio; 1: ardiendo. INSTANCE_CUSTOM: x azar, y fuerza (0 apagada).
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float anda = 0.0;
varying float suerte;
varying float fuerza;

void vertex() {
	suerte = INSTANCE_CUSTOM.x;
	fuerza = INSTANCE_CUSTOM.y;
	vec3 c = MODEL_MATRIX[3].xyz;
	vec2 e = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz)) * mix(0.35, 1.0, fuerza) * step(0.02, fuerza);
	vec3 f = CAMERA_POSITION_WORLD - c;
	vec3 lado = normalize(vec3(f.z, 0.0, -f.x) + 0.0001);
	vec3 w = c + lado * VERTEX.x * e.x + vec3(0.0, VERTEX.y * e.y, 0.0) + normalize(f) * 0.15;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}

void fragment() {
	float t = TIME * anda + suerte * 37.0;
	vec2 u = vec2(UV.x, 1.0 - UV.y);                                 // y hacia arriba
	float lame = texture(ruido, vec2(u.x * 0.55 + suerte, u.y * 0.42 - t * 0.85)).r - 0.5;
	float fino = texture(ruido, vec2(u.x * 1.3 + suerte * 3.0, u.y * 0.9 - t * 1.6)).a - 0.5;
	float x = (u.x - 0.5) * 2.0 + (lame * 1.3 + fino * 0.45) * u.y;
	float ancho = mix(0.62, 0.0, pow(u.y, 0.8)) * (1.0 + 0.6 * sin(u.y * 5.0 + suerte * 6.0) * 0.3);
	float d = ancho - abs(x) + (lame + fino * 0.6) * 0.38 * (0.3 + u.y);
	float forma = smoothstep(0.0, 0.16, d) * smoothstep(1.0, 0.72, u.y) * smoothstep(0.0, 0.06, u.y);
	float nucleo = smoothstep(0.03, 0.42, d) * (1.0 - u.y * 0.55);
	float filo = smoothstep(0.0, 0.05, d) * (1.0 - smoothstep(0.05, 0.13, d));   // paradas, el canto brilla como un cristal
	vec3 col = mix(vec3(0.72, 0.10, 0.01), vec3(1.0, 0.46, 0.05), smoothstep(0.0, 0.45, nucleo));
	col = mix(col, vec3(1.0, 0.86, 0.42), smoothstep(0.35, 0.80, nucleo));
	col += filo * (1.0 - anda) * vec3(0.55, 0.40, 0.25);
	ALBEDO = col * 1.25;
	ALPHA = forma * mix(0.72, 0.85, nucleo) * smoothstep(0.02, 0.3, fuerza);
}
