extends RefCounted
# Jual beli dengan koin. Harga di data/shop.json.
const Relations = preload("res://scripts/npc/relations.gd")
const Quests = preload("res://scripts/quest/quests.gd")

static func is_open() -> bool:
	return not Game.night() and Game.s.raid.get("phase", "") != "active"

static func discount() -> float:
	return float(Game.shop.discount[Relations.level(Game.shop.keeper)])

static func buy_price(id: String) -> int:
	return maxi(1, ceili(float(Game.shop.buy[id]) * (1.0 - discount()) - 0.001))

static func sell_price(id: String) -> int:
	return int(Game.shop.sell[id])

static func buy(id: String, n := 1) -> bool:
	if not is_open() or not Game.shop.buy.has(id) or n <= 0: return false
	var total := buy_price(id) * n
	if int(Game.s.coins) < total:
		Game.msg = "Koin kurang (%d)" % total
		return false
	if Game.inventory_used() + n > Game.storage_capacity():
		Game.msg = "Gudang penuh; kosongkan ruang dulu"
		return false
	Game.s.coins = int(Game.s.coins) - total
	Game.add(id, n)
	Game.msg = "Beli %s x%d (-%d koin)" % [Game.items[id].name, n, total]
	return true

static func sell(id: String, n := 1) -> bool:
	if not is_open() or not Game.shop.sell.has(id): return false
	n = mini(n, Game.count(id))
	if n <= 0: return false
	var total := sell_price(id) * n
	Game.add(id, -n)
	Game.s.coins = int(Game.s.coins) + total
	Game.msg = "Jual %s x%d (+%d koin)" % [Game.items[id].name, n, total]
	Quests.event("sell", "", total)
	return true
