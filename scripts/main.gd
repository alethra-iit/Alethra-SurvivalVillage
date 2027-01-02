extends Node3D
var world: World
var player: Player
var cam := Camera3D.new()
var stick := Joystick.new()
var settings := SettingsUI.new()
var settings_button := TouchButton.new()
var title := Label.new()
var fade := ColorRect.new()
var cam_button := TouchButton.new()
var zoom_in := TouchButton.new()
var zoom_out := TouchButton.new()
var fps := Label.new()
var act := TouchButton.new()
var atk := TouchButton.new() # Serang, terpisah dari Aksi
const HAND := preload("res://assets/tangan.png") # ikon aksi tanpa alat
const TALK := preload("res://assets/bicara.png") # ikon Bicara
const BAG_ICON := preload("res://assets/tas.png")
const FIST := preload("res://assets/tinju.png") # ikon Serang tanpa senjata
var bag := Label.new()
var bag_button := TouchButton.new()
var full_note := Label.new()
var inventory := InventoryUI.new()
var hotbar := HotbarUI.new()
var builder := BuildMode.new()
var night := Night.new()
var status := StatusUI.new()
var note := Label.new()
var note_left := 0.0
var dialog := DialogUI.new()
var task := Label.new()
var act_was_held := false
var atk_was_held := false
var worked := Vector2i(999, 999) # petak terakhir dikerjakan
var cooldown := 0.0
var farm_full := 0.0 # lama tulisan "Tas penuh" setelah panen gagal
var fps_timer := 0.0
var env := Environment.new()
const FOV := 40.0
const BASE_SIZE := 11.0
const ZOOMS: Array[float] = [0.7, 0.85, 1.0, 1.2, 1.4] # makin besar makin jauh
var zoom_step := 2
var busy := false
var map_button := TouchButton.new()
var map_view := MapUI.new()
var save_timer := 0.0

