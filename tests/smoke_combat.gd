extends Node
# Tes Tahap 5: senjata, panah, AI, monster baru, tabel jatuhan, pool, migrasi v5 -> v6.
const Save = preload("res://scripts/save.gd")
const Gear = preload("res://scripts/character/gear.gd")
const Items = preload("res://scripts/inventory/items.gd")
const Enemies = preload("res://scripts/enemies.gd")
var fails = 0
var main
var p

func check(ok, what):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n):
	for i in n: await get_tree().process_frame

func wipe():
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)

func foe(kind, at):
	return main.enemies.spawn(kind, at, false)

func arm(id):
	var item = Gear.find(id)
	if item == null:
		item = {"id":id, "lv":1}
		Game.s.gear.append(item)
	Gear.equip(item, "main_hand")

func swing():
	p.swing = 0.0
	main.act("attack")

# Jalankan AI satu monster selama "sec" detik.
func think(e, sec):
	for i in int(sec * 20): e.tick(0.05, p, main.world)

func loot():
	for i in 3:
		for d in main.Drops.here():
			main.player.position = Vector2(d.x, d.y)
			main.Drops.tick(main, 1.0)

func _ready():
	Save.dir = "user://smoke/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	wipe()
	for id in ["skeleton", "orc"]: check(Game.monsters.has(id) and Game.loot.has(id), "monster " + id)
	for table in [Game.spawns.west, Game.spawns.east, Game.raids.levels[-1].mix]:
		for row in table: check(Game.monsters.has(row.k), "spawn " + row.k)
	check(Enemies.pick(Game.spawns.east, 1, 0.99) == "wolf" and Enemies.pick(Game.spawns.east, 3, 0.99) == "orc", "tabel spawn per hari")

	main = load("res://main.tscn").instantiate()
	add_child(main)
	await frames(5)
	Game.slot = 1
	main.new_game(1)
	main.menu.close()
	main.set_process(false)  # waktu dikendalikan tes
	p = main.player
	Game.s.things = []
	p.position = Vector2.ZERO
	p.face = Vector2.RIGHT

	# Jangkauan dan kecepatan berbeda
	var near = foe("orc", Vector2(45, 0))
	var far = foe("orc", Vector2(88, 0))
	var side = foe("orc", Vector2(30, 30))
	swing()
	check(near.hp == 120 - 12 and far.hp == 120 and side.hp < 120 and p.swing == 0.25, "tinju/pedang")
	main.enemies.clear()
	arm("spear")
	near = foe("orc", Vector2(45, 0))
	far = foe("orc", Vector2(88, 0))
	side = foe("orc", Vector2(30, 30))
	swing()
	check(near.hp < 120 and far.hp < 120 and side.hp == 120 and p.swing == 0.45, "tombak menembus, sempit")

	# Busur: panah terbang, tak terbatas, dan dipakai ulang
	main.enemies.clear()
	arm("bow")
	Game.s.inv.arrow = 100
	var target = foe("orc", Vector2(250, 40))
	var inv = Game.s.inv.duplicate()
	swing()
	check(main.combat.arrows.is_empty() and Game.count("arrow") == int(inv.arrow), "masih menarik busur")
	main.combat.tick(0.2, main.enemies)
	check(target.hp == 120 and main.combat.arrows.size() == 1 and is_equal_approx(p.swing, 0.7), "panah belum kena")
	for i in 20: main.combat.tick(0.05, main.enemies)
	check(target.hp < 120 and main.combat.arrows.is_empty() and Game.count("arrow") == int(inv.arrow) - 1, "panah kena")
	for i in 40:
		swing()
		main.combat.tick(1.0, main.enemies)
	check(main.combat.pool.created == 1, "pool panah: %d" % main.combat.pool.created)
	p.face = Vector2.LEFT
	swing()
	main.combat.tick(0.2, main.enemies)
	main.combat.clear()
	check(main.combat.arrows.is_empty(), "panah dibersihkan")

	# Pool monster
	main.enemies.clear()
	var made = main.enemies.pool.created
	for round in 5:
		for i in made: foe("slime", Vector2(900, i * 20))
		main.enemies.clear()
	check(main.enemies.pool.created == made and main.enemies.alive().is_empty(), "pool monster")
	var e = foe("orc", Vector2(500, 0))
	e.hurt(50)
	main.enemies.clear()
	var again = foe("slime", Vector2(500, 0))
	check(again.hp == 30 and again.state == "patrol" and again.aggro == 0 and again.visible, "node bekas bersih")

	# AI: patroli -> kejar -> serang -> kembali
	main.enemies.clear()
	p.position = Vector2(2000, 2000)
	var start = Vector2(600, 0)
	e = foe("skeleton", start)
	think(e, 6)
	check(e.state == "patrol" and e.position.distance_to(start) > 1 and e.position.distance_to(start) <= 75, "patroli")
	p.position = e.position + Vector2(150, 0)
	think(e, 0.05)
	check(e.state == "chase", "kejar")
	p.position = e.position + Vector2(30, 0)
	Game.s.hp = 100
	think(e, 0.05)
	check(e.state == "attack" and Game.s.hp == 100, "ancang-ancang")
	think(e, 0.6)
	check(Game.s.hp == 89, "serangan kena: %s" % Game.s.hp)
	think(e, 1.2)
	p.dodge = 1.0
	var hp = Game.s.hp
	think(e, 1.0)
	p.dodge = 0.0
	check(Game.s.hp == hp, "hindar")
	e.hp = 20
	e.aggro = 0.0
	p.position = Vector2(2000, 2000)
	think(e, 0.6)
	check(e.state in ["return", "patrol"], "menyerah: " + e.state)
	think(e, 8)
	check(e.state == "patrol" and e.position.distance_to(start) <= 75 and e.hp > 40, "kembali dan pulih")
	# Kejaran dibatasi jarak dari rumah
	e.state = "chase"
	e.position = start + Vector2(400, 0)
	p.position = e.position + Vector2(100, 0)
	think(e, 0.05)
	check(e.state == "return", "batas kejar")
	# Dipukul dari jauh: mengejar
	e.setup("skeleton", start, false)
	p.position = start + Vector2(280, 0)
	e.hurt(5)
	think(e, 0.5)
	check(e.state == "chase" and e.position.x > start.x, "aggro dari panah")
	# Raid tetap menuju desa
	p.position = Vector2(-2000, 0)
	var r = main.enemies.spawn("orc", Vector2(600, 0), true)
	think(r, 2)
	check(r.position.x < 600, "raid maju")

	# Tabel jatuhan
	main.enemies.clear()
	Game.s.inv.bone = 0
	Game.s.drops = []
	foe("skeleton", Vector2(900, 0)).hurt(999)
	check(Game.s.inv.bone == 0 and not Game.s.drops.is_empty(), "jatuhan ada di tanah dulu")
	loot()
	check(Game.s.inv.bone >= 1 and Game.s.inv.bone <= 2, "tulang")
	var leather = Items.count("leather")
	var orc = foe("orc", Vector2(900, 0))
	orc.hurt(999)
	orc.hurt(999)
	loot()
	check(Game.s.drops.is_empty(), "jatuhan terambil")
	Game.s.drops = []
	var room: int = Game.inventory_used()
	Game.s.inv.wood += Game.storage_capacity() - room
	main.Drops.add("stone", 3, main.player.position)
	loot()
	check(main.Drops.here().size() == 1, "gudang penuh: tetap di tanah")
	Game.s.inv.wood -= Game.storage_capacity() - room
	loot()
	check(main.Drops.here().is_empty(), "terambil setelah ada ruang")
	var saved = load("res://scripts/save.gd").migrate({"version":17, "inv":{}, "things":[]}, Game.base_state())
	check(int(saved.version) == load("res://scripts/save.gd").VERSION and saved.drops.is_empty(), "migrasi v17")
	check(Items.count("leather") - leather in [2, 3], "jatuhan orc sekali")

	# Senjata bertingkat
	Game.s.inv.merge({"wood":99, "bone":20}, true)
	arm("sword")
	Game.s.gear = []
	Game.s.equip.main_hand = null
	check(Gear.forge("spear") and Items.count("bone") == 17 and Gear.weapon_type() == "spear", "tempa tombak")
	check(Gear.cost("spear").wood == 8 and Gear.cost("spear").bone == 5 and Gear.forge("spear") and Gear.level_of("spear") == 2, "tingkatkan tombak")
	check(Gear.cost("sword").wood == 5 and Gear.cost("sword").stone == 4 and Gear.cost("sword").size() == 2, "biaya pedang tidak terpengaruh")

	# Simpan/muat keadaan AI
	main.enemies.clear()
	e = foe("orc", Vector2(700, 0))
	e.state = "return"
	main.save_game()
	main.enemies.clear()
	main.load_slot(1)
	var back = main.enemies.alive()
	check(back.size() == 1 and back[0].kind == "orc" and back[0].state == "return", "muat AI")

	# Migrasi v5
	wipe()
	var panel = main.hud.get_parent().get_child(1)
	panel.run("old5")
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Save.path(1)))
	check(int(raw.version) == 5 and not raw.inv.has("bone") and not raw.enemies[0].has("st"), "bentuk v5")
	check(main.load_slot(1) and int(Game.s.version) == Save.VERSION, "muat v5")
	check(Items.count("wood") == 137 and Items.count("bone") == 0 and Gear.sword_level() == 3 and Game.s.points == 12, "isi v5 utuh")
	check(main.enemies.alive()[0].state == "patrol", "monster lama patroli")

	# Alat debug
	Gear.unequip("main_hand")
	for w in ["sword", "spear", "bow"]:
		panel.run("weapon")
		check(Gear.weapon_type() == w, "ganti senjata " + w)
	main.enemies.clear()
	for a in ["skeleton", "orc", "swarm", "ai"]: panel.run(a)
	check(main.enemies.alive().size() == 32, "spawn debug")
	# Semua keadaan berjalan dan tergambar lewat loop game asli
	p.position = Vector2.ZERO
	main.set_process(true)
	for i in 90:
		if i % 20 == 0: main.act("attack")
		await get_tree().process_frame
	check(main.enemies.alive().size() > 0, "loop ramai")

	wipe()
	print("SMOKE COMBAT OK" if fails == 0 else "SMOKE COMBAT GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
