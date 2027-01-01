extends Node2D
# Efek saat pukulan monster mendarat (selain tebasan goblin/skeleton). Hanya gambar.
# Node anak dengan z_index 1 supaya tidak tertutup badan pemain.

func _init() -> void:
	z_index = 1

func _draw() -> void:
	var e = get_parent()
	if e.d == null: return
	# Monster ber-"arc" memakai swing, yang lain lunge.
	var left: float = e.swing if e.d.has("arc") else e.lunge
	if left <= 0.0: return
	var t: float = clampf(1.0 - left / e.SWING, 0.0, 1.0)
	if e.alt:  # serangan kedua bos
		if e.kind == "crystal_golem": _sweep(e.aim.angle(), t)
		else: _lance(e.aim, t)
		return
	match e.kind:
		"wolf": _bite(e.aim * 22.0 + Vector2(0, -4), t)
		"orc": _chop(e.aim * 34.0 + Vector2(0, 18), t)
		"slime": _splash(e.aim * 22.0 + Vector2(0, 8), t)
		"spider": _stab(e.aim * 24.0 + Vector2(0, 6), e.aim, t)
		"bat": _screech(e.aim * 20.0, e.aim, t)
		"stone_golem": _chop(e.aim * 36.0 + Vector2(0, 14), t)
		"crystal_golem": _shards(e.aim * 54.0 + Vector2(0, 22), t)
		"rift_lord": _burst(e.aim * 58.0 + Vector2(0, 22), t)

# Genangan dan cipratan lendir.
func _splash(at: Vector2, t: float) -> void:
	var fade := 1.0 - t * t
	draw_set_transform(at, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, lerpf(5.0, 16.0, t), Color(0.25, 0.8, 0.72, 0.6 * fade))
	draw_set_transform(Vector2.ZERO)
	for i in 8:
		var v := Vector2.from_angle(i * TAU / 8.0 + 0.2) * Vector2(1.0, 0.6)
		var p := at + v * lerpf(6.0, 24.0, t) - Vector2(0, sin(PI * t) * 10.0)
		draw_circle(p, lerpf(3.5, 1.5, t), Color(0.55, 0.95, 0.85, fade))

# Dua taring menusuk, lalu tetesan bisa.
func _stab(at: Vector2, dir: Vector2, t: float) -> void:
	var fade := 1.0 - maxf(0.0, t - 0.6) / 0.4
	var side := dir.orthogonal()
	var tip := at + dir * lerpf(-8.0, 6.0, minf(1.0, t * 2.5))
	for s in [-1.0, 1.0]:
		var base: Vector2 = tip - dir * 14.0 + side * s * 7.0
		draw_line(base, tip + side * s * 2.0, Color(0.13, 0.05, 0.16, fade), 4.0)
		draw_line(base, tip + side * s * 2.0, Color(0.95, 0.9, 1.0, fade), 2.0)
	if t > 0.35:
		for i in 6:
			var v := Vector2.from_angle(i * TAU / 6.0)
			draw_circle(at + v * lerpf(3.0, 16.0, t), lerpf(3.0, 1.0, t), Color(0.6, 0.95, 0.25, fade))

# Gelombang jeritan ke arah mangsa.
func _screech(at: Vector2, dir: Vector2, t: float) -> void:
	var mid := dir.angle()
	for i in 3:
		var k := t * 1.6 - i * 0.25
		if k <= 0.0 or k >= 1.0: continue
		draw_arc(at, 4.0 + 20.0 * k, mid - 0.9, mid + 0.9, 12, Color(0.95, 0.75, 1.0, 1.0 - k), 2.0)

