extends RefCounted
const Inventory = preload("res://scripts/inventory.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Attributes = preload("res://scripts/attributes.gd")
const VERSION = 6
const SLOTS = 3
static var dir = "user://"
static var items_db = {}

static func path(slot):
	return dir + "slot%d.json" % slot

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

static func migrate(raw_data, defaults, db = null) -> Dictionary:
	var use_db = items_db if db == null else db
	if not (raw_data is Dictionary) or not (raw_data.get("things") is Array): return {}
	var d = raw_data.duplicate(true)
	var version = int(d.get("version", 1))
	if version > VERSION: return {}
	if version < 4 and not (d.get("inv") is Dictionary): return {}
	if version >= 4 and not (d.get("bag") is Array): return {}
	if version < 2:
		d.enemies = []
		d.raid_day = 0
		d.spawn_timer = 0.0
	if version < 3:
		d.saved_at = 0
	if version < 4:
		var bag = _migrate_inv_to_bag(d.inv, use_db)
		var quick = Inventory.empty_quick()
		if Inventory.count(bag, "food") > 0: quick[0] = "food"
		d.bag = bag
		d.quick = quick
		d.erase("inv")
	if version < 5:
		# Tahap 3 menyimpan level upgrade pedang sebagai angka. Ubah angka itu
		# menjadi instance Pedang Besi dengan bonus setara (+6 per level lama).
		var old_sword_level = maxi(0, int(d.get("sword", 0)))
		var migrated_equipment = Equipment.empty_slots()
		if old_sword_level > 0 and use_db.has("iron_sword"):
			var sword = {"id":"iron_sword", "qty":1}
			if old_sword_level > 1: sword.upgrade = old_sword_level - 1
			migrated_equipment.main_hand = sword
		d.equipment = migrated_equipment
		d.attributes = Attributes.defaults()
		d.attribute_points = 0
		d.erase("sword")
	if version < 6:
		# Tahap 5: state AI baru dan perlengkapan senjata ditambahkan secara opsional.
		# Monster lama tetap valid; field AI akan memakai nilai default saat restore.
		for enemy in d.get("enemies", []):
			if enemy is Dictionary:
				enemy["state"] = str(enemy.get("state", "patrol"))
				enemy["pa"] = float(enemy.get("pa", 0.0))
				enemy["pt"] = float(enemy.get("pt", 1.0))
				enemy["fx"] = float(enemy.get("fx", 0.0))
				enemy["fy"] = float(enemy.get("fy", 1.0))
	d.version = VERSION
	d.merge(defaults)
	d.bag = Inventory.sanitize_bag(d.get("bag", []), use_db)
	d.quick = Inventory.sanitize_quick(d.get("quick", []), use_db)
	d.equipment = Equipment.sanitize(d.get("equipment", {}), use_db)
	d.attributes = Attributes.sanitize(d.get("attributes", {}))
	d.attribute_points = maxi(0, int(d.get("attribute_points", 0)))
	return d

static func info(slot, defaults, db = null) -> Dictionary:
	if not FileAccess.file_exists(path(slot)): return {"status":"kosong"}
	var d = read(slot, defaults.duplicate(true), db)
	if d.is_empty(): return {"status":"rusak"}
	var when = float(d.saved_at)
	if when <= 0: when = float(FileAccess.get_modified_time(path(slot)))
	return {"status":"ok", "day":int(d.day), "lvl":int(d.lvl), "when":when}

static func latest(defaults, db = null) -> int:
	var best = 0
	var newest = -1.0
	for n in range(1, SLOTS + 1):
		var i = info(n, defaults, db)
		if i.status == "ok" and i.when > newest:
			newest = i.when
			best = n
	return best
