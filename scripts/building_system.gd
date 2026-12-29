extends RefCounted
const Inventory = preload("res://scripts/inventory.gd")

static func is_building(kind: String) -> bool:
	return Game.buildings.has(kind)

static func upgrade(thing: Dictionary) -> bool:
	var kind := str(thing.get("k", ""))
	if not is_building(kind) or bool(thing.get("constructing", false)):
		Game.msg = "Bangunan belum selesai atau tidak valid"
		return false
	var def: Dictionary = Game.buildings[kind]
	var level := maxi(1, int(thing.get("level", 1)))
	if level >= int(def.get("max_level", 1)):
		Game.msg = "Bangunan sudah mencapai level maksimum"
		return false
	var cost: Dictionary = def.get("upgrade_cost", {})
	if not Game.pay(cost): return false
	thing.level = level + 1
	thing.hp = float(thing.get("hp", def.hp)) + float(def.get("upgrade_hp", 0))
	Game.ensure_inventory_capacity()
	Game.msg = "%s ditingkatkan ke level %d" % [kind.capitalize(), thing.level]
	return true

static func demolish(thing: Dictionary) -> bool:
	var kind := str(thing.get("k", ""))
	if not is_building(kind): return false
	var def: Dictionary = Game.buildings[kind]
	var refund_pool: Dictionary = {}
	var cost: Dictionary = def.get("cost", {})
	for id in cost: refund_pool[id] = int(refund_pool.get(id, 0)) + int(floor(float(cost[id]) * 0.5))
	var upgrade_cost: Dictionary = def.get("upgrade_cost", {})
	for level_step in range(maxi(0, int(thing.get("level", 1)) - 1)):
		for id in upgrade_cost:
			refund_pool[id] = int(refund_pool.get(id, 0)) + int(floor(float(upgrade_cost[id]) * 0.5))
	for id in refund_pool:
		if int(refund_pool[id]) > 0: Game.add(str(id), int(refund_pool[id]))
	Game.s.things.erase(thing)
	Game.msg = "%s dibongkar; refund 50%% bahan awal" % kind.capitalize()
	return true

static func complete(thing: Dictionary) -> void:
	thing.constructing = false
	thing.build_left = 0.0
	thing.hp = float(Game.buildings.get(str(thing.k), {}).get("hp", 100))
	Game.msg = "%s selesai dibangun" % str(thing.k).capitalize()
