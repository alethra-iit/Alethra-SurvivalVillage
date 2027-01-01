extends Node
# Tes Tahap 4: peralatan, perbandingan, atribut, poin level, layar Karakter, migrasi.
const Save = preload("res://scripts/save.gd")
const Gear = preload("res://scripts/character/gear.gd")
const Items = preload("res://scripts/inventory/items.gd")
const Screen = preload("res://scripts/character/screen.gd")
var fails = 0
var main
var menu

func check(ok, what):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n):
	for i in n: await get_tree().process_frame

# Klik lewat input asli.
func click(key):
	await frames(2)
	if not menu.character.buttons.has(key):
		check(false, "tombol tidak ada: " + key)
		return
	var b = menu.character.buttons[key]
	for down in [true, false]:
		var e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = b.get_global_rect().get_center()
		e.pressed = down
		get_viewport().push_input(e, true)
	await frames(2)

func wipe():
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)

func rich():
	for k in ["wood", "stone", "leather"]: Game.s.inv[k] = 999

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	wipe()

	var slots = {}
	for id in Game.gear:
		var d = Game.gear[id]
		slots[d.slot] = true
		check(Game.recipes.has(id) and Game.meta.rarities.has(d.rarity), "data " + id)
		for k in d.get("stats", d.get("per_level", {})):
			check(k in ["atk", "def"] or Game.attributes.has(k), "stat %s %s" % [id, k])
	check(slots.size() == 6 and Gear.SLOTS.size() == 8 and Game.attributes.size() == 6, "slot dan atribut")

	main = load("res://main.tscn").instantiate()
	main.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(main)
	menu = main.menu
	await frames(5)
	Game.slot = 1
	main.new_game(1)
	menu.close()
	var p = main.player

	# Nilai dasar sama dengan versi lama
	check(Game.atk() == 12 and Game.max_hp() == 100 and Game.max_stamina() == 100 and Game.damage_taken(8) == 8, "dasar")

	# Tempa pedang: biaya dan serangan seperti dulu
	rich()
	main.act("craft")
	check(Gear.sword_level() == 0, "pedang perlu bengkel")
	var bench: Dictionary = main.world.Gen.node("workbench", p.position + Vector2(50, 0), 80)
	Game.s.things.append(bench)
	main.act("craft")
	check(Gear.sword_level() == 1 and Game.atk() == 18 and Game.s.inv.wood == 994 and Game.s.inv.stone == 995, "pedang baru")
	check(Gear.valid(Game.s.equip.main_hand), "pedang terpasang")
	main.act("craft")
	check(Gear.sword_level() == 1, "peningkatan perlu Pandai Besi")
	Game.s.things.erase(bench)
	var forge: Dictionary = main.world.Gen.node("blacksmith", p.position + Vector2(50, 0), 150)
	Game.s.things.append(forge)
	main.act("craft")
	check(Gear.sword_level() == 2 and Game.atk() == 24 and Game.s.inv.stone == 987 and Gear.owned().size() == 1, "tingkatkan")

	# Perbandingan, pasang, lepas
	check(Gear.forge("club") and Game.s.equip.main_hand.id == "sword", "tidak mengganti otomatis")
	var club = Gear.find("club")
	var diff = Gear.compare(club, "main_hand")
	check(diff.has(["Serangan", 12, 8]) and diff.has(["Kekuatan", 0, 2]), "perbandingan %s" % [diff])
	Gear.equip(club, "main_hand")
	check(Game.atk() == 10 + 2 + 8 + 4 and Game.s.gear.size() == 1, "pasang gada")
	Gear.equip(club, "head")
	check(Game.s.equip.head == null, "slot salah ditolak")
	check(not Gear.forge("club"), "tidak bisa ganda")
	for id in ["wood_charm", "stone_ring", "leather_belt"]: Gear.forge(id)
	check(["acc1", "acc2", "acc3"].all(func(k): return Gear.valid(Game.s.equip[k])), "3 aksesori")
	check(Game.max_hp() == 120, "VIT dari sabuk")
	Game.s.hp = 120
	Gear.unequip("acc3")
	check(Game.max_hp() == 100 and Game.s.hp == 100, "HP dibatasi setelah lepas")

	# Poin atribut saat naik level
	for slot in Gear.SLOTS: Gear.unequip(slot)
	Game.gain(50)
	check(Game.s.lvl == 2 and Game.s.points == 3, "poin naik level")
	Game.s.points = 60
	var hp = Game.max_hp()
	for i in 10:
		for a in Game.attributes: Gear.add_point(a)
	check(Game.s.points == 0 and not Gear.add_point("str"), "poin habis")
	check(Game.atk() == 10 + 4 + 20, "efek STR")
	check(Game.max_hp() == hp + 100, "efek VIT")
	check(Game.max_stamina() == 180, "efek END")
	Game.s.hp = 1
	Game.s.inv.food = 1
	Items.use("food", p)
	check(Game.s.hp == 46, "efek INT pada makanan")
	var xp = int(Game.s.xp)
	Game.gain(10)
	check(Game.s.xp == xp + 15, "efek INT pada XP")
	p.position = Vector2(0, 60)
	p.move(0.1, Vector2.RIGHT, false, main.world)
	check(is_equal_approx(p.position.x, 130 * 1.2 * 0.1), "efek DEX")
	main.act("attack")
	check(p.swing < 0.2, "efek DEX pada serangan")
	p.stamina = 0
	p.move(1.0, Vector2.ZERO, false, main.world)
	check(is_equal_approx(p.stamina, 20), "efek END pada pulih")
	check(is_equal_approx(Gear.bonus("crit"), 0.2) and is_equal_approx(Gear.bonus("drop"), 0.3), "efek LUK")
	Gear.equip(Gear.find("stone_ring"), "acc1")
	check(Gear.attribute("str") == 12, "bonus alat ke atribut")

	# Pertahanan mengurangi kerusakan monster
	rich()
	Gear.forge("stone_armor")
	p.position = Vector2.ZERO
	Game.s.hp = 100
	var e = main.enemies.spawn("goblin", Vector2(10, 0), false)
	for i in 5: e.tick(0.1, p, main.world)
	check(is_equal_approx(Game.s.hp, 100 - 8 * 20.0 / 26.0), "pertahanan")
	main.enemies.clear()

	# Layar Karakter
	Screen.tab = "gear"
	Game.s.points = 1
	await frames(2)
	for down in [true, false]:
		var t = InputEventScreenTouch.new()
		t.position = main.hud.at("char")
		t.pressed = down
		get_viewport().push_input(t, true)
	await frames(2)
	check(menu.screen == "char" and get_tree().paused, "tombol KARAKTER")
	var view = get_viewport().get_visible_rect()
	for tab in ["gear", "stats", "skill"]:
		await click("tab_" + tab)
		await frames(2)
		var c = menu.character
		check(view.encloses(c.get_global_rect()) and view.encloses(c.buttons.close.get_global_rect()), "muat di layar %s %s" % [tab, c.get_global_rect()])
	await click("tab_gear")
	var Doll = load("res://scripts/character/doll.gd")
	Doll.row = 0
	Doll.wait = 0.0
	await frames(5)
	check(Doll.row > 0, "pemain di menu bergerak acak saat game dijeda")
	Doll.advance(2.0)
	check(Doll.row == 0 and Doll.wait > 0, "kembali diam")
	await click("main_hand")
	await click("equip")
	check(Gear.valid(Game.s.equip.main_hand), "tombol Pasang")
	await click("unequip")
	check(Game.s.equip.main_hand == null, "tombol Lepas")
	await click("tab_stats")
	var str_before = Gear.attribute("str")
	await click("add_str")
	check(Gear.attribute("str") == str_before + 1 and Game.s.points == 0 and menu.character.buttons.add_str.disabled, "tombol +")
	await click("tab_skill")
	var order = menu.skill_screen.buttons.keys().filter(func(k): return k.begins_with("tab_"))
	check(order == ["tab_combat", "tab_survival", "tab_farming", "tab_crafting", "tab_village"], "urutan kategori %s" % [order])
	menu.go_back()
	check(menu.screen == "" and not get_tree().paused, "Kembali menutup")

	# Perlengkapan dibuat di stasiun
	for id in Game.gear:
		check(Game.recipes[id].has("station") or Game.recipes[id].has("forge_at"), "stasiun " + id)
	rich()
	Game.s.things.append(forge)
	p.position = main.world.pos(forge)
	menu.open_crafting("blacksmith")
	await frames(2)
	menu.crafting.buttons.make_sword.pressed.emit()
	await frames(2)
	check(Gear.sword_level() == 3, "tombol Tingkatkan")
	check(menu.crafting.buttons.has("make_iron_club") and not menu.crafting.buttons.has("make_club"), "resep Pandai Besi")
	Game.s.things.erase(forge)
	menu.close()

	# Simpan dan muat
	main.save_game()
	var before = JSON.stringify([Game.s.equip, Game.s.gear, Game.s.stats, int(Game.s.points), Game.atk()])
	Game.s = Game.base_state()
	main.load_slot(1)
	var after = JSON.stringify([Game.s.equip, Game.s.gear, Game.s.stats, int(Game.s.points), Game.atk()])
	check(JSON.parse_string(before) == JSON.parse_string(after), "muat peralatan")

	# Migrasi v4: pedang jadi item, serangan sama, poin diberikan
	wipe()
	var panel = main.hud.get_parent().get_child(1)
	panel.run("old4")
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Save.path(1)))
	check(int(raw.version) == 4 and int(raw.sword) == 3 and not raw.has("equip"), "bentuk v4")
	check(main.load_slot(1) and Gear.sword_level() == 3 and Gear.owned().size() == 1, "pedang jadi item")
	check(Game.atk() == 10 + 2 * 5 + 6 * 3 and Game.s.points == 12 and not Game.s.has("sword"), "serangan dan poin")
	check(Items.count("wood") == 137 and Items.count("leather") == 11, "bahan utuh")
	main.save_game()
	main.load_slot(1)
	check(Gear.sword_level() == 3 and Gear.owned().size() == 1 and Game.s.points == 12, "tidak dobel")
	var old = Save.migrate({"inv":{}, "things":[], "sword":0.0}, Game.base_state())
	check(old.equip.main_hand == null and old.points == 0 and old.gear.is_empty(), "v1 tanpa pedang")
	var legs = Game.base_state()
	legs.equip.legs = {"id":"leather_pants", "lv":1}
	legs.equip.feet = {"id":"leather_boots", "lv":1}
	legs.gear = [{"id":"stone_greaves", "lv":1}]
	legs = Save.migrate(JSON.parse_string(JSON.stringify(legs)), Game.base_state())
	check(not legs.equip.has("legs") and legs.equip.feet.id == "leather_boots" and legs.gear.is_empty(), "celana lama dibuang")
	check(legs.inv.leather == 7 and legs.inv.stone == 14, "bahan celana kembali")

	for a in ["level", "gear", "respec"]: panel.run(a)
	check(Game.s.lvl == 6 and Game.s.points == 15 and Gear.owned().size() == Game.gear.size(), "alat debug")

	wipe()
	print("SMOKE CHARACTER OK" if fails == 0 else "SMOKE CHARACTER GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
