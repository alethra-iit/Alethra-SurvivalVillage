extends RefCounted
# Menggambar ikon item sederhana lewat kode (tanpa aset eksternal).

static func draw_icon(c: CanvasItem, r: Rect2, icon_id: String):
	var cx = r.position.x + r.size.x * 0.5
	var cy = r.position.y + r.size.y * 0.5
	var ctr = Vector2(cx, cy)
	var s = minf(r.size.x, r.size.y) * 0.42
	match icon_id:
		"wood":
			c.draw_rect(Rect2(cx - s * 0.9, cy - s * 0.35, s * 1.8, s * 0.7), Color("7a4e26"))
			c.draw_rect(Rect2(cx - s * 0.85, cy - s * 0.12, s * 1.7, s * 0.18), Color("946438"))
			c.draw_circle(Vector2(cx + s * 0.75, cy), s * 0.35, Color("c49a6c"))
			c.draw_circle(Vector2(cx + s * 0.75, cy), s * 0.15, Color("8a5d32"))
		"stone":
			var pts = PackedVector2Array([
				Vector2(cx - s * 0.8, cy + s * 0.45),
				Vector2(cx - s * 0.65, cy - s * 0.4),
				Vector2(cx - s * 0.05, cy - s * 0.75),
				Vector2(cx + s * 0.7, cy - s * 0.3),
				Vector2(cx + s * 0.82, cy + s * 0.45)
			])
			c.draw_colored_polygon(pts, Color("8b909a"))
			c.draw_colored_polygon(PackedVector2Array([
				Vector2(cx - s * 0.5, cy - s * 0.3),
				Vector2(cx - s * 0.05, cy - s * 0.62),
				Vector2(cx + s * 0.35, cy - s * 0.25),
				Vector2(cx - s * 0.1, cy - s * 0.05)
			]), Color("b4bac4"))
		"food":
			c.draw_circle(Vector2(cx - s * 0.2, cy + s * 0.05), s * 0.6, Color("d97a3a"))
			c.draw_rect(Rect2(cx + s * 0.1, cy - s * 0.15, s * 0.75, s * 0.3), Color("e6dec8"))
			c.draw_circle(Vector2(cx + s * 0.8, cy - s * 0.12), s * 0.16, Color("e6dec8"))
			c.draw_circle(Vector2(cx + s * 0.8, cy + s * 0.12), s * 0.16, Color("e6dec8"))
			c.draw_circle(Vector2(cx - s * 0.35, cy - s * 0.12), s * 0.16, Color("f0a065"))
		"leather":
			var lp = PackedVector2Array([
				Vector2(cx - s * 0.7, cy - s * 0.65),
				Vector2(cx, cy - s * 0.45),
				Vector2(cx + s * 0.7, cy - s * 0.65),
				Vector2(cx + s * 0.55, cy),
				Vector2(cx + s * 0.75, cy + s * 0.65),
				Vector2(cx, cy + s * 0.48),
				Vector2(cx - s * 0.75, cy + s * 0.65),
				Vector2(cx - s * 0.55, cy)
			])
			c.draw_colored_polygon(lp, Color("a66b38"))
			c.draw_line(Vector2(cx, cy - s * 0.4), Vector2(cx, cy + s * 0.42), Color("70431d"), 2.0)
		"herb":
			c.draw_colored_polygon(PackedVector2Array([
				Vector2(cx, cy - s * 0.85),
				Vector2(cx + s * 0.6, cy - s * 0.1),
				Vector2(cx, cy + s * 0.65),
				Vector2(cx - s * 0.6, cy - s * 0.1)
			]), Color("46b35b"))
			c.draw_line(Vector2(cx, cy - s * 0.6), Vector2(cx, cy + s * 0.85), Color("246b31"), 2.5)
			c.draw_line(Vector2(cx, cy - s * 0.1), Vector2(cx - s * 0.32, cy - s * 0.3), Color("88e096"), 1.5)
			c.draw_line(Vector2(cx, cy + s * 0.1), Vector2(cx + s * 0.32, cy - s * 0.1), Color("88e096"), 1.5)
		"iron_ore":
			c.draw_colored_polygon(PackedVector2Array([
				Vector2(cx - s * 0.75, cy + s * 0.5),
				Vector2(cx - s * 0.55, cy - s * 0.45),
				Vector2(cx + s * 0.15, cy - s * 0.75),
				Vector2(cx + s * 0.78, cy - s * 0.15),
				Vector2(cx + s * 0.65, cy + s * 0.55)
			]), Color("58606c"))
			c.draw_rect(Rect2(cx - s * 0.35, cy - s * 0.25, s * 0.3, s * 0.24), Color("c4d8f2"))
			c.draw_rect(Rect2(cx + s * 0.1, cy + s * 0.02, s * 0.32, s * 0.22), Color("9ebce0"))
		"amber":
			c.draw_colored_polygon(PackedVector2Array([
				Vector2(cx, cy - s * 0.85),
				Vector2(cx + s * 0.62, cy - s * 0.12),
				Vector2(cx + s * 0.38, cy + s * 0.72),
				Vector2(cx - s * 0.38, cy + s * 0.72),
				Vector2(cx - s * 0.62, cy - s * 0.12)
			]), Color("f0a828"))
			c.draw_colored_polygon(PackedVector2Array([
				Vector2(cx, cy - s * 0.6),
				Vector2(cx + s * 0.3, cy - s * 0.05),
				Vector2(cx - s * 0.18, cy - s * 0.05)
			]), Color("ffe078"))
		"berry":
			c.draw_circle(Vector2(cx - s * 0.28, cy + s * 0.18), s * 0.38, Color("d93860"))
			c.draw_circle(Vector2(cx + s * 0.28, cy + s * 0.22), s * 0.35, Color("c42852"))
			c.draw_circle(Vector2(cx, cy - s * 0.15), s * 0.36, Color("eb4f76"))
			c.draw_line(Vector2(cx, cy - s * 0.45), Vector2(cx + s * 0.25, cy - s * 0.82), Color("469c40"), 2.5)
			c.draw_circle(Vector2(cx - s * 0.12, cy - s * 0.25), s * 0.1, Color("ffb3c6"))
		"tonic":
			c.draw_rect(Rect2(cx - s * 0.22, cy - s * 0.82, s * 0.44, s * 0.36), Color("c4b496"))
			c.draw_circle(Vector2(cx, cy + s * 0.18), s * 0.62, Color("d2ecff"))
			c.draw_circle(Vector2(cx, cy + s * 0.26), s * 0.48, Color("2cc4d9"))
			c.draw_circle(Vector2(cx - s * 0.2, cy + s * 0.05), s * 0.12, Color("b8f6ff"))
		"potion":
			c.draw_rect(Rect2(cx - s * 0.22, cy - s * 0.82, s * 0.44, s * 0.36), Color("c4a070"))
			c.draw_circle(Vector2(cx, cy + s * 0.18), s * 0.64, Color("f0e6e6"))
			c.draw_circle(Vector2(cx, cy + s * 0.24), s * 0.5, Color("e62c44"))
			c.draw_circle(Vector2(cx - s * 0.2, cy + s * 0.02), s * 0.13, Color("ff99aa"))
		"bundle":
			c.draw_circle(Vector2(cx, cy + s * 0.2), s * 0.64, Color("c49658"))
			c.draw_rect(Rect2(cx - s * 0.35, cy - s * 0.52, s * 0.7, s * 0.22), Color("8f6030"))
			c.draw_colored_polygon(PackedVector2Array([
				Vector2(cx - s * 0.35, cy - s * 0.52),
				Vector2(cx - s * 0.5, cy - s * 0.8),
				Vector2(cx + s * 0.5, cy - s * 0.8),
				Vector2(cx + s * 0.35, cy - s * 0.52)
			]), Color("c49658"))
			c.draw_rect(Rect2(cx - s * 0.14, cy + s * 0.02, s * 0.28, s * 0.28), Color("f0c850"))
		"manual":
			c.draw_rect(Rect2(cx - s * 0.6, cy - s * 0.72, s * 1.2, s * 1.44), Color("583882"))
			c.draw_rect(Rect2(cx - s * 0.42, cy - s * 0.6, s * 0.94, s * 1.2), Color("efe2c4"))
			c.draw_line(Vector2(cx - s * 0.24, cy - s * 0.28), Vector2(cx + s * 0.34, cy - s * 0.28), Color("8a6a42"), 2.0)
			c.draw_line(Vector2(cx - s * 0.24, cy + s * 0.02), Vector2(cx + s * 0.34, cy + s * 0.02), Color("8a6a42"), 2.0)
			c.draw_line(Vector2(cx - s * 0.24, cy + s * 0.32), Vector2(cx + s * 0.2, cy + s * 0.32), Color("8a6a42"), 2.0)
		_:
			c.draw_circle(ctr, s * 0.55, Color("8a8f99"))
			c.draw_circle(ctr, s * 0.25, Color("c4c9d4"))
