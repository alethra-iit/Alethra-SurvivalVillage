extends RefCounted
# Logika murni 9 slot perlengkapan, pasang/lepas, perbandingan item, dan tempa pedang bertingkat.
const ItemDB = preload("res://scripts/item_db.gd")
const Inventory = preload("res://scripts/inventory.gd")

const SLOTS = ["head", "body", "legs", "feet", "main_hand", "off_hand", "acc_1", "acc_2", "acc_3"]
const ACCESSORY_SLOTS = ["acc_1", "acc_2", "acc_3"]
const SLOT_NAMES = {
	"head": "Kepala", "body": "Badan", "legs": "Kaki", "feet": "Sepatu",
	"main_hand": "T. Utama", "off_hand": "T. Kiri",
	"acc_1": "Aks 1", "acc_2": "Aks 2", "acc_3": "Aks 3"
}
const ITEM_SLOT_NAMES = {
	"head": "Kepala", "body": "Badan", "legs": "Kaki", "feet": "Sepatu",
	"main_hand": "T. Utama", "off_hand": "T. Kiri", "accessory": "Aksesori"
}
const COMPARE_FIELDS = [
	["atk", "ATK", false], ["def", "DEF", false], ["hp", "HP", false],
	["stamina", "STA", false], ["spd", "SPD", false], ["crit", "KRIT", true],
	["str", "STR", false], ["vit", "VIT", false], ["agi", "AGI", false],
	["end", "END", false], ["dex", "DEX", false], ["luk", "LUK", false]
]

static func empty() -> Dictionary:
	var eq = {}
	for sk in SLOTS:
		eq[sk] = ""
	return eq

static func matches_slot(items: Dictionary, item_id: String, target_slot: String) -> bool:
	if item_id == "" or not ItemDB.is_equipment(items, item_id):
		return false
	var need = ItemDB.equip_slot(items, item_id)
	if need == "accessory":
		return target_slot in ACCESSORY_SLOTS
	return need == target_slot

static func normalize(raw, items: Dictionary) -> Dictionary:
	var out = empty()
	if not raw is Dictionary:
		return out
	for sk in SLOTS:
		var v = raw.get(sk, "")
		var id = str(v.get("id", "")) if v is Dictionary else ("" if v == null else str(v))
		if id != "" and matches_slot(items, id, sk):
			out[sk] = id
	return out

static func migrate_sword(eq: Dictionary, sword_lvl: int) -> String:
	if sword_lvl <= 0 or str(eq.get("main_hand", "")) != "":
		return ""
	var id = "sword_%d" % mini(sword_lvl, 5)
	eq["main_hand"] = id
	return id

static func default_target_slot(eq: Dictionary, items: Dictionary, item_id: String) -> String:
	var need = ItemDB.equip_slot(items, item_id)
	if need == "":
		return ""
	if need != "accessory":
		return need
	for sk in ACCESSORY_SLOTS:
		if str(eq.get(sk, "")) == "":
			return sk
	return "acc_1"

static func slot_label(slot_key: String) -> String:
	return str(SLOT_NAMES.get(slot_key, ITEM_SLOT_NAMES.get(slot_key, slot_key)))

static func raw_bonuses(items: Dictionary, item_id: String) -> Dictionary:
	var out = {
		"atk": 0.0, "def": 0.0, "hp": 0.0, "stamina": 0.0, "spd": 0.0, "crit": 0.0,
		"str": 0.0, "vit": 0.0, "agi": 0.0, "end": 0.0, "dex": 0.0, "luk": 0.0
	}
	if item_id == "" or not ItemDB.is_equipment(items, item_id):
		return out
	var eq = ItemDB.def_of(items, item_id).equip
	for k in ["atk", "def", "hp", "stamina", "spd"]:
		out[k] = float(eq.get(k, 0))
	out["crit"] = float(eq.get("crit", 0.0)) * 100.0
	var st = eq.get("stats", {})
	if st is Dictionary:
		for k in ["str", "vit", "agi", "end", "dex", "luk"]:
			out[k] = float(st.get(k, 0))
	return out

static func compare(items: Dictionary, cand_id: String, cur_id: String) -> Array:
	var a = raw_bonuses(items, cand_id)
	var b = raw_bonuses(items, cur_id)
	var rows = []
	for f in COMPARE_FIELDS:
		var k = str(f[0])
		var cv = float(a[k])
		var ov = float(b[k])
		if is_zero_approx(cv) and is_zero_approx(ov):
			continue
		rows.append({"key": k, "label": str(f[1]), "cand": cv, "cur": ov, "diff": cv - ov, "is_pct": bool(f[2])})
	return rows

