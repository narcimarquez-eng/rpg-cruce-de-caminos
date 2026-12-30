shader_type spatial;
render_mode cull_disabled, world_vertex_coords, diffuse_lambert_wrap;
#include "viento.gdshaderinc"
// Silueta que gira hacia la cámara, con normales abombadas para que reciba la luz como una copa.
uniform sampler2D silueta : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 tamano = vec2(11.0, 18.0);
uniform vec4 tramo = vec4(0.0, 0.0, 9000.0, 9001.0);
uniform vec3 tinte : source_color = vec3(1.0);
varying float dist;
varying vec3 der;
varying vec3 fre;
void vertex() {
	vec3 b = MODEL_MATRIX[3].xyz;
	vec3 c = CAMERA_POSITION_WORLD - b;
	dist = length(c.xz);
	fre = normalize(vec3(c.x, 0.0, c.z));
	der = vec3(fre.z, 0.0, -fre.x);
	float e = length(MODEL_MATRIX[1].xyz);
	VERTEX = b + (der * (UV.x - 0.5) * tamano.x + vec3(0.0, (1.0 - UV.y) * tamano.y, 0.0)) * e;
	if (fract(b.x * 3.7) > 0.5) UV.x = 1.0 - UV.x;
}
void fragment() {
	vec4 c = texture(silueta, UV);
	float mip = max(0.0, log2(length(dFdy(UV)) * 512.0));
	if (c.a * (1.0 + mip * 0.2) < 0.42 || oculto(tramo, dist, FRAGCOORD.xy)) discard;
	float s = (UV.x - 0.5) * 1.7;
	vec3 n = normalize(der * s + fre * 0.6 + vec3(0.0, 0.6, 0.0));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = c.rgb * COLOR.rgb * tinte * 0.75;      // sin sombras propias: se compensa
	ROUGHNESS = 0.95;
	SPECULAR = 0.05;
	BACKLIGHT = c.rgb * tinte * 0.08;
}
