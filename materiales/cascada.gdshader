shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;
// Lámina de la cascada. UV en metros: x a lo ancho, y hacia abajo. `anda` 0: el agua quieta, como vidrio; 1: cayendo.
uniform sampler2D agua : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float anda = 0.0;
varying vec3 sitio;

void vertex() {
	sitio = VERTEX;
	VERTEX.z += anda * 0.10 * sin(UV.y * 1.7 - TIME * 9.0 + UV.x * 2.0) * smoothstep(0.5, 5.0, UV.y);
}

void fragment() {
	float t = TIME * anda;
	float caida = pow(max(UV.y, 0.0), 0.85);                          // al caer se estira
	float hebra = texture(agua, vec2(UV.x * 0.55, caida * 0.10 - t * 0.55)).g;
	float fina = texture(agua, vec2(UV.x * 1.4 + 0.3, caida * 0.16 - t * 0.85)).g;
	float velo = texture(agua, vec2(UV.x * 0.21 + 0.6, caida * 0.05 - t * 0.30)).g;
	float espuma = smoothstep(0.30, 0.85, hebra * 0.55 + fina * 0.45 + 0.22 * velo + 0.02 * UV.y);
	float borde = smoothstep(0.0, 0.9, UV.x + 0.5 * (hebra - 0.5)) * smoothstep(0.0, 0.9, 5.4 + UV.y * 0.13 - UV.x + 0.5 * (fina - 0.5));
	vec3 vidrio = mix(vec3(0.16, 0.42, 0.50), vec3(0.42, 0.72, 0.80), hebra);
	vec3 n = vec3((texture(agua, vec2(UV.x * 0.35, caida * 0.12 - t * 0.5)).ba - 0.5) * vec2(1.3, 0.5), 1.0);
	ALBEDO = mix(vidrio, vec3(0.90, 0.95, 0.97), espuma * mix(0.55, 1.0, anda));
	ALPHA = borde * clamp(mix(0.50, 0.40, anda) + espuma * 0.75, 0.0, 0.97);
	NORMAL = normalize(NORMAL * (FRONT_FACING ? 1.0 : 1.0) + TANGENT * n.x * 0.5 + BINORMAL * n.y * 0.5);
	ROUGHNESS = mix(0.06, 0.55, espuma * anda + 0.12);
	SPECULAR = 0.6;
	EMISSION = ALBEDO * mix(0.10, 0.05, anda);
}
