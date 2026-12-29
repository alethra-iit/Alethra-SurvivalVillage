extends RefCounted
const ItemDB = preload("res://scripts/item_db.gd")

const SLOT_DEFS = [
	{"id":"head", "name":"Head", "label":"Kepala"},
	{"id":"body", "name":"Body", "label":"Badan"},
	{"id":"legs", "name":"Legs", "label":"Kaki"},
	{"id":"feet", "name":"Feet", "label":"Telapak"},
	{"id":"main_hand", "name":"Main Hand", "label":"Tangan Utama"},
	{"id":"off_hand", "name":"Off Hand", "label":"Tangan Kedua"},
	{"id":"accessory_1", "name":"Accessory 1", "label":"Aksesori 1"},
	{"id":"accessory_2", "name":"Accessory 2", "label":"Aksesori 2"},
	{"id":"accessory_3", "name":"Accessory 3", "label":"Aksesori 3"}
]
const STAT_KEYS = ["attack", "defense", "max_hp", "max_stamina", "move_speed_pct", "stamina_regen", "xp_gain_pct", "crit_chance", "strength", "vitality", "agility", "endurance", "intelligence", "luck"]
const STAT_LABELS = {
	"attack":"Serangan", "defense":"Pertahanan", "max_hp":"HP Maks", "max_stamina":"Stamina Maks",
	"move_speed_pct":"Kecepatan", "stamina_regen":"Regenerasi Stamina", "xp_gain_pct":"Perolehan XP",
	"crit_chance":"Peluang Kritis", "strength":"Kekuatan", "vitality":"Vitalitas", "agility":"Kelincahan",
	"endurance":"Ketahanan", "intelligence":"Kecerdasan", "luck":"Keberuntungan"
}

static func empty_slots() -> Dictionary:
	var out = {}
	for slot in SLOT_DEFS:
		out[slot.id] = {}
	return out

static func item_slot(db: Dictionary, item_id: String) -> String:
	return str(ItemDB.def(db, item_id).get("equip_slot", ""))

static func is_equipment(db: Dictionary, item_id: String) -> bool:
	return item_slot(db, item_id) != ""

static func fits(slot_id: String, item_id: String, db: Dictionary) -> bool:
	var target = item_slot(db, item_id)
	if target == "accessory":
		return slot_id.begins_with("accessory_")
	return target == slot_id and target != ""

static func slot_label(slot_id: String) -> String:
	for slot in SLOT_DEFS:
		if slot.id == slot_id:
			return str(slot.name)
	return slot_id

static func item_stats(instance: Dictionary, db: Dictionary) -> Dictionary:
	var id = str(instance.get("id", ""))
	var definition = ItemDB.def(db, id)
	var raw = definition.get("stats", {})
	var out = {}
	for key in STAT_KEYS:
		out[key] = float(raw.get(key, 0.0)) if raw is Dictionary else 0.0
	# Save lama menyimpan level pedang sebagai angka. Migrasi menyimpannya
	# sebagai tingkat peningkatan pada item, tanpa menghilangkan bonus serangan.
	var legacy_upgrade = maxi(0, int(instance.get("upgrade", 0)))
	if legacy_upgrade > 0:
		out.attack = float(out.get("attack", 0.0)) + 6.0 * legacy_upgrade
	return out

static func total_stats(equipment: Dictionary, db: Dictionary) -> Dictionary:
	var out = {}
	for key in STAT_KEYS:
		out[key] = 0.0
	for slot in SLOT_DEFS:
		var instance = equipment.get(slot.id, {})
		if not (instance is Dictionary) or instance.is_empty():
			continue
		var values = item_stats(instance, db)
		for key in STAT_KEYS:
			out[key] = float(out[key]) + float(values.get(key, 0.0))
	return out

static func item_name(instance: Dictionary, db: Dictionary) -> String:
	if instance.is_empty():
		return "Kosong"
	var id = str(instance.get("id", ""))
	var label = ItemDB.name_of(db, id)
	var upgrade = maxi(0, int(instance.get("upgrade", 0)))
	if upgrade > 0:
		label += " +%d" % (upgrade + 1)
	return label

static func stat_text(key: String, value: float, signed: bool = false) -> String:
	var label = str(STAT_LABELS.get(key, key))
	var prefix = "+" if signed and value > 0 else ("" if value >= 0 else "")
	if key in ["move_speed_pct", "xp_gain_pct", "crit_chance"]:
		return "%s %s%.1f%%" % [label, prefix, value * 100.0]
	if key == "stamina_regen":
		return "%s %s%.1f/dtk" % [label, prefix, value]
	return "%s %s%d" % [label, prefix, roundi(value)]

static func stat_lines(instance: Dictionary, db: Dictionary) -> Array:
	var values = item_stats(instance, db)
	var lines = []
	for key in STAT_KEYS:
		var value = float(values.get(key, 0.0))
		if not is_zero_approx(value):
			lines.append(stat_text(key, value, true))
	return lines

static func sanitize(raw, db: Dictionary) -> Dictionary:
	var out = empty_slots()
	if not (raw is Dictionary):
		return out
	for slot in SLOT_DEFS:
		var instance = raw.get(slot.id, {})
		if not (instance is Dictionary) or instance.is_empty():
			continue
		var id = str(instance.get("id", ""))
		if not db.has(id) or not fits(slot.id, id, db):
			continue
		var clean = {"id":id, "qty":1}
		var upgrade = maxi(0, int(instance.get("upgrade", 0)))
		if upgrade > 0:
			clean.upgrade = upgrade
		out[slot.id] = clean
	return out

