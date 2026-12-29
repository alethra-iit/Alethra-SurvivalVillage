extends RefCounted
const CATEGORIES = [["all","Semua",-1],["material","Bahan",0],["food","Makanan",1],["medicine","Obat",2],["equipment","Perlengkapan",3]]
const RARITIES = {
	"common":{"label":"Umum","rank":0,"color":Color("b8bec4")},
	"uncommon":{"label":"Tak Umum","rank":1,"color":Color("4dc96e")},
	"rare":{"label":"Langka","rank":2,"color":Color("4b96ff")},
	"epic":{"label":"Epik","rank":3,"color":Color("b464ff")},
}
static func def(db: Dictionary, id: String) -> Dictionary:
	return db[id] if db.has(id) and db[id] is Dictionary else {}
static func name_of(db: Dictionary, id: String) -> String: return str(def(db, id).get("name", id))
static func category_of(db: Dictionary, id: String) -> String: return str(def(db, id).get("category", "material"))
static func category_label(cat: String) -> String:
	for c in CATEGORIES:
		if c[0] == cat: return c[1]
	return cat
static func category_order(cat: String) -> int:
	for c in CATEGORIES:
		if c[0] == cat and c[2] >= 0: return c[2]
	return 99
static func rarity_of(db: Dictionary, id: String) -> String:
	var r = str(def(db, id).get("rarity", "common"))
	return r if RARITIES.has(r) else "common"
static func rarity_label(r: String) -> String: return str(RARITIES.get(r, RARITIES["common"]).label)
static func rarity_rank(db: Dictionary, id: String) -> int: return int(RARITIES[rarity_of(db, id)].rank)
static func rarity_color(db: Dictionary, id: String) -> Color: return RARITIES[rarity_of(db, id)].color
static func max_stack(db: Dictionary, id: String) -> int: return maxi(1, int(def(db, id).get("max_stack", 20)))
static func color_of(db: Dictionary, id: String) -> Color: return Color(str(def(db, id).get("color", "cccccc")))
static func icon_of(db: Dictionary, id: String) -> String: return str(def(db, id).get("icon", "default"))
static func desc_of(db: Dictionary, id: String) -> String: return str(def(db, id).get("desc", ""))
static func is_usable(db: Dictionary, id: String) -> bool: return bool(def(db, id).get("usable", false))
static func effect_text(db: Dictionary, id: String) -> String:
	var d = def(db, id)
	var parts = []
	var heal = int(d.get("heal", 0))
	if heal >= 999: parts.append("HP Penuh")
	elif heal > 0: parts.append("+%d HP" % heal)
	var sta = int(d.get("stamina", 0))
	if sta >= 100: parts.append("Stamina Penuh")
	elif sta > 0: parts.append("+%d Stamina" % sta)
	var xp = int(d.get("xp", 0))
	if xp > 0: parts.append("+%d XP" % xp)
	return ", ".join(parts)
static func validate(db: Dictionary) -> Array:
	var errs = []
	for id in db:
		var d = db[id]
		if not (d is Dictionary): errs.append("%s bukan Dictionary" % id); continue
		if str(d.get("name", "")) == "": errs.append("%s tanpa name" % id)
		if category_order(str(d.get("category", ""))) == 99: errs.append("%s category tidak valid" % id)
		if not RARITIES.has(str(d.get("rarity", ""))): errs.append("%s rarity tidak valid" % id)
		if int(d.get("max_stack", 0)) < 1: errs.append("%s max_stack < 1" % id)
		if str(d.get("equip_slot", "")) != "" and str(d.get("category", "")) != "equipment": errs.append("%s equip_slot harus category equipment" % id)
		if str(d.get("category", "")) == "equipment" and str(d.get("equip_slot", "")) == "": errs.append("%s equipment tanpa equip_slot" % id)
		var weapon_type = str(d.get("weapon_type", ""))
		if weapon_type != "":
			if weapon_type not in ["sword", "spear", "bow"]: errs.append("%s weapon_type tidak valid" % id)
			if str(d.get("equip_slot", "")) != "main_hand": errs.append("%s senjata harus main_hand" % id)
			if float(d.get("damage", 0.0)) <= 0.0: errs.append("%s damage senjata tidak valid" % id)
			if float(d.get("range", 0.0)) <= 0.0: errs.append("%s range senjata tidak valid" % id)
			if float(d.get("cooldown", 0.0)) <= 0.0: errs.append("%s cooldown senjata tidak valid" % id)
	return errs
