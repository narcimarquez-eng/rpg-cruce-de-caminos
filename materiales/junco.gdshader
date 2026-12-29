shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
#include "viento.gdshaderinc"
uniform vec3 tono : source_color = vec3(0.3, 0.4, 0.15);
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = max(VERTEX.y, 0.0);
	VERTEX += (inverse(MODEL_MATRIX) * vec4(viento(w, h * 9.0), 0.0)).xyz * 0.9;
}
void fragment() {
	ALBEDO = tono * COLOR.rgb;
	ROUGHNESS = 0.8;
	SPECULAR = 0.2;
	BACKLIGHT = tono * 0.35;
}
