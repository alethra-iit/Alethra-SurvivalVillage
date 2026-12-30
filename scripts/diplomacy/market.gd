extends RefCounted
# Jual beli di desa lain dan kota. Harga bergoyang tiap hari; stok dan permintaan
# terbatas per hari. Data: data/settlements.json.
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const Shop = preload("res://scripts/shop/shop.gd")
const Quests = preload("res://scripts/quest/quests.gd")

static func is_open(id: String) -> bool:
	return Shop.is_open() and not Diplomacy.hostile(id)

# Catatan hari ini; otomatis kosong saat hari berganti.
static func record(id: String) -> Dictionary:
	var r = Game.s.diplo.market.get(id)
	if r == null or int(r.day) != int(Game.s.day):
		r = {"day":int(Game.s.day), "bought":{}, "sold":{}, "coins":0, "rep":0}
		Game.s.diplo.market[id] = r
	return r

# Pengali harga harian, sama untuk hari yang sama (tidak bisa diacak ulang dengan muat save).
static func factor(id: String, item: String) -> float:
	var roll := posmod(hash("%d/%s/%s" % [int(Game.s.day), id, item]), 201) - 100
	return 1.0 + float(Game.settlements.settings.fluctuation) * roll / 100.0

static func buy_price(id: String, item: String) -> int:
	var base := float(Diplomacy.data(id).sells[item][0])
	return maxi(1, ceili(base * factor(id, item) * (1.0 - Diplomacy.price_bonus(id)) - 0.001))

static func sell_price(id: String, item: String) -> int:
	var base := float(Diplomacy.data(id).buys[item][0])
	return maxi(1, floori(base * factor(id, item) * (1.0 + Diplomacy.price_bonus(id)) + 0.001))

static func _limit(id: String, base: int) -> int:
	return floori(base * (float(Game.settlements.settings.pact_stock) if Diplomacy.pact_active(id) else 1.0))

static func stock_left(id: String, item: String) -> int:
	return maxi(0, _limit(id, int(Diplomacy.data(id).sells[item][1])) - int(record(id).bought.get(item, 0)))

static func demand_left(id: String, item: String) -> int:
	return maxi(0, _limit(id, int(Diplomacy.data(id).buys[item][1])) - int(record(id).sold.get(item, 0)))

static func buy(id: String, item: String, n := 1) -> bool:
	if not is_open(id) or not Diplomacy.data(id).sells.has(item) or n <= 0: return false
	if stock_left(id, item) < n:
		Game.msg = "Stok hari ini tidak cukup"
		return false
	var total := buy_price(id, item) * n
	if int(Game.s.coins) < total:
		Game.msg = "Koin kurang (%d)" % total
		return false
	if Game.inventory_used() + n > Game.storage_capacity():
		Game.msg = "Gudang penuh; kosongkan ruang dulu"
		return false
	Game.s.coins = int(Game.s.coins) - total
	Game.add(item, n)
	var r := record(id)
	r.bought[item] = int(r.bought.get(item, 0)) + n
	Game.msg = "Beli %s x%d (-%d koin)" % [Game.items[item].name, n, total]
	_trade_rep(id, total)
	return true

static func sell(id: String, item: String, n := 1) -> bool:
	if not is_open(id) or not Diplomacy.data(id).buys.has(item): return false
	n = mini(n, mini(Game.count(item), demand_left(id, item)))
	if n <= 0: return false
	var total := sell_price(id, item) * n
	Game.add(item, -n)
	Game.s.coins = int(Game.s.coins) + total
	var r := record(id)
	r.sold[item] = int(r.sold.get(item, 0)) + n
	Game.msg = "Jual %s x%d (+%d koin)" % [Game.items[item].name, n, total]
	_trade_rep(id, total)
	Quests.event("sell", "", total)
	Quests.event("trade", id, total)
	return true

# Berdagang menaikkan reputasi sedikit, dibatasi per hari.
static func _trade_rep(id: String, coins: int) -> void:
	var cfg: Dictionary = Game.settlements.settings
	var r := record(id)
	r.coins = int(r.coins) + coins
	var earned := mini(int(r.coins) / int(cfg.trade_coins_per_rep), int(cfg.trade_rep_per_day))
	if earned > int(r.rep):
		Diplomacy.change_rep(id, earned - int(r.rep))
		r.rep = earned
