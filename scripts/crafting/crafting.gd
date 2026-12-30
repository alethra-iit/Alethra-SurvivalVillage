extends RefCounted
# Resep yang butuh stasiun (entri data/recipes.json yang punya "station").
const Gear = preload("res://scripts/character/gear.gd")

static func ids(station) -> Array:
	var own: Array = Game.recipes.keys().filter(func(id): return Game.recipes[id].get("station", "") == station)
	# Pedang (tempat tempanya diatur forge_at/upgrade_at) di akhir daftar.
	return own + Game.recipes.keys().filter(func(id): return is_gear(id) and station in Gear.stations(id))

static func is_gear(id) -> bool: return Game.gear.has(id)

# Biaya setelah skill Hemat Bahan.
static func cost(id) -> Dictionary:
	return Gear.cost(id) if is_gear(id) else Gear.Skills.discounted(Game.recipes[id].cost)

# Alat dan perlengkapan hanya perlu satu.
static func owned_once(id) -> bool:
	if is_gear(id): return not Gear.can_forge(id)
	var out = Game.items[Game.recipes[id].out]
	return out.cat == "alat" and Game.count(Game.recipes[id].out) > 0

# Alasan tidak bisa dibuat, atau "" bila bisa.
static func problem(id, near: bool, at := "") -> String:
	if owned_once(id): return "Sudah punya"
	if not near: return "Dekati " + Game.buildings[Game.recipes[id].get("station", at)].name
	var need = cost(id)
	for k in need:
		if Game.count(k) < need[k]: return "Bahan kurang"
	return ""

static func craft(id, near: bool, at := "") -> bool:
	var why = problem(id, near, at)
	if why != "":
		Game.msg = why
		return false
	if is_gear(id): return Gear.forge(id)
	var r = Game.recipes[id]
	var need = cost(id)
	var spent = 0
	for material in need: spent += int(need[material])
	if Game.inventory_used() - spent + int(r.n) > Game.storage_capacity():
		Game.msg = "Gudang penuh; kosongkan ruang sebelum memasak/membuat item"
		return false
	if not Game.pay(need): return false
	Game.add(r.out, int(r.n))
	Game.msg = "Dibuat: %s x%d" % [Game.items[r.out].name, r.n]
	return true
