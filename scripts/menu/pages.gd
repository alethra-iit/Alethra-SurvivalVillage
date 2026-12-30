extends RefCounted
# Isi layar menu. "m" adalah node menu.
const W = preload("res://scripts/menu/widgets.gd")
const Slots = preload("res://scripts/menu/slots.gd")
const Save = preload("res://scripts/save.gd")
const Settings = preload("res://scripts/settings.gd")
const Licenses = preload("res://scripts/menu/licenses.gd")

static func main_menu(m):
	# Tombol Kembali di menu utama = keluar, sesuai kebiasaan Android.
	m.show_screen("main", "SURVIVAL VILLAGE", func(): m.get_tree().quit(), true)
	var last = Save.latest(Game.base_state())
	if last > 0:
		m.add("Lanjutkan (slot %d)" % last, func():
			if m.main.load_slot(last): m.close())
	m.add("Game Baru", func(): Slots.open(m, "new"))
	m.add("Muat Game", func(): Slots.open(m, "load"))
	m.add("Pengaturan", func(): settings(m))
	m.add("Kredit", func(): credits(m))
	m.add("Keluar", func(): m.get_tree().quit())

static func pause_menu(m):
	m.show_screen("pause", "JEDA", m.close, false)
	m.add("Lanjutkan Main", m.close)
	m.add("Simpan", func(): Slots.open(m, "save"))
	m.add("Muat", func(): Slots.open(m, "load"))
	m.add("Pengaturan", func(): settings(m))
	m.add("Menu Utama", m.quit_to_main)

static func settings(m):
	m.show_screen("settings", "Pengaturan", m.home)
	var change = func(f: Callable):
		f.call()
		m.main.hud.queue_redraw()
		settings(m)
	m.add("Autosave tiap: %d detik" % Settings.interval, func(): change.call(Settings.next_interval))
	m.add("Latar tombol: %s" % Settings.ALPHAS[Settings.alpha][0], func(): change.call(Settings.next_alpha))
	m.add("Layar tetap menyala: %s" % ("Ya" if Settings.keep_on else "Tidak"), func(): change.call(Settings.toggle_keep_on))
	m.add("Volume musik: %d%%" % Settings.music, func(): change.call(Settings.next_music))
	m.add("Volume efek: %d%%" % Settings.sfx, func(): change.call(Settings.next_sfx))
	m.add("Batas FPS: %d%s" % [Settings.fps, " (hemat baterai)" if Settings.fps == 30 else ""], func(): change.call(Settings.next_fps))
	m.add("Kembali", m.home)

static func credits(m):
	m.show_screen("credits", "Kredit", m.home)
	var text = "Survival Village v%s\nSprite, musik, dan efek suara dibuat sendiri untuk proyek ini (CC0 1.0).\nIkon aplikasi dan logo pembuka: logo Godot Engine (CC BY 4.0).\n\nDibuat dengan Godot Engine.\n\n%s" % [
		ProjectSettings.get_setting("application/config/version"), Engine.get_license_text()]
	m.box.add_child(W.scroll_text(text))
	m.add("Lisensi pihak ketiga", func(): Licenses.open(m))
	m.add("Kembali", m.home)
