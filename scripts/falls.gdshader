shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, cull_disabled;

// Satu corak untuk arus deras dan jatuhan, jadi tidak ada sambungan di bibir.
// COLOR.r = jarak jatuh (0 bibir, 1 dasar), COLOR.g = penguatan arus (0 hulu, 1 bibir),
// COLOR.b = jarak dari sisi tirai (0 tepi, 1 tengah).
uniform sampler2D noise_tex : filter_linear, repeat_enable;

void fragment() {
	vec2 p = floor(UV * 16.0) / 16.0;
	float t = COLOR.r;
	float f = COLOR.g;
	float n = textureLod(noise_tex, vec2(p.x / 2.2, p.y / 9.0 - TIME * 0.28), 0.0).r;
	float m = textureLod(noise_tex, vec2(p.x / 0.9 + 0.37, p.y / 5.0 - TIME * 0.5), 0.0).r;
	float s = n * 0.6 + m * 0.4 + t * t * 0.22;
	vec3 col = mix(vec3(0.22, 0.62, 0.80), vec3(0.55, 0.85, 0.93), step(0.47, s));
	col = mix(col, vec3(0.94, 0.98, 1.0), step(0.60, s));
	// di hulu hanya garis arus; makin dekat bibir makin penuh
	float streak = step(0.47, s + f * f * 0.12) * smoothstep(0.0, 0.5, f);
	ALBEDO = col;
	// sisi tirai pecah menjadi serat dan butiran air, bukan garis lurus
	float rag = textureLod(noise_tex, vec2(p.x / 0.8, p.y / 4.0 - TIME * 0.6), 0.0).r;
	float edge = COLOR.b + (rag - 0.5) * 1.2;
	if (COLOR.b < 0.55 && edge < 0.45) {
		col = vec3(0.94, 0.98, 1.0);
	}
	ALPHA = max(streak * 0.9, smoothstep(0.65, 1.0, f)) * step(0.25, edge);
}
