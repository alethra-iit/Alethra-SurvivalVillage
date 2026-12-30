extends RefCounted
# Hubungan dengan NPC. Data di data/npcs.json, keadaan di Game.s.npcs.

static func blank() -> Dictionary:
	return {"rel":0, "talk_day":0, "gift_day":0, "rewarded":false}

static func state(id: String) -> Dictionary:
	if not Game.s.npcs.has(id): Game.s.npcs[id] = blank()
	return Game.s.npcs[id]

static func points(id: String) -> int:
	return int(state(id).rel)

static func level(id: String) -> int:
	var out := 0
	var levels: Array = Game.npcs.relations.levels
	for i in levels.size():
		if points(id) >= int(levels[i].min): out = i
	return out

static func level_name(id: String) -> String:
	return str(Game.npcs.relations.levels[level(id)].name)

static func add(id: String, amount: int) -> void:
	var s := state(id)
	s.rel = clampi(int(s.rel) + amount, 0, int(Game.npcs.relations.max))
	# Hadiah sekali saat pertama mencapai "Teman".
	if level(id) >= 2 and not s.rewarded:
		s.rewarded = true
		var got := []
		var gift: Dictionary = Game.npcs.people[id].friend_gift
		for k in gift:
			Game.add(k, int(gift[k]), true)
			got.append("%s %d" % [Game.items[k].name, int(gift[k])])
		Game.msg = "%s memberimu: %s" % [Game.npcs.people[id].name, ", ".join(got)]

# Obrolan pertama tiap hari menambah hubungan.
static func talk(id: String) -> bool:
	var s := state(id)
	if int(s.talk_day) == int(Game.s.day): return false
	s.talk_day = int(Game.s.day)
	add(id, int(Game.npcs.relations.talk))
	return true

static func can_gift(id: String) -> bool:
	return int(state(id).gift_day) != int(Game.s.day)

static func giftable(id: String) -> Array:
	return Game.npcs.people[id].likes.filter(func(k): return Game.count(k) > 0)

static func gift(id: String, item: String) -> bool:
	if not can_gift(id) or not item in Game.npcs.people[id].likes or Game.count(item) <= 0: return false
	Game.add(item, -1)
	state(id).gift_day = int(Game.s.day)
	Game.msg = "%s senang menerima %s" % [Game.npcs.people[id].name, Game.items[item].name]
	add(id, int(Game.npcs.relations.gift))
	return true