func _ready() -> void:
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("9fd3e8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff0dd")
	env.ambient_light_energy = 0.55
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_color = Color("ffe2b8")
	sun.light_energy = 0.75
	add_child(sun)
	for i in ZOOMS.size():
		if absf(ZOOMS[i] - State.zoom) < absf(ZOOMS[zoom_step] - State.zoom):
			zoom_step = i
	cam.size = BASE_SIZE * ZOOMS[zoom_step]
	cam.fov = FOV
	cam.rotation_degrees.x = -Billboard.PITCH
	add_child(cam)
	add_child(night) # sebelum ui: tombol tidak ikut gelap
	var ui := CanvasLayer.new()
	add_child(ui)
	for c: Control in [stick, title, fade]:
		ui.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(cam_button)
	cam_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	cam_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	cam_button.position += Vector2(-24, 20)
	cam_button.custom_minimum_size = Vector2(240, 64)
	cam_button.add_theme_font_size_override("font_size", 24)
	cam_button.pressed.connect(toggle_camera)
	# Zoom di kanan bawah: terjangkau jempol kanan, jauh dari joystick.
	for z: Array in [[zoom_in, "+", -1, -224], [zoom_out, "\u2212", 1, -120]]:
		var b: TouchButton = z[0]
		ui.add_child(b)
		b.text = z[1]
		b.add_theme_font_size_override("font_size", 52)
		b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		b.offset_left = -112
		b.offset_right = -24
		b.offset_top = z[3]
		b.offset_bottom = z[3] + 88
		b.pressed.connect(change_zoom.bind(z[2]))
	change_zoom(0)
	# Tombol Aksi di sebelah kiri zoom; tahan untuk memukul berulang.
	ui.add_child(act)
	act.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	act.offset_left = -288
	act.offset_right = -144
	act.offset_top = -328
	act.offset_bottom = -184
	act.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	act.expand_icon = true
	act.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	act.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	act.add_theme_constant_override("icon_max_width", 80)
	# Tombol Serang di bawah tombol Aksi (paling dekat jempol), berlatar merah agar tidak tertukar.
	ui.add_child(atk)
	atk.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	atk.offset_left = -288
	atk.offset_right = -144
	atk.offset_top = -168
	atk.offset_bottom = -24
	atk.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	atk.expand_icon = true
	atk.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	atk.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	atk.add_theme_constant_override("icon_max_width", 80)
	var red := StyleBoxFlat.new()
	red.bg_color = Color(0.62, 0.2, 0.16, 0.65)
	red.set_corner_radius_all(6)
	for style: String in ["normal", "hover", "pressed"]:
		atk.add_theme_stylebox_override(style, red)
	ui.add_child(bag_button)
	# Ikon saja, tanpa latar, di kiri slot cepat 1.
	bag_button.icon = BAG_ICON
	bag_button.expand_icon = true
	bag_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bag_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for style: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		bag_button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	bag_button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bag_button.offset_left = -360
	bag_button.offset_right = -276
	bag_button.offset_top = -98
	bag_button.offset_bottom = -14
	bag_button.pressed.connect(open_inventory)
	ui.add_child(status)
	status.position = Vector2(24, 100)
	ui.add_child(note)
	note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	note.offset_top = -188 # di atas slot cepat
	note.offset_bottom = -148
	note.add_theme_font_size_override("font_size", 30)
	note.add_theme_constant_override("outline_size", 10)
	note.add_theme_color_override("font_outline_color", Color("4a3040"))
	note.hide()
	ui.add_child(full_note)
	full_note.text = "Tas penuh"
	full_note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	full_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	full_note.offset_top = -146
	full_note.offset_bottom = -106
	full_note.add_theme_font_size_override("font_size", 32)
	full_note.add_theme_constant_override("outline_size", 10)
	full_note.add_theme_color_override("font_outline_color", Color("4a3040"))
	full_note.hide()
	ui.add_child(bag)
	bag.position = Vector2(24, 56)
	bag.add_theme_font_size_override("font_size", 28)
	bag.add_theme_constant_override("outline_size", 8)
	bag.add_theme_color_override("font_outline_color", Color("4a3040"))
	ui.add_child(fps)
	fps.position = Vector2(24, 20)
	fps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fps.add_theme_font_size_override("font_size", 24)
	fps.add_theme_constant_override("outline_size", 8)
	fps.add_theme_color_override("font_outline_color", Color("4a3040"))
	fps.text = "FPS --"
	apply_camera()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color("4a3040"))
	fade.color = Color(0.1, 0.07, 0.12, 0)
	ui.add_child(hotbar)
	hotbar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hotbar.setup(State.bag)
	# Terakhir ditambahkan: menerima sentuhan lebih dulu daripada joystick dan tombol.
	ui.add_child(inventory)
	inventory.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inventory.setup(State.bag)
	inventory.closed.connect(show_controls.bind(true))
	ui.add_child(builder)
	builder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	builder.stick = stick
	builder.closed.connect(func():
		stick.fixed = State.stick_fixed
		show_controls(true))
	ui.add_child(task)
	task.position = Vector2(24, 240)
	task.mouse_filter = Control.MOUSE_FILTER_IGNORE
	task.add_theme_font_size_override("font_size", 24)
	task.add_theme_constant_override("outline_size", 8)
	task.add_theme_color_override("font_outline_color", Color("4a3040"))
	ui.add_child(dialog)
	dialog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dialog.closed.connect(end_talk)
	dialog.accepted.connect(func(): say(Quest.act(), 3.0))
	# Tombol Atur di bawah tombol kamera.
	ui.add_child(settings_button)
	settings_button.text = "Atur"
	settings_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	settings_button.offset_left = -184
	settings_button.offset_right = -24
	settings_button.offset_top = 100
	settings_button.offset_bottom = 164
	settings_button.add_theme_font_size_override("font_size", 24)
	settings_button.pressed.connect(open_settings)
	ui.add_child(settings)
	settings.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings.closed.connect(show_controls.bind(true))
	settings.chosen.connect(set_stick)
	# Tombol Peta di bawah tombol Atur.
	ui.add_child(map_button)
	map_button.text = "Peta"
	map_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	map_button.offset_left = -184
	map_button.offset_right = -24
	map_button.offset_top = 180
	map_button.offset_bottom = 244
	map_button.add_theme_font_size_override("font_size", 24)
	map_button.pressed.connect(open_map)
	ui.add_child(map_view)
	map_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map_view.closed.connect(show_controls.bind(true))
	stick.fixed = State.stick_fixed
	stick.queue_redraw()
	load_world(State.pos)

func open_map() -> void:
	if busy or inventory.visible or builder.visible or dialog.visible or settings.visible:
		return
	stick.reset()
	player.input = Vector2.ZERO
	show_controls(false)
	map_view.open(Vector2(player.position.x, player.position.z))

