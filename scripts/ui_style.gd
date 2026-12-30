extends RefCounted
# Kotak bersudut sedikit membulat untuk semua elemen HUD.
const BORDER := Color("c9a86a")
static var box := StyleBoxFlat.new()

static func panel(c: CanvasItem, rect: Rect2, fill: Color, border := Color.TRANSPARENT) -> void:
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(2 if border.a > 0 else 0)
	box.set_corner_radius_all(6)
	c.draw_style_box(box, rect)

static func button(c: CanvasItem, rect: Rect2, alpha: float, border := Color(BORDER, 0.8)) -> void:
	panel(c, rect, Color(0.09, 0.08, 0.11, clampf(alpha + 0.2, 0.0, 0.9)), border)
