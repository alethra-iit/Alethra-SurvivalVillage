extends RefCounted
# Logika murni inventory grid (stack, sortir, filter, tukar/gabung, quick slot).
const ItemDB = preload("res://scripts/item_db.gd")
const InvMigrate = preload("res://scripts/inv/inv_migrate.gd")
const COLS = InvMigrate.COLS
const BASE_SLOTS = InvMigrate.BASE_SLOTS
const QUICK_SLOTS = InvMigrate.QUICK_SLOTS
const SORTS = ["slot", "name", "category", "rarity", "qty"]
const SORT_NAMES = {
	"slot": "Urutan", "name": "Nama", "category": "Kategori",
	"rarity": "Rarity", "qty": "Jumlah"
}

static func pad_size(needed: int) -> int: return InvMigrate.pad_size(needed)
static func empty(sz: int = BASE_SLOTS) -> Dictionary: return InvMigrate.empty(sz)
static func from_legacy(inv_dict: Dictionary, items: Dictionary) -> Dictionary: return InvMigrate.from_legacy(inv_dict, items)
static func normalize(raw: Dictionary, items: Dictionary) -> Dictionary: return InvMigrate.normalize(raw, items)

static func count(inv: Dictionary, id: String) -> int:
	var total = 0
	for e in inv.get("slots", []):
		if e is Dictionary and str(e.get("id", "")) == id:
			total += int(e.get("qty", 0))
	return total

static func totals(inv: Dictionary) -> Dictionary:
	var out = {}
	for e in inv.get("slots", []):
		if not e is Dictionary: continue
		var id = str(e.get("id", ""))
		var q = int(e.get("qty", 0))
		if id != "" and q > 0: out[id] = int(out.get(id, 0)) + q
	return out

static func used_slots(inv: Dictionary) -> int:
	var n = 0
	for e in inv.get("slots", []):
		if e is Dictionary: n += 1
	return n

static func free_slots(inv: Dictionary) -> int:
	return inv.get("slots", []).size() - used_slots(inv)

# Tambahkan item; kembalikan sisa yang tidak muat di tas.
static func add(inv: Dictionary, items: Dictionary, id: String, qty: int) -> int:
	if qty <= 0: return 0
	var slots = inv.slots
	var cap = ItemDB.max_stack(items, id)
	var rem = qty
	for i in slots.size():
		var e = slots[i]
		if e is Dictionary and str(e.id) == id and int(e.qty) < cap:
			var take = mini(rem, cap - int(e.qty))
			e.qty = int(e.qty) + take
			rem -= take
			if rem == 0: return 0
	for i in slots.size():
		if slots[i] == null:
			var take = mini(rem, cap)
			slots[i] = {"id": id, "qty": take}
			rem -= take
			if rem == 0: return 0
	return rem

# Ambil qty dari seluruh tas (prioritas stak terkecil agar stak penuh rapi).
static func remove(inv: Dictionary, id: String, qty: int) -> bool:
	if qty <= 0: return true
	if count(inv, id) < qty: return false
	var slots = inv.slots
	var idxs = []
	for i in slots.size():
		var e = slots[i]
		if e is Dictionary and str(e.id) == id: idxs.append(i)
	idxs.sort_custom(func(a, b):
		var qa = int(slots[a].qty)
		var qb = int(slots[b].qty)
		return qa < qb if qa != qb else a > b
	)
	var rem = qty
	for i in idxs:
		var q = int(slots[i].qty)
		if q <= rem:
			rem -= q
			slots[i] = null
		else:
			slots[i].qty = q - rem
			rem = 0
		if rem == 0: break
	return true

static func remove_at(inv: Dictionary, idx: int, qty: int = 1) -> bool:
	var slots = inv.slots
	if idx < 0 or idx >= slots.size() or qty <= 0: return false
	var e = slots[idx]
	if not e is Dictionary or int(e.qty) < qty: return false
	var left = int(e.qty) - qty
	slots[idx] = null if left <= 0 else {"id": str(e.id), "qty": left}
	return true

