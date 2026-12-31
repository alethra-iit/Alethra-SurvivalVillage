extends RefCounted
# Rumah, lapak, dan papan nama desa lain dan kota.
const TOWN = preload("res://assets/sprites/town.png")

static func cell(w: Node2D, i: int, p: Vector2, tint := Color.WHITE) -> void:
	w.draw_texture_rect_region(TOWN, Rect2(p - Vector2(44, 64), Vector2(88, 96)), Rect2(i * 44, 0, 44, 48), tint)

# Rumah besar (tools/make_houses.py): sel 96x96, titik (48,72).
const HOUSES := {"tirta": preload("res://assets/sprites/house_tirta.png"),
	"karang": preload("res://assets/sprites/house_karang.png")}

static func house(w: Node2D, id: String, p: Vector2) -> void:
	if HOUSES.has(id):
		w.draw_texture_rect(HOUSES[id], Rect2(p - Vector2(96, 144), Vector2(192, 192)), false)
		return
	cell(w, 0, p)
	cell(w, 1, p, Color(str(Game.settlements.list[id].color)))

static func stall(w: Node2D, id: String) -> void:
	var d: Dictionary = Game.settlements.list[id]
	var s := Vector2(d.stall[0], d.stall[1] - 4)
	cell(w, 2, s)
	cell(w, 3, s, Color(str(d.color)).lightened(0.25))

# Istana di utara jalan masuk (kota saja).
static func palace(w: Node2D, id: String, x: float) -> void:
	var color := Color(str(Game.settlements.list[id].color))
	w.draw_rect(Rect2(x - 28, -390, 56, 120), Color("a9a49a"))
	for y in range(-378, -270, 16): w.draw_line(Vector2(x - 28, y), Vector2(x + 28, y), Color("8d887f"), 2)
	w.draw_rect(Rect2(x + 16, -390, 12, 120), Color("87827a"))
	w.draw_rect(Rect2(x - 28, -390, 5, 120), Color("c4bfb4"))
	w.draw_rect(Rect2(x - 8, -300, 16, 30), Color("4a2f1c"))
	w.draw_colored_polygon([Vector2(x - 28, -390), Vector2(x, -440), Vector2(x, -390)], color.lightened(0.15))
	w.draw_colored_polygon([Vector2(x, -440), Vector2(x + 28, -390), Vector2(x, -390)], color.darkened(0.3))
