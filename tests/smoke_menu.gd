extends Node
# Tes Tahap 2: menu, slot, konfirmasi timpa, autosave, migrasi, pengaturan.
const Save = preload("res://scripts/save.gd")
const Settings = preload("res://scripts/settings.gd")
var fails = 0
var main
var menu

func check(ok, what):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n):
	for i in n: await get_tree().process_frame

func press(start):
	for text in menu.buttons:
		if text.begins_with(start) and not menu.buttons[text].disabled:
			menu.buttons[text].pressed.emit()
			return
	check(false, "tombol tidak ada: %s (layar %s)" % [start, menu.screen])

# Klik sungguhan lewat input, bukan sinyal.
func click(start):
	await frames(2)
	for text in menu.buttons:
		if text.begins_with(start):
			var at = menu.buttons[text].get_global_rect().get_center()
			for down in [true, false]:
				var e = InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_LEFT
				e.position = at
				e.pressed = down
				get_viewport().push_input(e, true)
			return
	check(false, "tombol tidak ada: " + start)

func day_in(n): return Save.read(n, Game.base_state()).get("day", -1)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Save.dir = "user://smoke/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	for f in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + f)
	Settings.interval = 60
	main = load("res://main.tscn").instantiate()
	main.process_mode = Node.PROCESS_MODE_PAUSABLE  # seperti di game asli
	add_child(main)
	menu = main.menu
	await frames(5)

	# Menu utama tanpa save
	check(menu.screen == "main" and get_tree().paused, "mulai di menu utama")
	check(not menu.buttons.keys().any(func(k): return k.begins_with("Lanjutkan")), "Lanjutkan tersembunyi tanpa save")
	main.to_background()
	check(not FileAccess.file_exists(Save.path(1)), "menu utama tidak autosave")

	# Game baru di slot kosong
	await click("Game Baru")
	await click("Slot 1")
	check(menu.screen == "creator" and get_tree().paused and Game.active == 0, "buat karakter muncul")
	check(not FileAccess.file_exists(Save.path(1)), "belum menyimpan sebelum Mulai")
	menu.go_back()
	check(menu.screen == "slots_new", "Kembali dari buat karakter")
	press("Slot 1")
	await frames(2)
	var screen = menu.creator
	var view = get_viewport().get_visible_rect()
	for c in menu.buttons.values() + [screen.name_edit, menu.frame]:
		check(view.encloses(c.get_global_rect()), "kontrol buat karakter di dalam layar")
	screen.name_edit.text = "  Budi  "
	screen.name_edit.text_changed.emit(screen.name_edit.text)
	await click("Gaya >")
	await click("Kulit 4")
	await click("Rambut 3")
	await click("Baju 2")
	await click("Celana 3")
	check(screen.look.style == 1 and screen.look.skin == 3 and screen.look.hair == 2 and screen.look.shirt == 1 and screen.look.pants == 2, "pilihan penampilan")
	await click("Mulai")
	var saved = Save.read(1, Game.base_state()).hero
	check(saved.name == "Budi" and saved.style == 1 and saved.shirt == 1 and main.player.visible, "penampilan tersimpan")
	check(Save.info(1, Game.base_state()).name == "Budi", "nama di daftar slot")
	var old = Game.base_state()
	old.erase("hero")
	check(Save.migrate(old, Game.base_state()).hero == Game.Hero.blank(), "save lama pakai penampilan bawaan")
	var bad = Game.base_state().merged({"hero":{"name":5, "style":99, "skin":-3, "hair":"x"}}, true)
	var fixed = Save.migrate(bad, Game.base_state()).hero
	check(fixed.name == "" and fixed.style == 5 and fixed.skin == 0 and fixed.hair == 0, "nilai rusak diperbaiki")
	check(menu.screen == "" and not get_tree().paused and Game.active == 1 and day_in(1) == 1, "game baru slot 1")

	# SLOT tidak memindahkan tujuan autosave
	Save.write(2, Game.base_state().merged({"day":9}, true))
	main.act("slot")
	Game.s.day = 4
	main.autosave()
	check(day_in(1) == 4 and day_in(2) == 9, "autosave tetap di slot 1")

	# SIMPAN ke slot terisi minta konfirmasi
	main.act("save")
	check(menu.screen == "confirm" and get_tree().paused and day_in(2) == 9, "konfirmasi HUD")
	press("Batal")
	check(menu.screen == "" and day_in(2) == 9 and Game.active == 1, "batal tidak menimpa")
	main.act("save")
	press("Ya")
	check(day_in(2) == 4 and Game.active == 2 and not get_tree().paused, "timpa setelah setuju")

	# Jeda menghentikan game
	main.act("pause")
	var t = Game.s.t
	await frames(10)
	check(menu.screen == "pause" and Game.s.t == t, "jeda membekukan waktu")
	menu.go_back()
	check(menu.screen == "" and not get_tree().paused, "Kembali menutup jeda")
	menu.go_back()
	check(menu.screen == "pause", "Kembali membuka jeda")

	# Simpan dari menu jeda
	press("Simpan")
	press("Slot 3")
	check(menu.screen == "slots_save" and day_in(3) == 4 and Game.active == 3, "simpan ke slot kosong")
	press("Slot 1")
	check(menu.screen == "confirm", "konfirmasi dari menu jeda")
	press("Batal")
	check(menu.screen == "slots_save", "batal kembali ke daftar slot")
	menu.go_back()
	menu.close()

	# Autosave berkala
	Game.s.day = 5
	main.auto_t = 59.99
	await frames(5)
	check(day_in(3) == 5 and main.flash > 0, "autosave berkala")

	# Notifikasi sistem
	for what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST]:
		menu.close()
		Game.s.day += 1
		main.notification(what)
		check(day_in(3) == Game.s.day, "autosave notifikasi %d" % what)
		check((menu.screen == "pause") == (what != NOTIFICATION_WM_CLOSE_REQUEST), "jeda otomatis %d" % what)

	# Muat slot lain menyimpan permainan berjalan dulu
	menu.close()
	Game.s.day = 20
	check(main.load_slot(1) and Game.active == 1 and day_in(3) == 20, "pindah slot")
	# Muat slot sendiri = kembali ke isi file
	Game.s.day = 30
	check(main.load_slot(1) and int(Game.s.day) == 4, "muat ulang slot aktif")

	# Menu utama menyimpan lalu menonaktifkan autosave
	main.act("pause")
	Game.s.day = 11
	press("Menu Utama")
	check(menu.screen == "main" and Game.active == 0 and day_in(1) == 11, "keluar ke menu utama")
	Game.s.day = 99
	main.notification(NOTIFICATION_APPLICATION_PAUSED)
	check(day_in(1) == 11, "tidak autosave di menu utama")

	# Lanjutkan memilih yang terbaru
	for n in [1, 2, 3]:
		Save.write(n, Game.base_state().merged({"day":n + 40, "saved_at":[100, 300, 200][n - 1]}, true))
	menu.open_main()
	press("Lanjutkan (slot 2)")
	check(int(Game.s.day) == 42 and Game.active == 2, "Lanjutkan")

	# Game baru di atas save: konfirmasi
	menu.open_main()
	press("Game Baru")
	press("Slot 2")
	check(menu.screen == "confirm" and day_in(2) == 42, "konfirmasi game baru")
	menu.go_back()
	check(menu.screen == "slots_new" and day_in(2) == 42, "batal game baru")
	press("Slot 2")
	press("Ya")
	check(menu.screen == "creator" and day_in(2) == 42, "timpa baru terjadi saat Mulai")
	press("Mulai")
	check(day_in(2) == 1 and int(Game.s.day) == 1, "game baru menimpa")

	# Migrasi v2 (format Tahap 1) lewat alat debug, tanpa menimpa
	DirAccess.remove_absolute(Save.path(3))
	var panel = main.hud.get_parent().get_child(1)
	Game.s.day = 8
	var one = FileAccess.get_file_as_string(Save.path(1))
	panel.run("old")
	var raw = JSON.parse_string(FileAccess.get_file_as_string(Save.path(3)))
	check(int(raw.version) == 2 and not raw.has("saved_at"), "alat save v2")
	check(FileAccess.get_file_as_string(Save.path(1)) == one, "alat tidak menimpa")
	check(Save.info(3, Game.base_state()).when > 1000, "waktu save lama dari file")
	check(main.load_slot(3) and int(Game.s.version) == Save.VERSION and int(Game.s.day) == 8, "muat v2")

	# Save rusak: tidak bisa dipilih di Muat, tidak mengganti tujuan autosave
	var f = FileAccess.open(Save.path(1), FileAccess.WRITE)
	f.store_string("rusak{")
	f.close()
	check(not main.load_slot(1) and Game.active == 3, "save rusak ditolak")
	menu.open_main()
	press("Muat Game")
	check(menu.buttons.keys().any(func(k): return k.begins_with("Slot 1") and menu.buttons[k].disabled), "slot rusak nonaktif")
	menu.go_back()

	# Pengaturan tersimpan
	press("Pengaturan")
	press("Autosave tiap")
	press("Latar tombol")
	press("Layar tetap")
	Settings.interval = 60
	Settings.alpha = 1
	Settings.keep_on = true
	Settings.load_file()
	check(Settings.interval == 180 and Settings.alpha == 2 and not Settings.keep_on, "pengaturan tersimpan")
	press("Kembali")
	press("Kredit")
	press("Kembali")
	check(menu.screen == "main", "kredit kembali")

	# Hapus slot dari Muat Game: konfirmasi, batal, lalu kosong. Slot rusak juga bisa.
	Game.active = 0
	Save.write(2, Game.base_state().merged({"day":7, "saved_at":100}, true))
	menu.open_main()
	press("Muat Game")
	check(menu.buttons.has("Hapus slot 1") and menu.buttons.has("Hapus slot 2"), "tombol hapus di slot terisi")
	await click("Hapus slot 2")
	check(menu.screen == "confirm" and day_in(2) == 7, "hapus minta konfirmasi")
	menu.go_back()
	check(menu.screen == "slots_load" and day_in(2) == 7, "batal hapus")
	press("Hapus slot 2")
	press("Ya, hapus")
	check(menu.screen == "slots_load" and not FileAccess.file_exists(Save.path(2)), "slot terhapus")
	check(not menu.buttons.has("Hapus slot 2") and menu.buttons.keys().has("Slot 2: kosong"), "slot jadi kosong")
	press("Hapus slot 1")
	press("Ya, hapus")
	check(not FileAccess.file_exists(Save.path(1)), "slot rusak terhapus")
	# Slot yang sedang dimainkan tidak bisa dihapus dari menu jeda.
	main.new_game(2)
	menu.close()
	menu.open_pause()
	press("Muat")
	check(menu.buttons.has("Hapus slot 2") and menu.buttons["Hapus slot 2"].disabled, "slot aktif terlindungi")

	for file in DirAccess.get_files_at(Save.dir): DirAccess.remove_absolute(Save.dir + file)
	print("SMOKE MENU OK" if fails == 0 else "SMOKE MENU GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
