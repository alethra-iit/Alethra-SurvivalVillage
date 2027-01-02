shader_type spatial;
render_mode unshaded;

uniform sampler2D grass_tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D road_tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D sand_tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D rock_tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D color_tex : source_color, filter_linear, repeat_disable;
uniform sampler2D mask_tex : filter_linear, repeat_disable;
uniform vec3 ref_color : source_color;
uniform vec2 data_origin;
uniform vec2 data_size;
uniform sampler2D shadow_tex : filter_linear, repeat_disable, hint_default_black;
uniform vec2 shadow_origin;
uniform float shadow_size = 32.0;
uniform float shadow_strength = 1.0; // bayangan jatuh; 0 di malam hari

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = VERTEX;
	world_normal = NORMAL;
}

void fragment() {
	vec2 p = (floor(world_pos.xz * 48.0) + 0.5) / 48.0; // seukuran piksel sprite
	vec2 data_uv = (world_pos.xz - data_origin + 0.5) / data_size;
	vec4 m = texture(mask_tex, data_uv);
	float rough = textureLod(noise_tex, p / 5.0, 0.0).r - 0.5; // tepi tidak rata
	vec2 uv = world_pos.xz / 8.0;
	vec3 col = texture(grass_tex, uv).rgb * (texture(color_tex, data_uv).rgb / ref_color);
	float patch_n = textureLod(noise_tex, p / 23.0, 0.0).r;
	col *= patch_n > 0.62 ? 1.12 : (patch_n < 0.36 ? 0.87 : 1.0);
	if (m.g + rough * 0.8 > 0.5) {
		col = texture(sand_tex, uv).rgb;
		// pasir basah: tipis, memudar ke arah darat, tepinya tidak rata
		float wet = 1.0 - smoothstep(-3.17, -3.06, world_pos.y + rough * 0.14);
		col *= mix(1.0, 0.92, floor(wet * 3.0 + 0.5) / 3.0);
	}
	float d = m.r * 8.0 + rough * 1.3;
	if (d < 1.2) {
		col = texture(road_tex, uv).rgb;
		if (d > 1.16) {
			col *= 0.9; // tepi tanah tipis
		}
	} else if (d < 1.24) {
		col *= 0.86; // bibir rumput tipis
	}
	vec3 n = normalize(world_normal);
	if (n.y + rough * 0.18 < 0.78 || m.b + rough > 0.55) {
		// Tebing: tekstur batu diproyeksikan dari samping agar tidak melar.
		vec2 side = n.y < 0.8 ? vec2(world_pos.x + world_pos.z * 0.5, world_pos.y * 1.6 - world_pos.z * 0.3) : world_pos.xz;
		col = texture(rock_tex, side / 8.0).rgb;
		if (n.y < 0.6 && fract(world_pos.y * 0.9 + rough) < 0.14) {
			col *= 0.72; // lapisan batuan
		}
	}
	if (world_pos.y + rough * 4.0 > 10.0 && n.y > 0.45) {
		col = vec3(0.92, 0.94, 0.97) * (rough > 0.05 ? 1.0 : 0.94);
	}
	vec3 light = normalize(vec3(-0.5, 0.75, -0.35));
	col *= clamp(1.0 + (dot(n, light) - light.y) * 0.6, 0.62, 1.25);
	// Bayangan menggelapkan warna ground (sedikit keunguan), teksturnya tetap terlihat.
	vec2 sh = texture(shadow_tex, (world_pos.xz - shadow_origin) / shadow_size).rg;
	float s = max(sh.r * shadow_strength, sh.g);
	col *= mix(vec3(1.0), vec3(0.36, 0.38, 0.56), s);
	ALBEDO = col;
}
