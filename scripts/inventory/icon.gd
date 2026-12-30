extends Control
# Ikon item dari assets/sprites/items.png (dibuat tools/make_icons.py).
# paint() juga dipakai HUD untuk quick slot.
const SHEET = preload("res://assets/sprites/items.png")
const CELL = 32
const COLS = 8
var id = ""

static func make(item_id, side) -> Control:
	var c = new()
	c.id = item_id
	c.custom_minimum_size = Vector2(side, side)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

# Urutan sel di lembar = urutan item di items.json.
static func region(item_id) -> Rect2:
	var i = Game.items.keys().find(item_id)
	return Rect2(Vector2(i % COLS, i / COLS) * CELL, Vector2(CELL, CELL))

static func paint(ci: CanvasItem, item_id, c: Vector2, s: float, a := 1.0):
	var side = roundf(s * 8.0 / 3.0)
	var at = (c - Vector2(side, side) / 2).round()
	ci.draw_texture_rect_region(SHEET, Rect2(at, Vector2(side, side)), region(item_id), Color(1, 1, 1, a))

func _draw():
	if id != "": paint(self, id, size / 2, minf(size.x, size.y) * 0.32)
