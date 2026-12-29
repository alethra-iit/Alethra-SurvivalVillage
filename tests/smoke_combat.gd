extends Node
const Save = preload("res://scripts/save.gd")
const WeaponSystem = preload("res://scripts/weapon_system.gd")
const Inventory = preload("res://scripts/inventory.gd")
var fails = 0
func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("GAGAL: " + what)
func frames(n: int) -> void:
	for i in n: await get_tree().process_frame
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_combat/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)
	var main = load("res://main.tscn").instantiate()
	main.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(main)
	await frames(4)
	main.menu.close()
	Game.s.equipment.main_hand = {"id":"iron_sword","qty":1}
	var sword = Game.weapon()
	check(sword.weapon_type == "sword" and int(sword.range) == 58 and float(sword.cooldown) < 0.5, "pedang punya jangkauan dan animasi cepat")
	Game.s.equipment.main_hand = {"id":"iron_spear","qty":1}
	var spear = Game.weapon()
	check(spear.weapon_type == "spear" and float(spear.range) > float(sword.range) and float(spear.cooldown) > float(sword.cooldown), "tombak lebih jauh dan lebih lambat")
	Game.s.equipment.main_hand = {"id":"hunter_bow","qty":1}
	var bow = Game.weapon()
	check(bow.weapon_type == "bow" and float(bow.range) > float(spear.range), "busur punya jangkauan terjauh")
	var target = main.enemies.spawn("slime", main.player.position + Vector2(65, 0), false)
	main.player.face = Vector2.RIGHT
	Game.add("arrow", 2)
	var arrows_before = Game.count("arrow")
	main.act("attack")
	main.projectiles._process(0.12)
	check(Game.count("arrow") == arrows_before - 1, "tembakan busur mengonsumsi satu panah")
	check(main.projectiles.active.size() == 0 and main.projectiles.pool.size() > 0 and target.hp < float(Game.monsters.slime.hp), "busur melepas panah, mengenai target, lalu memakai pool")
	main.player.swing = 0.0
	Game.s.bag = Inventory.empty_bag()
	var arrows_pool_before = main.projectiles.pool.size()
	main.act("attack")
	check(main.projectiles.pool.size() == arrows_pool_before and Game.msg.find("Panah habis") >= 0, "busur tidak menembak tanpa panah")
	var old = main.enemies.spawn("skeleton", Vector2(260, 0), false)
	old.position = Vector2(260, 0)
	old.tick(0.1, main.player, main.world)
	check(old.state == "patrol", "AI monster berpatroli saat pemain jauh")
	old.position = main.player.position + Vector2(100, 0)
	old.cd = 0.0
	old.tick(0.1, main.player, main.world)
	check(old.state == "chase", "AI monster mengejar pemain dalam jarak deteksi")
	old.position = main.player.position + Vector2(10, 0)
	old.cd = 0.0
	var hp_before = Game.s.hp
	old.tick(0.1, main.player, main.world)
	check(old.state == "attack" and Game.s.hp < hp_before, "AI monster menyerang dalam jangkauan")
	old.position = Vector2(600, 0)
	old.tick(0.1, main.player, main.world)
	check(old.state == "return", "AI monster kembali ke titik patroli")
	var reused = old
	old.hurt(9999)
	check(main.enemies.pool.has(reused) and not reused.visible, "monster mati masuk object pool")
	var replacement = main.enemies.spawn("orc", Vector2(300, 0), false)
	check(replacement == reused and replacement.visible and replacement.kind == "orc", "object pool memakai ulang instance monster")
	check(Game.monsters.has("skeleton") and Game.monsters.has("orc"), "data skeleton dan orc tersedia")
	main.pack()
	check(main.save_game(), "save Tahap 5 tersimpan")
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Save.path(Game.slot)))
	check(int(raw.version) == 9, "versi save naik ke v9")
	# Save v5 lama tanpa field AI baru tetap dimigrasikan.
	var old_save = Game.base_state()
	old_save.version = 5
	old_save.enemies = [{"k":"skeleton","x":40,"y":50,"hp":20,"raid":false,"cd":0,"hx":40,"hy":50}]
	check(Save.write(2, old_save), "fixture save v5 dibuat")
	var migrated = Save.read(2, Game.base_state(), Game.items)
	check(int(migrated.version) == 9 and migrated.enemies[0].has("state"), "migrasi save v5 ke v9")
	main.enemies.restore(migrated.enemies)
	check(main.enemies.alive().size() == 1 and main.enemies.alive()[0].kind == "skeleton", "monster save lama dipulihkan")
	print("SMOKE COMBAT OK" if fails == 0 else "SMOKE COMBAT GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
