shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
#include "viento.gdshaderinc"
uniform sampler2D hojas : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 tramo = vec4(0.0, 0.0, 9000.0, 9001.0);
uniform vec3 tinte : source_color = vec3(1.0);
varying float dist;
varying vec3 n_copa;
void vertex() {
	vec3 base = MODEL_MATRIX[3].xyz;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	dist = distance(base.xz, CAMERA_POSITION_WORLD.xz);
	vec3 o = viento(w, w.y - base.y);
	o.y += 0.05 * sin(TIME * 2.1 + w.x * 1.7 + w.z * 1.3);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w + o, 1.0)).xyz;
	n_copa = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec4 c = texture(hojas, UV);
	float mip = max(0.0, log2(max(length(dFdx(UV)), length(dFdy(UV))) * 1024.0));
	if (c.a * (1.0 + mip * 0.28) < 0.45 || oculto(tramo, dist, FRAGCOORD.xy)) discard;
	// Las ramas pegadas a la cámara se deshacen para no tapar al personaje
	if (fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) > smoothstep(1.2, 3.6, -VERTEX.z)) discard;
	ALBEDO = c.rgb * COLOR.rgb * tinte;
	NORMAL = normalize(n_copa);      // normal de la copa, no de la lámina: volumen suave
	ROUGHNESS = 0.85;
	SPECULAR = 0.15;
	AO = mix(0.8, 1.0, COLOR.g);
	BACKLIGHT = c.rgb * COLOR.rgb * tinte;
	EMISSION = ALBEDO * 0.05;       // el lado en sombra no se queda negro: la copa deja pasar algo de cielo
}
