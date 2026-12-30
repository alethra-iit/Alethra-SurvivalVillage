extends RefCounted
const Quests = preload("res://scripts/quest/quests.gd")
# Aturan ladang dan ternak. Detail tanaman/ternak berasal dari data/.
const Skills = preload("res://scripts/skills/skills.gd")
const Weather = preload("res://scripts/time/weather.gd")

static func water_time() -> float:
	return 90.0 * (1.0 + Skills.bonus("water_time"))

static func till(plot: Dictionary) -> bool:
	if Game.count("hoe") <= 0:
		Game.msg = "Butuh Cangkul (buat di Workbench)"
		return false
	if plot.get("crop", "") != "":
		Game.msg = "Petak masih ditanami"
		return false
	plot["soil"] = true
	plot["water"] = 0.0
	plot["fertilized"] = false
	Game.msg = "Tanah selesai dicangkul"
	return true

static func plant(plot: Dictionary, crop_id: String) -> bool:
	if not Game.crops.has(crop_id) or not plot.get("soil", false) or plot.get("crop", "") != "":
		Game.msg = "Cangkul tanah terlebih dahulu"
		return false
	var seed = Game.crops[crop_id].seed
	if Game.count(seed) <= 0:
		Game.msg = "Benih %s habis" % Game.crops[crop_id].name
		return false
	Game.add(seed, -1)
	plot["crop"] = crop_id
	plot["growth"] = 0.0
	plot["water"] = 0.0
	plot["fertilized"] = false
	Game.msg = "%s ditanam. Siram agar tumbuh." % Game.crops[crop_id].name
	return true

static func water(plot: Dictionary) -> bool:
	if plot.get("crop", "") == "":
		Game.msg = "Belum ada tanaman"
		return false
	plot["water"] = water_time()
	Game.msg = "Tanaman disiram"
	return true

static func fertilize(plot: Dictionary) -> bool:
	if plot.get("crop", "") == "" or plot.get("fertilized", false):
		Game.msg = "Pupuk tidak diperlukan"
		return false
	if Game.count("fertilizer") <= 0:
		Game.msg = "Pupuk habis (buat di Workbench)"
		return false
	Game.add("fertilizer", -1)
	plot["fertilized"] = true
	Game.msg = "Pupuk diberikan"
	return true

static func harvest(plot: Dictionary) -> bool:
	var id = str(plot.get("crop", ""))
	if id == "" or float(plot.get("growth", 0.0)) < 1.0:
		Game.msg = "Tanaman belum siap panen"
		return false
	var d = Game.crops[id]
	var quality = "Biasa"
	var amount = int(d["yield"]) + int(Skills.bonus("crop_yield"))
	if plot.get("fertilized", false):
		quality = "Unggul"
		amount += 2
	elif float(plot.get("water", 0.0)) > 10.0:
		quality = "Bagus"
		amount += 1
	if Game.inventory_used() + amount > Game.storage_capacity():
		Game.msg = "Gudang penuh; panen tetap di petak"
		return false
	Game.add(d.item, amount)
	Game.gain(int(d.xp) + (4 if quality == "Unggul" else 0))
	plot["crop"] = ""
	plot["growth"] = 0.0
	plot["water"] = 0.0
	plot["fertilized"] = false
	plot["soil"] = true
	Game.msg = "Panen %s: %s x%d" % [quality, Game.items[d.item].name, amount]
	Quests.event("crop", id)
	return true

static func tick(delta: float) -> void:
	for plot in Game.s.things:
		if plot.k != "farm" or plot.get("ruined", false): continue
		var id = str(plot.get("crop", ""))
		plot["water"] = maxf(0.0, float(plot.get("water", 0.0)) - delta * Weather.mod("water"))
		# Hujan menjaga petak yang ditanami tetap penuh air.
		if id != "" and Weather.raining(): plot["water"] = maxf(plot.water, water_time())
		if id != "" and float(plot.get("water", 0.0)) > 0.0:
			plot["growth"] = minf(1.0, float(plot.get("growth", 0.0)) + delta * (1.0 + Skills.bonus("crop_speed")) * Weather.crop_factor(id) / float(Game.crops[id].grow_seconds))

static func daily_produce() -> void:
	for building in Game.s.things:
		if not Game.animals.has(building.k) or building.get("ruined", false): continue
		var d = Game.animals[building.k]
		var amount = int(d.daily) if randf() <= float(d.chance) else 0
		if amount > 0:
			amount += int(Skills.bonus("animal_yield"))
			var added = Game.add(d.item, amount)
			if added > 0:
				Game.msg = "%s menghasilkan %s x%d" % [d.name, Game.items[d.item].name, added]
