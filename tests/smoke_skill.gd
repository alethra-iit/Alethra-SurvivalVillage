extends Node
# Tes Tahap 12: skill tree, 4 ability (biaya, cooldown, efek), bonus pasif, UI, dan migrasi v13.
const Save = preload("res://scripts/save.gd")
const Skills = preload("res://scripts/skills/skills.gd")
const Abilities = preload("res://scripts/skills/abilities.gd")
const Buttons = preload("res://scripts/skills/hud_buttons.gd")
const Layout = preload("res://scripts/layout.gd")
const Farming = preload("res://scripts/farming.gd")
const Crafting = preload("res://scripts/crafting/crafting.gd")
const Gear = preload("res://scripts/character/gear.gd")
const Guards = preload("res://scripts/defense/guards.gd")
const Village = preload("res://scripts/village_system.gd")
var fails := 0
var main

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n := 2):
	for i in n: await get_tree().process_frame

func touch(p: Vector2) -> void:
	var e = InputEventScreenTouch.new()
	e.position = p
	e.pressed = true
	get_viewport().push_input(e, true)
	e = e.duplicate()
	e.pressed = false
	get_viewport().push_input(e, true)

func check_data() -> void:
	for id in Game.skills.nodes:
		var n = Game.skills.nodes[id]
		check(Game.skills.branches.has(n.branch), id + ": cabang")
		check(n.has("per") != n.has("ability"), id + ": pasif atau ability")
		for r in n.get("requires", {}):
			check(Game.skills.nodes.has(r) and Game.skills.nodes[r].branch == n.branch and int(n.requires[r]) <= int(Game.skills.nodes[r].max), id + ": syarat")
	check(Game.skills.abilities.size() == 4, "4 ability")
	for id in Game.skills.abilities:
		var a = Game.skills.abilities[id]
		check(Game.skills.nodes[a.node].ability == id and a.cost > 0 and a.cooldown > 0 and a.cost_type in ["mp", "stamina"], id + ": data")