func open_settings() -> void:
	if busy or inventory.visible or builder.visible or dialog.visible or settings.visible:
		return
	stick.reset()
	player.input = Vector2.ZERO
	show_controls(false)
	settings.open(State.stick_fixed)

func set_stick(fixed: bool) -> void:
	State.stick_fixed = fixed
	stick.fixed = fixed
	stick.reset()
	State.save()

func open_talk() -> void:
	if busy or inventory.visible or builder.visible or dialog.visible:
		return
	stick.reset()
	player.input = Vector2.ZERO
	var to := world.npc.position - player.position
	player.dir = Character.sector(Vector2(to.x, to.z))
	world.farm.point(Vector2i.ZERO, false)
	show_controls(false)
	dialog.open("%s - %s" % [Quest.NAME, Quest.JOB], Quest.talk())

func end_talk() -> void:
	act_was_held = true # tombol yang masih ditahan tidak membuka dialog lagi
	show_controls(true)

func open_builder() -> void:
	if busy or inventory.visible or builder.visible or dialog.visible:
		return
	if not World.in_village(player.position):
		say("Membangun hanya bisa di Desa Utama")
		return
	stick.reset()
	player.input = Vector2.ZERO
	show_controls(false)
	builder.open(world, player)

func open_inventory() -> void:
	if busy or inventory.visible or builder.visible or dialog.visible:
		return
	stick.reset()
	player.input = Vector2.ZERO
	show_controls(false)
	inventory.open()

# Kontrol di belakang layar tas disembunyikan dan dilepas.
func show_controls(on: bool) -> void:
	for b: TouchButton in [act, atk, bag_button, zoom_in, zoom_out, cam_button, settings_button, map_button]:
		b.release()
		b.visible = on
	stick.visible = on
	hotbar.visible = on

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo():
		return
	if map_view.visible:
		if e.keycode == KEY_M or e.is_action("ui_cancel"):
			map_view.close()
		return
	if e.keycode == KEY_M:
		open_map()
		return
	if settings.visible:
		if e.is_action("ui_cancel"):
			settings.close()
		return
	if dialog.visible:
		if e.is_action("ui_accept"):
			dialog.forward()
		elif e.is_action("ui_cancel"):
			dialog.close()
		return
	if builder.visible:
		if e.keycode == KEY_B or e.is_action("ui_cancel"):
			builder.close()
	elif e.keycode == KEY_B and not inventory.visible:
		open_builder()
	elif e.keycode >= KEY_1 and e.keycode <= KEY_5 and not inventory.visible:
		hotbar.choose(e.keycode - KEY_1)
	elif e.keycode == KEY_E and not inventory.visible:
		eat()
	elif e.keycode == KEY_I and not inventory.visible:
		open_inventory()
	elif inventory.visible and (e.keycode == KEY_I or e.is_action("ui_cancel")):
		inventory.close()

func say(text: String, seconds := 2.0) -> void:
	note.text = text
	note_left = seconds

func eat(from_hand := false) -> void:
	if busy or inventory.visible or builder.visible or dialog.visible:
		return
	var food := State.bag.held() if from_hand else "wortel"
	var why := Survival.eat(food, from_hand)
	if why != "":
		say(why)
		return
	say("Nyam! Kenyang +%d" % Survival.FOOD[food])
	# Makanan kecil naik di atas kepala.
	var s := Billboard.sprite(Art.get_tex(food))
	s.position = Vector3(0, 1.6, 0)
	s.no_depth_test = true
	player.add_child(s)
	var tw := s.create_tween()
	tw.tween_property(s, "position:y", 2.3, 0.6)
	tw.tween_callback(s.queue_free)

# Jam dan lapar berjalan terus, juga saat tas atau mode bangun terbuka.
func survive(delta: float) -> void:
	var before := State.food
	Survival.advance(delta)
	if before > Survival.LOW and State.food <= Survival.LOW:
		say("Perut mulai lapar. Pilih wortel di slot cepat.", 4.0)
	elif before > 0.0 and State.food <= 0.0:
		say("Sangat lapar: jalan jadi pelan", 4.0)
	player.pace = Survival.speed()
	note_left -= delta
	var free_view := not inventory.visible and not builder.visible and not dialog.visible and not settings.visible
	note.visible = note_left > 0.0 and free_view
	task.text = Quest.tracker()
	task.visible = free_view
	status.refresh()
	night.update(Survival.hour(), cam, world, player.position)
	world.terrain.set_shadows(Night.shadows(Survival.hour()))

