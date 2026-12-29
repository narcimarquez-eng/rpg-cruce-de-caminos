shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// El mar de niebla bajo la Escalera: opaco, para que nada de lo que tapa cueste. A lo lejos se funde con el cielo.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float luz = 1.0;
varying vec3 w;

void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = w.xz;
	float a = texture(ruido, p / 130.0 + TIME * vec2(0.0030, 0.0018)).r;
	float b = texture(ruido, p / 57.0 - TIME * vec2(0.0042, -0.0025) + a * 0.22).a;
	float n = smoothstep(0.10, 1.0, a * 0.55 + b * 0.5);
	vec3 col = mix(vec3(0.075, 0.045, 0.125), vec3(0.26, 0.17, 0.38), n);
	col += vec3(0.42, 0.22, 0.70) * smoothstep(0.72, 1.0, n) * 0.28;
	float lejos = length(p - CAMERA_POSITION_WORLD.xz);
	col = mix(col, vec3(0.19, 0.125, 0.27), smoothstep(60.0, 330.0, lejos));
	ALBEDO = col * luz;
}
