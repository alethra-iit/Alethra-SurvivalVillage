extends Node
const Save = preload("res://scripts/save.gd")
const Inventory = preload("res://scripts/inventory.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Attributes = preload("res://scripts/attributes.gd")
const WeaponSystem = preload("res://scripts/weapon_system.gd")
const Farming = preload("res://scripts/farming.gd")
var farming_defs = _json("farming")
const NIGHT = 0.65
var monsters = _json("monsters")
var buildings = _json("buildings")
var items = _json("items")
var recipes = _json("recipes")
var loot_tables = _json("loot_tables")
var resources = _json("resources")
var s = {}
var slot = 1
var active = 0
var msg = ""

func _json(n):
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % n))

func _ready():
	Save.items_db = items
	fresh()

func base_state():
	return {
		"version":Save.VERSION, "pos":[0,60], "hp":100, "lvl":1, "xp":0,
		"attributes":Attributes.defaults(), "attribute_points":0,
		"equipment":Equipment.empty_slots(), "crafting_intro":false,
		"day":1, "t":0.1, "bag":Inventory.empty_bag(), "quick":Inventory.empty_quick(),
		"things":[], "enemies":[], "raid_day":0, "spawn_timer":0.0, "saved_at":0, "selected_seed":"wheat"
	}

func fresh():
	s = base_state()
	msg = ""
	add("wood", 15); add("stone", 8); add("food", 3); s.quick[0] = "food"
	var r = RandomNumberGenerator.new(); r.seed = 7
	for i in 90:
		var p = Vector2(r.randf_range(-1150,1150), r.randf_range(-750,750))
		if p.length() > 300:
			var roll = r.randf()
			var kind = "tree" if roll < 0.28 else ("rock" if roll < 0.52 else ("copper_vein" if roll < 0.65 else ("iron_vein" if roll < 0.76 else ("coal_vein" if roll < 0.87 else ("fiber_plant" if roll < 0.95 else "herb_plant")))))
			s.things.append({"k":kind, "x":p.x, "y":p.y, "hp":3, "g":-1.0, "respawn":0.0})
	for spec in [["copper_vein",340,70],["iron_vein",-360,120],["coal_vein",110,-390],["fiber_plant",-120,350],["herb_plant",210,330]]:
		s.things.append({"k":spec[0],"x":spec[1],"y":spec[2],"hp":3,"g":-1.0,"respawn":0.0})

func night():
	return s.t > NIGHT

func equipment_stats() -> Dictionary:
	return Equipment.total_stats(s.get("equipment", Equipment.empty_slots()), items)

func attribute_value(id: String) -> int:
	var attributes = s.get("attributes", Attributes.defaults())
	var base = int(attributes.get(id, Attributes.BASE_VALUE))
	return base + int(round(float(equipment_stats().get(id, 0.0))))

func max_hp() -> int:
	var gear = equipment_stats()
	return maxi(1, 100 + 12 * (int(s.lvl) - 1) + 8 * (attribute_value("vitality") - Attributes.BASE_VALUE) + roundi(float(gear.get("max_hp", 0.0))))

func max_stamina() -> float:
	return maxf(1.0, 100.0 + 5.0 * (attribute_value("endurance") - Attributes.BASE_VALUE) + float(equipment_stats().get("max_stamina", 0.0)))

func stamina_regen() -> float:
	return maxf(0.0, 10.0 + 0.5 * (attribute_value("endurance") - Attributes.BASE_VALUE) + float(equipment_stats().get("stamina_regen", 0.0)))

func move_speed_multiplier() -> float:
	return maxf(0.25, 1.0 + 0.025 * (attribute_value("agility") - Attributes.BASE_VALUE) + float(equipment_stats().get("move_speed_pct", 0.0)))

func xp_multiplier() -> float:
	return maxf(0.1, 1.0 + 0.03 * (attribute_value("intelligence") - Attributes.BASE_VALUE) + float(equipment_stats().get("xp_gain_pct", 0.0)))

func crit_chance() -> float:
	return clampf(0.05 + 0.01 * (attribute_value("luck") - Attributes.BASE_VALUE) + float(equipment_stats().get("crit_chance", 0.0)), 0.05, 0.5)

func defense() -> float:
	return maxf(0.0, float(equipment_stats().get("defense", 0.0)))

func incoming_damage(raw: float) -> float:
	return maxf(1.0, raw * maxf(0.2, 1.0 - minf(0.8, defense() * 0.04)))

func take_damage(raw: float) -> float:
	var dealt = incoming_damage(raw)
	s.hp = maxf(0.0, float(s.hp) - dealt)
	return dealt

