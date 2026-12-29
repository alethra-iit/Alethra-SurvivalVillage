extends RefCounted
const Inventory = preload("res://scripts/inventory.gd")
const VERSION = 4
const SLOTS = 3
static var dir = "user://"
static var items_db = {}
static func path(slot): return dir + "slot%d.json" % slot
static func write(slot, state) -> bool:
	var tmp = path(slot) + ".tmp"
	var f = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(state))
	var ok = f.get_error() == OK
	f.close()
	return ok and DirAccess.rename_absolute(tmp, path(slot)) == OK
static func read(slot, defaults, db = null) -> Dictionary:
	if not FileAccess.file_exists(path(slot)): return {}
	var json = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path(slot))) != OK: return {}
	return migrate(json.data, defaults, db)
static func _migrate_inv_to_bag(old_inv: Dictionary, db: Dictionary) -> Array:
	var bag = Inventory.empty_bag()
	for k in db:
		if old_inv.has(k):
			var qty = int(round(float(old_inv[k])))
			if qty > 0: Inventory.add(bag, db, str(k), qty, true)
	return bag
static func migrate(d, defaults, db = null) -> Dictionary:
	var use_db = items_db if db == null else db
	if not (d is Dictionary) or not (d.get("things") is Array): return {}
	var version = int(d.get("version", 1))
	if version > VERSION: return {}
	if version < 4 and not (d.get("inv") is Dictionary): return {}
	if version >= 4 and not (d.get("bag") is Array): return {}
	if version < 2:
		d.enemies = []; d.raid_day = 0; d.spawn_timer = 0.0
	if version < 3:
		d.saved_at = 0
	if version < 4:
		var bag = _migrate_inv_to_bag(d.inv, use_db)
		var quick = Inventory.empty_quick()
		if Inventory.count(bag, "food") > 0: quick[0] = "food"
		d.bag = bag; d.quick = quick; d.erase("inv")
	d.version = VERSION
	d.merge(defaults)
	d.bag = Inventory.sanitize_bag(d.bag, use_db)
	d.quick = Inventory.sanitize_quick(d.quick, use_db)
	return d
static func info(slot, defaults, db = null) -> Dictionary:
	if not FileAccess.file_exists(path(slot)): return {"status":"kosong"}
	var d = read(slot, defaults.duplicate(true), db)
	if d.is_empty(): return {"status":"rusak"}
	var when = float(d.saved_at)
	if when <= 0: when = float(FileAccess.get_modified_time(path(slot)))
	return {"status":"ok", "day":int(d.day), "lvl":int(d.lvl), "when":when}
static func latest(defaults, db = null) -> int:
	var best = 0; var newest = -1.0
	for n in range(1, SLOTS + 1):
		var i = info(n, defaults, db)
		if i.status == "ok" and i.when > newest: newest = i.when; best = n
	return best
