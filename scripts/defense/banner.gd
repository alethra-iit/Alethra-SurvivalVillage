extends RefCounted
# Spanduk peringatan, status gelombang, dan hasil raid di HUD.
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
	var font := ThemeDB.fallback_font
	var width := 430.0
	var rect := Rect2(Vector2(view.x / 2 - width / 2, ins.y + 178), Vector2(width, 14.0 + 20.0 * lines.size()))
	hud.draw_rect(rect, Color(color, 0.85))
	for i in lines.size():
		hud.draw_string(font, rect.position + Vector2(8, 22 + 20 * i), lines[i], HORIZONTAL_ALIGNMENT_CENTER, width - 16, 15 if i == 0 else 13)
	# Panah penunjuk arah datangnya serangan.
	if angle != null:
		var dir := Vector2.from_angle(angle)
		var at := rect.position + Vector2(22, rect.size.y / 2)
		hud.draw_colored_polygon([at + dir * 16, at + dir.rotated(2.5) * 13, at + dir.rotated(-2.5) * 13], Color("ffd34e"))
