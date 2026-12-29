extends RefCounted
# Metadata dan helper tampilan item berbasis data/items.json.
const CATEGORIES = ["all", "equipment", "material", "consumable", "misc"]
const CATEGORY_NAMES = {
	"all": "Semua",
	"equipment": "Perlengkapan",
	"material": "Bahan",
	"consumable": "Konsumsi",
	"misc": "Lainnya"
}
const CATEGORY_SHORT = {
	"all": "Semua",
	"equipment": "Alat",
	"material": "Bahan",
	"consumable": "Pakai",
	"misc": "Lain"
}
const RARITY_RANK = {"common": 0, "uncommon": 1, "rare": 2, "epic": 3}
const RARITY_NAMES = {"common": "Umum", "uncommon": "Jarang", "rare": "Langka", "epic": "Epik"}

static func rarity_color(rarity: String) -> Color:
	match rarity:
		"uncommon": return Color("5ec76a")
		"rare": return Color("4da6ff")
		"epic": return Color("b86bff")
		_: return Color("b8bcc2")

static func rarity_name(rarity: String) -> String:
	return str(RARITY_NAMES.get(rarity, "Umum"))

static func category_name(cat: String) -> String:
	return str(CATEGORY_NAMES.get(cat, "Lainnya"))

static func category_short(cat: String) -> String:
	return str(CATEGORY_SHORT.get(cat, "Lain"))

static func def_of(items: Dictionary, id: String) -> Dictionary:
	var raw = items.get(id, {})
	if not raw is Dictionary:
		raw = {}
	var eff = raw.get("use", {})
	if not eff is Dictionary:
		eff = {}
	if eff.is_empty() and raw.has("heal"):
		eff = {"heal": raw.heal}
	var eq = raw.get("equip", {})
	if not eq is Dictionary:
		eq = {}
	return {
		"id": id,
		"name": str(raw.get("name", id.capitalize())),
		"icon": str(raw.get("icon", id)),
		"category": str(raw.get("category", "misc")),
		"rarity": str(raw.get("rarity", "common")),
		"stack": maxi(1, int(raw.get("stack", 20))),
		"value": maxi(0, int(raw.get("value", 0))),
		"desc": str(raw.get("desc", "Item tanpa deskripsi.")),
		"use": eff,
		"equip": eq
	}

static func max_stack(items: Dictionary, id: String) -> int:
	return int(def_of(items, id).stack)

static func can_use(items: Dictionary, id: String) -> bool:
	return not def_of(items, id).use.is_empty()

static func is_equipment(items: Dictionary, id: String) -> bool:
	var eq = def_of(items, id).equip
	return eq is Dictionary and eq.has("slot") and str(eq.get("slot", "")) != ""

static func equip_slot(items: Dictionary, id: String) -> String:
	if not is_equipment(items, id):
		return ""
	return str(def_of(items, id).equip.get("slot", ""))

static func equip_summary(items: Dictionary, id: String) -> String:
	if not is_equipment(items, id):
		return ""
	var eq = def_of(items, id).equip
	var parts = []
	for pair in [["atk", "ATK"], ["def", "DEF"], ["hp", "HP"], ["stamina", "STA"], ["spd", "SPD"]]:
		var v = int(eq.get(pair[0], 0))
		if v != 0:
			parts.append("%s %+d" % [pair[1], v])
	var cr = float(eq.get("crit", 0.0))
	if not is_zero_approx(cr):
		parts.append("KRIT %+d%%" % int(round(cr * 100.0)))
	var st = eq.get("stats", {})
	if st is Dictionary:
		for k in ["str", "vit", "agi", "end", "dex", "luk"]:
			var sv = int(st.get(k, 0))
			if sv != 0:
				parts.append("%s %+d" % [k.to_upper(), sv])
	return ", ".join(parts)

static func effect_text(items: Dictionary, id: String) -> String:
	var eff = def_of(items, id).use
	if eff.is_empty():
		return ""
	var parts = []
	if eff.has("heal"):
		parts.append("+%d HP" % int(eff.heal))
	if eff.has("stamina"):
		var st = int(eff.stamina)
		parts.append("Stamina penuh" if st >= 100 else "+%d Stamina" % st)
	if eff.has("xp"):
		parts.append("+%d XP" % int(eff.xp))
	if eff.has("loot") and eff.loot is Dictionary:
		for lk in eff.loot:
			parts.append("+%d %s" % [int(eff.loot[lk]), def_of(items, str(lk)).name])
	return ", ".join(parts)
