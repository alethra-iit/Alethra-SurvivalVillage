extends RefCounted
# Logika murni 6 atribut karakter, bonus perlengkapan, dan statistik turunan.
const ItemDB = preload("res://scripts/item_db.gd")
const KEYS = ["str", "vit", "agi", "end", "dex", "luk"]
const BASE_VAL = 5
const POINTS_PER_LEVEL = 3
const NAMES = {"str": "STR", "vit": "VIT", "agi": "AGI", "end": "END", "dex": "DEX", "luk": "LUK"}
const HINTS = {
	"str": "+2 ATK",
	"vit": "+12 HP, +DEF",
	"agi": "Gerak & Hindar",
	"end": "Max/Regen STA",
	"dex": "Cepat & Krit",
	"luk": "Drop & Krit DMG"
}

static func base_attrs() -> Dictionary:
	return {"str": BASE_VAL, "vit": BASE_VAL, "agi": BASE_VAL, "end": BASE_VAL, "dex": BASE_VAL, "luk": BASE_VAL}

static func normalize_attrs(raw) -> Dictionary:
	var out = base_attrs()
	if raw is Dictionary:
		for k in KEYS:
			out[k] = maxi(BASE_VAL, int(raw.get(k, BASE_VAL)))
	return out

static func gear_bonuses(equipment: Dictionary, items: Dictionary) -> Dictionary:
	var out = {
		"atk": 0, "def": 0, "hp": 0, "stamina": 0, "spd": 0, "crit": 0.0,
		"str": 0, "vit": 0, "agi": 0, "end": 0, "dex": 0, "luk": 0
	}
	if not equipment is Dictionary:
		return out
	for sk in equipment:
		var id = str(equipment[sk])
		if id == "" or not ItemDB.is_equipment(items, id):
			continue
		var eq = ItemDB.def_of(items, id).equip
		out.atk = int(out.atk) + int(eq.get("atk", 0))
		out.def = int(out.def) + int(eq.get("def", 0))
		out.hp = int(out.hp) + int(eq.get("hp", 0))
		out.stamina = int(out.stamina) + int(eq.get("stamina", 0))
		out.spd = int(out.spd) + int(eq.get("spd", 0))
		out.crit = float(out.crit) + float(eq.get("crit", 0.0))
		var st = eq.get("stats", {})
		if st is Dictionary:
			for k in KEYS:
				out[k] = int(out[k]) + int(st.get(k, 0))
	return out

static func compute(state: Dictionary, items: Dictionary) -> Dictionary:
	var lvl = maxi(1, int(state.get("lvl", 1)))
	var base = normalize_attrs(state.get("attrs", {}))
	var g = gear_bonuses(state.get("equipment", {}), items)
	var total = {}
	var bonus = {}
	for k in KEYS:
		bonus[k] = int(g[k])
		total[k] = int(base[k]) + int(g[k])
	var str_v = int(total.str)
	var vit_v = int(total.vit)
	var agi_v = int(total.agi)
	var end_v = int(total.end)
	var dex_v = int(total.dex)
	var luk_v = int(total.luk)

	var max_hp = 40 + 12 * vit_v + 4 * (lvl - 1) + int(g.hp)
	var atk = 2 + 2 * str_v + (lvl - 1) + int(g.atk)
	var def = maxi(0, int((vit_v - BASE_VAL) / 2)) + int(g.def)
	var max_stamina = 75.0 + 5.0 * float(end_v) + float(g.stamina)
	var stamina_regen = 7.5 + 0.5 * float(end_v)
	var run_cost = maxf(14.0, 25.0 - float(end_v - BASE_VAL) * 0.6)
	var walk_spd = minf(240.0, 105.0 + 5.0 * float(agi_v) + float(g.spd))
	var run_spd = walk_spd * (210.0 / 130.0)
	var dodge_cost = maxf(12.0, 25.0 - float(agi_v - BASE_VAL) * 1.0)
	var swing_cd = maxf(0.12, 0.25 - float(dex_v - BASE_VAL) * 0.012)
	var reach = minf(80.0, 55.0 + float(dex_v - BASE_VAL) * 1.2)
	var crit_chance = clampf(0.05 + float(dex_v - BASE_VAL) * 0.02 + float(g.crit), 0.0, 0.65)
	var crit_mult = 1.5 + float(luk_v - BASE_VAL) * 0.04
	var drop_mult = minf(3.0, 1.0 + float(luk_v - BASE_VAL) * 0.08)
	var extra_loot = clampf(float(luk_v - BASE_VAL) * 0.04, 0.0, 0.50)

	return {
		"base": base, "bonus": bonus, "total": total, "gear": g,
		"max_hp": max_hp, "atk": atk, "def": def,
		"max_stamina": max_stamina, "stamina_regen": stamina_regen,
		"run_cost": run_cost, "walk_spd": walk_spd, "run_spd": run_spd,
		"dodge_cost": dodge_cost, "swing_cd": swing_cd, "reach": reach,
		"crit_chance": crit_chance, "crit_mult": crit_mult,
		"drop_mult": drop_mult, "extra_loot": extra_loot
	}

static func with_equipped(state: Dictionary, items: Dictionary, slot_key: String, item_id: String) -> Dictionary:
	var sim_eq = {}
	if state.get("equipment") is Dictionary:
		sim_eq = state.equipment.duplicate()
	sim_eq[slot_key] = item_id
	return compute({"lvl": int(state.get("lvl", 1)), "attrs": state.get("attrs", {}), "equipment": sim_eq}, items)
