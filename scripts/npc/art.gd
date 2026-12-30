extends RefCounted
# Gambar NPC di dunia dan potretnya di layar dialog.

static func body(c: CanvasItem, d: Dictionary, p: Vector2, k := 1.0) -> void:
	c.draw_rect(Rect2(p + Vector2(-8, -4) * k, Vector2(16, 18) * k), Color(d.color))
	c.draw_circle(p + Vector2(0, -11) * k, 8.0 * k, Color("e9bd8c"))
	c.draw_rect(Rect2(p + Vector2(-10, -20) * k, Vector2(20, 6) * k), Color(d.hat))
	for x in [-3, 3]: c.draw_circle(p + Vector2(x, -10) * k, 1.4 * k, Color.BLACK)

# mark: "?" siap dilaporkan, "!" ada misi baru, "" tidak ada.
static func paint(w: Node2D, d: Dictionary, p: Vector2, mark: String) -> void:
	body(w, d, p)
	var font := ThemeDB.fallback_font
	w.draw_string(font, p + Vector2(-60, 28), str(d.name), HORIZONTAL_ALIGNMENT_CENTER, 120, 11, Color("fff1c0"))
	if mark != "":
		w.draw_circle(p + Vector2(0, -34), 9, Color("ffd94a") if mark == "?" else Color("ff9a3a"))
		w.draw_string(font, p + Vector2(-10, -29), mark, HORIZONTAL_ALIGNMENT_CENTER, 20, 15, Color.BLACK)

static func portrait(d: Dictionary, size := 72.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(size, size)
	c.draw.connect(func(): body(c, d, Vector2(size / 2, size * 0.62), size / 36.0))
	return c
