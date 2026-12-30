extends RefCounted
# Senjata di tangan pemain dan animasinya. t: 0..1 selama serangan, 1 = diam.

static func paint(p, type, t):
	var a = p.face.angle()
	var busy = t < 1.0
	match type:
		"sword":
			var ang = a + (lerpf(-1.3, 1.3, t) if busy else 0.9)
			var v = Vector2.from_angle(ang)
			p.draw_line(v * 10, v * 34, Color("dfe3ea"), 4)
			p.draw_line(v * 10 + v.orthogonal() * 5, v * 10 - v.orthogonal() * 5, Color("8a6236"), 3)
			if busy: p.draw_arc(Vector2.ZERO, 34, a - 1.3, ang, 12, Color(1, 1, 1, 0.7), 5)
		"spear":
			var v = p.face
			var push = sin(t * PI) * 48 if busy else 0.0
			var side = v.orthogonal() * (0.0 if busy else 10.0)
			p.draw_line(side - v * 12 + v * push, side + v * (36 + push), Color("a9713f"), 3)
			p.draw_colored_polygon([side + v * (48 + push), side + v * (34 + push) + v.orthogonal() * 5,
				side + v * (34 + push) - v.orthogonal() * 5], Color("dfe3ea"))
		"bow":
			var v = p.face
			var pull = (1.0 - t) * 10 if busy else 0.0
			p.draw_arc(v * 8, 14, a - 1.2, a + 1.2, 12, Color("a9713f"), 3)
			var top = v * 8 + Vector2.from_angle(a - 1.2) * 14
			var low = v * 8 + Vector2.from_angle(a + 1.2) * 14
			var mid = (top + low) / 2 - v * pull
			p.draw_polyline([top, mid, low], Color.WHITE, 1)
		_:
			if busy: p.draw_arc(Vector2.ZERO, 34, a - 1, a + 1, 12, Color.WHITE, 5)
