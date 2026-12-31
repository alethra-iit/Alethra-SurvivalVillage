extends RefCounted
# Tombol ability di HUD. Hanya ability yang sudah dipelajari yang digambar.
const Layout = preload("res://scripts/layout.gd")
const UI = preload("res://scripts/ui_style.gd")
const Abilities = preload("res://scripts/skills/abilities.gd")
const Settings = preload("res://scripts/settings.gd")
const COLORS = {"whirl":"e8eef8", "wind":"7dff8c", "rain":"6fc0ff", "rally":"ffd34e"}

# Posisi tetap per ability agar tidak bergeser saat ability baru dipelajari.
const ICONS = preload("res://assets/sprites/skill_icons.png")
const CELL := {"whirl":0, "wind":1, "rain":2, "rally":3}

static func pos(id: String, view: Vector2, ins: Vector4) -> Vector2:
	return Layout.ability_pos(Game.skills.abilities.keys().find(id), view, ins)

# Id ability di bawah titik sentuh, atau "".
static func hit(p: Vector2, view: Vector2, ins: Vector4) -> String:
	for id in Abilities.learned():
		if Layout.square(pos(id, view, ins), Layout.QUICK_R + 2).has_point(p): return id
	return ""

static func paint(hud: Node2D, view: Vector2, ins: Vector4, player) -> void:
	var r: float = Layout.QUICK_R
	var font := ThemeDB.fallback_font
	for id in Abilities.learned():
		var p := pos(id, view, ins)
		var d: Dictionary = Abilities.data(id)
		var left := Abilities.cooldown(id)
		var ready := left <= 0 and Abilities.resource(id, player) >= float(d.cost)
		var col := Color(COLORS[id], 1.0 if ready else 0.4)
		UI.button(hud, Layout.square(p, r), Settings.button_alpha(), col)
		# Ikon skill 2x; redup bila belum siap. Saat jeda: sisa detik di atas ikon.
		hud.draw_texture_rect_region(ICONS, Rect2(p - Vector2(24, 26), Vector2(48, 48)), Rect2(CELL[id] * 24, 0, 24, 24),
			Color(1, 1, 1, 1.0 if ready else 0.35))
		if left > 0:
			var part := clampf(left / float(d.cooldown), 0.0, 0.999)
			# Batang sisa jeda di tepi bawah tombol.
			hud.draw_rect(Rect2(p + Vector2(-r + 4, r - 7), Vector2((r * 2 - 8) * part, 3)), Color(1, 1, 1, 0.8))
			hud.draw_string_outline(font, p + Vector2(-r, 6), str(ceili(left)), HORIZONTAL_ALIGNMENT_CENTER, r * 2, 18, 4, Color.BLACK)
			hud.draw_string(font, p + Vector2(-r, 6), str(ceili(left)), HORIZONTAL_ALIGNMENT_CENTER, r * 2, 18)
		else:
			var cost := "%d %s" % [int(d.cost), "TNG" if d.cost_type == "stamina" else "MP"]
			hud.draw_string_outline(font, p + Vector2(-r, 23), cost, HORIZONTAL_ALIGNMENT_CENTER, r * 2, 10, 3, Color.BLACK)
			hud.draw_string(font, p + Vector2(-r, 23), cost, HORIZONTAL_ALIGNMENT_CENTER, r * 2, 10, col)
