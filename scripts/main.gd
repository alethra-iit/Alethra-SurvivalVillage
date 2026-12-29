extends Node2D
const World = preload("res://scripts/world.gd")
const Player = preload("res://scripts/player.gd")
const Enemies = preload("res://scripts/enemies.gd")
const Hud = preload("res://scripts/hud.gd")
const DebugPanel = preload("res://scripts/debug_panel.gd")
const Menu = preload("res://scripts/menu/menu.gd")
const InventoryUI = preload("res://scripts/inv/inventory_ui.gd")
const CharacterUI = preload("res://scripts/character_ui.gd")
const Save = preload("res://scripts/save.gd")
const CraftingUI = preload("res://scripts/crafting_ui.gd")
const Settings = preload("res://scripts/settings.gd")
const Projectiles = preload("res://scripts/projectiles.gd")
const Farming = preload("res://scripts/farming.gd")
const BuildMenu = preload("res://scripts/build_menu.gd")
var world = World.new(); var player = Player.new(); var hud = Hud.new(); var enemies = Enemies.new()
var night = CanvasModulate.new(); var projectiles = Projectiles.new(); var menu = Menu.new(); var inv_ui = InventoryUI.new(); var character_ui = CharacterUI.new()
var crafting_ui = CraftingUI.new(); var build_menu = BuildMenu.new(); var auto_t = 0.0; var test_interval = 0.0; var flash = 0.0
func _ready():
	for n in [world, player, enemies, night, projectiles]: add_child(n)
	var layer = CanvasLayer.new(); add_child(layer); layer.add_child(hud); hud.pressed.connect(act)
	if ProjectSettings.get_setting("survival/debug/enabled", false):
		var panel = DebugPanel.new(); panel.main = self; layer.add_child(panel)
	Settings.load_file(); build_menu.main = self; add_child(build_menu); crafting_ui.main = self; add_child(crafting_ui); inv_ui.main = self; add_child(inv_ui); menu.main = self; add_child(menu); character_ui.main = self; add_child(character_ui)
	Game.active = 0; reset(); menu.open_main()
func reset():
	auto_t = 0.0; flash = 0.0; world.build = 0; world.selected_kind = ""; player.stamina = Game.max_stamina(); player.swing = 0.0; player.dodge = 0.0; player.face = Vector2.DOWN
	hud.release()
	if inv_ui.visible: inv_ui.close()
	if character_ui.visible: character_ui.close()
	if crafting_ui.visible: crafting_ui.close()
	if build_menu.visible: build_menu.close_menu()
	enemies.restore(Game.s.enemies); projectiles.clear_active(); world.shots = []; player.position = Vector2(Game.s.pos[0], Game.s.pos[1])
func pack(): Game.s.pos = [player.position.x, player.position.y]; Game.s.enemies = enemies.serialize()
func save_game():
	pack(); var ok = Game.save_game()
	if ok: auto_t = 0.0
	return ok
func request_save(n, done = Callable()):
	var write = func():
		Game.slot = n; save_game()
		if done.is_valid(): done.call()
		else: menu.close()
	if FileAccess.file_exists(Save.path(n)): menu.ask_overwrite(n, write, done if done.is_valid() else menu.close)
	else: write.call()
func autosave() -> bool:
	if Game.active == 0: return false
	pack(); var ok = Game.autosave(); auto_t = 0.0
	if ok: flash = 2.0
	else: Game.msg = "Autosave gagal (slot %d)" % Game.active
	return ok
func new_game(n): Game.fresh(); Game.slot = n; reset(); save_game()
func load_slot(n) -> bool:
	if n != Game.active and Save.info(n, Game.base_state()).status == "ok": autosave()
	Game.slot = n
	if not Game.load_game(): return false
	reset(); return true
