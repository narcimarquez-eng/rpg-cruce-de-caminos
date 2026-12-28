shader_type spatial;
#include "viento.gdshaderinc"
uniform sampler2D corteza : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tramo = vec4(0.0, 0.0, 9000.0, 9001.0);
varying float dist;
void vertex() {
	vec3 base = MODEL_MATRIX[3].xyz;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	dist = distance(base.xz, CAMERA_POSITION_WORLD.xz);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w + viento(w, w.y - base.y), 1.0)).xyz;
}
void fragment() {
	if (oculto(tramo, dist, FRAGCOORD.xy)) discard;
	vec3 c = texture(corteza, UV).rgb;
	ALBEDO = c * COLOR.rgb * 0.8;
	ROUGHNESS = 0.95 - 0.2 * c.g;
	SPECULAR = 0.2;
}
