extends RefCounted
# Raid saat pemain berada di wilayah lain sampai pagi: menara dan penjaga bertahan
# sendiri. Tanpa hadiah; bila pertahanan kurang, beberapa bangunan rusak.
const Arc = preload("res://scripts/story/arc.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Raid = preload("res://scripts/defense/raid.gd")
const Towers = preload("res://scripts/defense/towers.gd")
const Guards = preload("res://scripts/defense/guards.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const HIT = 0.6  # bagian HP maksimal yang hilang per bangunan yang diserang
const SECONDS = 60.0  # waktu pertahanan untuk menghabisi seluruh penyerang

# Kerusakan per detik menara dan penjaga.
static func defense() -> float:
	var total := 0.0
	for t in Game.s.things:
		if not Game.buildings.get(t.k, {}).has("attack") or not Towers.can_fire(t): continue
		var s := Towers.stats(t)
		total += float(s.dmg) / float(s.cd)
	var order := 0
	for i in Guards.indices():
		var r: Dictionary = Game.s.residents[i]
		if order >= int(Game.guards.max_active): break
		if r.get("down", false): continue
		order += 1
		total += Guards.damage(r) / float(Game.guards.cooldown)
	return total

static func threat(level: int) -> float:
	var p := Raid.plan(level)
	var hp := 0.0
	var weight := 0.0
	for row in p.mix:
		if int(Game.s.day) < int(row.get("min_day", 1)): continue
		hp += float(Game.monsters[row.k].hp) * float(row.weight)
		weight += float(row.weight)
	return int(p.waves) * int(p.per_wave) * hp / maxf(1.0, weight) * float(p.hp) * Diplomacy.raid_mult() * Arc.raid_mult() / SECONDS

# Dipanggil sebelum hari berganti.
static func settle() -> void:
	var r: Dictionary = Game.s.raid
	if not Areas.away() or r.get("phase", "") != "warning" or int(r.get("day", 0)) != int(Game.s.day): return
	var need := threat(int(r.level))
	var have := defense()
	var text := "Pertahanan desa memukul mundur raid tanpa kamu. Tidak ada hadiah."
	if have < need:
		var targets: Array = Game.s.things.filter(func(t):
			return t.k != "farm" and Game.buildings.has(t.k) and BuildingSystem.working(t) and not Game.buildings[t.k].get("deco", false) and not t.has("edge"))
		targets.shuffle()
		targets = targets.slice(0, ceili((1.0 - have / need) * 3.0))
		var ruined := 0
		for t in targets:
			if BuildingSystem.damage(t, BuildingSystem.max_hp(t) * HIT): ruined += 1
		if not targets.is_empty():
			text = "Desa diserang saat kamu pergi: %d bangunan rusak, %d hancur." % [targets.size(), ruined]
		else:
			text = "Monster menjarah desa kosong, lalu pergi."
	Game.s.raid_day = int(Game.s.day)
	Game.s.raid = {"phase":"none", "result":text, "show":Raid.RESULT_SECONDS, "won":have >= need}
	Game.msg = text
