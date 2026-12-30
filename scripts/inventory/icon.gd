extends Control
# Ikon item digambar lewat kode. paint() juga dipakai HUD untuk quick slot.
var id = ""

static func make(item_id, side) -> Control:
	var c = new()
	c.id = item_id
	c.custom_minimum_size = Vector2(side, side)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func paint(ci: CanvasItem, item_id, c: Vector2, s: float, a := 1.0):
	var d = Game.items[item_id]
	var col = Color(d.col, a)
	var dark = col.darkened(0.4)
	match d.icon:
		"log":
			ci.draw_line(c + Vector2(-s, s * 0.6), c + Vector2(s, -s * 0.6), col, s * 0.7)
			ci.draw_circle(c + Vector2(s, -s * 0.6), s * 0.35, dark)
		"stone":
			ci.draw_circle(c, s * 0.85, col)
			ci.draw_circle(c + Vector2(-s * 0.25, -s * 0.25), s * 0.3, col.lightened(0.3))
		"hide":
			ci.draw_colored_polygon([c + Vector2(-s, -s * 0.8), c + Vector2(0, -s * 0.4), c + Vector2(s, -s * 0.8),
				c + Vector2(s * 0.6, 0), c + Vector2(s, s * 0.8), c + Vector2(0, s * 0.5), c + Vector2(-s, s * 0.8), c + Vector2(-s * 0.6, 0)], col)
		"bone":
			ci.draw_line(c + Vector2(-s * 0.6, s * 0.6), c + Vector2(s * 0.6, -s * 0.6), col, s * 0.35)
			for end in [Vector2(-0.6, 0.6), Vector2(0.6, -0.6)]:
				ci.draw_circle(c + (end + Vector2(-0.18, -0.18)) * s, s * 0.25, col)
				ci.draw_circle(c + (end + Vector2(0.18, 0.18)) * s, s * 0.25, col)
		"ore":
			ci.draw_circle(c, s * 0.85, Color("6a6a74", a))
			for o in [Vector2(-0.35, -0.2), Vector2(0.3, -0.35), Vector2(0.1, 0.4)]: ci.draw_circle(c + o * s, s * 0.25, col)
		"fiber":
			for x in [-0.6, -0.2, 0.2, 0.6]: ci.draw_line(c + Vector2(x * s * 0.4, s), c + Vector2(x * s * 1.4, -s), col, s * 0.18)
		"herb":
			ci.draw_line(c + Vector2(0, s), c + Vector2(0, -s * 0.3), Color("2f7a3a", a), s * 0.2)
			ci.draw_circle(c + Vector2(0, -s * 0.45), s * 0.5, col)
		"gem", "fish", "rod", "flower": paint_extra(ci, d.icon, c, s, col, a)
		"hoe":
			ci.draw_line(c + Vector2(-s * 0.55, s * 0.8), c + Vector2(s * 0.45, -s * 0.7), Color("a9713f", a), s * 0.22)
			ci.draw_line(c + Vector2(s * 0.05, -s * 0.45), c + Vector2(s * 0.85, -s * 0.65), col, s * 0.32)
		"axe", "pickaxe", "arrow":
			ci.draw_line(c + Vector2(-s * 0.7, s * 0.8), c + Vector2(s * 0.6, -s * 0.7), Color("a9713f", a), s * 0.22)
			var tip = c + Vector2(s * 0.45, -s * 0.5)
			if d.icon == "axe":
				ci.draw_colored_polygon([tip, tip + Vector2(-s * 0.7, -s * 0.4), tip + Vector2(-s * 0.1, -s * 0.7), tip + Vector2(s * 0.4, -s * 0.2)], col)
			elif d.icon == "pickaxe":
				ci.draw_polyline([tip + Vector2(-s * 0.8, -s * 0.3), tip + Vector2(0.1, -0.1) * s, tip + Vector2(s * 0.4, s * 0.8)], col, s * 0.28)
			else:
				ci.draw_colored_polygon([tip + Vector2(s * 0.45, -s * 0.45), tip + Vector2(-s * 0.15, -s * 0.2), tip + Vector2(s * 0.2, s * 0.15)], Color("dfe3ea", a))
		"apple":
			ci.draw_circle(c + Vector2(0, s * 0.15), s * 0.75, col)
			ci.draw_line(c + Vector2(0, -s * 0.4), c + Vector2(s * 0.35, -s), Color("4a8a2a", a), s * 0.25)
		"meat":
			ci.draw_line(c, c + Vector2(s, s), Color("eee4d0", a), s * 0.3)
			ci.draw_circle(c + Vector2(-s * 0.2, -s * 0.2), s * 0.75, col)
		"bottle":
			ci.draw_circle(c + Vector2(0, s * 0.3), s * 0.7, col)
			ci.draw_rect(Rect2(c + Vector2(-s * 0.25, -s * 0.8), Vector2(s * 0.5, s * 0.7)), dark)
			ci.draw_rect(Rect2(c + Vector2(-s * 0.35, -s), Vector2(s * 0.7, s * 0.25)), Color("8a6236", a))

func _draw():
	if id != "": paint(self, id, size / 2, minf(size.x, size.y) * 0.32)

# Bentuk tambahan Tahap 14.
static func paint_extra(ci: CanvasItem, shape: String, c: Vector2, s: float, col: Color, a: float):
	match shape:
		"gem":
			ci.draw_colored_polygon([c + Vector2(0, -s), c + Vector2(s * 0.8, -s * 0.2), c + Vector2(0, s), c + Vector2(-s * 0.8, -s * 0.2)], col)
			ci.draw_line(c + Vector2(-s * 0.8, -s * 0.2), c + Vector2(s * 0.8, -s * 0.2), col.lightened(0.5), s * 0.14)
		"fish":
			ci.draw_circle(c + Vector2(-s * 0.25, 0), s * 0.55, col)
			ci.draw_colored_polygon([c + Vector2(s * 0.1, 0), c + Vector2(s, -s * 0.6), c + Vector2(s, s * 0.6)], col)
			ci.draw_circle(c + Vector2(-s * 0.45, -s * 0.15), s * 0.11, Color(0, 0, 0, a))
		"rod":
			ci.draw_line(c + Vector2(-s * 0.8, s * 0.8), c + Vector2(s * 0.7, -s * 0.8), col, s * 0.18)
			ci.draw_line(c + Vector2(s * 0.7, -s * 0.8), c + Vector2(s * 0.7, s * 0.4), Color(1, 1, 1, a), s * 0.08)
			ci.draw_circle(c + Vector2(s * 0.7, s * 0.5), s * 0.16, Color("e8483c", a))
		"flower":
			for i in 5: ci.draw_circle(c + Vector2.from_angle(i * TAU / 5) * s * 0.55, s * 0.38, col)
			ci.draw_circle(c, s * 0.25, Color("ffd34e", a))
