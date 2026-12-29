extends RefCounted
const ItemDB = preload("res://scripts/item_db.gd")
const COLS = 6
const SLOTS = 24
const QUICK_SLOTS = 4
const SORT_MODES = [["category","Kategori"],["rarity","Rarity"],["name","Nama"],["qty","Jumlah"]]
static func empty_bag(size: int = SLOTS) -> Array:
	var bag = []
	for i in size: bag.append({})
	return bag
static func empty_quick() -> Array:
	var q = []
	for i in QUICK_SLOTS: q.append("")
	return q
static func slot_empty(s) -> bool: return not (s is Dictionary) or s.is_empty() or int(s.get("qty", 0)) <= 0
static func slot_id(s) -> String: return "" if slot_empty(s) else str(s.get("id", ""))
static func slot_qty(s) -> int: return 0 if slot_empty(s) else int(s.get("qty", 0))
static func count(bag: Array, id: String) -> int:
	var total = 0
	for s in bag:
		if slot_id(s) == id: total += slot_qty(s)
	return total
static func used_slots(bag: Array) -> int:
	var n = 0
	for s in bag:
		if not slot_empty(s): n += 1
	return n
static func free_slots(bag: Array) -> int:
	return bag.size() - used_slots(bag)
static func add_instance(bag: Array, db: Dictionary, instance: Dictionary, expand_if_full: bool = false) -> int:
	var id = str(instance.get("id", ""))
	if not db.has(id): return 0
	var qty = maxi(1, int(instance.get("qty", 1)))
	var upgrade = maxi(0, int(instance.get("upgrade", 0)))
	var is_unique = ItemDB.category_of(db, id) == "equipment" or upgrade > 0
	if not is_unique:
		return qty - add(bag, db, id, qty, expand_if_full)
	var added = 0
	for n in qty:
		var dest = -1
		for i in bag.size():
			if slot_empty(bag[i]): dest = i; break
		if dest < 0 and expand_if_full:
			dest = bag.size()
			for j in COLS: bag.append({})
		if dest < 0: break
		var copy = {"id":id, "qty":1}
		if upgrade > 0: copy.upgrade = upgrade
		bag[dest] = copy
		added += 1
	return added
static func find_first(bag: Array, id: String) -> int:
	for i in bag.size():
		if slot_id(bag[i]) == id: return i
	return -1
static func add(bag: Array, db: Dictionary, id: String, qty: int, expand_if_full: bool = false) -> int:
	if qty <= 0 or not db.has(id): return maxi(0, qty)
	# Equipment selalu menjadi instance tersendiri, tidak pernah menumpuk
	# seperti bahan. Ini menjaga upgrade dan identitas tiap perlengkapan.
	if ItemDB.category_of(db, id) == "equipment":
		return qty - add_instance(bag, db, {"id": id, "qty": qty}, expand_if_full)
	var cap = ItemDB.max_stack(db, id)
	var left = qty
	for i in bag.size():
		if left <= 0: break
		if slot_id(bag[i]) == id and slot_qty(bag[i]) < cap:
			var put = mini(left, cap - slot_qty(bag[i]))
			bag[i] = {"id": id, "qty": slot_qty(bag[i]) + put}
			left -= put
	for i in bag.size():
		if left <= 0: break
		if slot_empty(bag[i]):
			var put = mini(left, cap)
			bag[i] = {"id": id, "qty": put}
			left -= put
	while left > 0 and expand_if_full:
		var start = bag.size()
		for j in COLS: bag.append({})
		for j in COLS:
			if left <= 0: break
			var put = mini(left, cap)
			bag[start + j] = {"id": id, "qty": put}
			left -= put
	return left
