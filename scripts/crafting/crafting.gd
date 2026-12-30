extends RefCounted
# Resep yang butuh stasiun (entri data/recipes.json yang punya "station").
const Gear = preload("res://scripts/character/gear.gd")

static func ids(station) -> Array:
	return Game.recipes.keys().filter(func(id): return Game.recipes[id].get("station", "") == station)

static func is_gear(id) -> bool: return Game.gear.has(id)

# Alat dan perlengkapan hanya perlu satu.
static func owned_once(id) -> bool:
	if is_gear(id): return not Gear.can_forge(id)
	var out = Game.items[Game.recipes[id].out]
	return out.cat == "alat" and Game.count(Game.recipes[id].out) > 0

# Alasan tidak bisa dibuat, atau "" bila bisa.
static func problem(id, near: bool) -> String:
	if owned_once(id): return "Sudah punya"
	if not near: return "Dekati " + Game.buildings[Game.recipes[id].station].name
	var cost = Game.recipes[id].cost
	for k in cost:
		if Game.count(k) < cost[k]: return "Bahan kurang"
	return ""

static func craft(id, near: bool) -> bool:
	var why = problem(id, near)
	if why != "":
		Game.msg = why
		return false
	if is_gear(id): return Gear.forge(id)
	var r = Game.recipes[id]
	var spent = 0
	for material in r.cost: spent += int(r.cost[material])
	if Game.inventory_used() - spent + int(r.n) > Game.storage_capacity():
		Game.msg = "Gudang penuh; kosongkan ruang sebelum memasak/membuat item"
		return false
	if not Game.pay(r.cost): return false
	Game.add(r.out, int(r.n))
	Game.msg = "Dibuat: %s x%d" % [Game.items[r.out].name, r.n]
	return true
