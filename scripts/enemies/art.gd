extends RefCounted
# Gambar monster lewat kode.

static func paint(e):
	var d = e.d
	var r = float(d.size)
	var col = Color(d.col)
	# Ancang-ancang: lingkaran merah yang membesar = serangan akan datang.
	if e.state == "attack":
		var f = 1.0 - clampf(e.windup / d.windup, 0, 1)
		e.draw_circle(Vector2.ZERO, d.range, Color(1, 0.2, 0.1, 0.12 + 0.2 * f))
		e.draw_arc(Vector2.ZERO, d.range * f, 0, TAU, 24, Color(1, 0.3, 0.2), 2)
	match e.kind:
		"skeleton":
			e.draw_rect(Rect2(-6, 0, 12, 14), col.darkened(0.15))
			for y in [3, 7, 11]: e.draw_line(Vector2(-7, y), Vector2(7, y), Color("3a3a3a"), 1.5)
			e.draw_circle(Vector2(0, -6), 9, col)
		"orc":
			e.draw_circle(Vector2.ZERO, r, col)
			e.draw_rect(Rect2(-r, 4, r * 2, 8), Color("5a3a22"))
			for x in [-6, 6]: e.draw_line(Vector2(x, 2), Vector2(x, -5), Color("f0ead0"), 3)
		"spider":
			for x in [-1, 1]:
				for y in [-7, 0, 7]: e.draw_line(Vector2.ZERO, Vector2(x * (r + 7), y + 4), col.darkened(0.2), 2)
			e.draw_circle(Vector2(0, 3), r * 0.8, col)
			e.draw_circle(Vector2(0, -5), r * 0.55, col.lightened(0.15))
		"bat":
			for x in [-1, 1]:
				e.draw_colored_polygon([Vector2(x * 4, -4), Vector2(x * 24, -12), Vector2(x * 17, 0), Vector2(x * 20, 8), Vector2(x * 5, 4)], col.darkened(0.2))
			e.draw_circle(Vector2.ZERO, r * 0.75, col)
		"stone_golem":
			e.draw_rect(Rect2(-r, -r * 0.8, r * 2, r * 1.7), col)
			for x in [-r - 6, r - 2]: e.draw_rect(Rect2(x, -4, 8, 18), col.darkened(0.2))
		"crystal_golem": _boss(e, r, col)
		_:
			e.draw_circle(Vector2.ZERO, r, col)
	var eyes = Color("c03020") if e.kind in ["skeleton", "orc", "spider", "bat", "crystal_golem"] else Color.BLACK
	for x in [-4, 4]: e.draw_circle(Vector2(x, -7 if e.kind == "skeleton" else -3), 2, eyes)
	e.draw_rect(Rect2(-14, -r - 9, 28.0 * max(e.hp, 0) / e.max_hp, 4), Color.RED)
	if e.show_ai:
		e.draw_string(ThemeDB.fallback_font, Vector2(-30, r + 14), e.state, HORIZONTAL_ALIGNMENT_CENTER, 60, 11)
		e.draw_arc(Vector2.ZERO, e.sight(), 0, TAU, 48, Color(1, 1, 0, 0.25), 1)

static func _boss(e, r: float, col: Color):
	if e.slam_t > 0.0:
		var at: Vector2 = e.slam_at - e.position
		var reach := float(e.d.boss.slam_radius)
		var f := 1.0 - clampf(e.slam_t / float(e.d.boss.slam_windup), 0, 1)
		e.draw_circle(at, reach, Color(1, 0.2, 0.5, 0.15 + 0.25 * f))
		e.draw_arc(at, reach * f, 0, TAU, 32, Color("ff4a9a"), 3)
		e.draw_arc(at, reach, 0, TAU, 32, Color("ff4a9a"), 2)
	var body := col.lerp(Color("ff6a9a"), 0.55) if e.enraged() else col
	e.draw_rect(Rect2(-r, -r * 0.6, r * 2, r * 1.5), body.darkened(0.3))
	for x in [-r - 12, r - 4]: e.draw_rect(Rect2(x, -8, 16, 36), body.darkened(0.45))
	for spike in [Vector2(-22, -18), Vector2(0, -30), Vector2(22, -18)]:
		e.draw_colored_polygon([spike + Vector2(-9, 8), spike + Vector2(0, -20), spike + Vector2(9, 8)], body.lightened(0.25))
	e.draw_circle(Vector2(0, 14), 9, Color("ff7ad0"))
