extends Node
# Tes Tahap 16: alur misi utama, pilihan, efek, Retakan, boss terakhir, epilog, migrasi v17.
const Save = preload("res://scripts/save.gd")
const Quests = preload("res://scripts/quest/quests.gd")
const Arc = preload("res://scripts/story/arc.gd")
const DebugArc = preload("res://scripts/story/debug_arc.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Travel = preload("res://scripts/areas/travel.gd")
const Raid = preload("res://scripts/defense/raid.gd")
var main
var fails := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  GAGAL: ", what)

func frames(n := 2) -> void:
	for i in n: await get_tree().process_frame

func fresh() -> void:
	main.menu.close()
	Game.fresh()
	main.reset()

func panel():
	for c in main.hud.get_parent().get_children():
		if c.has_method("make_old_save"): return c
	return null

func check_data() -> void:
	var listed := []
	for c in Game.story.chapters:
		for id in c.quests:
			check(Game.quests.has(id) and Game.quests[id].type == "main", "bab: " + id)
			listed.append(id)
	check(listed == Game.quests.keys().filter(func(q): return Game.quests[q].type == "main"), "semua misi utama punya bab, berurutan")
	for i in range(1, listed.size()):
		check(listed[i - 1] in Game.quests[listed[i]].requires, "rantai " + listed[i])
	for quest in Game.story.choices:
		var options := Arc.choices_of(quest)
		check(Game.quests.has(quest) and options.size() >= 2, "pilihan " + quest)
		check(options.any(func(o): return not o.has("coins") and not o.has("items")), "ada pilihan gratis " + quest)
		for o in options:
			for k in o.get("items", {}).keys() + o.effects.get("daily", {}).keys(): check(Game.items.has(k), "item " + k)

# Seluruh cerita dengan pilihan ke-"pick" di setiap percabangan.
func playthrough(pick: int) -> void:
	fresh()
	Game.s.things = []
	for id in Game.quests:
		if Game.quests[id].type != "main": continue
		check(Quests.next_main() == id and Quests.accept(id), "terima " + id)
		preload("res://scripts/quest/debug_quest.gd").fill(main, id)
		check(Quests.is_ready(id), "siap " + id)
		var options := Arc.choices_of(id)
		if options.is_empty(): check(Quests.turn_in(id), "serah " + id)
		else:
			check(not Quests.turn_in(id), "wajib memilih " + id)
			var o: Dictionary = options[mini(pick, options.size() - 1)]
			Game.s.coins += int(o.get("coins", 0))
			for k in o.get("items", {}): Game.add(k, int(o["items"][k]), true)
			check(Quests.turn_in(id, o.id), "pilih " + o.id)
	check(Quests.next_main() == "" and Arc.chapter().is_empty(), "cerita tamat")
	check(Arc.taken().size() == 4 and Arc.epilogue() != "", "epilog")

func gating() -> void:
	fresh()
	check(not Arc.rift_open() and Areas.way_to("rift") == Vector2.ZERO, "Retakan tertutup di awal")
	# Debug membangun di desa, jadi lompat dulu sebelum pergi.
	DebugArc.skip_to(main, "m12")
	Travel.go(main, "cave")
	var door: Vector2 = Areas.rect(Game.areas.cave.exits[1].rect).get_center()
	check(Areas.exit_at(door) == null, "pintu tertutup tidak bisa dilewati")
	check(Quests.accept("m12") and Arc.rift_open(), "Retakan terbuka saat m12")
	check(Areas.exit_at(door) != null and Areas.way_to("rift") != Vector2.ZERO, "pintu terbuka")
	main.menu.open_map()
	await frames()
	check(main.menu.map_screen.buttons.rift.visible, "Retakan di peta")
	main.menu.close()

func final_boss() -> void:
	fresh()
	DebugArc.skip_to(main, "m12")
	Quests.accept("m12")
	check(Travel.go(main, "rift"), "masuk Retakan")
	main.player.position = Vector2(-540, 0)
	await frames(3)
	var boss = main.enemies.boss()
	check(boss != null and boss.kind == "rift_lord", "boss terakhir muncul")
	if boss == null: return
	# Pilihan pertama: tirta, segel, raja.
	check(is_equal_approx(boss.max_hp, 3000.0 * Arc.boss_hp_mult()) and boss.max_hp < 3000.0, "pilihan mengurangi HP boss")
	check(boss.minion_count() == 2, "segel mengurangi pengikut")
	check(boss.in_ring(boss.position + Vector2(150, 0)) and not boss.in_ring(boss.position + Vector2(40, 0)) and not boss.in_ring(boss.position + Vector2(300, 0)), "zona cincin")
	main.set_process(false)
	main.player.position = boss.position + Vector2(150, 0)
	Game.s.hp = Game.max_hp()
	boss.ring_t = 0.05
	boss.tick(0.1, main.player, main.world)
	check(float(Game.s.hp) < Game.max_hp(), "cincin melukai")
	var kills := int(Game.s.boss.kills)
	var ready := int(Game.s.boss.ready_day)
	var hp: float = boss.max_hp
	main.autosave()
	main.load_slot(1)
	boss = main.enemies.boss()
	check(boss != null and boss.kind == "rift_lord" and is_equal_approx(boss.max_hp, hp), "boss dipulihkan")
	if boss == null: return
	boss.hurt(99999)
	check(Arc.slain() and int(Game.s.boss.kills) == kills and int(Game.s.boss.ready_day) == ready, "Golem tidak terpengaruh")
	check(Quests.is_ready("m12"), "m12 siap")
	main.set_process(true)
	await frames(5)
	check(main.enemies.boss() == null, "boss terakhir tidak muncul lagi")
	Travel.go(main, "village")
	check(Quests.turn_in("m12", "tutup") and not Arc.rift_open(), "Retakan ditutup")
	main.menu.open_journal()
	await frames()
	check(main.menu.screen == "journal" and "TAMAT" in main.menu.journal_screen.text(), "jurnal tamat")
	main.menu.close()

func choice_ui() -> void:
	fresh()
	DebugArc.skip_to(main, "m8")
	Quests.accept("m8")
	preload("res://scripts/quest/debug_quest.gd").fill(main, "m8")
	main.menu.open_npc("elder")
	await frames()
	main.menu.dialog.buttons.q_m8.pressed.emit()
	await frames()
	check(main.menu.dialog.buttons.choice_damai.disabled, "damai butuh biaya")
	main.menu.dialog.buttons.choice_tirta.pressed.emit()
	await frames()
	check(Arc.chosen("water") == "", "ketuk pertama belum memilih")
	main.menu.dialog.buttons.choice_tirta.pressed.emit()
	await frames()
	check(Arc.chosen("water") == "tirta" and Quests.finished("m8"), "ketuk kedua memilih")
	main.menu.close()
	var carp := Game.count("fish_carp")
	Arc.daily()
	check(Game.count("fish_carp") == carp + 2, "kiriman harian")
	var atk: int = Game.atk()
	Game.s.arc.choices["heart"] = "tempa"
	check(Game.atk() == atk + 8 and is_equal_approx(Arc.raid_mult(), 1.1), "efek tempa")

func balance() -> void:
	fresh()
	check(Arc.xp_mult() == 1.0, "tanpa bonus di awal")
	DebugArc.skip_to(main, "m9")
	Game.s.lvl = 3
	check(is_equal_approx(Arc.xp_mult(), 1.5), "bonus kejar level")
	Game.s.lvl = 20
	check(Arc.xp_mult() == 1.0, "tanpa bonus bila cukup")
	# Jalur utama saja harus cukup untuk syarat Village Level dan mendekati saran level.
	fresh()
	DebugArc.skip_to(main, "m12")
	print("  Level dari misi utama saja sebelum boss: %d, Village Level %d" % [int(Game.s.lvl), int(Game.s.village_level)])
	var village_xp := 0
	for id in ["m1", "m2", "m3", "m4", "m5", "m6", "m7", "m8", "m9"]: village_xp += int(Game.quests[id].reward.village_xp)
	check(village_xp >= 300, "XP desa cukup untuk level 3 saat m10: %d" % village_xp)

func migration() -> void:
	fresh()
	Travel.go(main, "cave")
	# Letakkan batu tepat di pintu baru, lalu jadikan save v16.
	Game.s.areas.cave.things[0].x = 700.0
	Game.s.areas.cave.things[0].y = 0.0
	var count: int = Game.s.areas.cave.things.size()
	var old: Dictionary = Game.s.duplicate(true)
	old.version = 16
	old.erase("arc")
	var d := Save.migrate(JSON.parse_string(JSON.stringify(old)), Game.base_state())
	check(d.version == Save.VERSION and d.arc.choices.is_empty() and not d.arc.slain, "migrasi v16")
	check(d.areas.cave.things.size() == count and not Areas.near_passage(Vector2(d.areas.cave.things[0].x, d.areas.cave.things[0].y), 100.0, "cave"), "pintu Gua bersih")
	var bad: Dictionary = Game.base_state()
	bad.arc = {"choices":{"water":"api", "heart":"segel", "x":1}, "slain":"ya"}
	d = Save.migrate(bad, Game.base_state())
	check(d.arc.choices == {"heart":"segel"} and d.arc.slain == false, "data rusak dibersihkan")

func debug_tools() -> void:
	fresh()
	var p = panel()
	for a in DebugArc.ACTIONS:
		p.run(a[0])
		await frames()
		main.menu.close()
		p.page = 7
	fresh()
	p.run("s_old16")
	p.page = 0
	await frames()
	var view: Vector2 = p.get_viewport_rect().size
	for i in p.ACTIONS.size():
		check(p.rect(i).end.y <= view.y, "tombol debug di luar layar %d" % i)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_story/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.process_mode = Node.PROCESS_MODE_PAUSABLE
	await frames(5)
	main.menu.close()
	Game.slot = 1
	Game.active = 1
	check_data()
	for pick in 3: playthrough(pick)
	await gating()
	await final_boss()
	await choice_ui()
	balance()
	migration()
	await debug_tools()
	print("SMOKE STORY OK" if fails == 0 else "SMOKE STORY GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
