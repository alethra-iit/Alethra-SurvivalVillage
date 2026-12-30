extends RefCounted
# Aturan misi. Data di data/quests.json, keadaan di Game.s.quests:
# id -> {"st":"active"/"done", "p":[hitungan kejadian], "day":hari selesai, "times":n}
# Target "keadaan" (build, recruit, guard, have, give) dihitung langsung dari permainan;
# target "kejadian" (talk, kill, crop, sell, raid) dihitung sejak misi diterima.
const Relations = preload("res://scripts/npc/relations.gd")
const Village = preload("res://scripts/village_system.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Arc = preload("res://scripts/story/arc.gd")
const EVENTS = ["talk", "kill", "crop", "sell", "raid", "trade"]

static func entry(id: String) -> Dictionary:
	return Game.s.quests.get(id, {})

static func is_active(id: String) -> bool:
	return entry(id).get("st", "") == "active"

static func finished(id: String) -> bool:
	return int(entry(id).get("times", 0)) > 0

static func is_available(id: String) -> bool:
	var q: Dictionary = Game.quests[id]
	var e := entry(id)
	if not e.is_empty():
		if e.st == "active" or not q.repeat or int(Game.s.day) <= int(e.day): return false
	if not q.requires.all(func(r): return finished(r)): return false
	# Misi antardesa: reputasi, permusuhan, dan pilihan pihak.
	var need: Dictionary = q.get("need_rep", {})
	for town in need:
		if Diplomacy.rep(town) < int(need[town]): return false
	if q.has("region") and Diplomacy.hostile(q.region): return false
	for other in q.get("excludes", []):
		if is_active(other) or finished(other): return false
	return Relations.level(q.giver) >= int(q.rel)

static func accept(id: String) -> bool:
	if not is_available(id): return false
	var counts := []
	counts.resize(Game.quests[id].objectives.size())
	counts.fill(0)
	Game.s.quests[id] = {"st":"active", "p":counts, "day":0, "times":int(entry(id).get("times", 0))}
	var tracked := str(Game.s.tracked)
	if not is_active(tracked) or Game.quests[id].type == "main": Game.s.tracked = id
	Game.msg = "Misi diterima: " + Game.quests[id].name
	return true

static func value(id: String, i: int) -> int:
	var o: Dictionary = Game.quests[id].objectives[i]
	var n := 0
	match str(o.type):
		"give", "have":
			n = Game.count(o.target)
		"build":
			for t in Game.s.things:
				if not Game.buildings.has(t.k) or not BuildingSystem.working(t): continue
				if t.k == o.target or (o.target == "segment" and BuildingSystem.is_segment(t.k)): n += 1
		"slain":
			# Dibaca dari keadaan, jadi kemenangan sebelum misi diterima tetap dihitung.
			if o.target == "rift_lord": n = 1 if Arc.slain() else 0
			else: n = int(Game.s.boss.kills)
		"vlevel":
			n = int(Game.s.village_level)
		"recruit":
			n = Game.s.residents.size()
		"guard":
			n = Game.s.residents.filter(func(r): return r.get("profession", "") == "guard").size()
		_:
			var e := entry(id)
			if not e.is_empty() and i < e.p.size(): n = int(e.p[i])
	return mini(n, int(o.n))

static func is_ready(id: String) -> bool:
	if not is_active(id): return false
	for i in Game.quests[id].objectives.size():
		if value(id, i) < int(Game.quests[id].objectives[i].n): return false
	return true

static func event(type: String, target := "", amount := 1) -> void:
	for id in Game.s.quests:
		if not is_active(id) or not Game.quests.has(id): continue
		var was := is_ready(id)
		var list: Array = Game.quests[id].objectives
		for i in list.size():
			var o: Dictionary = list[i]
			if o.type != type or not str(o.target) in ["", "any", target]: continue
			Game.s.quests[id].p[i] = mini(int(o.n), int(Game.s.quests[id].p[i]) + amount)
		if not was and is_ready(id):
			Game.msg = "Misi siap dilaporkan: " + Game.quests[id].name

# Misi dengan pilihan (data/story.json) hanya bisa diserahkan bersama "choice".
static func turn_in(id: String, choice := "") -> bool:
	if not is_ready(id): return false
	var q: Dictionary = Game.quests[id]
	var option := Arc.option(id, choice)
	if not Arc.choices_of(id).is_empty() and (option.is_empty() or Arc.choice_problem(option) != ""): return false
	for o in q.objectives:
		if o.type == "give": Game.add(o.target, -int(o.n))
	var e: Dictionary = Game.s.quests[id]
	e.st = "done"
	e.day = int(Game.s.day)
	e.times = int(e.times) + 1
	var r: Dictionary = q.reward
	Game.s.coins = int(Game.s.coins) + int(r.coins)
	Game.msg = "Misi selesai: %s (+%d koin)" % [q.name, int(r.coins)]
	# Hadiah misi tidak boleh hilang walau gudang penuh.
	for k in r.items: Game.add(k, int(r.items[k]), true)
	Relations.add(q.turn_in, int(r.rel))
	var reps: Dictionary = r.get("rep", {})
	for town in reps: Diplomacy.change_rep(town, int(reps[town]))
	if not option.is_empty():
		Arc.choose(id, choice)
		var swing: Dictionary = option.get("rep", {})
		for town in swing: Diplomacy.change_rep(town, int(swing[town]))
		if option.get("peace", false): Game.s.diplo.peace = true
	if q.get("sets_flag", "") == "peace": Game.s.diplo.peace = true
	if int(r.village_xp) > 0: Village.add_xp(int(r.village_xp))
	Game.gain(int(r.xp))
	if Game.s.tracked == id: Game.s.tracked = ""
	return true

static func objective_text(id: String, i: int) -> String:
	var o: Dictionary = Game.quests[id].objectives[i]
	var v := value(id, i) if is_active(id) else 0
	return "%s %s %d/%d" % ["[x]" if v >= int(o.n) else "[ ]", o.text, v, int(o.n)]

static func reward_text(id: String) -> String:
	var r: Dictionary = Game.quests[id].reward
	var out := ["%d koin" % int(r.coins), "%d XP" % int(r.xp)]
	for k in r.items: out.append("%s %d" % [Game.items[k].name, int(r.items[k])])
	var reps: Dictionary = r.get("rep", {})
	for town in reps: out.append("reputasi %s %+d" % [Diplomacy.data(town).name, int(reps[town])])
	return ", ".join(out)

# Tanda di atas kepala NPC.
static func marker(npc: String) -> String:
	for id in Game.quests:
		if Game.quests[id].turn_in == npc and is_ready(id): return "?"
	for id in Game.quests:
		if Game.quests[id].giver == npc and is_available(id): return "!"
	return ""

# Misi yang ditampilkan di HUD: pilihan pemain, lalu misi utama aktif, lalu aktif lain.
static func tracked() -> String:
	if is_active(str(Game.s.tracked)): return str(Game.s.tracked)
	for type in ["main", "side"]:
		for id in Game.quests:
			if Game.quests[id].type == type and is_active(id): return id
	return ""

static func next_main() -> String:
	for id in Game.quests:
		if Game.quests[id].type == "main" and is_available(id): return id
	return ""
