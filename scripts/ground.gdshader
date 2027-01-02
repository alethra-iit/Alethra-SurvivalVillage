shader_type spatial;
render_mode unshaded;

uniform sampler2D grass_tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D road_tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform vec2 ends[4];
uniform int road_count = 0;
uniform sampler2D shadow_tex : filter_linear, repeat_disable;
uniform float map_half = 20.0;
uniform float shadow_strength = 1.0; // bayangan jatuh; 0 di malam hari

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = VERTEX;
	world_normal = NORMAL;
}

void fragment() {
	vec2 p = (floor(world_pos.xz * 48.0) + 0.5) / 48.0; // seukuran piksel sprite
	float d = 1000.0;
	for (int i = 0; i < road_count; i++) {
		vec2 e = ends[i];
		float t = clamp(dot(p, e) / dot(e, e), 0.0, 1.0);
		d = min(d, distance(p, e * t));
	}
	d += (textureLod(noise_tex, p / 5.0, 0.0).r - 0.5) * 1.3; // tepi tidak rata
	vec2 uv = world_pos.xz / 8.0;
	vec3 col = texture(grass_tex, uv).rgb;
	float patch_n = textureLod(noise_tex, p / 23.0, 0.0).r;
	col *= patch_n > 0.62 ? 1.12 : (patch_n < 0.36 ? 0.87 : 1.0);
	if (d < 1.2) {
		col = texture(road_tex, uv).rgb;
		if (d > 1.16) {
			col *= 0.9; // tepi tanah tipis
		}
	} else if (d < 1.24) {
		col *= 0.86; // bibir rumput tipis
	}
	vec3 light = normalize(vec3(-0.5, 0.75, -0.35));
	col *= clamp(1.0 + (dot(normalize(world_normal), light) - light.y) * 0.6, 0.75, 1.2);
	// Bayangan menggelapkan warna ground (sedikit keunguan), teksturnya tetap terlihat.
	vec2 sh = texture(shadow_tex, world_pos.xz / (map_half * 2.0) + 0.5).rg;
	float s = max(sh.r * shadow_strength, sh.g);
	col *= mix(vec3(1.0), vec3(0.36, 0.38, 0.56), s);
	ALBEDO = col;
}