func load_world(at: Vector2) -> void:
	world = World.new()
	add_child(world)
	world.build("desa")
	player = Player.new()
	world.add_child(player)
	player.setup(world.terrain, at)
	env.background_color = Color("3480ba") # sewarna laut lepas
	move_player(at)

# Pindah seketika (memuat, pingsan): siapkan sekitar tujuan dulu.
func move_player(at: Vector2) -> void:
	world.stream(at, true)
	at = world.free_spot(at)
	player.teleport(at)
	State.pos = at
	State.save()
	title.text = WorldData.region_name(at)
	cam.position = cam_target()

func apply_camera() -> void:
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE if State.perspective else Camera3D.PROJECTION_ORTHOGONAL
	cam_button.text = "Kamera: Perspektif" if State.perspective else "Kamera: Lama"

func toggle_camera() -> void:
	State.perspective = not State.perspective
	apply_camera()
	cam.position = cam_target()
	State.save()

func change_zoom(step: int) -> void:
	zoom_step = clampi(zoom_step + step, 0, ZOOMS.size() - 1)
	zoom_in.disabled = zoom_step == 0
	zoom_out.disabled = zoom_step == ZOOMS.size() - 1
	if step != 0:
		State.zoom = ZOOMS[zoom_step]
		State.save()

func cam_target() -> Vector3:
	var seen := builder.at if builder.visible else player.position
	var focus := seen + Vector3(0, 0.8, 0)
	# Jarak perspektif dibuat agar ukuran karakter sama dengan kamera lama.
	var distance := cam.size / 2.0 / tan(deg_to_rad(FOV / 2.0)) if State.perspective else 30.0
	return focus + cam.basis.z * distance

func _process(delta: float) -> void:
	fps_timer += delta
	farm_full -= delta
	world.farm.update()
	# Chunk di sekitar pandangan dimuat sedikit demi sedikit.
	var seen := builder.at if builder.visible else player.position
	world.stream(Vector2(seen.x, seen.z))
	if fps_timer >= 0.5:
		fps_timer = 0.0
		fps.text = "FPS %d" % Engine.get_frames_per_second()
		title.text = WorldData.region_name(Vector2(player.position.x, player.position.z))
	cam.size = lerpf(cam.size, BASE_SIZE * ZOOMS[zoom_step], 1.0 - exp(-12.0 * delta))
	cam.position = cam.position.lerp(cam_target(), 1.0 - exp(-8.0 * delta))
	survive(delta)
	world.npc.update(delta, player.position)
	if busy:
		return
	if dialog.visible or settings.visible or map_view.visible:
		player.input = Vector2.ZERO
		world.gather.update(delta, player.position)
		update_hud()
		return
	if inventory.visible or builder.visible: # dunia tetap berjalan, pemain diam
		player.input = Vector2.ZERO
		if builder.visible:
			build_walk()
		world.farm.point(Vector2i.ZERO, false)
		world.gather.update(delta, player.position)
		update_hud()
		if builder.visible:
			builder.refresh()
		return
	steer()
	gathering(delta)
	if fight(delta):
		return
	State.pos = Vector2(player.position.x, player.position.z)
	save_timer += delta
	if save_timer > 3.0:
		save_timer = 0.0
		State.save()

# Gerak pemain dari joystick atau keyboard.
func steer() -> void:
	var keys := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	player.input = stick.value if stick.value != Vector2.ZERO else keys
	# Lari: joystick didorong penuh (berhenti lari bila ditarik di bawah 85%), atau Shift di PC.
	if stick.value != Vector2.ZERO:
		player.sprint = stick.value.length() > (0.85 if player.sprint else 0.98)
	else:
		player.sprint = Input.is_key_pressed(KEY_SHIFT)

# Saat menaruh atau memindah, pemain tetap bisa berjalan dan benda ikut di depannya.
# Seret layar hanya menggeser benda; pemain diam.
func build_walk() -> void:
	var on := not builder.menu.visible
	if stick.visible != on:
		stick.reset()
		stick.visible = on
	if not on:
		return
	stick.fixed = true # separuh layar lain tetap bisa diseret
	steer()
	State.pos = Vector2(player.position.x, player.position.z)
	if player.input != Vector2.ZERO:
		builder.follow(player.input)

