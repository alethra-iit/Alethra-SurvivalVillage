extends RefCounted
# Pelacak misi di HUD (kiri, di atas joystick).
const Quests = preload("res://scripts/quest/quests.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Npcs = preload("res://scripts/npc/npcs.gd")

# Hasil: {"title", "lines", "npc"}; kosong bila tidak ada yang perlu ditampilkan.
static func info() -> Dictionary:
	var id := Quests.tracked()
	if id == "":
		var next := Quests.next_main()
		if next == "": return {}
		var giver: String = Game.quests[next].giver
		return {"title":"Misi baru: " + Game.quests[next].name, "lines":["Temui " + Npcs.who(giver)], "npc":giver}
	var q: Dictionary = Game.quests[id]
	if Quests.is_ready(id):
		return {"title":q.name, "lines":["Selesai! Lapor ke " + Npcs.who(q.turn_in)], "npc":q.turn_in}
	var lines := []
	var npc := ""
	var area := ""
	for i in q.objectives.size():
		var o: Dictionary = q.objectives[i]
		if Quests.value(id, i) >= int(o.n): continue
		lines.append(Quests.objective_text(id, i))
		if npc == "" and o.type == "talk": npc = o.target
		if o.type == "slain": area = "rift" if o.target == "rift_lord" else "cave"
	return {"title":q.name, "lines":lines.slice(0, 3), "npc":npc, "area":area}

const WIDTH := 246.0

# Kotak misi, sekaligus tombol pembuka daftar misi. Selalu ada walau tanpa misi.
static func rect(origin: Vector2) -> Rect2:
	var data := info()
	var rows: int = 0 if data.is_empty() else data.lines.size()
	return Rect2(origin + Vector2(0, 156), Vector2(WIDTH, 26.0 + 18.0 * rows))

# Tepi bawah kotak misi relatif ke origin HUD (tempat notifikasi di bawahnya).
static func bottom() -> float:
	return rect(Vector2.ZERO).end.y + 6.0

static func paint(hud: Node2D, origin: Vector2, main) -> void:
	var data := info()
	var font := ThemeDB.fallback_font
	var box := rect(origin)
	hud.draw_rect(box, Color(0, 0, 0, 0.5))
	if data.is_empty():
		hud.draw_string(font, box.position + Vector2(8, 18), "Misi", HORIZONTAL_ALIGNMENT_LEFT, 210, 14, Color("ffd94a"))
		return
	hud.draw_string(font, box.position + Vector2(8, 18), data.title, HORIZONTAL_ALIGNMENT_LEFT, 210, 14, Color("ffd94a"))
	for i in data.lines.size():
		hud.draw_string(font, box.position + Vector2(8, 36 + 18 * i), data.lines[i], HORIZONTAL_ALIGNMENT_LEFT, 232, 13)
	# Panah menuju NPC yang dicari.
	var area: String = data.get("area", "")
	if data.npc != "" or (area != "" and area != Areas.current()):
		var goal: Vector2 = Areas.way_to(area)
		if data.npc != "":
			goal = main.world.npcs.at(data.npc) if Npcs.here(data.npc) else Areas.way_to(Npcs.area_of(data.npc))
		var dir: Vector2 = (goal - main.player.position).normalized()
		var at := box.position + Vector2(230, 13)
		if dir != Vector2.ZERO:
			hud.draw_colored_polygon([at + dir * 11, at + dir.rotated(2.5) * 9, at + dir.rotated(-2.5) * 9], Color("ffd34e"))
