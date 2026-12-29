extends RefCounted
# Pembentuk baris perbandingan perlengkapan (dipakai detail tas & layar Karakter).
const Equipment = preload("res://scripts/equipment.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const Stats = preload("res://scripts/stats.gd")

const COL_UP = Color("7ef07a")
const COL_DOWN = Color("ff7373")
const COL_SAME = Color("aab4ad")
const COL_HEAD = Color("d8e3da")

static func _fmt_num(v: float, is_pct: bool) -> String:
	var n = int(round(v))
	return ("%d%%" % n) if is_pct else str(n)

static func _fmt_diff(d: float, is_pct: bool) -> String:
	var n = int(round(d))
	if n > 0:
		return ("+%d%%" % n) if is_pct else ("+%d" % n)
	return ("%d%%" % n) if is_pct else str(n)

static func lines(state: Dictionary, items: Dictionary, cand_id: String, target_slot: String) -> Array:
	var out = []
	var eq = state.get("equipment", {})
	var cur_id = str(eq.get(target_slot, ""))
	var cur_name = ItemDB.def_of(items, cur_id).name if cur_id != "" else "(Kosong)"
	out.append({"text": "vs %s: %s" % [Equipment.slot_label(target_slot), cur_name], "color": COL_HEAD})
	if cur_id == cand_id:
		out.append({"text": "Sama dengan item terpasang.", "color": COL_SAME})
		return out
	for r in Equipment.compare(items, cand_id, cur_id):
		var d = float(r.diff)
		var col = COL_UP if d > 0.01 else (COL_DOWN if d < -0.01 else COL_SAME)
		out.append({
			"text": "%s: %s -> %s (%s)" % [
				str(r.label), _fmt_num(float(r.cur), bool(r.is_pct)),
				_fmt_num(float(r.cand), bool(r.is_pct)), _fmt_diff(d, bool(r.is_pct))
			],
			"color": col
		})
	var now_s = Stats.compute(state, items)
	var sim_s = Stats.with_equipped(state, items, target_slot, cand_id)
	var eff_parts = []
	var any_up = false
	var any_dn = false
	for pair in [["atk", "ATK"], ["def", "DEF"], ["max_hp", "HP"], ["max_stamina", "STA"], ["walk_spd", "SPD"]]:
		var dv = int(round(float(sim_s[pair[0]]) - float(now_s[pair[0]])))
		if dv != 0:
			eff_parts.append("%s %+d" % [pair[1], dv])
			if dv > 0: any_up = true
			else: any_dn = true
	var dcr = int(round((float(sim_s.crit_chance) - float(now_s.crit_chance)) * 100.0))
	if dcr != 0:
		eff_parts.append("KRIT %+d%%" % dcr)
		if dcr > 0: any_up = true
		else: any_dn = true
	if not eff_parts.is_empty():
		var ec = COL_UP if (any_up and not any_dn) else (COL_DOWN if (any_dn and not any_up) else Color("ffd859"))
		out.append({"text": "Dampak: " + ", ".join(eff_parts), "color": ec})
	return out

static func inline_delta(items: Dictionary, cand_id: String, cur_id: String) -> String:
	var rows = Equipment.compare(items, cand_id, cur_id)
	if rows.is_empty():
		return "Sama"
	var parts = []
	for r in rows:
		var d = float(r.diff)
		if is_zero_approx(d):
			continue
		parts.append("%s %s" % [str(r.label), _fmt_diff(d, bool(r.is_pct))])
		if parts.size() >= 3:
			break
	return "Sama" if parts.is_empty() else " ".join(parts)

static func inline_color(items: Dictionary, cand_id: String, cur_id: String) -> Color:
	var ups = 0
	var downs = 0
	for r in Equipment.compare(items, cand_id, cur_id):
		if float(r.diff) > 0.01: ups += 1
		elif float(r.diff) < -0.01: downs += 1
	if ups > 0 and downs == 0: return COL_UP
	if downs > 0 and ups == 0: return COL_DOWN
	if ups > 0 and downs > 0: return Color("ffd859")
	return COL_SAME