func weapon() -> Dictionary:
	return WeaponSystem.attack_data(items, s.get("equipment", Equipment.empty_slots()), atk())

func atk() -> int:
	var gear = equipment_stats()
	return maxi(1, 10 + 2 * int(s.lvl) + 2 * (attribute_value("strength") - Attributes.BASE_VALUE) + roundi(float(gear.get("attack", 0.0))))

func count(k: String) -> int:
	return Inventory.count(s.bag, k)

func warehouse_slots() -> int:
	var extra := 0
	for thing in s.get("things", []):
		if str(thing.get("k", "")) == "warehouse" and not bool(thing.get("constructing", false)):
			extra += int(buildings.get("warehouse", {}).get("capacity_slots", 12)) * maxi(1, int(thing.get("level", 1)))
	return extra

func inventory_capacity() -> int:
	return Inventory.SLOTS + warehouse_slots()

func ensure_inventory_capacity() -> void:
	while s.bag.size() < inventory_capacity(): s.bag.append({})

func add(k: String, n: int) -> int:
	if n > 0:
		ensure_inventory_capacity()
		var cap := inventory_capacity()
		var active_bag: Array = []
		for i in range(mini(cap, s.bag.size())): active_bag.append(s.bag[i])
		var left = Inventory.add(active_bag, items, k, n, false)
		for i in active_bag.size(): s.bag[i] = active_bag[i]
		if left > 0: msg = "Tas penuh! %d %s tidak masuk" % [left, ItemDB.name_of(items, k)]
		return n - left
	elif n < 0:
		return -Inventory.remove(s.bag, k, -n)
	return 0

func pay(cost: Dictionary) -> bool:
	for k in cost:
		if count(str(k)) < int(cost[k]):
			msg = "Bahan kurang: " + ItemDB.name_of(items, str(k))
			return false
	for k in cost:
		add(str(k), -int(cost[k]))
	return true

func has_station(station: String) -> bool:
	if station == "": return true
	for thing in s.things:
		if str(thing.get("k", "")) == station and float(thing.get("hp", 0.0)) > 0.0:
			return true
	return false

func craft_recipe(recipe_id: String) -> bool:
	var recipe: Dictionary = recipes.get(recipe_id, {})
	if recipe.is_empty(): msg = "Resep tidak ditemukan"; return false
	var station = str(recipe.get("station", ""))
	if not has_station(station):
		msg = "Bangun %s terlebih dahulu" % ("Workbench" if station == "workbench" else "Blacksmith")
		return false
	var trial_bag = s.bag.duplicate(true)
	var cost: Dictionary = recipe.get("cost", {})
	for key in cost:
		if Inventory.count(trial_bag, str(key)) < int(cost[key]):
			msg = "Bahan kurang: %s (%d/%d)" % [ItemDB.name_of(items, str(key)), Inventory.count(trial_bag, str(key)), int(cost[key])]
			return false
	for key in cost: Inventory.remove(trial_bag, str(key), int(cost[key]))
	var result = str(recipe.get("result", recipe_id))
	var qty = maxi(1, int(recipe.get("qty", 1)))
	if Inventory.add(trial_bag, items, result, qty, false) > 0:
		msg = "Tas penuh! Kosongkan slot untuk hasil crafting."; return false
	var bonus_arrows = maxi(0, int(recipe.get("bonus_arrows", 0)))
	if bonus_arrows > 0 and Inventory.add(trial_bag, items, "arrow", bonus_arrows, false) > 0:
		msg = "Tas penuh! Sediakan slot untuk panah."; return false
	s.bag = trial_bag
	msg = "%s berhasil dibuat%s" % [ItemDB.name_of(items, result), " (+%d panah)" % bonus_arrows if bonus_arrows > 0 else ""]
	return true

func craft_sword() -> bool:
	# Kompatibilitas tombol TEMPA lama; resep pedang sekarang melalui Blacksmith.
	return craft_recipe("iron_sword")

func tool_type() -> String:
	var hand = s.get("equipment", {}).get("main_hand", {})
	var id = str(hand.get("id", "")) if hand is Dictionary else ""
	return str(items.get(id, {}).get("tool_type", ""))