static func equip_from_bag(inv: Dictionary, eq: Dictionary, items: Dictionary, from_slot: int, target_slot: String = "") -> Dictionary:
	var slots = inv.get("slots", [])
	if from_slot < 0 or from_slot >= slots.size():
		return {"ok": false, "msg": "Slot tas tidak valid", "slot": "", "old_id": ""}
	var entry = slots[from_slot]
	if not entry is Dictionary:
		return {"ok": false, "msg": "Tidak ada item di slot itu", "slot": "", "old_id": ""}
	var id = str(entry.get("id", ""))
	if not ItemDB.is_equipment(items, id):
		return {"ok": false, "msg": "%s bukan perlengkapan" % ItemDB.def_of(items, id).name, "slot": "", "old_id": ""}
	var dest = target_slot if target_slot != "" else default_target_slot(eq, items, id)
	if not matches_slot(items, id, dest):
		return {"ok": false, "msg": "%s tidak cocok di slot %s" % [ItemDB.def_of(items, id).name, slot_label(dest)], "slot": "", "old_id": ""}
	var old_id = str(eq.get(dest, ""))
	var qty = int(entry.get("qty", 1))
	if qty <= 1:
		slots[from_slot] = null if old_id == "" else {"id": old_id, "qty": 1}
	else:
		if old_id != "":
			var sim = inv.duplicate(true)
			Inventory.remove_at(sim, from_slot, 1)
			if Inventory.add(sim, items, old_id, 1) > 0:
				return {"ok": false, "msg": "Tas penuh! Gagal menukar perlengkapan", "slot": "", "old_id": ""}
			slots[from_slot].qty = qty - 1
			Inventory.add(inv, items, old_id, 1)
		else:
			Inventory.remove_at(inv, from_slot, 1)
	eq[dest] = id
	var name = ItemDB.def_of(items, id).name
	var note = "Dipasang: %s (%s)" % [name, slot_label(dest)] if old_id == "" else "Diganti: %s -> %s" % [ItemDB.def_of(items, old_id).name, name]
	return {"ok": true, "msg": note, "slot": dest, "old_id": old_id}

static func unequip_to_bag(inv: Dictionary, eq: Dictionary, items: Dictionary, slot_key: String) -> Dictionary:
	if not slot_key in SLOTS:
		return {"ok": false, "msg": "Slot tidak dikenal"}
	var old_id = str(eq.get(slot_key, ""))
	if old_id == "":
		return {"ok": false, "msg": "Slot %s kosong" % slot_label(slot_key)}
	var name = ItemDB.def_of(items, old_id).name
	if Inventory.add(inv, items, old_id, 1) > 0:
		return {"ok": false, "msg": "Tas penuh! Tidak bisa melepas " + name}
	eq[slot_key] = ""
	return {"ok": true, "msg": "Dilepas: %s" % name}

static func sword_tier_of(item_id: String, recipes: Dictionary) -> int:
	var list = recipes.get("swords", [])
	if not list is Array:
		return 0
	for i in list.size():
		if str(list[i].get("item", "")) == item_id:
			return i + 1
	return 0

static func highest_sword_tier(inv: Dictionary, eq: Dictionary, recipes: Dictionary) -> int:
	var best = sword_tier_of(str(eq.get("main_hand", "")), recipes)
	for e in inv.get("slots", []):
		if e is Dictionary:
			best = maxi(best, sword_tier_of(str(e.get("id", "")), recipes))
	return best

static func next_sword_recipe(inv: Dictionary, eq: Dictionary, recipes: Dictionary) -> Dictionary:
	var list = recipes.get("swords", [])
	if not list is Array or list.is_empty():
		return {}
	var tier = highest_sword_tier(inv, eq, recipes)
	if tier >= list.size():
		return {}
	var rec = list[tier]
	return {"item": str(rec.get("item", "")), "cost": rec.get("cost", {}), "tier": tier + 1}

static func bag_indices_for_slot(inv: Dictionary, items: Dictionary, target_slot: String) -> Array:
	var out = []
	var slots = inv.get("slots", [])
	for i in slots.size():
		var e = slots[i]
		if e is Dictionary and matches_slot(items, str(e.get("id", "")), target_slot):
			out.append(i)
	return out
