extends Node2D
const World = preload("res://scripts/world.gd")
const Player = preload("res://scripts/player.gd")
const Enemies = preload("res://scripts/enemies.gd")
const Hud = preload("res://scripts/hud.gd")
const DebugPanel = preload("res://scripts/debug_panel.gd")
const Menu = preload("res://scripts/menu/menu.gd")
const InvUI = preload("res://scripts/inv/inv_ui.gd")
const CharUI = preload("res://scripts/char/char_ui.gd")
const Inventory = preload("res://scripts/inventory.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const Save = preload("res://scripts/save.gd")
const Settings = preload("res://scripts/settings.gd")
var world = World.new()
var player = Player.new()
var hud = Hud.new()
var enemies = Enemies.new()
var night = CanvasModulate.new()
var menu = Menu.new()
var inv_ui = InvUI.new()
var char_ui = CharUI.new()
var auto_t = 0.0
var test_interval = 0.0  # diisi panel debug; 0 = pakai pengaturan
var flash = 0.0  # lama tulisan "Tersimpan otomatis"

func _ready():
	for n in [world, player, enemies, night]: add_child(n)
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.pressed.connect(act)
	hud.quick_pressed.connect(use_quick)
	# Matikan lewat survival/debug/enabled di project.godot.
	if ProjectSettings.get_setting("survival/debug/enabled", false):
		var panel = DebugPanel.new()
		panel.main = self
		layer.add_child(panel)
	Settings.load_file()
	menu.main = self
	inv_ui.main = self
	char_ui.main = self
	add_child(inv_ui)
	add_child(char_ui)
	add_child(menu)
	Game.active = 0
	reset()
	menu.open_main()

func reset():
	auto_t = 0.0
	flash = 0.0
	world.build = 0
	player.stamina = Game.max_stamina()
	player.swing = 0.0
	player.crit_swing = false
	player.dodge = 0.0
	player.face = Vector2.DOWN
	hud.release()
	enemies.restore(Game.s.enemies)
	world.shots = []
	player.position = Vector2(Game.s.pos[0], Game.s.pos[1])
	if inv_ui.visible:
		inv_ui.close(false)
	if char_ui.visible:
		char_ui.close(false)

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

func new_game(n):
	Game.fresh()
	Game.slot = n
	reset()
	save_game()

func load_slot(n) -> bool:
	# Pindah ke slot lain: simpan dulu permainan yang sedang berjalan.
	if n != Game.active and Save.info(n, Game.base_state(), Game.items).status == "ok":
		autosave()
	Game.slot = n
	if not Game.load_game(): return false
	reset()
	return true

func use_item(id, from_slot = -1) -> bool:
	var ok = Game.use_item(id, player, from_slot)
	hud.queue_redraw()
	return ok

func use_quick(q_idx: int):
	if q_idx < 0 or q_idx >= Inventory.QUICK_SLOTS:
		return
	var id = str(Game.s.inventory.quick[q_idx])
	if id == "":
		inv_ui.open("Pilih item lalu tekan Q%d" % (q_idx + 1))
		return
	if Game.count(id) <= 0:
		Game.msg = "%s habis" % ItemDB.def_of(Game.items, id).name
		hud.queue_redraw()
		return
	use_item(id)

# Aplikasi diminimalkan atau kehilangan fokus.
func to_background():
	if Game.active == 0: return
	autosave()
	if not menu.visible:
		inv_ui.close(false)
		char_ui.close(false)
		menu.open_pause()

func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		to_background()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		autosave()

func act(id):
	match id:
		"attack":
			if player.swing > 0: return
			var st = Game.stats()
			var is_crit = randf() < float(st.crit_chance)
			var dmg = int(round(float(st.atk) * float(st.crit_mult))) if is_crit else int(st.atk)
			player.swing = float(st.swing_cd)
			player.crit_swing = is_crit
			var hit_any = false
			for e in enemies.alive():
				var to = e.position - player.position
				if to.length() < float(st.reach) and (to.length() < 0.001 or player.face.dot(to.normalized()) > 0.3):
					e.hurt(dmg)
					hit_any = true
			if is_crit and hit_any:
				Game.msg = "Kritis! %d dmg" % dmg
		"dodge": player.roll()
		"use": world.interact(player.position, player.position + player.face * 56)
		"build": world.build = (world.build + 1) % world.KINDS.size()
		"craft": Game.craft_sword()
		"eat": use_item("food")
		"bag":
			if inv_ui.visible: inv_ui.close()
			else: inv_ui.open()
		"char":
			if char_ui.visible: char_ui.close()
			else: char_ui.open()
		"save": request_save(Game.slot)
		"load": load_slot(Game.slot)
		"pause": menu.open_pause()
		"slot": Game.slot = Game.slot % 3 + 1

func _unhandled_key_input(e):
	if menu.visible or inv_ui.visible or char_ui.visible: return
	var keys = {KEY_SPACE:"attack",KEY_K:"dodge",KEY_E:"use",KEY_B:"build",KEY_C:"craft",KEY_F:"eat",KEY_I:"bag",KEY_U:"char",KEY_F5:"save",KEY_F9:"load",KEY_TAB:"slot",KEY_P:"pause"}
	if e.pressed and not e.echo:
		if keys.has(e.keycode):
			act(keys[e.keycode])
		elif e.keycode in [KEY_1, KEY_2, KEY_3, KEY_4]:
			use_quick(e.keycode - KEY_1)

func _process(delta):
	var input = hud.stick
	if input == Vector2.ZERO:
		input = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	player.move(delta, input, hud.stick.length() > 0.95 or Input.is_key_pressed(KEY_SHIFT), world)
	Game.s.t += delta / 180.0
	enemies.tick(delta, player, world)
	if Game.s.t >= 1:
		Game.s.t = 0.0
		Game.s.day += 1
		Game.add("wood", 3 * Game.population())
		Game.add("food", Game.population())
	night.color = Color(0.45,0.45,0.7) if Game.night() else Color.WHITE
	world.tick(delta, enemies.alive())
	if Game.s.hp <= 0:
		Game.s.hp = Game.max_hp()
		Game.add("wood", -int(Game.count("wood") / 4))
		player.position = Vector2(0, 60)
		Game.msg = "Kamu pingsan. Sebagian kayu hilang."
	flash -= delta
	auto_t += delta
	if auto_t >= (test_interval if test_interval > 0 else float(Settings.interval)):
		autosave()
	hud.queue_redraw()
