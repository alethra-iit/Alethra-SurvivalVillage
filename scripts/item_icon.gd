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
		"sword_1", "sword_2", "sword_3", "sword_4", "sword_5":
			var blade_cols = {
				"sword_1": Color("9aa0a8"), "sword_2": Color("b8d4e8"),
				"sword_3": Color("80c4ff"), "sword_4": Color("d8e6f5"),
				"sword_5": Color("f5c048")
			}
			_draw_sword(c, ctr, s, blade_cols[icon_id], Color("7a4e26") if icon_id != "sword_5" else Color("6e3294"))
		"shield_wood", "shield_iron":
			_draw_shield(c, ctr, s, Color("946234") if icon_id == "shield_wood" else Color("8b99aa"),
				Color("d4a464") if icon_id == "shield_wood" else Color("d0e0f0"))
		"helm_leather", "helm_iron":
			_draw_helm(c, ctr, s, Color("a66b38") if icon_id == "helm_leather" else Color("8d9aa8"))
		"armor_leather", "armor_iron":
			_draw_armor(c, ctr, s, Color("996030") if icon_id == "armor_leather" else Color("8896a8"))
		"legs_cloth", "legs_iron":
			_draw_legs(c, ctr, s, Color("4c6f9c") if icon_id == "legs_cloth" else Color("7e8d9e"))
		"boots_leather", "boots_swift":
			_draw_boots(c, ctr, s, Color("855028") if icon_id == "boots_leather" else Color("4cb8b8"))
		"ring_power", "ring_vital", "ring_wind":
			var gem = {"ring_power": Color("ff7a38"), "ring_vital": Color("e63858"), "ring_wind": Color("4cd9e6")}[icon_id]
			_draw_ring(c, ctr, s, gem)
		"amulet_luck":
			_draw_amulet(c, ctr, s, Color("f5b638"))
		_:
			c.draw_circle(ctr, s * 0.55, Color("8a8f99"))
			c.draw_circle(ctr, s * 0.25, Color("c4c9d4"))

static func _draw_sword(c: CanvasItem, ctr: Vector2, s: float, blade: Color, hilt: Color):
	c.draw_line(ctr + Vector2(-s * 0.65, s * 0.65), ctr + Vector2(-s * 0.22, s * 0.22), hilt, s * 0.24)
	c.draw_line(ctr + Vector2(-s * 0.48, s * 0.08), ctr + Vector2(-s * 0.08, s * 0.48), Color("d9b25a"), s * 0.18)
	var poly = PackedVector2Array([
		ctr + Vector2(-s * 0.26, s * 0.12),
		ctr + Vector2(s * 0.58, -s * 0.72),
		ctr + Vector2(s * 0.76, -s * 0.76),
		ctr + Vector2(s * 0.72, -s * 0.58),
		ctr + Vector2(-s * 0.12, s * 0.26)
	])
	c.draw_colored_polygon(poly, blade)
	c.draw_line(ctr + Vector2(-s * 0.14, s * 0.14), ctr + Vector2(s * 0.62, -s * 0.62), Color.WHITE, 1.5)

static func _draw_shield(c: CanvasItem, ctr: Vector2, s: float, body: Color, rim: Color):
	var poly = PackedVector2Array([
		ctr + Vector2(-s * 0.66, -s * 0.68),
		ctr + Vector2(s * 0.66, -s * 0.68),
		ctr + Vector2(s * 0.6, s * 0.18),
		ctr + Vector2(0, s * 0.8),
		ctr + Vector2(-s * 0.6, s * 0.18)
	])
	c.draw_colored_polygon(poly, body)
	c.draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[4], poly[0]]), rim, 2.5)
	c.draw_circle(ctr + Vector2(0, -s * 0.08), s * 0.2, rim)

static func _draw_helm(c: CanvasItem, ctr: Vector2, s: float, col: Color):
	c.draw_circle(ctr + Vector2(0, -s * 0.1), s * 0.65, col)
	c.draw_rect(Rect2(ctr.x - s * 0.68, ctr.y - s * 0.08, s * 1.36, s * 0.55), col.darkened(0.15))
	c.draw_rect(Rect2(ctr.x - s * 0.44, ctr.y + s * 0.04, s * 0.88, s * 0.24), Color("1a2026"))
	c.draw_rect(Rect2(ctr.x - s * 0.1, ctr.y - s * 0.72, s * 0.2, s * 0.75), col.lightened(0.25))

