extends RefCounted
const Drops = preload("res://scripts/drops.gd")
# Jatuhan monster dari data/loot.json jatuh ke tanah (scripts/drops.gd). Peluang di bawah 100% dinaikkan Keberuntungan.

static func give(kind, at: Vector2):
	var rare = []
	for row in Game.loot[kind]:
		if row.chance < 1.0 and randf() >= row.chance * (1.0 + Game.Gear.bonus("drop")): continue
		var n = randi_range(int(row.get("min", 1)), int(row.get("max", 1)))
		# Jatuhan boss boleh diambil walau gudang penuh.
		Drops.add(row.id, n, at, Game.monsters[kind].has("boss"))
		if row.chance < 1.0: rare.append(Game.items[row.id].name)
	if not rare.is_empty(): Game.msg = "Jatuh: " + ", ".join(rare)
