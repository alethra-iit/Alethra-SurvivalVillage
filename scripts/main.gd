extends Node2D
const AreaFx = preload("res://scripts/enemies/area_fx.gd")
const World = preload("res://scripts/world.gd")
const Player = preload("res://scripts/player.gd")
const Enemies = preload("res://scripts/enemies.gd")
const Hud = preload("res://scripts/hud.gd")
const DebugPanel = preload("res://scripts/debug_panel.gd")
const Menu = preload("res://scripts/menu/menu.gd")
const Save = preload("res://scripts/save.gd")
const Settings = preload("res://scripts/settings.gd")
const Items = preload("res://scripts/inventory/items.gd")
const Combat = preload("res://scripts/combat/combat.gd")
const Farming = preload("res://scripts/farming.gd")
const Drops = preload("res://scripts/drops.gd")
const ContextAction = preload("res://scripts/context_action.gd")
const Raid = preload("res://scripts/defense/raid.gd")
const Skills = preload("res://scripts/skills/skills.gd")
const Abilities = preload("res://scripts/skills/abilities.gd")
const Fx = preload("res://scripts/skills/fx.gd")
const Day = preload("res://scripts/time/day.gd")
const SkyFx = preload("res://scripts/time/sky.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Travel = preload("res://scripts/areas/travel.gd")
const Fishing = preload("res://scripts/fishing/fishing.gd")
const Audio = preload("res://scripts/audio/audio.gd")
const Sprites = preload("res://scripts/art/sprites.gd")
var audio = Audio.new()
var world = World.new()
var player = Player.new()
var hud = Hud.new()
var enemies = Enemies.new()
var combat = Combat.new()
var night = CanvasModulate.new()
var fx = Fx.new()
var sky = SkyFx.new()
var menu = Menu.new()
var fishing = Fishing.new()
var exit_armed = false  # pintu aktif setelah pemain keluar dari zonanya
var fade = 0.0
var auto_t = 0.0
var test_interval = 0.0  # diisi panel debug; 0 = pakai pengaturan
var flash = 0.0  # lama tulisan "Tersimpan otomatis"

func _ready():
	y_sort_enabled = true
	enemies.y_sort_enabled = true
	combat.z_index = 1
	fx.z_index = 1
	var area_fx = AreaFx.new()
	area_fx.enemies = enemies
	for n in [world, area_fx, player, enemies, combat, fx, night]: add_child(n)
	# Efek cuaca di atas dunia, di bawah HUD (lapisan terpisah, ditambahkan lebih dulu).
	var sky_layer = CanvasLayer.new()
	add_child(sky_layer)
	sky_layer.add_child(sky)
	var layer = CanvasLayer.new()
	add_child(layer)
	fx.player = player
	layer.add_child(hud)
	hud.pressed.connect(act)
	# Matikan lewat survival/debug/enabled di project.godot.
	if ProjectSettings.get_setting("survival/debug/enabled", false):
		var panel = DebugPanel.new()
		panel.main = self
		layer.add_child(panel)
	Settings.load_file()
	menu.main = self
	add_child(menu)
	Game.active = 0
	reset()
	audio.main = self
	add_child(audio)
	menu.open_main()

func reset():
	selected_slot = -1
	auto_t = 0.0
	flash = 0.0
	world.build = ""
	world.build_rotation = 0
	player.stamina = Game.max_stamina()
	player.swing = 0.0
	player.dodge = 0.0
	player.face = Vector2.DOWN
	hud.release()
	fishing.cancel()
	exit_armed = false
	fade = 0.0
	Areas.ensure(Areas.current())
	player.set_bounds(Areas.half())
	enemies.restore(Game.s.enemies)
	world.shots = []
	world.guards.reset()
	world.npcs.reset()
	combat.clear()
	fx.clear()
	Sprites.last.clear()
	player.position = Vector2(Game.s.pos[0], Game.s.pos[1])

func pack():
	Game.s.pos = [player.position.x, player.position.y]
	Game.s.enemies = enemies.serialize()

# Simpan ke slot pilihan tanpa bertanya. Dari UI pakai request_save().
func save_game():
	pack()
	var ok = Game.save_game()
	if ok: auto_t = 0.0
	return ok

# Minta konfirmasi dulu bila slot sudah berisi file.
func request_save(n, done = Callable()):
	var write = func():
		Game.slot = n
		save_game()
		if done.is_valid(): done.call()
		else: menu.close()
	if FileAccess.file_exists(Save.path(n)):
		menu.ask_overwrite(n, write, done if done.is_valid() else menu.close)
	else:
		write.call()

func autosave() -> bool:
	if Game.active == 0: return false
	pack()
	var ok = Game.autosave()
	auto_t = 0.0
	if ok: flash = 2.0
	else: Game.msg = "Autosave gagal (slot %d)" % Game.active
	return ok

func new_game(n, hero := {}):
	Game.fresh()
	if not hero.is_empty(): Game.s.hero = hero.duplicate()
	Game.slot = n
	reset()
	save_game()

func load_slot(n) -> bool:
	# Pindah ke slot lain: simpan dulu permainan yang sedang berjalan.
	if n != Game.active and Save.info(n, Game.base_state()).status == "ok":
		autosave()
	Game.slot = n
	if not Game.load_game(): return false
	reset()
	return true

# Aplikasi diminimalkan atau kehilangan fokus.
func to_background():
	if Game.active == 0: return
	autosave()
	if not menu.visible: menu.open_pause()

func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		to_background()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		autosave()

# AKSI: memancing yang berjalan, lalu yang terdekat (NPC atau bangunan/sumber daya), atau air.
func use():
	if fishing.state != "":
		fishing.press(self)
		return
	var empty: bool = not world.building_mode() and world.nearest(player.position, 60) == null
	if not world.building_mode() and talk_first():
		talk()
		return
	if empty and Fishing.available(player.position):
		fishing.start(self)
		return
	var station = world.interact(player.position, player.position + player.face * 56)
	if station != "": menu.open_crafting(station)

# Ada NPC dalam jangkauan yang tidak kalah dekat dari bangunan/sumber daya.
func talk_first() -> bool:
	var id = world.npcs.nearest(player.position)
	if id == "": return false
	var t = world.nearest(player.position, 60)
	return t == null or player.position.distance_to(world.npcs.at(id)) <= world.Solid.reach(t, player.position)

func talk() -> bool:
	var id = world.npcs.nearest(player.position)
	if id == "": return false
	menu.open_npc(id)
	return true

# Slot yang disorot menentukan fungsi AKSI (tidak disimpan di save).
var selected_slot := -1

func selected_item() -> String:
	if selected_slot < 0: return ""
	var id := str(Game.s.quick[selected_slot])
	return id if Items.slottable(id) else ""

# Ganti ke senjata berikutnya; yang lama masuk ke belakang daftar.
func next_weapon():
	if not Game.Gear.swap_weapons():
		Game.msg = "Pasang senjata di Tangan Kedua untuk berganti"
		return
	player.stamina = minf(player.stamina, Game.max_stamina())
	Game.msg = "Senjata: " + Game.Gear.title(Game.s.equip.main_hand)

# Tekan slot: sorot; tekan lagi: lepas. Mengisi slot dilakukan di layar TAS.
func use_quick(i):
	selected_slot = -1 if selected_slot == i else i
	if selected_slot < 0: Game.msg = "Pilihan slot dilepas"
	elif selected_item() == "": Game.msg = "Slot %d kosong. Isi lewat TAS." % (i + 1)
	else: Game.msg = "%s dipilih, tekan AKSI" % Game.items[selected_item()].name

func act(id):
	match id:
		"bag": menu.open_bag()
		"weapon": next_weapon()
		"char": menu.open_character()
		"quick0", "quick1", "quick2", "quick3": use_quick(int(id.right(1)))
		"sleep": menu.open_sleep()
		"calendar": menu.open_calendar()
		"attack":
			fishing.cancel()
			combat.attack(player, enemies)
		"dodge": player.roll()
		"talk": talk()
		"quests": menu.open_quests()
		"skills": menu.open_skills()
		"cast_whirl", "cast_wind", "cast_rain", "cast_rally": Abilities.cast(id.trim_prefix("cast_"), self)
		"use": ContextAction.plan(self).run.call()
		"map": menu.open_map()
		"recipes":  # tombol keyboard R: daftar resep di dalam Tas
			menu.open_bag()
			menu.bag.set_recipes(true)
		"village":  # ketukan pada barak atau tombol keyboard M
			var found: Array = world.barracks()
			if found.is_empty(): Game.msg = "Bangun Barak Pekerja di Desa dulu"
			else: menu.open_village(found[0])
		"build":
			if world.building_mode():  # tombolnya sedang berikon X
				Game.msg = "Batal memindah" if world.picking or not world.moving.is_empty() else "Batal membangun"
				world.build = ""
				hud.queue_redraw()
			elif Areas.away(): Game.msg = "Hanya bisa membangun di Desa"
			else: menu.open_build_menu()
		"rotate": world.rotate_build()
		"craft":
			if Game.Gear.at_station("sword", world, player.position): Game.craft_sword()
			else: Game.msg = "Tempa pedang di " + Game.Gear.station_names("sword")
		"eat": Items.use("food", player)
		"save": request_save(Game.slot)
		"load": load_slot(Game.slot)
		"pause": menu.open_pause()
		"slot": Game.slot = Game.slot % 3 + 1

func _unhandled_key_input(e):
	var keys = {KEY_SPACE:"attack",KEY_K:"dodge",KEY_E:"use",KEY_B:"build",KEY_C:"craft",KEY_F:"eat",KEY_F5:"save",KEY_F9:"load",KEY_TAB:"slot",KEY_P:"pause",KEY_I:"bag",KEY_H:"char",KEY_R:"recipes",KEY_V:"rotate",KEY_1:"quick0",KEY_2:"quick1",KEY_3:"quick2",KEY_4:"quick3",KEY_M:"village",KEY_Q:"quests",KEY_T:"talk",KEY_L:"skills",KEY_5:"cast_whirl",KEY_6:"cast_wind",KEY_7:"cast_rain",KEY_8:"cast_rally",KEY_N:"calendar",KEY_Z:"sleep",KEY_G:"map"}
	if e.pressed and not e.echo and keys.has(e.keycode): act(keys[e.keycode])

func _process(delta):
	var input = hud.stick
	if input == Vector2.ZERO:
		input = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	player.move(delta, input, hud.stick.length() > 0.95 or Input.is_key_pressed(KEY_SHIFT), world)
	Travel.check(self)
	fishing.tick(delta, self)
	fade -= delta * 2.5
	Game.s.t += delta / float(Game.calendar.day_seconds)
	enemies.tick(delta, player, world)
	combat.tick(delta, enemies)
	Drops.tick(self, delta)
	Raid.tick(delta, enemies)
	# Malam diperpanjang selama raid belum selesai.
	if Game.s.t >= 1 and Raid.active():
		Game.s.t = 0.999
	if Game.s.t >= 1: Day.next()
	night.color = SkyFx.tint()
	world.tick(delta, enemies.alive())
	Farming.tick(delta)
	Skills.tick(delta)
	if Game.s.hp <= 0:
		Game.s.hp = Game.max_hp()
		Game.s.buffs = {}
		combat.pull = {}  # pingsan membatalkan tarikan busur
		Game.add("wood", -int(Game.s.inv.wood / 4))
		Game.msg = "Kamu pingsan. Sebagian kayu hilang."
		# Raid berakhir agar tidak pingsan berulang di tengah penyerang.
		if Raid.active(): Raid.finish(enemies, "kalah")
		# Selalu sadar di desa, juga bila pingsan di wilayah lain.
		if Areas.away():
			Travel.go(self, Areas.HOME)
			Game.msg = "Kamu pingsan dan dibawa pulang. Sebagian kayu hilang."
		else: player.position = Vector2(0, 60)
	flash -= delta
	auto_t += delta
	if auto_t >= (test_interval if test_interval > 0 else float(Settings.interval)):
		autosave()
	hud.queue_redraw()
