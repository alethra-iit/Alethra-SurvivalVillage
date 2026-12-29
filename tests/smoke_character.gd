extends Node

const Save = preload("res://scripts/save.gd")
const Inventory = preload("res://scripts/inventory.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const Equipment = preload("res://scripts/equipment.gd")

var fails = 0
var main

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func equip_item(slot_id: String, item_id: String) -> void:
	var ui = main.character_ui
	var idx = Inventory.find_first(Game.s.bag, item_id)
	check(idx >= 0, "item tersedia untuk dipasang: " + item_id)
	if idx < 0: return
	ui.selected_slot = slot_id
	ui.selected_item_index = idx
	ui._equip_selected()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_character/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for file in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + file)
	main = load("res://main.tscn").instantiate()
	main.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(main)
	await frames(5)
	main.menu.close()

	check(ItemDB.validate(Game.items).is_empty(), "data item dan equipment valid")
	check(Equipment.SLOT_DEFS.size() == 9, "sembilan slot equipment tersedia")
	check(Game.s.attributes.size() == 6 and int(Game.s.attribute_points) == 0, "enam atribut dasar dibuat")
	var gear_bag = Inventory.empty_bag(2)
	check(Inventory.add(gear_bag, Game.items, "iron_sword", 2, false) == 0 and Inventory.used_slots(gear_bag) == 2, "equipment disimpan sebagai instance terpisah")
	check(Inventory.swap_or_merge(gear_bag, Game.items, 1, 0) == "swapped" and Inventory.used_slots(gear_bag) == 2, "equipment tidak digabung saat dipindah")

	var debug = main.hud.get_parent().get_child(1)
	debug.run("gear_pack")
	check(Game.count("iron_sword") == 1 and Game.count("leather_cap") == 1, "panel debug menambah perlengkapan uji")
	Game.add("iron_sword", 1)
	check(Game.count("iron_sword") == 2, "dua pedang tersimpan sebagai dua instance")
	check(Equipment.fits("head", "leather_cap", Game.items) and not Equipment.fits("feet", "leather_cap", Game.items), "validasi slot item")

	main.act("character")
	check(main.character_ui.visible and get_tree().paused, "layar Character membuka dan menjeda game")
	await frames(2)
	var ui = main.character_ui
	var before_attack = Game.atk()
	equip_item("main_hand", "iron_sword")
	check(Game.atk() == before_attack + 6, "senjata menambah serangan")

	var axe_idx = Inventory.find_first(Game.s.bag, "battle_axe")
	ui.selected_slot = "main_hand"
	ui.selected_item_index = axe_idx
	ui.refresh()
	check(ui.compare_label.text.contains("Perubahan dibanding") and ui.compare_label.text.contains("Serangan") and ui.compare_label.text.contains("Kecepatan"), "panel membandingkan statistik item")
	equip_item("main_hand", "battle_axe")
	check(Game.atk() == before_attack + 10, "mengganti senjata memperbarui serangan dan mengembalikan senjata lama ke tas")

	equip_item("head", "leather_cap")
	equip_item("body", "hunter_vest")
	equip_item("legs", "sturdy_pants")
	equip_item("feet", "swift_boots")
	equip_item("off_hand", "wood_shield")
	equip_item("accessory_1", "copper_ring")
	equip_item("accessory_2", "lucky_charm")
	equip_item("accessory_3", "explorer_charm")
	check(Game.defense() >= 8.0 and Game.incoming_damage(10.0) < 10.0, "pertahanan equipment mengurangi damage masuk")
	# Kapak Perang yang sedang dipakai memberi penalti kecepatan -5%,
	# sedangkan Sepatu Gesit memberi +4%. Lepas penalti senjata sementara
	# agar uji bonus sepatu mengukur efek +4% secara terpisah.
	equip_item("main_hand", "iron_sword")
	var boot_speed_ok = Game.move_speed_multiplier() > 1.0
	var accessory_xp_ok = Game.xp_multiplier() > 1.0
	var accessory_crit_ok = Game.crit_chance() > 0.05
	equip_item("main_hand", "battle_axe")
	check(boot_speed_ok and accessory_xp_ok and accessory_crit_ok, "bonus sepatu dan aksesori memengaruhi statistik")
	check(is_equal_approx(Game.move_speed_multiplier(), 0.99), "penalti Kapak Perang dan bonus Sepatu Gesit terakumulasi dengan benar")

	# Setiap kenaikan level memberikan tiga poin atribut.
	Game.s.xp = 0
	Game.gain(50)
	check(int(Game.s.lvl) == 2 and int(Game.s.attribute_points) == 3, "level up memberi tiga poin atribut")
	var attack_before = Game.atk()
	check(Game.spend_attribute("strength", main.player) and Game.atk() == attack_before + 2, "Strength meningkatkan damage serangan")
	var hp_before = Game.max_hp()
	check(Game.spend_attribute("vitality", main.player) and Game.max_hp() == hp_before + 8, "Vitality meningkatkan HP maksimum")
	var stamina_before = Game.max_stamina()
	check(Game.spend_attribute("endurance", main.player) and Game.max_stamina() == stamina_before + 5, "Endurance meningkatkan stamina maksimum")
	check(int(Game.s.attribute_points) == 0, "tiga poin pertama terpakai")
	Game.gain(100)
	check(int(Game.s.lvl) >= 3 and int(Game.s.attribute_points) >= 3, "level berikutnya memberi poin lagi")
	var speed_before = Game.move_speed_multiplier()
	Game.spend_attribute("agility", main.player)
	check(Game.move_speed_multiplier() > speed_before, "Agility meningkatkan kecepatan gerak")
	var xp_before = Game.xp_multiplier()
	Game.spend_attribute("intelligence", main.player)
	check(Game.xp_multiplier() > xp_before, "Intelligence meningkatkan XP")
	var crit_before = Game.crit_chance()
	Game.spend_attribute("luck", main.player)
	check(Game.crit_chance() > crit_before, "Luck meningkatkan peluang kritis")
	check(int(Game.s.attribute_points) == 0, "keenam atribut bisa dinaikkan melalui dua level")

	# Layar Character harus bisa ditutup tanpa meninggalkan status pause.
	ui.close()
	check(not ui.visible and not get_tree().paused, "tutup Character melanjutkan game")

	# Round-trip save versi 5 menyimpan equipment dan atribut.
	Game.slot = 1
	check(main.save_game(), "save versi 5 berhasil ditulis")
	var saved_attack = Game.atk()
	var saved_points = int(Game.s.attribute_points)
	Game.s.equipment.main_hand = {}
	Game.s.attributes.strength = 5
	check(main.load_slot(1), "save versi 5 berhasil dimuat")
	check(Game.atk() == saved_attack and int(Game.s.attribute_points) == saved_points and Game.s.equipment.main_hand.id == "battle_axe", "equipment dan atribut pulih dari save")

	# Migrasi save v4: sword=3 harus menjadi Pedang Besi dengan +18 serangan.
	var old = Game.base_state()
	old.version = 4
	old.sword = 3
	old.erase("equipment")
	old.erase("attributes")
	old.erase("attribute_points")
	check(Save.write(2, old), "fixture save v4 dibuat")
	Game.slot = 2
	check(Game.load_game(), "save v4 dapat dimigrasikan")
	check(Game.s.version == Save.VERSION and not Game.s.has("sword"), "migrasi memakai save v5 dan menghapus field upgrade lama")
	check(Game.s.equipment.main_hand.id == "iron_sword" and int(Game.s.equipment.main_hand.upgrade) == 2 and Game.atk() == 30, "upgrade pedang lama menjadi item dengan bonus setara")

	for file in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + file)
	print("SMOKE CHARACTER OK" if fails == 0 else "SMOKE CHARACTER GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
