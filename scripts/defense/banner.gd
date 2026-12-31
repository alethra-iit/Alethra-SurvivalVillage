extends RefCounted
# Spanduk peringatan, status gelombang, dan hasil raid di HUD.
const Tracker = preload("res://scripts/quest/tracker.gd")
const Raid = preload("res://scripts/defense/raid.gd")

static func paint(hud: Node2D, view: Vector2, ins: Vector4) -> void:
	var lines := []
	var color := Color("7a1f1f")
	var angle = null
	var r: Dictionary = Game.s.raid
	match Raid.phase():
		"warning":
			angle = float(r.dir)
			var p := Raid.plan(int(r.level))
			lines = ["PERINGATAN RAID dari %s" % Raid.direction_name(angle),
				"%d dtk lagi · %d gelombang · %d monster" % [ceili(Raid.seconds_to_night()), p.waves, p.waves * p.per_wave]]
		"active":
			angle = float(r.dir)
			lines = ["RAID Lv %d dari %s · gelombang %d/%d" % [int(r.level), Raid.direction_name(angle), int(r.wave), int(r.waves)],
				"Dikalahkan %d/%d · sisa waktu %d dtk" % [int(r.killed), int(r.total), ceili(Raid.seconds_left())]]
		_:
			if not r.has("result"): return
			lines = Array(str(r.result).split("\n"))
			color = Color("1f5c2a") if r.get("won", false) else Color("4d4842")
	# Selebar kotak misi, tepat di bawahnya di sisi kiri; teks panjang dilipat.
	var font := ThemeDB.fallback_font
	var width := Tracker.WIDTH
	var room := width - (44.0 if angle != null else 16.0)  # sisakan tempat panah
	var heights := []
	var total := 10.0
	for i in lines.size():
		var h := font.get_multiline_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, room, 14 if i == 0 else 13).y
		heights.append(h)
		total += h
	var rect := Rect2(Vector2(ins.x + 10, ins.y + Tracker.bottom()), Vector2(width, total))
	hud.draw_rect(rect, Color(color, 0.85))
	var y := rect.position.y + 5.0
	for i in lines.size():
		var size := 14 if i == 0 else 13
		hud.draw_multiline_string(font, Vector2(rect.position.x + 8, y + font.get_ascent(size)), lines[i], HORIZONTAL_ALIGNMENT_LEFT, room, size)
		y += heights[i]
	# Panah penunjuk arah datangnya serangan.
	if angle != null:
		var dir := Vector2.from_angle(angle)
		var at := Vector2(rect.end.x - 20, rect.get_center().y)
		hud.draw_colored_polygon([at + dir * 14, at + dir.rotated(2.5) * 11, at + dir.rotated(-2.5) * 11], Color("ffd34e"))
