extends RefCounted
# Rumah, lapak, dan papan nama desa lain dan kota.

static func paint(w: Node2D, id: String) -> void:
	var d: Dictionary = Game.settlements.list[id]
	var color := Color(str(d.color))
	w.draw_circle(Vector2(0, -20), 230, Color(1, 0.95, 0.8, 0.16))
	for h in d.houses:
		var p := Vector2(h[0], h[1])
		w.draw_rect(Rect2(p + Vector2(-34, -14), Vector2(68, 46)), Color("b98a5a"))
		w.draw_colored_polygon([p + Vector2(-44, -12), p + Vector2(0, -50), p + Vector2(44, -12)], color)
		w.draw_rect(Rect2(p + Vector2(-8, 8), Vector2(16, 24)), Color("4a2f1c"))
	var s := Vector2(d.stall[0], d.stall[1])
	w.draw_rect(Rect2(s + Vector2(-32, 8), Vector2(64, 20)), Color("8a6236"))
	for i in 4:
		w.draw_rect(Rect2(s + Vector2(-36 + i * 18, -40), Vector2(18, 12)), color if i % 2 == 0 else Color("f2e8c9"))
	for x in [-34, 34]: w.draw_line(s + Vector2(x, -30), s + Vector2(x, 10), Color("4a2f1c"), 3)
	if id == "kota":
		# Istana di utara jalan masuk dan bendera kerajaan.
		for x in [-140, 140]:
			w.draw_rect(Rect2(x - 28, -390, 56, 120), Color("a9a49a"))
			w.draw_colored_polygon([Vector2(x - 36, -390), Vector2(x, -440), Vector2(x + 36, -390)], color)
	w.draw_string(ThemeDB.fallback_font, Vector2(-120, -140), str(d.name).to_upper(),
		HORIZONTAL_ALIGNMENT_CENTER, 240, 20, Color("fff1c0"))
