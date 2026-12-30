extends RefCounted
# Baca/tulis save dan migrasi antar versi.
# v1 = save lama tanpa "version". v2 = tambah monster, status raid, timer spawn.
# v3 = tambah "saved_at" (waktu simpan, untuk Lanjutkan dan daftar slot).
# v4 = tambah "quick" (4 quick slot). Jumlah di "inv" tidak diubah; item baru mulai dari 0.
# v5 = "sword" (level) menjadi item pedang di "equip"; tambah "gear", "stats", "points".
# v6 = monster menyimpan keadaan AI ("st", "ag"); item baru "bone" mulai dari 0.
const VERSION = 6
const SLOTS = 3

# Tes mengganti folder ini agar save pemain tidak tersentuh.
static var dir = "user://"

static func path(slot): return dir + "slot%d.json" % slot

static func write(slot, state) -> bool:
	# Tulis ke file sementara dulu agar save lama tidak rusak bila app dimatikan.
	var tmp = path(slot) + ".tmp"
	var f = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(state))
	var ok = f.get_error() == OK
	f.close()
	return ok and DirAccess.rename_absolute(tmp, path(slot)) == OK

# Mengembalikan state versi terbaru, atau {} bila tidak bisa dibaca.
static func read(slot, defaults) -> Dictionary:
	if not FileAccess.file_exists(path(slot)): return {}
	var json = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path(slot))) != OK: return {}
	return migrate(json.data, defaults)

static func migrate(d, defaults) -> Dictionary:
	if not d is Dictionary or not d.get("inv") is Dictionary or not d.get("things") is Array:
		return {}
	var version = int(d.get("version", 1))
	if version > VERSION: return {}
	if version < 2:
		d.enemies = []
		# 0 = raid belum muncul; save malam v1 akan memunculkan raid lagi.
		d.raid_day = 0
		d.spawn_timer = 0.0
	if version < 3:
		d.saved_at = 0  # tidak diketahui; info() memakai waktu file
	if version < 4 or not d.get("quick") is Array or d.quick.size() != defaults.quick.size():
		d.quick = defaults.quick.duplicate()
	for key in ["equip", "stats"]:
		if not d.get(key) is Dictionary: d[key] = defaults[key].duplicate()
		d[key].merge(defaults[key])
	if not d.get("gear") is Array: d.gear = []
	if version < 5:
		var sword = int(d.get("sword", 0))
		if sword > 0: d.equip.main_hand = {"id":"sword", "lv":sword}
		# Level yang sudah dicapai tetap mendapat poin atribut (3 per level).
		d.points = maxi(0, int(d.get("lvl", 1)) - 1) * 3
	d.erase("sword")
	if version < 6 and d.get("enemies") is Array:
		for e in d.enemies:
			if e is Dictionary:
				e.st = "patrol"
				e.ag = 0.0
	d.version = VERSION
	d.merge(defaults)
	d.inv.merge(defaults.inv)
	return d

# Ringkasan slot. status: "kosong", "ok", atau "rusak" (termasuk versi lebih baru).
static func info(slot, defaults) -> Dictionary:
	if not FileAccess.file_exists(path(slot)): return {"status":"kosong"}
	var d = read(slot, defaults.duplicate(true))
	if d.is_empty(): return {"status":"rusak"}
	var when = float(d.saved_at)
	if when <= 0: when = float(FileAccess.get_modified_time(path(slot)))
	return {"status":"ok", "day":int(d.day), "lvl":int(d.lvl), "when":when}

# Slot dengan save terbaru yang bisa dibaca, atau 0.
static func latest(defaults) -> int:
	var best = 0
	var newest = -1.0
	for n in range(1, SLOTS + 1):
		var i = info(n, defaults)
		if i.status == "ok" and i.when > newest:
			newest = i.when
			best = n
	return best