static func remove(bag: Array, id: String, qty: int) -> int:
	if qty <= 0: return 0
	var idxs = []
	for i in bag.size():
		if slot_id(bag[i]) == id: idxs.append(i)
	idxs.sort_custom(func(a, b): return slot_qty(bag[a]) < slot_qty(bag[b]))
	var left = qty
	for i in idxs:
		if left <= 0: break
		var cur = slot_qty(bag[i])
		var take = mini(left, cur)
		left -= take
		bag[i] = {} if cur - take <= 0 else {"id": id, "qty": cur - take}
	return qty - left
static func remove_at(bag: Array, idx: int, qty: int = 1) -> int:
	if idx < 0 or idx >= bag.size() or qty <= 0 or slot_empty(bag[idx]): return 0
	var cur = slot_qty(bag[idx])
	var take = mini(qty, cur)
	var rem = cur - take
	bag[idx] = {} if rem <= 0 else {"id": slot_id(bag[idx]), "qty": rem}
	return take
static func swap_or_merge(bag: Array, db: Dictionary, from_idx: int, to_idx: int) -> String:
	if from_idx == to_idx or from_idx < 0 or to_idx < 0 or from_idx >= bag.size() or to_idx >= bag.size(): return "none"
	if slot_empty(bag[from_idx]): return "none"
	var a_id = slot_id(bag[from_idx])
	var a_qty = slot_qty(bag[from_idx])
	if slot_id(bag[to_idx]) == a_id and ItemDB.category_of(db, a_id) != "equipment" and int(bag[from_idx].get("upgrade", 0)) <= 0 and int(bag[to_idx].get("upgrade", 0)) <= 0:
		var cap = ItemDB.max_stack(db, a_id)
		var b_qty = slot_qty(bag[to_idx])
		if b_qty < cap:
			var put = mini(a_qty, cap - b_qty)
			bag[to_idx] = {"id": a_id, "qty": b_qty + put}
			var rem = a_qty - put
			bag[from_idx] = {} if rem <= 0 else {"id": a_id, "qty": rem}
			return "merged"
	var tmp = bag[to_idx]
	bag[to_idx] = bag[from_idx]
	bag[from_idx] = {} if slot_empty(tmp) else tmp
	return "swapped"
static func split_stack(bag: Array, idx: int) -> int:
	if idx < 0 or idx >= bag.size() or slot_empty(bag[idx]): return -1
	var cur = slot_qty(bag[idx])
	if cur < 2: return -1
	var dest = -1
	for i in bag.size():
		if slot_empty(bag[i]): dest = i; break
	if dest < 0: return -1
	var half = cur / 2
	var id = slot_id(bag[idx])
	bag[idx] = {"id": id, "qty": cur - half}
	bag[dest] = {"id": id, "qty": half}
	return dest
static func sort_label(mode: String) -> String:
	for m in SORT_MODES:
		if m[0] == mode: return m[1]
	return SORT_MODES[0][1]
static func next_sort(mode: String) -> String:
	for i in SORT_MODES.size():
		if SORT_MODES[i][0] == mode: return SORT_MODES[(i + 1) % SORT_MODES.size()][0]
	return SORT_MODES[0][0]
static func _compare_ids(a: String, b: String, totals: Dictionary, db: Dictionary, mode: String) -> bool:
	match mode:
		"rarity":
			var ra = ItemDB.rarity_rank(db, a); var rb = ItemDB.rarity_rank(db, b)
			if ra != rb: return ra > rb
		"category":
			var ca = ItemDB.category_order(ItemDB.category_of(db, a)); var cb = ItemDB.category_order(ItemDB.category_of(db, b))
			if ca != cb: return ca < cb
			var ra2 = ItemDB.rarity_rank(db, a); var rb2 = ItemDB.rarity_rank(db, b)
			if ra2 != rb2: return ra2 > rb2
		"qty":
			var qa = int(totals[a]); var qb = int(totals[b])
			if qa != qb: return qa > qb
	return ItemDB.name_of(db, a).naturalnocasecmp_to(ItemDB.name_of(db, b)) < 0