static func swap_or_merge(inv: Dictionary, items: Dictionary, a: int, b: int) -> String:
	var slots = inv.slots
	if a == b or a < 0 or b < 0 or a >= slots.size() or b >= slots.size(): return ""
	var ea = slots[a]
	var eb = slots[b]
	if not ea is Dictionary: return ""
	if eb is Dictionary and str(eb.id) == str(ea.id):
		var space = ItemDB.max_stack(items, str(ea.id)) - int(eb.qty)
		if space <= 0: return "Stak tujuan sudah penuh"
		var move = mini(int(ea.qty), space)
		eb.qty = int(eb.qty) + move
		var rem = int(ea.qty) - move
		slots[a] = null if rem <= 0 else {"id": str(ea.id), "qty": rem}
		return "Stak digabung" if rem <= 0 else "Sebagian stak digabung"
	slots[a] = eb
	slots[b] = ea
	return "Slot ditukar" if eb is Dictionary else "Item dipindahkan"

static func _compare(a: Dictionary, b: Dictionary, items: Dictionary, mode: String) -> bool:
	var da = ItemDB.def_of(items, a.id)
	var db = ItemDB.def_of(items, b.id)
	var na = str(da.name).to_lower()
	var nb = str(db.name).to_lower()
	var ca = ItemDB.CATEGORIES.find(str(da.category))
	var cb = ItemDB.CATEGORIES.find(str(db.category))
	var ra = int(ItemDB.RARITY_RANK.get(da.rarity, 0))
	var rb = int(ItemDB.RARITY_RANK.get(db.rarity, 0))
	match mode:
		"name":
			if na != nb: return na < nb
			if a.qty != b.qty: return a.qty > b.qty
		"category":
			if ca != cb: return ca < cb
			if ra != rb: return ra > rb
			if na != nb: return na < nb
			if a.qty != b.qty: return a.qty > b.qty
		"rarity":
			if ra != rb: return ra > rb
			if ca != cb: return ca < cb
			if na != nb: return na < nb
			if a.qty != b.qty: return a.qty > b.qty
		"qty":
			if a.qty != b.qty: return a.qty > b.qty
			if na != nb: return na < nb
	if a.id != b.id: return a.id < b.id
	return a.seq < b.seq

# Gabungkan stak yang sama lalu urutkan sesuai mode.
static func sort_inv(inv: Dictionary, items: Dictionary, mode: String):
	var slots = inv.slots
	var order = []
	var sums = {}
	for e in slots:
		if not e is Dictionary: continue
		var id = str(e.id)
		if not sums.has(id):
			order.append(id)
			sums[id] = 0
		sums[id] = int(sums[id]) + int(e.qty)
	var packed = []
	var seq = 0
	for id in order:
		var cap = ItemDB.max_stack(items, id)
		var rem = int(sums[id])
		while rem > 0:
			var take = mini(rem, cap)
			packed.append({"id": id, "qty": take, "seq": seq})
			seq += 1
			rem -= take
	if mode != "slot":
		packed.sort_custom(func(a, b): return _compare(a, b, items, mode))
	slots.resize(pad_size(maxi(slots.size(), packed.size())))
	slots.fill(null)
	for i in packed.size():
		slots[i] = {"id": packed[i].id, "qty": packed[i].qty}
	inv.size = slots.size()

static func view_indices(inv: Dictionary, items: Dictionary, cat_filter: String) -> Array:
	var out = []
	var slots = inv.get("slots", [])
	for i in slots.size():
		if cat_filter == "all":
			out.append(i)
		else:
			var e = slots[i]
			if e is Dictionary and str(ItemDB.def_of(items, str(e.id)).category) == cat_filter:
				out.append(i)
	return out

static func quick_index_of(inv: Dictionary, id: String) -> int:
	var quick = inv.get("quick", [])
	for i in quick.size():
		if id != "" and str(quick[i]) == id: return i
	return -1

static func toggle_quick(inv: Dictionary, q_idx: int, id: String) -> String:
	if q_idx < 0 or q_idx >= QUICK_SLOTS or id == "": return ""
	var quick = inv.quick
	if str(quick[q_idx]) == id:
		quick[q_idx] = ""
		return "Dilepas dari Quick Slot %d" % (q_idx + 1)
	for i in quick.size():
		if str(quick[i]) == id: quick[i] = ""
	quick[q_idx] = id
	return "Dipasang ke Quick Slot %d" % (q_idx + 1)