func check_layout() -> void:
	for view in [Vector2(960,540), Vector2(960,720), Vector2(1200,540), Vector2(960,900)]:
		for ins in [Vector4.ZERO, Vector4(80,20,80,30)]:
			for i in 4:
				var p = Layout.ability_pos(i, view, ins)
				for id in Layout.BTN:
					check(not Layout.square(p, Layout.QUICK_R).intersects(Layout.rect(id, view, ins)), "ability %d menimpa %s %s" % [i, id, view])
				for q in Layout.QUICK_N:
					check(p.distance_to(Layout.quick_pos(q, view, ins)) >= Layout.QUICK_R * 2, "ability menimpa quick %s" % view)
				check(p.distance_to(Layout.stick_base(view, ins)) >= Layout.QUICK_R + 70, "ability menimpa joystick %s %s" % [view, ins])
				for j in range(i + 1, 4):
					check(p.distance_to(Layout.ability_pos(j, view, ins)) >= Layout.QUICK_R * 2, "ability bertumpuk")

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke_skill/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await frames()
	main.menu.close()
	main.set_process(false)
	Game.fresh()
	main.reset()
	check_data()
	check_layout()
	var p = main.player

	# Poin dan syarat
	check(Game.s.skill_points == 0 and Game.s.mp == Game.max_mp() and Abilities.learned().is_empty(), "awal")
	check(not Skills.learn("c_power"), "tanpa poin")
	Game.gain(50)
	check(Game.s.skill_points == 1, "1 poin per level")
	Game.s.skill_points = 30
	check(not Skills.learn("c_whirl") and Skills.problem("c_whirl").begins_with("Butuh"), "syarat ability")
	check(Skills.learn("c_power") and Skills.learn("c_whirl") and Game.s.skill_points == 28, "pelajari")
	for i in 5: Skills.learn("c_power")
	check(Skills.rank("c_power") == 3 and Game.s.skill_points == 26, "batas peringkat")

	# Pusaran: biaya, cooldown, kena semua di radius saja
	Game.s.things = []
	p.position = Vector2.ZERO
	p.stamina = 100.0
	var near = main.enemies.spawn("orc", Vector2(60, 0), false)
	var behind = main.enemies.spawn("orc", Vector2(-60, 0), false)
	var far = main.enemies.spawn("orc", Vector2(300, 0), false)
	check(Abilities.cast("whirl", main), "pusaran aktif")
	check(near.hp < 120 and behind.hp < 120 and far.hp == 120 and p.stamina == 65.0 and not main.fx.list.is_empty(), "efek pusaran")
	var hp = near.hp
	check(not Abilities.cast("whirl", main) and near.hp == hp and p.stamina == 65.0, "cooldown menahan")
	Skills.tick(8.1)
	p.stamina = 10.0
	check(not Abilities.cast("whirl", main) and Abilities.cooldown("whirl") == 0, "tenaga kurang")
	main.enemies.clear()

	# Napas Kedua
	Skills.learn("s_vital")
	Skills.learn("s_wind")
	Game.s.hp = Game.max_hp()
	p.stamina = Game.max_stamina()
	check(not Abilities.cast("wind", main) and Game.s.mp == Game.max_mp(), "penuh tidak memakai MP")
	Game.s.hp = 10
	var mp = Game.s.mp
	check(Abilities.cast("wind", main) and Game.s.hp > 40 and Game.s.mp == mp - 25, "pulih dengan MP")
	Skills.tick(10.0)
	check(Game.s.mp > mp - 25 and Game.s.mp <= Game.max_mp() and Abilities.cooldown("wind") > 0, "MP pulih")
	Game.s.cooldowns = {}
	Game.s.mp = 5.0
	Game.s.hp = 10
	check(not Abilities.cast("wind", main) and Game.s.hp == 10, "MP kurang")

	# Hujan Berkah
	Game.s.mp = Game.max_mp()
	Skills.learn("f_grow")
	Skills.learn("f_rain")
	check(not Abilities.cast("rain", main) and Game.s.mp == Game.max_mp(), "tanpa tanaman")
	var plot = main.world.Gen.node("farm", Vector2(0, -60), 40)
	plot.merge({"soil":true,"crop":"carrot","growth":0.5,"water":0.0}, true)
	Game.s.things.append(plot)
	check(Abilities.cast("rain", main) and is_equal_approx(plot.growth, 0.65) and plot.water == 90.0, "hujan")

	# Seruan Desa
	var resident = {"name":"A", "happiness":75, "profession":"guard"}
	var base = Guards.damage(resident)
	Skills.learn("v_guard")
	Skills.learn("v_rally")
	check(Guards.damage(resident) > base, "pelatih penjaga")
	var trained = Guards.damage(resident)
	Game.s.mp = Game.max_mp()
	check(Abilities.cast("rally", main) and is_equal_approx(Guards.damage(resident), trained * 1.5) and Skills.rally_guard() == 0.75, "seruan")
	Skills.tick(11.0)
	check(Guards.damage(resident) == trained and Skills.rally_guard() == 1.0, "seruan habis")

	# Bonus pasif
	Skills.reset_all()
	check(Game.s.skills.is_empty() and Game.s.skill_points == 30, "reset mengembalikan poin: %d" % Game.s.skill_points)
	Game.s.skill_points = 60
	var def = Gear.bonus("def")
	var max_hp = Game.max_hp()
	var forge = Gear.cost("sword")
	for id in Game.skills.nodes:
		for i in 3: Skills.learn(id)
	# Sebagian syarat dipelajari setelah anaknya: ulangi sekali.
	for id in Game.skills.nodes:
		for i in 3: Skills.learn(id)
	check(Game.skills.nodes.keys().all(func(id): return Skills.rank(id) == int(Game.skills.nodes[id].max)), "semua bisa dipelajari")
	check(Gear.bonus("def") == def + 9 and Game.max_hp() == max_hp + 45, "pasif tempur/bertahan")
	check(Gear.cost("sword").wood < forge.wood and Crafting.cost("arrows").wood >= 1, "hemat bahan")
	Game.s.inv.merge({"herb":3, "fiber":1}, true)
	var potions = Game.count("potion")
	check(Crafting.craft("herb_potion", true) and Game.count("potion") == potions + 1 and Game.count("herb") == 0, "racik hemat")
	var tree = main.world.Gen.node("tree", Vector2(500, 0), 3)
	Game.s.things.append(tree)
	Game.s.inv.wood = 0
	Game.s.inv.axe = 0
	main.world.harvest(tree)
	check(Game.count("wood") == 4, "pengumpul: %d" % Game.count("wood"))
	check(is_equal_approx(Farming.water_time(), 135.0), "tanah lembap")
	plot.merge({"crop":"carrot","growth":1.0,"water":0.0,"fertilized":false}, true)
	Game.s.inv.carrot = 0
	check(Farming.harvest(plot) and Game.count("carrot") == 5, "tangan dingin: %d" % Game.count("carrot"))
	Game.s.village_level = 5
	Game.s.village_xp = 0
	Village.add_xp(100)
	check(Game.s.village_xp == 130, "gotong royong")

	# UI: tab Skill di Karakter, pelajari, tombol ability lewat sentuhan asli
	Skills.reset_all()
	Game.s.skill_points = 2
	check(not main.hud.Layout.BTN.has("skills"), "tombol SKILL di HUD dihapus")
	main.act("skills")
	await frames()
	check(main.menu.screen == "char" and get_tree().paused, "buka tab Skill")
	for key in ["learn_c_power", "learn_c_whirl"]:
		main.menu.skill_screen.buttons[key].pressed.emit()
		await frames()
	check(Skills.rank("c_whirl") == 1, "tombol pelajari")
	for branch in Game.skills.branches:
		main.menu.skill_screen.buttons["tab_" + branch].pressed.emit()
		await frames()
	main.menu.character.buttons["close"].pressed.emit()
	await frames()
	check(not get_tree().paused and Abilities.learned() == ["whirl"], "tutup")
	Game.s.cooldowns = {}
	p.stamina = Game.max_stamina()
	var view = get_viewport().get_visible_rect().size
	touch(Buttons.pos("wind", view, main.hud.ins))
	await frames()
	check(Game.s.cooldowns.is_empty(), "ability belum dipelajari tidak punya tombol")
	touch(Buttons.pos("whirl", view, main.hud.ins))
	await frames()
	check(Abilities.cooldown("whirl") > 0 and main.hud.finger < 0, "sentuh ability")
	for i in 3: await get_tree().process_frame
	main.fx.add("heal", p.position, 1.0, 20.0)
	main.fx.add("rain", p.position, 1.0, 20.0)
	main.fx.add("ring", p.position, 1.0, 20.0, Color.YELLOW)
	main.fx.add("hit", p.position, 1.0, 13.0)
	Game.s.buffs["rally"] = 2.0
	await frames(5)

	# Simpan/muat: skill, MP, cooldown
	Game.s.mp = 12.0
	Game.s.cooldowns = {"whirl":5.0}
	Game.slot = 1
	main.save_game()
	Game.fresh()
	check(main.load_slot(1), "muat")
	check(Skills.rank("c_whirl") == 1 and Game.s.mp == 12.0 and Abilities.cooldown("whirl") == 5.0, "skill tersimpan")

	# Migrasi v12 dan data rusak
	var old = JSON.parse_string(JSON.stringify({"version":12,"lvl":7,"points":4,"inv":{"wood":9},"coins":55,"things":[]}))
	var d = Save.migrate(old, Game.base_state())
	check(int(d.version) == Save.VERSION and d.skill_points == 6 and d.skills.is_empty() and d.mp == -1.0, "migrasi v12")
	check(int(d.coins) == 55 and int(d.points) == 4 and int(d.inv.wood) == 9, "data v12 utuh")
	d = Save.migrate({"version":13,"inv":{},"things":[],"skills":{"c_power":99,"hantu":1,"s_vital":"x"},"skill_points":-3,"mp":"x","cooldowns":{"whirl":999,"zz":1},"buffs":5}, Game.base_state())
	check(d.skills == {"c_power":3} and d.skill_points == 0 and d.cooldowns == {"whirl":8.0} and d.buffs.is_empty(), "data rusak")

	# Panel debug dan loop game asli
	var panel = main.hud.get_parent().get_child(1)
	Game.fresh()
	main.reset()
	for a in preload("res://scripts/skills/debug_skill.gd").ACTIONS:
		if a[0] not in ["k_back", "k_old12", "k_reset"]: panel.run(a[0])
	panel.run("k_old12")
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Save.path(2)))
	check(int(raw.version) == 12 and not raw.has("skills") and raw.has("coins") and main.load_slot(2), "debug save v12")
	panel.run("k_all")
	panel.run("k_farm")
	panel.run("k_ring")
	main.set_process(true)
	for i in 90:
		if i % 15 == 0:
			Game.s.cooldowns = {}
			Game.s.mp = Game.max_mp()
			Game.s.hp = 20
			p.stamina = Game.max_stamina()
			for id in Game.skills.abilities: main.act("cast_" + id)
		await get_tree().process_frame

	print("SMOKE SKILL OK" if fails == 0 else "SMOKE SKILL GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
