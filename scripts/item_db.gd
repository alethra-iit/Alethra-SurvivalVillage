extends RefCounted
# Metadata dan helper tampilan item berbasis data/items.json.
const CATEGORIES = ["all", "material", "consumable", "misc"]
const CATEGORY_NAMES = {
	"all": "Semua",
	"material": "Bahan",
	"consumable": "Konsumsi",
	"misc": "Lainnya"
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

static func def_of(items: Dictionary, id: String) -> Dictionary:
	var raw = items.get(id, {})
	if not raw is Dictionary:
		raw = {}
	var eff = raw.get("use", {})
	if not eff is Dictionary:
		eff = {}
	if eff.is_empty() and raw.has("heal"):
		eff = {"heal": raw.heal}
	return {
		"id": id,
		"name": str(raw.get("name", id.capitalize())),
		"icon": str(raw.get("icon", id)),
		"category": str(raw.get("category", "misc")),
		"rarity": str(raw.get("rarity", "common")),
		"stack": maxi(1, int(raw.get("stack", 20))),
		"value": maxi(0, int(raw.get("value", 0))),
		"desc": str(raw.get("desc", "Item tanpa deskripsi.")),
		"use": eff
	}

static func max_stack(items: Dictionary, id: String) -> int:
	return int(def_of(items, id).stack)

static func can_use(items: Dictionary, id: String) -> bool:
	return not def_of(items, id).use.is_empty()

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
