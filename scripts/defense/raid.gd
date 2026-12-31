extends RefCounted
# Raid malam: peringatan, gelombang, akhir raid, dan hadiah. Angka di data/raids.json.
# Keadaan ada di Game.s.raid (ikut disimpan). phase: "none", "warning", "active".
# Angka dari save JSON bertipe float, jadi selalu dibaca lewat int()/float().
const Enemies = preload("res://scripts/enemies.gd")
const Village = preload("res://scripts/village_system.gd")
const Quests = preload("res://scripts/quest/quests.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const Arc = preload("res://scripts/story/arc.gd")
const DIRECTIONS = ["Timur", "Tenggara", "Selatan", "Barat Daya", "Barat", "Barat Laut", "Utara", "Timur Laut"]
const RESULT_SECONDS = 9.0

static func phase() -> String:
	return str(Game.s.raid.get("phase", "none"))

static func active() -> bool:
	return phase() == "active"

# Kekuatan raid hanya ditentukan village level.
static func plan(level: int) -> Dictionary:
	var table: Array = Game.raids.levels
	level = maxi(1, level)
	var row: Dictionary = table[mini(level, table.size()) - 1].duplicate(true)
	var extra := level - table.size()
	if extra > 0:
		var b: Dictionary = Game.raids.beyond
		row.hp = minf(float(b.max_hp), float(row.hp) + float(b.hp) * extra)
		row.atk = minf(float(b.max_atk), float(row.atk) + float(b.atk) * extra)
		row.per_wave = mini(int(b.max_per_wave), int(row.per_wave) + extra / int(b.per_wave_every))
		row.waves = mini(int(b.max_waves), int(row.waves) + extra / int(b.waves_every))
	row.level = level
	row.waves = int(row.waves)
	row.per_wave = int(row.per_wave)
	return row

static func direction_name(angle: float) -> String:
	return DIRECTIONS[posmod(roundi(angle / (PI / 4.0)), 8)]

static func seconds_to_night() -> float:
	return maxf(0.0, (Game.NIGHT - float(Game.s.t)) * 180.0)

static func seconds_left() -> float:
	return maxf(0.0, float(Game.raids.time_limit) - float(Game.s.raid.get("elapsed", 0.0)))

static func warn() -> void:
	var p := plan(int(Game.s.village_level))
	Game.s.raid = {"phase":"warning", "day":int(Game.s.day), "level":p.level, "dir":randf() * TAU}
	Game.msg = "Pengintai: monster berkumpul di %s!" % direction_name(Game.s.raid.dir)

static func start(enemies) -> void:
	if phase() != "warning" or int(Game.s.raid.get("day", 0)) != int(Game.s.day):
		warn()
	var p := plan(int(Game.s.raid.level))
	# Sisa penyerang lama (mis. dari save lama) tidak ikut dihitung.
	enemies.despawn_raiders()
	Game.s.raid_day = int(Game.s.day)
	Game.s.raid.merge({"phase":"active", "wave":0, "waves":p.waves, "per_wave":p.per_wave,
		"total":p.waves * p.per_wave, "killed":0, "destroyed":0, "elapsed":0.0, "next_in":0.0}, true)
	spawn_wave(enemies)

static func spawn_wave(enemies) -> void:
	var r: Dictionary = Game.s.raid
	var p := plan(int(r.level))
	r.wave = int(r.wave) + 1
	r.next_in = float(Game.raids.wave_gap)
	var spread := float(Game.raids.spread)
	for i in int(r.per_wave):
		var angle := float(r.dir) + randf_range(-spread, spread)
		# Monster selalu muncul di luar area bangun, juga saat desa sudah melebar.
		var dir := Vector2.from_angle(angle)
		var far := maxf(float(Game.raids.spawn_radius), (Village.build_half() + 100.0) / maxf(absf(dir.x), absf(dir.y)))
		var at := dir * (far + randf_range(-30, 30))
		var e = enemies.spawn(Enemies.pick(p.mix, int(Game.s.day), randf()), at, true)
		# Sekutu mengurangi kekuatan penyerang.
		e.scale_power(float(p.hp) * Diplomacy.raid_mult() * Arc.raid_mult(), float(p.atk))
	Game.msg = "Monster menyerang desa! Gelombang %d/%d" % [r.wave, r.waves]

static func tick(delta: float, enemies) -> void:
	var r: Dictionary = Game.s.raid
	if r.has("show") and not Areas.away():
		r.show = float(r.show) - delta
		if r.show <= 0:
			r.erase("show")
			r.erase("result")
	var day := int(Game.s.day)
	match phase():
		"none", "warning":
			if int(Game.s.raid_day) == day: return
			# Selama pemain pergi, raid hanya diperingatkan; mulai saat ia pulang.
			if Areas.away():
				if float(Game.s.t) >= float(Game.raids.warn_at) and (phase() != "warning" or int(r.get("day", 0)) != day):
					warn()
					Game.msg = "Desa akan diserang! Pulang sebelum pagi."
				return
			if Game.night(): start(enemies)
			elif float(Game.s.t) >= float(Game.raids.warn_at):
				if phase() != "warning" or int(r.get("day", 0)) != day: warn()
			elif phase() == "warning":
				Game.s.raid = {"phase":"none"}
		"active":
			r.elapsed = float(r.elapsed) + delta
			var alive: int = enemies.raiders().size()
			if int(r.wave) < int(r.waves):
				r.next_in = float(r.next_in) - delta
				# Gelombang berikut dipercepat bila yang sekarang sudah habis.
				if alive == 0: r.next_in = minf(float(r.next_in), float(Game.raids.clear_gap))
				if r.next_in <= 0: spawn_wave(enemies)
			elif alive == 0:
				finish(enemies, "menang" if int(r.killed) >= int(r.total) else "batal")
				return
			if float(r.elapsed) >= float(Game.raids.time_limit):
				finish(enemies, "mundur")

# outcome: "menang" (semua dikalahkan), "mundur" (waktu habis), "kalah" (pemain pingsan),
# "batal" (panel debug).
static func finish(enemies, outcome: String) -> void:
	if not active():
		if phase() == "warning": Game.s.raid = {"phase":"none"}
		return
	var r: Dictionary = Game.s.raid
	enemies.despawn_raiders()
	var text := ""
	match outcome:
		"menang": text = _reward(int(r.level), int(r.destroyed))
		"kalah": text = "Kamu pingsan. Sebagian kayu hilang, penyerang pergi.\nTidak ada hadiah raid."
		"mundur": text = "Sisa monster mundur. Dikalahkan %d/%d, tidak ada hadiah raid." % [int(r.killed), int(r.total)]
		_: text = "Raid dibatalkan."
	if int(r.destroyed) > 0:
		text += "\n%d bangunan hancur: dekati puing dan tekan AKSI." % int(r.destroyed)
	Game.s.raid = {"phase":"none", "result":text, "show":RESULT_SECONDS, "won":outcome == "menang"}
	Game.msg = text.get_slice("\n", 0)
	if outcome == "menang": Quests.event("raid")

static func amount(row: Dictionary, level: int, flawless: bool) -> int:
	var n := int(row.base) + int(row.per_level) * (level - int(row.get("min_level", 1)))
	if flawless: n = ceili(n * (1.0 + float(Game.raids.rewards.flawless_bonus)))
	return n

static func _reward(level: int, destroyed: int) -> String:
	var cfg: Dictionary = Game.raids.rewards
	var flawless := destroyed == 0
	var got := []
	var lost := false
	for row in cfg.items:
		if level < int(row.min_level): continue
		var n := amount(row, level, flawless)
		var added: int = Game.add(row.id, n)
		if added < n: lost = true
		if added > 0: got.append("%s %d" % [Game.items[row.id].name, added])
	var village_xp := int(cfg.village_xp.base) + int(cfg.village_xp.per_level) * level
	var xp := int(cfg.xp.base) + int(cfg.xp.per_level) * level
	Village.add_xp(village_xp)
	Game.gain(xp)
	var text := "RAID DITAHAN!%s\n%s\nXP %d, XP desa %d" % [
		" Bonus tanpa kerusakan." if flawless else "", ", ".join(got), xp, village_xp]
	if lost: text += "\nGudang penuh: sebagian hadiah tidak tertampung."
	return text
