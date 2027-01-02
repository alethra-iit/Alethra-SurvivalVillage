shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;

uniform sampler2D noise_tex : filter_linear, repeat_enable;

varying vec3 world_pos;

void vertex() {
	world_pos = VERTEX;
}

void fragment() {
	vec2 p = (floor(world_pos.xz * 24.0) + 0.5) / 24.0;
	float a = textureLod(noise_tex, p / 6.0 + vec2(TIME * 0.03, TIME * 0.05), 0.0).r;
	float b = textureLod(noise_tex, p / 3.5 - vec2(TIME * 0.04, -TIME * 0.02), 0.0).r;
	float depth = COLOR.r;
	vec3 shallow = COLOR.g > 0.5 ? vec3(0.36, 0.77, 0.86) : vec3(0.35, 0.74, 0.80);
	vec3 deep = COLOR.g > 0.5 ? vec3(0.17, 0.57, 0.77) : vec3(0.20, 0.50, 0.73);
	vec3 col = mix(shallow, deep, clamp(depth * 1.4, 0.0, 1.0));
	if (a + b > 1.18) {
		col += 0.14; // riak
	}
	float foam = depth + (b - 0.5) * 0.12;
	if (foam < 0.045) {
		col = vec3(0.90, 0.97, 0.98);
	}
	ALBEDO = col;
	ALPHA = mix(0.75, 0.95, clamp(depth * 2.0, 0.0, 1.0));
}