# Sapuan kristal dari sisi kanan ke kiri: busur tebal, kristal mencuat, dan debu.
func _sweep(mid: float, t: float) -> void:
	var fade := 1.0 - t * t
	var from := mid + 1.4
	var end := from - 2.8 * minf(1.0, t * 1.8)
	draw_set_transform(Vector2(0, 14), 0.0, Vector2(1.0, 0.65))
	draw_arc(Vector2.ZERO, 66.0, end, from, 32, Color(0.1, 0.45, 0.62, 0.75 * fade), 26.0)
	draw_arc(Vector2.ZERO, 70.0, end, from, 32, Color(0.35, 0.82, 0.95, 0.9 * fade), 15.0)
	draw_arc(Vector2.ZERO, 78.0, end, from, 32, Color(0.95, 1.0, 1.0, fade), 4.0)
	draw_set_transform(Vector2.ZERO)
	var rise := sin(PI * minf(1.0, t * 1.1 + 0.15))
	for i in 7:
		var a := lerpf(from, mid - 1.4, i / 6.0)
		if a < end: continue
		var v := Vector2.from_angle(a) * Vector2(1.0, 0.65)
		var p := Vector2(0, 14) + v * 80.0
		var h := rise * (15.0 + 5.0 * (i % 3))
		draw_circle(p + v * 14.0 * t, lerpf(6.0, 2.0, t), Color(0.86, 0.76, 0.52, 0.8 * fade))
		draw_colored_polygon(PackedVector2Array([p + Vector2(-5, 2), p + Vector2(0, -h - 2.0), p + Vector2(5, 2)]), Color(0.45, 0.85, 0.98, fade))
		draw_line(p, p + Vector2(0, -h), Color(0.95, 1.0, 1.0, fade), 2.0)

# Semburan sihir lurus dari bola gabungan, meledak di ujungnya.
func _lance(dir: Vector2, t: float) -> void:
	var fade := 1.0 - t * t
	var side := dir.orthogonal()
	var from := dir * 40.0 + Vector2(0, -20)
	var to := dir * lerpf(60.0, 104.0, minf(1.0, t * 2.5)) + Vector2(0, -6)
	draw_line(from, to, Color(0.4, 0.08, 0.6, 0.7 * fade), lerpf(30.0, 10.0, t))
	draw_line(from, to, Color(0.82, 0.35, 1.0, 0.9 * fade), lerpf(20.0, 6.0, t))
	draw_line(from, to, Color(0.6, 1.0, 0.88, fade), lerpf(11.0, 3.0, t))
	draw_line(from, to, Color(1, 1, 1, fade), lerpf(4.0, 1.0, t))
	for i in 6:  # percikan berpilin di sepanjang sinar
		var k := fmod(i / 6.0 + t * 1.5, 1.0)
		var p := from.lerp(to, k) + side * sin(k * TAU * 2.0 + i) * 15.0
		draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), Color(0.75, 1.0, 0.92, fade))
	draw_circle(to, lerpf(12.0, 28.0, t), Color(0.75, 0.25, 0.95, 0.65 * fade))
	draw_arc(to, lerpf(12.0, 40.0, t), 0, TAU, 32, Color(0.9, 1.0, 0.95, fade), 3.0)
	for i in 8:
		var v := Vector2.from_angle(i * TAU / 8.0 + t)
		draw_line(to + v * (8.0 + 20.0 * t), to + v * (18.0 + 28.0 * t), Color(0.5, 1.0, 0.85, fade), 3.0)
	draw_circle(to, lerpf(11.0, 2.0, t), Color(1, 0.95, 1.0, fade))

# Retakan biru dan pecahan kristal mencuat dari tanah.
func _shards(at: Vector2, t: float) -> void:
	var fade := 1.0 - t * t
	var rise := sin(PI * minf(1.0, t * 1.2 + 0.1))
	for i in 8:
		var v := Vector2.from_angle(i * TAU / 8.0 + 0.2) * Vector2(1.0, 0.5)
		draw_line(at, at + v * (30.0 + 4.0 * (i % 3)), Color(0.55, 0.9, 1.0, fade), 2.0)
	for i in 7:
		var v := Vector2.from_angle(i * TAU / 7.0) * Vector2(1.0, 0.5)
		var p := at + v * (12.0 + 14.0 * t)
		var h := rise * (14.0 + 5.0 * (i % 3))
		draw_colored_polygon(PackedVector2Array([p + Vector2(-4, 0), p + Vector2(0, -h - 1.0), p + Vector2(4, 0)]), Color(0.45, 0.85, 0.98, fade))
		draw_line(p, p + Vector2(0, -h), Color(0.92, 1.0, 1.0, fade), 1.0)

