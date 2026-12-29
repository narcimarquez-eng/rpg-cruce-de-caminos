shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// El dibujo de una vidriera caído en el suelo o en el agua
uniform sampler2D dibujo : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 trozo = vec4(0.0, 0.0, 0.5, 1.0);     // qué parte de la lámina
uniform vec3 tono : source_color = vec3(1.0);
uniform float fuerza = 0.0;
uniform float ondas = 0.0;
void fragment() {
	vec2 u = UV + ondas * 0.02 * vec2(sin(UV.y * 21.0 + TIME * 1.4), sin(UV.x * 17.0 + TIME * 1.1));
	vec2 b = smoothstep(vec2(0.0), vec2(0.12), u) * smoothstep(vec2(0.0), vec2(0.12), 1.0 - u);
	ALBEDO = textureLod(dibujo, trozo.xy + clamp(u, 0.01, 0.99) * trozo.zw, 2.0).rgb * tono * b.x * b.y * fuerza;
}