static func compact_and_sort(bag: Array, db: Dictionary, mode: String) -> void:
	var totals = {}
	var unique_entries = []
	for s in bag:
		if slot_empty(s): continue
		var id = slot_id(s)
		if ItemDB.category_of(db, id) == "equipment" or int(s.get("upgrade", 0)) > 0:
			for n in slot_qty(s):
				var copy = {"id":id, "qty":1}
				var upgrade = maxi(0, int(s.get("upgrade", 0)))
				if upgrade > 0: copy.upgrade = upgrade
				unique_entries.append(copy)
		else:
			totals[id] = int(totals.get(id, 0)) + slot_qty(s)
	var ids = totals.keys()
	ids.sort_custom(func(a, b): return _compare_ids(a, b, totals, db, mode))
	unique_entries.sort_custom(func(a, b):
		var na = ItemDB.name_of(db, str(a.id)); var nb = ItemDB.name_of(db, str(b.id))
		if na == nb: return int(a.get("upgrade", 0)) > int(b.get("upgrade", 0))
		return na.naturalnocasecmp_to(nb) < 0)
	var built = []
	for id in ids:
		var left = int(totals[id])
		var cap = ItemDB.max_stack(db, id)
		while left > 0:
			var put = mini(left, cap)
			built.append({"id": id, "qty": put})
			left -= put
	built.append_array(unique_entries)
	var target = maxi(SLOTS, int(ceili(float(built.size()) / COLS)) * COLS)
	bag.clear()
	for e in built: bag.append(e)
	while bag.size() < target: bag.append({})
static func filtered_indices(bag: Array, db: Dictionary, cat: String) -> Array:
	var out = []
	for i in bag.size():
		if cat == "all" or (not slot_empty(bag[i]) and ItemDB.category_of(db, slot_id(bag[i])) == cat):
			out.append(i)
	return out
static func quick_index_of(quick: Array, id: String) -> int:
	if id == "": return -1
	for i in quick.size():
		if str(quick[i]) == id: return i
	return -1
static func assign_quick(quick: Array, q_idx: int, id: String) -> void:
	if q_idx < 0 or q_idx >= quick.size(): return
	for i in quick.size():
		if str(quick[i]) == id: quick[i] = ""
	quick[q_idx] = id
static func clear_quick(quick: Array, q_idx: int) -> void:
	if q_idx < 0 or q_idx >= quick.size(): return
	quick[q_idx] = ""
static func sanitize_bag(raw, db: Dictionary, min_slots: int = SLOTS) -> Array:
	var out = []
	var overflow = []
	if raw is Array:
		for s in raw:
			if slot_empty(s): out.append({}); continue
			var id = str(s.get("id", "")); var qty = int(s.get("qty", 0))
			if not db.has(id) or qty <= 0: out.append({}); continue
			var cap = ItemDB.max_stack(db, id)
			var upgrade = maxi(0, int(s.get("upgrade", 0)))
			var unique = ItemDB.category_of(db, id) == "equipment" or upgrade > 0
			if unique:
				for n in qty:
					var copy = {"id":id, "qty":1}
					if upgrade > 0: copy.upgrade = upgrade
					out.append(copy)
			else:
				out.append({"id": id, "qty": mini(qty, cap)})
				if qty > cap: overflow.append({"id": id, "qty": qty - cap})
	var target = maxi(min_slots, int(ceili(float(out.size()) / COLS)) * COLS)
	while out.size() < target: out.append({})
	for e in overflow: add(out, db, e.id, int(e.qty), true)
	return out
static func sanitize_quick(raw, db: Dictionary) -> Array:
	var q = empty_quick()
	if raw is Array:
		var seen = {}
		for i in mini(QUICK_SLOTS, raw.size()):
			var id = str(raw[i]) if raw[i] != null else ""
			if id != "" and db.has(id) and ItemDB.is_usable(db, id) and not seen.has(id):
				q[i] = id; seen[id] = true
	return q
