extends Control
# Ikon item dari assets/sprites/items.png (dibuat tools/make_icons.py).
# paint() juga dipakai HUD untuk quick slot.
const SHEET = preload("res://assets/sprites/items.png")
const CELL = 32
const COLS = 8
var id = ""

# Ikon perlengkapan (tools/make_gear_icons.py): urutan sel = GEAR.
const GEAR_SHEET = preload("res://assets/sprites/gear_icons.png")
const GEAR := ["club", "iron_club", "sword", "spear", "bow", "crystal_blade",
	"copper_helm", "copper_ring", "iron_shield", "iron_armor", "wood_shield",
	"stone_shield", "leather_cap", "stone_helm", "leather_armor", "stone_armor",
	"leather_boots", "wood_clogs", "wood_charm", "stone_ring", "leather_belt",
	"bead", "mithril_armor", "pearl_ring"]  # "fist" sengaja tidak ada: HUD memakai kepalan dari hud.png

# null bila item belum punya ikon sendiri.
static func gear_texture(item_id) -> AtlasTexture:
	if item_id not in GEAR: return null
	var t := AtlasTexture.new()
	t.atlas = GEAR_SHEET
	t.region = Rect2(GEAR.find(item_id) * CELL, 0, CELL, CELL)
	return t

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