func strike(foe: Monster) -> void:
	var me := Vector2(player.position.x, player.position.z)
	if foe.dead or me.distance_to(foe.flat()) > Combat.REACH + 0.4:
		return
	if not foe.hit(Combat.damage(), me):
		return
	Combat.popup(world, foe.position, "+%d EXP" % foe.info.xp, Color("ffd23c"))
	if Combat.gain(foe.info.xp):
		say("Naik ke level %d! HP penuh." % State.level, 3.0)
	State.save()

# Monster diam selama tas atau dialog terbuka. true = pemain kalah.
func fight(delta: float) -> bool:
	Combat.advance(delta)
	for foe in world.monsters:
		if foe.position.distance_to(player.position) > 45.0:
			continue
		var n := foe.update(delta, player.position)
		if n > 0:
			Combat.hurt(n)
			Combat.popup(world, player.position, "-%d" % n, Color("ff7a5c"))
			player.sprite.modulate = Color(1, 0.4, 0.4)
			player.sprite.create_tween().tween_property(player.sprite, "modulate", Color.WHITE, 0.3)
	if State.hp > 0.0:
		return false
	defeat()
	return true

# Kalah: kembali ke Desa Utama dengan HP penuh. Item, EXP, dan level tetap.
func defeat() -> void:
	busy = true
	player.input = Vector2.ZERO
	player.set_physics_process(false)
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.4)
	await tw.finished
	State.hp = Combat.max_hp()
	move_player(Vector2(0, 3))
	say("Kamu pingsan dan dibawa pulang ke desa.", 4.0)
	tw = create_tween()
	tw.tween_property(fade, "color:a", 0.0, 0.4)
	await tw.finished
	busy = false

func update_hud() -> void:
	bag.text = "Kayu %d   Batu %d   Wortel %d" % [State.bag.total("kayu"), State.bag.total("batu"), State.bag.total("wortel")]
	full_note.visible = (world.gather.full or farm_full > 0.0) and not inventory.visible and not builder.visible and not dialog.visible

