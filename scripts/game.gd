extends Node
const Save = preload("res://scripts/save.gd")
const Inventory = preload("res://scripts/inventory.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Stats = preload("res://scripts/stats.gd")
const NIGHT = 0.65
var monsters = _json("monsters")
var buildings = _json("buildings")
var items = _json("items")
var recipes = _json("recipes")
var s = {}
var slot = 1  # slot pilihan untuk SIMPAN/MUAT
var active = 0  # slot milik permainan berjalan (tujuan autosave), 0 = tidak ada
var msg = ""

func _json(n): return JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % n))

func _ready(): fresh()

func base_state():
	return {
		"version": Save.VERSION,
		"pos": [0, 60],
		"hp": 100,
		"lvl": 1,
		"xp": 0,
		"attrs": Stats.base_attrs(),
		"stat_points": 0,
		"equipment": Equipment.empty(),
		"day": 1,
		"t": 0.1,
		"inventory": Inventory.empty(Inventory.BASE_SLOTS),
		"things": [],
		"enemies": [],
		"raid_day": 0,
		"spawn_timer": 0.0,
		"saved_at": 0
	}

func fresh():
	s = base_state()
	msg = ""
	add("wood", 15)
	add("stone", 8)
	add("food", 3)
	s.inventory.quick[0] = "food"
	var r = RandomNumberGenerator.new()
	r.seed = 7
	for i in 90:
		var p = Vector2(r.randf_range(-1150, 1150), r.randf_range(-750, 750))
		if p.length() > 300:
			s.things.append({"k": "tree" if p.x < 200 else "rock", "x": p.x, "y": p.y, "hp": 3, "g": -1.0})

func night(): return s.t > NIGHT
func stats() -> Dictionary: return Stats.compute(s, items)
func max_hp() -> int: return int(stats().max_hp)
func max_stamina() -> float: return float(stats().max_stamina)
func atk() -> int: return int(stats().atk)
func def() -> int: return int(stats().def)
func count(k) -> int: return Inventory.count(s.inventory, str(k))
func inv_totals() -> Dictionary: return Inventory.totals(s.inventory)

func add(k, n) -> int:
	var id = str(k)
	var amt = int(n)
	if amt == 0:
		return 0
	if amt > 0:
		var left = Inventory.add(s.inventory, items, id, amt)
		if left > 0:
			msg = "Tas penuh! %d %s tidak muat" % [left, ItemDB.def_of(items, id).name]
		return amt - left
	return -amt if Inventory.remove(s.inventory, id, -amt) else 0

func pay(cost):
	for k in cost:
		if count(k) < int(cost[k]):
			msg = "Bahan kurang: " + ItemDB.def_of(items, str(k)).name
			return false
	for k in cost:
		Inventory.remove(s.inventory, str(k), int(cost[k]))
	return true

func craft_sword() -> bool:
	var rec = Equipment.next_sword_recipe(s.inventory, s.equipment, recipes)
	if rec.is_empty():
		msg = "Pedang sudah tingkat tertinggi"
		return false
	var target_id = str(rec.item)
	var cost = rec.cost
	var sname = ItemDB.def_of(items, target_id).name
	for k in cost:
		if count(k) < int(cost[k]):
			msg = "Bahan kurang (%s): %s" % [sname, ItemDB.def_of(items, str(k)).name]
			return false
	var auto_equip = str(s.equipment.get("main_hand", "")) == ""
	if not auto_equip:
		var sim = s.inventory.duplicate(true)
		for k in cost:
			Inventory.remove(sim, str(k), int(cost[k]))
		if Inventory.add(sim, items, target_id, 1) > 0:
			msg = "Tas penuh! Kosongkan 1 slot untuk menempa " + sname
			return false
	if not pay(cost):
		return false
	if auto_equip:
		s.equipment["main_hand"] = target_id
		msg = "Ditempa & dipasang: " + sname
	else:
		Inventory.add(s.inventory, items, target_id, 1)
		msg = "Ditempa: %s (cek TAS/KAR untuk bandingkan)" % sname
	return true

func equip_item(from_slot: int, target_slot: String = "") -> bool:
	var old_max = max_hp()
	var res = Equipment.equip_from_bag(s.inventory, s.equipment, items, from_slot, target_slot)
	msg = str(res.msg)
	if not bool(res.ok):
		return false
	var new_max = max_hp()
	if new_max > old_max:
		s.hp = minf(float(new_max), float(s.hp) + float(new_max - old_max))
	else:
		s.hp = minf(float(new_max), float(s.hp))
	return true

func unequip_slot(slot_key: String) -> bool:
	var res = Equipment.unequip_to_bag(s.inventory, s.equipment, items, slot_key)
	msg = str(res.msg)
	if not bool(res.ok):
		return false
	s.hp = minf(float(max_hp()), float(s.hp))
	return true

func spend_stat(key: String, player = null) -> bool:
	if int(s.get("stat_points", 0)) <= 0:
		msg = "Poin atribut habis"
		return false
	if not key in Stats.KEYS:
		return false
	var old_hp = max_hp()
	var old_st = max_stamina()
	s.attrs[key] = int(s.attrs.get(key, Stats.BASE_VAL)) + 1
	s.stat_points = int(s.stat_points) - 1
	var d_hp = max_hp() - old_hp
	if d_hp > 0:
		s.hp = minf(float(max_hp()), float(s.hp) + float(d_hp))
	var d_st = max_stamina() - old_st
	if player != null and d_st > 0:
		player.stamina = minf(max_stamina(), float(player.stamina) + d_st)
	msg = "%s naik jadi %d" % [Stats.NAMES[key], int(s.attrs[key])]
	return true

