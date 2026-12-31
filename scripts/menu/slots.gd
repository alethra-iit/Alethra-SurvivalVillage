extends RefCounted
# Layar pilih slot. mode: "new", "load", "save".
const Save = preload("res://scripts/save.gd")
const W = preload("res://scripts/menu/widgets.gd")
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
		var action := func(): pick(m, mode, n)
		var b: Button
		if mode == "load" and FileAccess.file_exists(Save.path(n)): b = _add_with_delete(m, n, action)
		else: b = m.add(describe(n), action)
		b.disabled = mode == "load" and Save.info(n, Game.base_state()).status != "ok"
	m.add("Kembali", m.home)

# Slot terisi (juga yang rusak) di layar Muat Game: tombol slot dan "Hapus" sebaris.
# Slot yang sedang dimainkan tidak bisa dihapus, karena autosave akan langsung menulisnya lagi.
static func _add_with_delete(m, n: int, action: Callable) -> Button:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	m.box.add_child(row)
	var text := describe(n)
	var slot := W.button(text, action)
	row.add_child(slot)
	m.buttons[text] = slot
	var erase := W.button("Hapus", func(): ask_delete(m, n))
	erase.custom_minimum_size.x = 110
	erase.disabled = n == Game.active
	row.add_child(erase)
	m.buttons["Hapus slot %d" % n] = erase
	return slot

static func ask_delete(m, n: int) -> void:
	var again = func(): open(m, "load")
	m.ask("Hapus slot %d?" % n, "%s\nSave ini akan hilang dan tidak bisa dikembalikan." % describe(n), "Ya, hapus",
		func():
			Save.remove(n)
			again.call(),
		again, not m.from_pause)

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
