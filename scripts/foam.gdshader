shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;

uniform sampler2D noise_tex : filter_linear, repeat_enable;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = floor(world_pos.xz * 16.0) / 16.0;
	float n = textureLod(noise_tex, p / 1.6 + vec2(0.0, -TIME * 0.12), 0.0).r;
	float m = textureLod(noise_tex, p / 0.7 + vec2(TIME * 0.07, -TIME * 0.2), 0.0).r;
	// UV.y 0 = dekat tebing; buih menipis ke laut dan ke samping
	float fade = (1.0 - smoothstep(0.25, 1.0, UV.y)) * (1.0 - smoothstep(0.3, 0.5, abs(UV.x - 0.5)));
	float a = step(mix(0.78, 0.50, fade), n * 0.35 + m * 0.65) * step(0.02, fade);
	ALBEDO = vec3(0.90, 0.96, 0.99);
	ALPHA = a * 0.92;
}
