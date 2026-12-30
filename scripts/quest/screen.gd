extends VBoxContainer
# Daftar misi: aktif (bisa dilacak), tersedia, dan selesai.
const W = preload("res://scripts/menu/widgets.gd")
const Quests = preload("res://scripts/quest/quests.gd")
const Npcs = preload("res://scripts/npc/npcs.gd")

var main
var buttons := {}

func _ready():
	add_theme_constant_override("separation", 6)
	refresh()

func refresh():
	for c in get_children():
		remove_child(c)
		c.queue_free()
	buttons = {}
	add_child(W.label("Koin: %d" % int(Game.s.coins), 16, 800))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(800, 340)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var tracked := Quests.tracked()
	_header(list, "AKTIF")
	var any := false
	for id in Game.quests:
		if not Quests.is_active(id): continue
		any = true
		var q: Dictionary = Game.quests[id]
		var lines := ["%s%s · lapor ke %s" % [q.name, " (utama)" if q.type == "main" else (" (antardesa)" if q.has("region") else ""), Npcs.who(q.turn_in)]]
		for i in q.objectives.size(): lines.append(Quests.objective_text(id, i))
		var row := HBoxContainer.new()
		row.add_child(W.label("\n".join(lines), 14, 590))
		var qid: String = id
		var b = W.button("Dilacak" if qid == tracked else "Lacak", func():
			Game.s.tracked = qid
			main.hud.queue_redraw()
			refresh.call_deferred())
		b.custom_minimum_size = Vector2(170, 44)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.disabled = qid == tracked
		buttons["track_" + qid] = b
		row.add_child(b)
		list.add_child(row)
	if not any: list.add_child(W.label("Belum ada. Temui warga bertanda ! di desa.", 14, 780))
	_header(list, "TERSEDIA")
	for id in Game.quests:
		if Quests.is_available(id):
			list.add_child(W.label("%s — temui %s" % [Game.quests[id].name, Npcs.who(Game.quests[id].giver)], 14, 780))
	_header(list, "SELESAI")
	for id in Game.quests:
		if Quests.finished(id):
			var n := int(Quests.entry(id).times)
			list.add_child(W.label(Game.quests[id].name + (" x%d" % n if n > 1 else ""), 14, 780))
	var close = W.button("Tutup", main.menu.close)
	close.custom_minimum_size = Vector2(200, 44)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	buttons["close"] = close
	var journal = W.button("Jurnal Cerita", func(): main.menu.open_journal())
	journal.custom_minimum_size = Vector2(200, 44)
	buttons["journal"] = journal
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_child(journal)
	foot.add_child(close)
	add_child(foot)

func _header(list: VBoxContainer, text: String) -> void:
	var l = W.label(text, 17, 780)
	l.add_theme_color_override("font_color", Color("ffd94a"))
	list.add_child(l)
