shader_type canvas_item;
render_mode blend_mul, unshaded;

uniform vec3 tint = vec3(1.0);
uniform vec2 view = vec2(1280.0, 720.0);
uniform vec4 spots[16]; // x, y, radius (piksel layar), kekuatan
uniform int count = 0;

void fragment() {
	vec2 p = UV * view;
	float light = 0.0;
	for (int i = 0; i < count; i++) {
		float d = distance(p, spots[i].xy) / spots[i].z;
		light = max(light, spots[i].w * (1.0 - smoothstep(0.2, 1.0, d)));
	}
	COLOR = vec4(mix(tint, vec3(1.0, 0.92, 0.74), light), 1.0);
}
