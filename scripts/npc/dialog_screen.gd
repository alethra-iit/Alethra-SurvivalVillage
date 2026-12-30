extends VBoxContainer
# Layar dialog NPC: sapaan, obrolan, misi, hadiah, dan pintu ke toko.
const W = preload("res://scripts/menu/widgets.gd")
const Art = preload("res://scripts/npc/art.gd")
const Npcs = preload("res://scripts/npc/npcs.gd")
const Relations = preload("res://scripts/npc/relations.gd")
const Quests = preload("res://scripts/quest/quests.gd")
const Shop = preload("res://scripts/shop/shop.gd")
const Weather = preload("res://scripts/time/weather.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const Arc = preload("res://scripts/story/arc.gd")
const ChoiceList = preload("res://scripts/story/choice_list.gd")

var main
var id := ""
var say := ""
var focus := ""  # id misi yang sedang dibahas
var buttons := {}

func _ready():
	add_theme_constant_override("separation", 6)
	Relations.talk(id)
	Quests.event("talk", id)
	say = greeting()
	refresh()

func greeting() -> String:
	var d: Dictionary = Game.npcs.people[id]
	if Npcs.raid_on(): return d.raid
	if Game.night() or Npcs.asleep(id): return d.night
	if Weather.bad(): return Game.npcs.weather_say[id]
	return d.greet[Relations.level(id)]

func btn(key: String, text: String, action: Callable, width := 560) -> Button:
	var b = W.button(text, action)
	b.custom_minimum_size = Vector2(width, 42)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_theme_font_size_override("font_size", 15)
	buttons[key] = b
	return b

func show_text(text: String, quest := "") -> void:
	say = text
	focus = quest
	refresh.call_deferred()

func refresh():
	for c in get_children():
		remove_child(c)
		c.queue_free()
	buttons = {}
	var d: Dictionary = Game.npcs.people[id]
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(Art.portrait(d))
	head.add_child(W.label("%s · %s\nHubungan: %s (%d/%d) · %s" % [d.name, d.role, Relations.level_name(id),
		Relations.points(id), int(Game.npcs.relations.max), Npcs.activity(id)] + _reputation(d), 15, 420))
	add_child(head)
	var line = W.label("“%s”" % say, 17, 760)
	line.custom_minimum_size.y = 62
	add_child(line)
	if Game.msg != "":
		var note = W.label(Game.msg, 13, 760)
		note.add_theme_color_override("font_color", Color("ffd94a"))
		add_child(note)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(760, 220)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	if focus != "": _quest_detail(list)
	else: _menu(list, d)
	var close = btn("close", "Sampai jumpa", main.menu.close, 220)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(close)

func _reputation(d: Dictionary) -> String:
	if not d.has("area"): return ""
	return "\nReputasi %s: %s (%d)" % [Diplomacy.data(d.area).name, Diplomacy.level_name(d.area), Diplomacy.rep(d.area)]

func _service(list: VBoxContainer, d: Dictionary) -> void:
	var town: String = d.area
	var market: bool = d.service == "market"
	if not Shop.is_open():
		list.add_child(W.label("Pasar dan balai buka pagi sampai sore.", 14, 740))
	elif not market:
		list.add_child(btn("diplo", "Diplomasi", func(): main.menu.open_diplomacy(town)))
	elif Diplomacy.hostile(town):
		list.add_child(W.label("Mereka menolak berdagang denganmu. Perbaiki reputasi lewat upeti.", 14, 740))
	else:
		list.add_child(btn("market", "Buka Pasar", func(): main.menu.open_market(town)))

func _quest_detail(list: VBoxContainer) -> void:
	var q: Dictionary = Game.quests[focus]
	var lines := [str(q.name) + (" (misi utama)" if q.type == "main" else " (sampingan)")]
	for i in q.objectives.size():
		lines.append(Quests.objective_text(focus, i))
	lines.append("Hadiah: " + Quests.reward_text(focus))
	var chapter := Arc.chapter_of(focus)
	if not chapter.is_empty(): lines.insert(1, "%s · saran Level %d (kamu %d)" % [chapter.title, int(chapter.level), int(Game.s.lvl)])
	var quest := focus
	# Saat memilih, rincian diringkas agar semua pilihan terlihat.
	if Quests.is_ready(quest) and q.turn_in == id and not Arc.choices_of(quest).is_empty():
		lines = [str(q.name) + " · hadiah: " + Quests.reward_text(quest)]
	list.add_child(W.label("\n".join(lines), 15, 740))
	if Quests.is_available(quest) and q.giver == id:
		list.add_child(btn("accept", "Terima misi", func():
			Quests.accept(quest)
			show_text("Baik. Kutunggu kabarnya.")))
	elif Quests.is_ready(quest) and q.turn_in == id and not Arc.choices_of(quest).is_empty():
		ChoiceList.add(self, list, quest)
	elif Quests.is_ready(quest) and q.turn_in == id:
		list.add_child(btn("turn_in", "Serahkan / selesaikan", func():
			if Quests.turn_in(quest): show_text(q.done)
			else: show_text(say, quest)))
	list.add_child(btn("back", "Kembali", func(): show_text(greeting())))

func _menu(list: VBoxContainer, d: Dictionary) -> void:
	for quest in Game.quests:
		var q: Dictionary = Game.quests[quest]
		var qid: String = quest
		if Quests.is_active(qid) and q.turn_in == id and Quests.is_ready(qid):
			list.add_child(btn("q_" + qid, "[?] Lapor: " + q.name, func(): show_text(q.progress, qid)))
		elif Quests.is_available(qid) and q.giver == id:
			list.add_child(btn("q_" + qid, "[!] Misi: " + q.name, func(): show_text(q.offer, qid)))
		elif Quests.is_active(qid) and (q.giver == id or q.turn_in == id):
			list.add_child(btn("q_" + qid, "... " + q.name + " (berjalan)", func(): show_text(q.progress, qid)))
	if id == Game.shop.keeper:
		if Shop.is_open():
			list.add_child(btn("shop", "Buka Toko", func(): main.menu.open_shop()))
		else:
			list.add_child(W.label("Toko buka pagi sampai sore.", 14, 740))
	if d.has("service"): _service(list, d)
	for i in d.topics.size():
		var topic: Dictionary = d.topics[i]
		if Relations.level(id) >= int(topic.level):
			list.add_child(btn("topic%d" % i, topic.ask, func(): show_text(topic.say)))
	if not Relations.can_gift(id):
		list.add_child(W.label("Hadiah hari ini sudah diberikan.", 13, 740))
	elif Relations.giftable(id).is_empty():
		var names: Array = d.likes.map(func(k): return Game.items[k].name)
		list.add_child(W.label("Kesukaan: %s (bawa salah satu untuk memberi hadiah)" % ", ".join(names), 13, 740))
	else:
		for item in Relations.giftable(id):
			var k: String = item
			list.add_child(btn("gift_" + k, "Beri hadiah: %s (punya %d)" % [Game.items[k].name, Game.count(k)], func():
				if Relations.gift(id, k): show_text("Untukku? Terima kasih banyak!")))
