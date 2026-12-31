extends RefCounted
# Layar pilih slot. mode: "new", "load", "save".
const Save = preload("res://scripts/save.gd")
const TITLES = {"new":"Game Baru: pilih slot", "load":"Muat Game", "save":"Simpan ke slot"}

static func describe(n) -> String:
	var i = Save.info(n, Game.base_state())
	if i.status == "kosong": return "Slot %d: kosong" % n
	if i.status == "rusak": return "Slot %d: tidak bisa dibaca" % n
	var local = int(i.when) + int(Time.get_time_zone_from_system().bias) * 60
	var when = Time.get_datetime_string_from_unix_time(local, true).left(16)
	var who: String = i.name + ", " if i.name != "" else ""
	return "Slot %d: %sHari %d, Lv %d (%s)" % [n, who, i.day, i.lvl, when]

static func open(m, mode):
	m.show_screen("slots_" + mode, TITLES[mode], m.home)
	for n in range(1, Save.SLOTS + 1):
		var b = m.add(describe(n), func(): pick(m, mode, n))
		b.disabled = mode == "load" and Save.info(n, Game.base_state()).status != "ok"
	m.add("Kembali", m.home)

static func pick(m, mode, n):
	var again = func(): open(m, mode)
	match mode:
		"load":
			if m.main.load_slot(n): m.close()
			else: again.call()
		"save": m.main.request_save(n, again)
		"new":
			var start = func(): m.open_creator(n)
			if FileAccess.file_exists(Save.path(n)):
				m.ask_overwrite(n, start, again, "Game baru akan menghapus save ini.")
			else:
				start.call()
