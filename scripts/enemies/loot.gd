extends RefCounted
# Jatuhan monster dari data/loot.json. Peluang di bawah 100% dinaikkan Keberuntungan.

static func give(kind):
	var rare = []
	for row in Game.loot[kind]:
		if row.chance < 1.0 and randf() >= row.chance * (1.0 + Game.Gear.bonus("drop")): continue
		var n = randi_range(int(row.get("min", 1)), int(row.get("max", 1)))
		Game.add(row.id, n)
		if row.chance < 1.0: rare.append(Game.items[row.id].name)
	if not rare.is_empty(): Game.msg = "Dapat " + ", ".join(rare)