func to_background():
	if Game.active == 0: return
	autosave()
	if inv_ui.visible: inv_ui.close()
	if character_ui.visible: character_ui.close()
	if crafting_ui.visible: crafting_ui.close()
	if build_menu.visible: build_menu.close_menu()
	if not menu.visible: menu.open_pause()
func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT: to_background()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST: autosave()
func act(id):
	if id.begins_with("quick_"):
		var qi = int(id.trim_prefix("quick_"))
		if qi >= 0 and qi < Game.s.quick.size():
			var item_id = str(Game.s.quick[qi])
			if item_id == "": Game.msg = "Quick slot %d kosong (atur di TAS)" % (qi + 1)
			else: Game.use_item(item_id, -1, player)
		return
	match id:
		"attack":
			if player.swing > 0.0: return
			var weapon = Game.weapon()
			var damage = float(weapon.get("damage", Game.atk()))
			var critical = randf() < Game.crit_chance()
			if critical: damage *= 2.0; Game.msg = "Serangan kritis! %d damage" % roundi(damage)
			var weapon_type = str(weapon.get("weapon_type", "sword"))
			var duration = float(weapon.get("cooldown", 0.5))
			player.begin_attack(str(weapon.get("animation", "slash")), duration)
			if weapon_type == "bow":
				if Game.count("arrow") <= 0:
					player.swing = 0.0; Game.msg = "Panah habis. Buat panah di Workbench."; return
				Game.add("arrow", -1)
				projectiles.fire(player.position + player.face * 18.0, player.face, float(weapon.get("projectile_speed", 430)), damage, float(weapon.get("range", 285)))
				Game.msg = "Panah dilepaskan" if not critical else Game.msg
			else:
				var reach = float(weapon.get("range", 55))
				for e in enemies.alive():
					var to = e.position - player.position
					if to.length() <= reach and to.length() > 0.1 and player.face.dot(to.normalized()) > (0.2 if weapon_type == "spear" else 0.3): e.hurt(damage)
		"dodge": player.roll()
		"use": world.interact(player.position, player.position + player.face * 56)
		"build": build_menu.open_menu()
		"craft": crafting_ui.open()
		"eat": Game.eat(player)
		"inv": inv_ui.toggle()
		"character": character_ui.open()
		"save": request_save(Game.slot)
		"load": load_slot(Game.slot)
		"pause": menu.open_pause()
		"slot": Game.slot = Game.slot % 3 + 1
func _unhandled_key_input(e):
	var keys = {KEY_SPACE:"attack",KEY_K:"dodge",KEY_E:"use",KEY_B:"build",KEY_C:"craft",KEY_F:"eat",
		KEY_I:"inv",KEY_V:"character",KEY_1:"quick_0",KEY_2:"quick_1",KEY_3:"quick_2",KEY_4:"quick_3",
		KEY_F5:"save",KEY_F9:"load",KEY_TAB:"slot",KEY_P:"pause"}
	if e.pressed and not e.echo and keys.has(e.keycode): act(keys[e.keycode])
func _process(delta):
	var input = hud.stick
	if input == Vector2.ZERO: input = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	player.move(delta, input, hud.stick.length() > 0.95 or Input.is_key_pressed(KEY_SHIFT), world)
	Game.s.t += delta / 180.0; enemies.tick(delta, player, world)
	if Game.s.t >= 1:
		Game.s.t = 0.0; Game.s.day += 1; Game.add("wood", 3 * Game.population()); Game.add("food", Game.population())
		Farming.new_day()
	night.color = Color(0.45,0.45,0.7) if Game.night() else Color.WHITE
	world.tick(delta, enemies.alive())
	if Game.s.hp <= 0:
		Game.s.hp = Game.max_hp(); Game.add("wood", -int(Game.count("wood") / 4)); player.position = Vector2(0, 60); Game.msg = "Kamu pingsan. Sebagian kayu hilang."
	flash -= delta; auto_t += delta
	if auto_t >= (test_interval if test_interval > 0 else float(Settings.interval)): autosave()
	hud.queue_redraw()