func use_item(id: String, slot_idx: int = -1, player = null) -> bool:
	if not items.has(id) or not ItemDB.is_usable(items, id):
		msg = "Item tidak bisa dipakai"
		return false
	if slot_idx >= 0:
		if Inventory.slot_id(s.bag[slot_idx]) != id: msg = "Item tidak ada di slot itu"; return false
	elif count(id) <= 0:
		msg = "Stok habis: " + ItemDB.name_of(items, id)
		return false
	var d = items[id]
	var heal = int(d.get("heal", 0)); var sta = int(d.get("stamina", 0)); var xp = int(d.get("xp", 0))
	var need_hp = heal > 0 and float(s.hp) < float(max_hp())
	var need_sta = sta > 0 and player != null and float(player.stamina) < max_stamina()
	if xp <= 0 and not need_hp and not need_sta:
		if heal > 0 and sta == 0: msg = "HP sudah penuh"
		elif sta > 0 and heal == 0: msg = "Stamina sudah penuh"
		else: msg = "HP dan stamina sudah penuh"
		return false
	if slot_idx >= 0: Inventory.remove_at(s.bag, slot_idx, 1)
	else: Inventory.remove(s.bag, id, 1)
	if heal > 0: s.hp = minf(float(max_hp()), float(s.hp) + float(heal))
	if sta > 0 and player != null: player.stamina = minf(max_stamina(), float(player.stamina) + float(sta))
	if xp > 0: gain(xp)
	msg = "Pakai %s (%s)" % [ItemDB.name_of(items, id), ItemDB.effect_text(items, id)]
	return true

func eat(player = null) -> bool:
	return use_item("food", -1, player)

func gain(x):
	if float(x) <= 0: return
	var awarded = maxi(1, roundi(float(x) * xp_multiplier()))
	s.xp += awarded
	while s.xp >= int(s.lvl) * 50:
		s.xp -= int(s.lvl) * 50
		s.lvl += 1
		s.attribute_points = int(s.get("attribute_points", 0)) + Attributes.POINTS_PER_LEVEL
		s.hp = max_hp()
		msg = "Naik level! +%d poin atribut" % Attributes.POINTS_PER_LEVEL

func spend_attribute(id: String, player = null) -> bool:
	if Attributes.definition(id).is_empty() or int(s.get("attribute_points", 0)) <= 0:
		msg = "Poin atribut tidak tersedia"
		return false
	var old_hp = max_hp()
	var old_stamina = max_stamina()
	s.attributes[id] = int(s.attributes.get(id, Attributes.BASE_VALUE)) + 1
	s.attribute_points -= 1
	if id == "vitality": s.hp = minf(float(max_hp()), float(s.hp) + float(max_hp() - old_hp))
	if id == "endurance" and player != null: player.stamina = minf(max_stamina(), float(player.stamina) + max_stamina() - old_stamina)
	msg = "%s meningkat menjadi %d" % [Attributes.definition(id).name, attribute_value(id)]
	return true

func farming_data() -> Dictionary:
	return farming_defs

func plant_seed(crop_id: String) -> bool:
	if not Farming.crops().has(crop_id): return false
	s.selected_seed = crop_id
	msg = "Benih aktif: %s" % Farming.crops()[crop_id].name
	return true

func fertilize_nearest(position: Vector2) -> bool:
	var best = null; var dist = 75.0
	for thing in s.things:
		if str(thing.get("k", "")) == "farm":
			var d = position.distance_to(Vector2(float(thing.x), float(thing.y)))
			if d < dist: best = thing; dist = d
	if best == null: msg = "Tidak ada petak di dekatmu"; return false
	return Farming.fertilize(best)

func population():
	return s.things.filter(func(t): return t.k == "house" and not bool(t.get("constructing", false))).size()

func _write(n):
	s.saved_at = Time.get_unix_time_from_system()
	return Save.write(n, s)

func save_game():
	var ok = _write(slot)
	if ok: active = slot
	msg = ("Tersimpan di slot %d" if ok else "Gagal menyimpan slot %d") % slot
	return ok

func autosave():
	return active > 0 and _write(active)

func load_game():
	var d = Save.read(slot, base_state(), items)
	if d.is_empty():
		msg = ("Save slot %d tidak bisa dibaca" if FileAccess.file_exists(Save.path(slot)) else "Slot %d kosong") % slot
		return false
	s = d
	ensure_inventory_capacity()
	_ensure_resource_nodes()
	active = slot
	msg = "Slot %d dimuat" % slot
	return true

func _ensure_resource_nodes() -> void:
	var present = {}
	for thing in s.get("things", []): present[str(thing.get("k", ""))] = true
	for spec in [["copper_vein",340,70],["iron_vein",-360,120],["coal_vein",110,-390],["fiber_plant",-120,350],["herb_plant",210,330]]:
		if not present.has(spec[0]): s.things.append({"k":spec[0],"x":spec[1],"y":spec[2],"hp":3,"g":-1.0,"respawn":0.0})
