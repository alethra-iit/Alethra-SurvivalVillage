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
		_:
			e.draw_circle(Vector2.ZERO, r, col)
	var eyes = Color("c03020") if e.kind in ["skeleton", "orc"] else Color.BLACK
	for x in [-4, 4]: e.draw_circle(Vector2(x, -7 if e.kind == "skeleton" else -3), 2, eyes)
	e.draw_rect(Rect2(-14, -r - 9, 28.0 * max(e.hp, 0) / e.max_hp, 4), Color.RED)
	if e.show_ai:
		e.draw_string(ThemeDB.fallback_font, Vector2(-30, r + 14), e.state, HORIZONTAL_ALIGNMENT_CENTER, 60, 11)
		e.draw_arc(Vector2.ZERO, e.sight(), 0, TAU, 48, Color(1, 1, 0, 0.25), 1)