func gathering(delta: float) -> void:
	var g := world.gather
	g.update(delta, player.position)
	update_hud()
	var held := act.finger != -1 or Input.is_action_pressed("ui_accept")
	var pressed := held and not act_was_held
	act_was_held = held
	var item := State.bag.held()
	player.pose = Character.pose(item)
	cooldown -= delta
	attack()
	# NPC didahulukan; bicara hanya pada tekanan baru, bukan saat ditahan.
	if world.npc and world.npc.near(player.position):
		world.farm.point(Vector2i.ZERO, false)
		show_action("Bicara", "", true)
		if pressed:
			open_talk()
		return
	var food := Survival.FOOD.has(item)
	var o: Dictionary = g.target(player.position, item) if item in ["kapak", "beliung", "sekop"] else {}
	var tile := Farm.front(player.position, player.dir)
	# Petak ladang: cangkul dan siram butuh alat; tanam dan panen tidak.
	var verb := world.farm.verb(tile) if o.is_empty() and not food else ""
	var need: String = {"Cangkul": "cangkul", "Siram": "penyiram"}.get(verb, "")
	if item == "cangkul" and verb != "" and world.farm.empty(tile):
		verb = "Ratakan" # petak belum ditanami
		need = "cangkul"
	# Sekop mencabut tanaman beri; bibit di tangan berarti menanam.
	if o.is_empty() and item == "sekop" and World.in_village(player.position) and State.plants.has(Farm.key(tile)):
		verb = "Gali"
		need = "sekop"
	elif item == "bibitberi" and world.farm.can_plant(tile):
		verb = "Tanam"
		need = "bibitberi"
	var missing := "" # alat yang kurang untuk petak di depan
	if need != "" and item != need:
		missing = need
		verb = ""
	# Tanaman beri liar berbuah bisa dipetik tanpa alat.
	var berry := g.ripe(player.position) if o.is_empty() and verb == "" and not food else {}
	world.farm.point(tile, verb != "")
	if food:
		show_action("Makan", item, State.food <= Survival.FULL - 5.0)
		if pressed:
			eat(true)
	elif not o.is_empty():
		show_action("Gali" if o.gone else Gather.RULES[o.kind].verb, item, true)
		if held and cooldown <= 0.0:
			cooldown = 0.55
			var to: Vector3 = o.at - player.position
			var stump: bool = o.gone
			var motion: String = {"kapak": "chop", "beliung": "chop_beliung", "sekop": "dig_sekop"}[item]
			player.chop(Vector2(to.x, to.z), func():
				if stump:
					g.dig(o)
				elif not o.gone:
					g.hit(o, player.position), motion)
	elif verb != "":
		show_action(verb, need, true)
		# Meratakan selalu butuh tekanan baru; tahan tombol tidak bolak-balik di petak sama.
		if held and cooldown <= 0.0 and (pressed or (verb != "Ratakan" and need != "bibitberi" and (verb != "Cangkul" or tile != worked))):
			cooldown = 0.55
			worked = tile
			var to := Farm.centre(tile) - player.position
			var aim := Vector2(to.x, to.z)
			var farm := world.farm
			var apply := func():
				if not farm.act(tile):
					farm_full = 2.0
			match verb:
				"Cangkul":
					player.chop(aim, apply, "hoe")
				"Ratakan":
					player.chop(aim, farm.flatten.bind(tile), "hoe")
				"Siram":
					player.chop(aim, apply, "water")
				"Gali":
					player.chop(aim, farm.uproot.bind(tile), "dig_sekop")
				"Tanam" when need == "bibitberi":
					player.chop(aim, func():
						# Slot bisa diganti selagi menunduk: cek lagi sebelum memakai bibit.
						if State.bag.held() == "bibitberi" and farm.can_plant(tile):
							farm.plant(tile)
							State.bag.use_held()
							State.save(), "reach")
				_: # tanam, petik, panen
					player.chop(aim, apply, "reach")
	elif not berry.is_empty():
		show_action("Petik", "", true)
		if held and cooldown <= 0.0:
			cooldown = 0.55
			var to: Vector3 = berry.at - player.position
			player.chop(Vector2(to.x, to.z), func():
				if not berry.gone and not g.picked(berry) and not g.pick(berry):
					farm_full = 2.0, "reach")
	elif item == "palu" and World.in_village(player.position):
		show_action("Bangun", item, true)
		if pressed:
			open_builder()
	else:
		var idle: String = {"kapak": "Tebang", "beliung": "Pecah", "sekop": "Gali", "palu": "Bangun", "cangkul": "Cangkul", "penyiram": "Siram", "bibitberi": "Tanam"}.get(item, "Aksi")
		show_action(idle, item, false)
		var near := g.target(player.position)
		if not near.is_empty():
			missing = "sekop" if near.gone else Gather.RULES[near.kind].tool
		if pressed and missing != "":
			say("Pilih %s di slot cepat" % Bag.NAMES[missing])

# Serang punya tombol sendiri (PC: F). Tahan untuk memukul berulang; tanpa
# monster di dekatnya, ayunan mengarah ke depan.
func attack() -> void:
	var foe := world.foe(player.position)
	var armed := State.bag.armed()
	var weapon := str(State.bag.slots[Bag.WEAPON][0]) if armed else ""
	atk.icon = Art.get_tex(weapon) if armed else FIST
	atk.self_modulate.a = 1.0 if armed else 0.55
	if foe:
		player.pose = ""
	var held := atk.finger != -1 or Input.is_key_pressed(KEY_F)
	var pressed := held and not atk_was_held
	atk_was_held = held
	if not armed:
		if pressed:
			say("Pasang senjata di slot Senjata lewat Tas", 3.0)
	elif held and cooldown <= 0.0:
		cooldown = 0.6
		var aim := Vector2.from_angle(PI / 2 - player.dir * PI / 4)
		var impact := Callable()
		if foe:
			var to := foe.position - player.position
			aim = Vector2(to.x, to.z)
			impact = strike.bind(foe)
		# Sekop sebagai senjata memakai ayunan dari atas.
		player.chop(aim, impact, "hoe_sekop" if weapon == "sekop" else "sword")

# Tombol Aksi hanya ikon (text dipakai untuk memilih ikon); redup jika tidak bisa dipakai sekarang.
func show_action(text: String, item: String, ready: bool) -> void:
	# Tanpa alat (atau memegang benda yang tidak punya aksi): ikon tangan.
	act.icon = HAND if item == "" or text == "Aksi" else Art.get_tex(item)
	if text == "Bicara":
		act.icon = TALK
	act.self_modulate.a = 1.0 if ready else 0.55

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		State.save()
