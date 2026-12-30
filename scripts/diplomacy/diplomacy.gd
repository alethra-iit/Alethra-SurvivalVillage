extends RefCounted
# Reputasi, pakta dagang, aliansi, dan kiriman sekutu. Data: data/settlements.json,
# keadaan di Game.s.diplo.

static func blank() -> Dictionary:
	return {"rep":{}, "pact":{}, "ally":{}, "peace":false, "gift_day":{}, "market":{}}

static func cfg() -> Dictionary:
	return Game.settlements.settings

static func ids() -> Array:
	return Game.settlements.list.keys()

static func data(id: String) -> Dictionary:
	return Game.settlements.list[id]

static func rep(id: String) -> int:
	return int(Game.s.diplo.rep.get(id, 0))

static func change_rep(id: String, amount: int) -> void:
	if Game.settlements.list.has(id):
		Game.s.diplo.rep[id] = clampi(rep(id) + amount, -100, 100)

static func level(id: String) -> int:
	var out := 0
	var levels: Array = cfg().levels
	for i in levels.size():
		if rep(id) >= int(levels[i].min): out = i
	return out

static func level_name(id: String) -> String:
	return str(cfg().levels[level(id)].name)

static func hostile(id: String) -> bool:
	return level(id) == 0

# Potongan beli / tambahan jual dari reputasi dan pakta.
static func price_bonus(id: String) -> float:
	return float(cfg().levels[level(id)].price) + (float(cfg().pact_price) if pact_active(id) else 0.0)

static func has_pact(id: String) -> bool:
	return Game.s.diplo.pact.get(id, false)

# Perjanjian ditangguhkan selama reputasi di bawah syaratnya.
static func pact_active(id: String) -> bool:
	return has_pact(id) and rep(id) >= int(cfg().pact_rep)

static func has_ally(id: String) -> bool:
	return Game.s.diplo.ally.get(id, false)

static func ally_active(id: String) -> bool:
	return has_ally(id) and rep(id) >= int(cfg().ally_rep)

static func status(id: String) -> String:
	if has_ally(id): return "Aliansi" if ally_active(id) else "Aliansi (ditangguhkan)"
	if has_pact(id): return "Pakta Dagang" if pact_active(id) else "Pakta Dagang (ditangguhkan)"
	return "Belum ada perjanjian"

# --- tindakan. *_problem mengembalikan "" bila boleh dilakukan ---

static func gift_problem(id: String) -> String:
	if int(Game.s.diplo.gift_day.get(id, 0)) == int(Game.s.day): return "Upeti hari ini sudah dikirim"
	if int(Game.s.coins) < int(cfg().gift_cost): return "Butuh %d koin" % int(cfg().gift_cost)
	return ""

static func gift(id: String) -> bool:
	if gift_problem(id) != "": return false
	Game.s.coins = int(Game.s.coins) - int(cfg().gift_cost)
	Game.s.diplo.gift_day[id] = int(Game.s.day)
	change_rep(id, int(cfg().gift_rep))
	Game.msg = "Upeti diterima %s (reputasi +%d)" % [data(id).name, int(cfg().gift_rep)]
	return true

static func pact_problem(id: String) -> String:
	if has_pact(id): return "Pakta sudah ada"
	if rep(id) < int(cfg().pact_rep): return "Butuh reputasi %d" % int(cfg().pact_rep)
	if int(Game.s.coins) < int(cfg().pact_cost): return "Butuh %d koin" % int(cfg().pact_cost)
	return ""

static func make_pact(id: String) -> bool:
	if pact_problem(id) != "": return false
	Game.s.coins = int(Game.s.coins) - int(cfg().pact_cost)
	Game.s.diplo.pact[id] = true
	Game.msg = "Pakta Dagang dengan %s disepakati" % data(id).name
	return true

static func ally_problem(id: String) -> String:
	if has_ally(id): return "Aliansi sudah ada"
	if not has_pact(id): return "Butuh Pakta Dagang dulu"
	if rep(id) < int(cfg().ally_rep): return "Butuh reputasi %d" % int(cfg().ally_rep)
	if int(Game.s.village_level) < int(data(id).village_level): return "Butuh Village Level %d" % int(data(id).village_level)
	if int(Game.s.coins) < int(cfg().ally_cost): return "Butuh %d koin" % int(cfg().ally_cost)
	return ""

# Nama saingan yang akan tersinggung oleh aliansi ini, atau "".
static func offended(id: String) -> String:
	return "" if Game.s.diplo.peace else str(data(id).rival)

static func make_ally(id: String) -> bool:
	if ally_problem(id) != "": return false
	Game.s.coins = int(Game.s.coins) - int(cfg().ally_cost)
	Game.s.diplo.ally[id] = true
	Game.msg = "Aliansi dengan %s terjalin" % data(id).name
	var rival := offended(id)
	if rival != "":
		change_rep(rival, -int(cfg().rival_penalty))
		Game.msg += " · %s tersinggung (-%d)" % [data(rival).name, int(cfg().rival_penalty)]
	return true

static func cancel(id: String) -> bool:
	if not has_pact(id) and not has_ally(id): return false
	Game.s.diplo.pact.erase(id)
	Game.s.diplo.ally.erase(id)
	change_rep(id, -int(cfg().break_penalty))
	Game.msg = "Perjanjian dengan %s dibatalkan (reputasi -%d)" % [data(id).name, int(cfg().break_penalty)]
	return true

# Sekutu aktif melemahkan penyerang (mengirim pengintai dan pasukan).
static func raid_mult() -> float:
	return 1.0 - float(cfg().ally_raid) * ids().filter(ally_active).size()

# Kiriman harian sekutu. Mengikuti kapasitas gudang.
static func daily() -> void:
	var got := []
	for id in ids():
		if not ally_active(id): continue
		var supply: Dictionary = data(id).supply
		for item in supply:
			var n: int = Game.add(item, int(supply[item]))
			if n > 0: got.append("%s %d" % [Game.items[item].name, n])
	if not got.is_empty():
		# Peringatan kekurangan makanan tidak boleh tertimpa.
		var keep: String = Game.msg + " · " if Game.msg.begins_with("Makanan kurang") else ""
		Game.msg = keep + "Kiriman sekutu: " + ", ".join(got)