# Ledakan sihir retakan.
func _burst(at: Vector2, t: float) -> void:
	var fade := 1.0 - t * t
	draw_circle(at, lerpf(8.0, 26.0, t), Color(0.75, 0.25, 0.95, 0.45 * fade))
	draw_arc(at, lerpf(10.0, 38.0, t), 0, TAU, 32, Color(0.85, 0.55, 1.0, fade), 3.0)
	for i in 10:
		var v := Vector2.from_angle(i * TAU / 10.0 + t)
		draw_line(at + v * (6.0 + 18.0 * t), at + v * (14.0 + 24.0 * t), Color(0.5, 1.0, 0.85, fade), 2.0)
	if t < 0.35:
		draw_circle(at, lerpf(10.0, 3.0, t / 0.35), Color(1, 0.95, 1.0, 0.9))

# Dua deret taring mengatup, lalu percikan.
func _bite(at: Vector2, t: float) -> void:
	var gap := lerpf(12.0, 1.0, minf(1.0, t * 2.0))
	var fade := 1.0 - maxf(0.0, t - 0.65) / 0.35
	var tooth := Color(1.0, 0.96, 0.85, fade)
	var edge := Color(0.13, 0.08, 0.04, fade)
	for side in [-1.0, 1.0]:
		for i in 4:
			var x := -9.0 + 6.0 * i
			var y: float = side * (gap + (3.0 if i == 0 or i == 3 else 0.0) * -0.5)
			var long := 8.0 if i == 0 or i == 3 else 5.0
			var shape := PackedVector2Array([at + Vector2(x - 2.5, y + side * 3), at + Vector2(x + 2.5, y + side * 3), at + Vector2(x, y + side * (3.0 - long))])
			draw_colored_polygon(shape, tooth)
			shape.append(shape[0])
			draw_polyline(shape, edge, 1.0)
	if t > 0.45:
		for i in 6:
			var v := Vector2.from_angle(i * TAU / 6.0 + 0.5)
			draw_line(at + v * (10.0 + 6.0 * t), at + v * (14.0 + 9.0 * t), Color(1, 0.9, 0.6, fade), 2.0)

# Retakan tanah, debu mengembang, dan serpihan batu di titik jatuhnya kapak.
func _chop(at: Vector2, t: float) -> void:
	var fade := 1.0 - t * t
	for i in 6:
		var v := Vector2.from_angle(i * TAU / 6.0 + 0.3) * Vector2(1.0, 0.5)
		var mid := at + v * 10.0 + v.orthogonal() * (3.0 if i % 2 == 0 else -3.0)
		draw_polyline(PackedVector2Array([at, mid, at + v * (18.0 + 3.0 * (i % 3))]), Color(0.16, 0.1, 0.05, fade), 2.0)
	for i in 10:
		var v := Vector2.from_angle(i * TAU / 10.0) * Vector2(1.0, 0.5)
		draw_circle(at + v * lerpf(8.0, 28.0, t), lerpf(5.0, 2.0, t), Color(0.86, 0.76, 0.52, 0.85 * fade))
	for i in 5:
		var x := (i - 2) * 8.0 * (0.4 + t)
		var up := sin(PI * t) * (10.0 + 4.0 * (i % 3))
		draw_rect(Rect2(at + Vector2(x - 1.5, -up - 1.5), Vector2(3, 3)), Color(0.45, 0.4, 0.28, fade))
	if t < 0.3:
		draw_circle(at + Vector2(0, -2), lerpf(5.0, 2.0, t / 0.3), Color(1, 0.95, 0.75, 0.8))
