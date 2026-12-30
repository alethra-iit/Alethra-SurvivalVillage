extends RefCounted
# Minimap di HUD. Ketuk untuk membuka peta dunia.
const Areas = preload("res://scripts/areas/areas.gd")
const Layout = preload("res://scripts/layout.gd")
const RARE = ["ancient_tree", "moonflower", "crystal", "mithril"]

# Di desa, spanduk raid memakai ruang yang sama.
static func visible() -> bool:
	if Areas.away(): return true
	return Game.s.raid.get("phase", "none") == "none" and not Game.s.raid.has("result")

static func paint(hud: Node2D, view: Vector2, ins: Vector4, main) -> void:
	if not visible(): return
	var box := Layout.map_rect(view, ins)
	var d := Areas.data()
	var half := Areas.half()
	var k := box.size / (half * 2)
	var c := box.get_center()
	var at := func(p: Vector2) -> Vector2: return (c + p * k).clamp(box.position, box.end)
	hud.draw_rect(box, Color(Color(str(d.ground)), 0.72))
	if d.has("water"):
		var w: Array = d.water
		var points := PackedVector2Array()
		for i in 24: points.append(at.call(Vector2(w[0], w[1]) + Vector2.from_angle(i * TAU / 24) * Vector2(w[2], w[3])))
		hud.draw_colored_polygon(points, Color("2f6fb0"))
	for wall in d.get("walls", []):
		hud.draw_circle(at.call(Vector2(wall[0], wall[1])), float(wall[2]) * k.x * 0.8, Color(0.1, 0.09, 0.12, 0.8))
	for t in Areas.things():
		var p: Vector2 = at.call(Vector2(t.x, t.y))
		if t.k in RARE: hud.draw_circle(p, 2.5, Color("7fffe0"))
		elif Game.buildings.has(t.k): hud.draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), Color("c9a06a"))
		else: hud.draw_rect(Rect2(p, Vector2(1.5, 1.5)), Color(0, 0, 0, 0.45))
	for e in d.exits:
		if not Areas.Arc.exit_open(e): continue
		var r := Areas.rect(e.rect)
		var from: Vector2 = at.call(r.position)
		var to: Vector2 = at.call(r.end)
		hud.draw_rect(Rect2(from, (to - from).max(Vector2(3, 3))), Color("ffd34e"))
	if d.has("settlement"):
		for h in Game.settlements.list[d.settlement].houses:
			hud.draw_rect(Rect2(at.call(Vector2(h[0], h[1])) - Vector2(3, 3), Vector2(6, 6)), Color("c9a06a"))
	for id in Game.npcs.people:
		if main.world.npcs.here(id): hud.draw_circle(at.call(main.world.npcs.at(id)), 2.0, Color("8fd8ff"))
	for e in main.enemies.list:
		if not e.active: continue
		var boss: bool = e.d.has("boss")
		hud.draw_circle(at.call(e.position), 4.5 if boss else 2.0, Color("ff5ad0") if boss else Color("ff4a3a"))
	var me: Vector2 = at.call(main.player.position)
	hud.draw_circle(me, 3.5, Color.BLACK)
	hud.draw_circle(me, 2.5, Color.WHITE)
	hud.draw_rect(box, Color(1, 1, 1, 0.55), false, 1.5)
	var warned: bool = Areas.away() and Game.s.raid.get("phase", "") == "warning"
	hud.draw_string(ThemeDB.fallback_font, box.position + Vector2(4, 12),
		"DESA TERANCAM!" if warned else str(d.name), HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 8, 11,
		Color("ff7a6a") if warned else Color.WHITE)

# Batang HP boss di atas deretan ability.
static func boss_bar(hud: Node2D, view: Vector2, ins: Vector4, main) -> void:
	var boss = main.enemies.boss()
	if boss == null or boss.position.distance_to(main.player.position) > 520: return
	var r := Rect2(view.x / 2 - 110, view.y - ins.w - 148, 220, 12)
	hud.draw_rect(r.grow(2), Color(0, 0, 0, 0.7))
	hud.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(boss.hp / boss.max_hp, 0, 1), r.size.y)), Color("e0489a"))
	hud.draw_string(ThemeDB.fallback_font, r.position + Vector2(0, -5), str(boss.d.name), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14)
