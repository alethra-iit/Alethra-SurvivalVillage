shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D noise_tex : filter_linear, repeat_enable;

varying vec3 world_pos;

void vertex() {
	world_pos = VERTEX;
}

void fragment() {
	float x = floor(world_pos.x * 12.0) / 12.0;
	float n = textureLod(noise_tex, vec2(x / 3.0, (COLOR.r * 0.5 - TIME * 0.6)), 0.0).r;
	vec3 col = n > 0.6 ? vec3(0.92, 0.98, 1.0) : (n > 0.45 ? vec3(0.55, 0.85, 0.93) : vec3(0.30, 0.68, 0.84));
	if (COLOR.r + (n - 0.5) * 0.4 > 0.82 || COLOR.r < 0.06) {
		col = vec3(0.94, 0.98, 1.0); // buih di bibir dan di dasar
	}
	ALBEDO = col;
}
