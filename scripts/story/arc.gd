extends RefCounted
# Alur cerita: bab, pilihan, efeknya, boss terakhir, dan epilog (Tahap 16).
# Data: data/story.json. Keadaan: Game.s.arc = {"choices":{kunci:id}, "slain":bool}.
# Sengaja tanpa preload: dipakai gear, raid, dan sistem lain.

static func blank() -> Dictionary:
	return {"choices":{}, "slain":false}

static func state() -> Dictionary:
	return Game.s.get("arc", {})

static func slain() -> bool:
	return state().get("slain", false)

static func quest_done(id: String) -> bool:
	return int(Game.s.get("quests", {}).get(id, {}).get("times", 0)) > 0

static func quest_active(id: String) -> bool:
	return Game.s.get("quests", {}).get(id, {}).get("st", "") == "active"

# --- pilihan ---

static func choices_of(quest: String) -> Array:
	return Game.story.choices.get(quest, {}).get("options", [])

static func option(quest: String, id: String) -> Dictionary:
	for o in choices_of(quest):
		if o.id == id: return o
	return {}

static func chosen(key: String) -> String:
	return str(state().get("choices", {}).get(key, ""))

static func taken() -> Array:
	var out := []
	for quest in Game.story.choices:
		var o := option(quest, chosen(Game.story.choices[quest].key))
		if not o.is_empty(): out.append(o)
	return out

# "" bila biaya pilihan cukup, selain itu apa yang kurang.
static func choice_problem(o: Dictionary) -> String:
	if int(Game.s.coins) < int(o.get("coins", 0)): return "Butuh %d koin" % int(o.coins)
	var need: Dictionary = o.get("items", {})
	for k in need:
		if Game.count(k) < int(need[k]): return "Butuh %s %d" % [Game.items[k].name, int(need[k])]
	return ""

# Membayar biaya dan mencatat pilihan. Reputasi dan perdamaian diurus quests.gd.
static func choose(quest: String, id: String) -> void:
	var o := option(quest, id)
	Game.s.coins = int(Game.s.coins) - int(o.get("coins", 0))
	var need: Dictionary = o.get("items", {})
	for k in need: Game.add(k, -int(need[k]))
	Game.s.arc.choices[Game.story.choices[quest].key] = id
	Game.s.hp = minf(float(Game.s.hp), float(Game.max_hp()))

# --- efek ---

static func total(key: String) -> float:
	var sum := 0.0
	for o in taken(): sum += float(o.effects.get(key, 0))
	return sum

# Dipakai gear.gd: atk, def, max_hp.
static func bonus(key: String) -> float:
	return total(key) if key in ["atk", "def", "max_hp"] else 0.0

static func raid_mult() -> float:
	return 1.0 + total("raid")

static func boss_hp_mult() -> float:
	return maxf(0.5, 1.0 + total("boss_hp"))

static func boss_atk_mult() -> float:
	return 1.0 + total("boss_atk")

static func boss_minions(base: int) -> int:
	return maxi(1, base + int(total("boss_minions")))

# Kiriman harian dari pilihan. Mengikuti kapasitas gudang.
static func daily() -> void:
	var got := []
	for o in taken():
		var supply: Dictionary = o.effects.get("daily", {})
		for item in supply:
			var n: int = Game.add(item, int(supply[item]))
			if n > 0: got.append("%s %d" % [Game.items[item].name, n])
	if not got.is_empty():
		var keep: String = Game.msg + " · " if Game.msg != "" else ""
		Game.msg = keep + "Kiriman cerita: " + ", ".join(got)

# --- boss terakhir dan pintu Retakan ---

static func boss_waiting() -> bool:
	return quest_active("m12") and not slain()

static func rift_open() -> bool:
	if quest_active("m12"): return true
	return quest_done("m12") and chosen("ending") != "tutup"

static func exit_open(e: Dictionary) -> bool:
	return e.get("story", "") != "rift" or rift_open()

# --- bab dan keseimbangan ---

# Bab yang sedang berjalan; {} bila cerita tamat.
static func chapter() -> Dictionary:
	for c in Game.story.chapters:
		if not c.quests.all(quest_done): return c
	return {}

static func chapter_of(quest: String) -> Dictionary:
	for c in Game.story.chapters:
		if quest in c.quests: return c
	return {}

# Bonus XP monster bila level tertinggal dari saran bab.
static func xp_mult() -> float:
	var c := chapter()
	if c.is_empty() or int(Game.s.lvl) >= int(c.level): return 1.0
	return 1.0 + float(c.catch_up)

static func epilogue() -> String:
	if not quest_done("m12"): return ""
	var lines := []
	for o in taken(): lines.append(str(o.epilogue))
	lines.append("Tamat pada hari ke-%d, Level %d, Village Level %d, %d penduduk." % [
		int(Game.s.day), int(Game.s.lvl), int(Game.s.village_level), Game.s.residents.size()])
	lines.append("Kamu masih bisa terus bermain.")
	return "\n\n".join(lines)
