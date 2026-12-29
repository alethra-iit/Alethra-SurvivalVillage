extends RefCounted
# Konversi dan normalisasi struktur save inventory (v1/v2/v3 -> v4) tanpa kehilangan item.
const ItemDB = preload("res://scripts/item_db.gd")
const COLS = 6
const BASE_SLOTS = 24
const QUICK_SLOTS = 4
const LEGACY_ORDER = ["wood", "stone", "food", "leather"]

static func pad_size(needed: int) -> int:
	return maxi(BASE_SLOTS, int(ceil(float(maxi(needed, BASE_SLOTS)) / float(COLS))) * COLS)

static func empty(sz: int = BASE_SLOTS) -> Dictionary:
	var slots = []
	slots.resize(pad_size(sz))
	slots.fill(null)
	var quick = []
	quick.resize(QUICK_SLOTS)
	quick.fill("")
	return {"size": slots.size(), "slots": slots, "quick": quick}

# Pindahkan dict inv lama ({id: jumlah}) ke inventory grid tanpa kehilangan satu pun unit.
static func from_legacy(inv_dict: Dictionary, items: Dictionary) -> Dictionary:
	var keys = []
	for k in LEGACY_ORDER:
		if inv_dict.has(k): keys.append(k)
	var extra = []
	for k in inv_dict.keys():
		if str(k) not in keys: extra.append(str(k))
	extra.sort()
	keys.append_array(extra)

	var entries = []
	for k in keys:
		var rem = int(inv_dict.get(k, 0))
		if rem <= 0: continue
		var cap = ItemDB.max_stack(items, str(k))
		while rem > 0:
			var take = mini(rem, cap)
			entries.append({"id": str(k), "qty": take})
			rem -= take

	var inv = empty(entries.size())
	for i in entries.size():
		inv.slots[i] = entries[i]
	inv.quick[0] = "food"
	return inv

static func normalize(raw: Dictionary, items: Dictionary) -> Dictionary:
	var raw_slots = raw.get("slots", [])
	if not raw_slots is Array:
		return empty(BASE_SLOTS)
	var slots = []
	slots.resize(pad_size(maxi(int(raw.get("size", raw_slots.size())), raw_slots.size())))
	slots.fill(null)
	var overflow = []
	for i in raw_slots.size():
		var e = raw_slots[i]
		if not e is Dictionary: continue
		var id = str(e.get("id", ""))
		var qty = int(e.get("qty", 0))
		if id == "" or qty <= 0: continue
		var cap = ItemDB.max_stack(items, id)
		var first = mini(qty, cap)
		slots[i] = {"id": id, "qty": first}
		var rem = qty - first
		while rem > 0:
			var take = mini(rem, cap)
			overflow.append({"id": id, "qty": take})
			rem -= take
	for ov in overflow:
		var placed = false
		for i in slots.size():
			if slots[i] == null:
				slots[i] = ov
				placed = true
				break
		if not placed:
			var old_n = slots.size()
			slots.resize(old_n + COLS)
			for j in range(old_n + 1, slots.size()): slots[j] = null
			slots[old_n] = ov

	var quick = []
	quick.resize(QUICK_SLOTS)
	quick.fill("")
	var raw_q = raw.get("quick", [])
	if raw_q is Array:
		for i in mini(QUICK_SLOTS, raw_q.size()):
			quick[i] = "" if raw_q[i] == null else str(raw_q[i])
	return {"size": slots.size(), "slots": slots, "quick": quick}