static func _draw_armor(c: CanvasItem, ctr: Vector2, s: float, col: Color):
	var poly = PackedVector2Array([
		ctr + Vector2(-s * 0.78, -s * 0.55),
		ctr + Vector2(-s * 0.34, -s * 0.72),
		ctr + Vector2(0, -s * 0.45),
		ctr + Vector2(s * 0.34, -s * 0.72),
		ctr + Vector2(s * 0.78, -s * 0.55),
		ctr + Vector2(s * 0.68, -s * 0.1),
		ctr + Vector2(s * 0.46, -s * 0.16),
		ctr + Vector2(s * 0.5, s * 0.74),
		ctr + Vector2(-s * 0.5, s * 0.74),
		ctr + Vector2(-s * 0.46, -s * 0.16),
		ctr + Vector2(-s * 0.68, -s * 0.1)
	])
	c.draw_colored_polygon(poly, col)
	c.draw_rect(Rect2(ctr.x - s * 0.45, ctr.y + s * 0.22, s * 0.9, s * 0.14), Color("d9b25a"))

static func _draw_legs(c: CanvasItem, ctr: Vector2, s: float, col: Color):
	c.draw_rect(Rect2(ctr.x - s * 0.55, ctr.y - s * 0.7, s * 1.1, s * 0.36), col.lightened(0.12))
	c.draw_rect(Rect2(ctr.x - s * 0.55, ctr.y - s * 0.36, s * 0.46, s * 1.08), col)
	c.draw_rect(Rect2(ctr.x + s * 0.09, ctr.y - s * 0.36, s * 0.46, s * 1.08), col.darkened(0.08))

static func _draw_boots(c: CanvasItem, ctr: Vector2, s: float, col: Color):
	c.draw_rect(Rect2(ctr.x - s * 0.58, ctr.y - s * 0.6, s * 0.46, s * 0.92), col)
	c.draw_rect(Rect2(ctr.x - s * 0.58, ctr.y + s * 0.22, s * 0.85, s * 0.38), col.lightened(0.1))
	c.draw_rect(Rect2(ctr.x - s * 0.6, ctr.y + s * 0.56, s * 0.9, s * 0.16), Color("2c221c"))
	c.draw_rect(Rect2(ctr.x + s * 0.04, ctr.y - s * 0.52, s * 0.42, s * 0.8), col.darkened(0.14))
	c.draw_rect(Rect2(ctr.x + s * 0.04, ctr.y + s * 0.22, s * 0.66, s * 0.34), col.darkened(0.04))

static func _draw_ring(c: CanvasItem, ctr: Vector2, s: float, gem: Color):
	c.draw_arc(ctr + Vector2(0, s * 0.14), s * 0.5, 0, TAU, 20, Color("e6c86e"), s * 0.2)
	c.draw_colored_polygon(PackedVector2Array([
		ctr + Vector2(0, -s * 0.72),
		ctr + Vector2(s * 0.28, -s * 0.4),
		ctr + Vector2(0, -s * 0.16),
		ctr + Vector2(-s * 0.28, -s * 0.4)
	]), gem)

static func _draw_amulet(c: CanvasItem, ctr: Vector2, s: float, gem: Color):
	c.draw_arc(ctr + Vector2(0, -s * 0.25), s * 0.46, PI * 0.15, PI * 0.85, 14, Color("e0c270"), 2.5)
	c.draw_line(ctr + Vector2(-s * 0.42, -s * 0.65), ctr + Vector2(-s * 0.2, s * 0.0), Color("e0c270"), 2.0)
	c.draw_line(ctr + Vector2(s * 0.42, -s * 0.65), ctr + Vector2(s * 0.2, s * 0.0), Color("e0c270"), 2.0)
	c.draw_colored_polygon(PackedVector2Array([
		ctr + Vector2(0, -s * 0.18),
		ctr + Vector2(s * 0.44, s * 0.28),
		ctr + Vector2(0, s * 0.76),
		ctr + Vector2(-s * 0.44, s * 0.28)
	]), gem)
	c.draw_circle(ctr + Vector2(-s * 0.1, s * 0.18), s * 0.14, Color("fff0a8"))
