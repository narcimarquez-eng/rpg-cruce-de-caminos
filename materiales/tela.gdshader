shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
#include "viento.gdshaderinc"
// Lienzo tendido: tinte por pieza, tejido de lino de cerca y luz que lo atraviesa. COLOR: sombra cocida en los pliegues
uniform sampler2D tinte : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D tejido : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relieve : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float alto = 2.62;
varying float cae;
void vertex() {
	cae = max(alto - VERTEX.y, 0.0);
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += (inverse(MODEL_MATRIX) * vec4(viento(w * 3.0, cae * 6.5), 0.0)).xyz;
}
void fragment() {
	vec4 t = texture(tinte, UV);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	vec2 u = vec2(UV.x * 8.0, UV.y * 2.4) * 3.2;
	ALBEDO = t.rgb * mix(vec3(0.44), texture(tejido, u).rgb, 0.6) * 2.1 * COLOR.rgb;
	NORMAL_MAP = texture(relieve, u).rgb;
	NORMAL_MAP_DEPTH = 0.45;
	ROUGHNESS = 0.92;
	SPECULAR = 0.15;
	BACKLIGHT = t.rgb * 0.55;
}
