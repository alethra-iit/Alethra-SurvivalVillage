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