func use_item(id, player = null, from_slot = -1) -> bool:
	var key = str(id)
	var def = ItemDB.def_of(items, key)
	if ItemDB.is_equipment(items, key):
		var slot_idx = from_slot
		if slot_idx < 0:
			for i in s.inventory.slots.size():
				var e = s.inventory.slots[i]
				if e is Dictionary and str(e.id) == key:
					slot_idx = i
					break
		if slot_idx < 0:
			msg = "%s tidak ditemukan di tas" % def.name
			return false
		return equip_item(slot_idx)
	var eff = def.use
	if eff.is_empty():
		msg = "%s tidak bisa dipakai" % def.name
		return false
	if from_slot >= 0:
		var e = s.inventory.slots[from_slot] if from_slot < s.inventory.slots.size() else null
		if not e is Dictionary or str(e.id) != key:
			msg = "Item tidak ditemukan di slot itu"
			return false
	elif count(key) <= 0:
		msg = "%s habis" % def.name
		return false

	# Buka bungkusan: pastikan seluruh hasil muat sebelum dikonsumsi.
	if eff.has("loot") and eff.loot is Dictionary:
		var sim = s.inventory.duplicate(true)
		if from_slot >= 0:
			Inventory.remove_at(sim, from_slot, 1)
		else:
			Inventory.remove(sim, key, 1)
		var gained = []
		for lk in eff.loot:
			var lq = int(eff.loot[lk])
			if Inventory.add(sim, items, str(lk), lq) > 0:
				msg = "Ruang tas tidak cukup untuk membuka " + def.name
				return false
			gained.append("+%d %s" % [lq, ItemDB.def_of(items, str(lk)).name])
		s.inventory = sim
		msg = "Membuka %s: %s" % [def.name, ", ".join(gained)]
		return true

	var has_heal = eff.has("heal")
	var has_stam = eff.has("stamina")
	var has_xp = eff.has("xp")
	var st_max = max_stamina()
	var hp_full = float(s.hp) >= float(max_hp())
	var st_full = player == null or float(player.stamina) >= st_max
	if has_heal and not has_stam and not has_xp and hp_full:
		msg = "HP sudah penuh"
		return false
	if has_stam and not has_heal and not has_xp and st_full:
		msg = "Stamina sudah penuh"
		return false
	if has_heal and has_stam and not has_xp and hp_full and st_full:
		msg = "HP dan stamina sudah penuh"
		return false

	var consumed = Inventory.remove_at(s.inventory, from_slot, 1) if from_slot >= 0 else Inventory.remove(s.inventory, key, 1)
	if not consumed:
		return false
	var notes = []
	if has_heal:
		var before = float(s.hp)
		s.hp = min(max_hp(), float(s.hp) + float(eff.heal))
		notes.append("+%d HP" % int(round(float(s.hp) - before)))
	if has_stam and player != null:
		var s_amt = st_max if int(eff.stamina) >= 100 else float(eff.stamina)
		player.stamina = minf(st_max, float(player.stamina) + s_amt)
		notes.append("Stamina penuh" if int(eff.stamina) >= 100 else "+%d Stamina" % int(eff.stamina))
	var old_lvl = int(s.lvl)
	if has_xp:
		gain(int(eff.xp))
		notes.append("+%d XP" % int(eff.xp))
	msg = "Pakai %s: %s" % [def.name, ", ".join(notes)]
	if int(s.lvl) > old_lvl:
		msg += " (Naik level! +%d poin)" % ((int(s.lvl) - old_lvl) * Stats.POINTS_PER_LEVEL)
	return true

func eat():
	return use_item("food")

func gain(x):
	s.xp += x
	var gained_lvl = 0
	while s.xp >= int(s.lvl) * 50:
		s.xp -= int(s.lvl) * 50
		s.lvl += 1
		s.stat_points = int(s.get("stat_points", 0)) + Stats.POINTS_PER_LEVEL
		s.hp = max_hp()
		gained_lvl += 1
	if gained_lvl > 0:
		msg = "Naik level! +%d poin atribut" % (gained_lvl * Stats.POINTS_PER_LEVEL)

func population():
	return s.things.filter(func(t): return t.k == "house").size()

func _write(n):
	s.saved_at = Time.get_unix_time_from_system()
	return Save.write(n, s)

func save_game():
	var ok = _write(slot)
	if ok: active = slot
	msg = ("Tersimpan di slot %d" if ok else "Gagal menyimpan slot %d") % slot
	return ok

# Hanya menulis ke slot milik permainan berjalan, tidak ke slot pilihan.
func autosave():
	return active > 0 and _write(active)

func load_game():
	var d = Save.read(slot, base_state(), items)
	if d.is_empty():
		msg = ("Save slot %d tidak bisa dibaca" if FileAccess.file_exists(Save.path(slot)) else "Slot %d kosong") % slot
		return false
	s = d
	s.hp = minf(float(s.hp), float(max_hp()))
	active = slot
	msg = "Slot %d dimuat" % slot
	return true
