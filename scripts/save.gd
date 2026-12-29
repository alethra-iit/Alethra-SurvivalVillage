extends RefCounted
# Baca/tulis save dan migrasi antar versi.
# v1 = save lama tanpa "version". v2 = tambah monster, status raid, timer spawn.
# v3 = tambah "saved_at" (waktu simpan, untuk Lanjutkan dan daftar slot).
# v4 = pindahkan "inv" ke "inventory" berbasis grid (stack & quick slot) tanpa kehilangan jumlah.
# v5 = tambah slot equipment (9 slot), 6 atribut + stat_points, ubah "sword" lama menjadi item pedang.
const Inventory = preload("res://scripts/inventory.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Stats = preload("res://scripts/stats.gd")
const VERSION = 5
const SLOTS = 3

# Tes mengganti folder ini agar save pemain tidak tersentuh.
static var dir = "user://"
static var _items_cache = {}

static func path(slot): return dir + "slot%d.json" % slot

static func _items(items) -> Dictionary:
	if items is Dictionary and not items.is_empty():
		return items
	if _items_cache.is_empty():
		var raw = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
		if raw is Dictionary:
			_items_cache = raw
	return _items_cache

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
static func read(slot, defaults, items = {}) -> Dictionary:
	if not FileAccess.file_exists(path(slot)): return {}
	var json = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path(slot))) != OK: return {}
	return migrate(json.data, defaults, items)

static func migrate(d, defaults, items = {}) -> Dictionary:
	if not d is Dictionary or not d.get("things") is Array:
		return {}
	var version = int(d.get("version", 1))
	if version > VERSION: return {}
	var db = _items(items)
	if version < 4:
		if not d.get("inv") is Dictionary: return {}
	else:
		if not d.get("inventory") is Dictionary or not d.inventory.get("slots") is Array:
			return {}
	if version >= 5:
		if not d.get("equipment") is Dictionary or not d.get("attrs") is Dictionary:
			return {}
	if version < 2:
		d.enemies = []
		d.raid_day = 0
		d.spawn_timer = 0.0
	if version < 3:
		d.saved_at = 0
	if version < 4:
		d.inventory = Inventory.from_legacy(d.inv, db)
		d.erase("inv")
	else:
		d.inventory = Inventory.normalize(d.inventory, db)
	if version < 5:
		var eq = Equipment.empty()
		Equipment.migrate_sword(eq, int(d.get("sword", 0)))
		d.equipment = eq
		d.erase("sword")
		d.attrs = Stats.base_attrs()
		d.stat_points = Stats.POINTS_PER_LEVEL * (maxi(1, int(d.get("lvl", 1))) - 1)
	else:
		d.equipment = Equipment.normalize(d.equipment, db)
		d.attrs = Stats.normalize_attrs(d.attrs)
		d.stat_points = maxi(0, int(d.get("stat_points", 0)))
		d.erase("sword")
	d.version = VERSION
	d.merge(defaults)
	return d

# Ringkasan slot. status: "kosong", "ok", atau "rusak" (termasuk versi lebih baru).
static func info(slot, defaults, items = {}) -> Dictionary:
	if not FileAccess.file_exists(path(slot)): return {"status":"kosong"}
	var d = read(slot, defaults.duplicate(true), items)
	if d.is_empty(): return {"status":"rusak"}
	var when = float(d.saved_at)
	if when <= 0: when = float(FileAccess.get_modified_time(path(slot)))
	return {"status":"ok", "day":int(d.day), "lvl":int(d.lvl), "when":when}

# Slot dengan save terbaru yang bisa dibaca, atau 0.
static func latest(defaults, items = {}) -> int:
	var best = 0
	var newest = -1.0
	for n in range(1, SLOTS + 1):
		var i = info(n, defaults, items)
		if i.status == "ok" and i.when > newest:
			newest = i.when
			best = n
	return best
