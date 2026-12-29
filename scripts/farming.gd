extends RefCounted

static func data() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/farming.json"))

static func crops() -> Dictionary:
	return data().crops

static func plant(plot: Dictionary, crop_id: String) -> bool:
	var crop: Dictionary = crops().get(crop_id, {})
	if crop.is_empty(): Game.msg = "Tanaman tidak dikenal"; return false
	var seed = str(crop.seed)
	if Game.count(seed) < 1: Game.msg = "Benih %s habis" % crop.name; return false
	Game.add(seed, -1)
	plot.crop = crop_id
	plot.growth = 0.0
	plot.watered = false
	plot.fertilized = false
	plot.quality = "normal"
	Game.msg = "%s ditanam. Siram petak dengan AKSI." % crop.name
	return true

static func interact(plot: Dictionary) -> void:
	if not bool(plot.get("tilled", false)):
		if Game.tool_type() != "hoe": Game.msg = "Gunakan Cangkul di Main Hand untuk mengolah tanah"; return
		plot.tilled = true; plot.crop = ""; plot.growth = 0.0
		Game.msg = "Tanah dicangkul. Tanam benih pilihan lewat menu LADANG."; return
	if str(plot.get("crop", "")) == "":
		Game.msg = "Pilih benih di menu LADANG"; return
	if float(plot.get("growth", 0.0)) >= float(crops()[plot.crop].days):
		harvest(plot); return
	plot.watered = true
	Game.msg = "Tanaman disiram"

static func harvest(plot: Dictionary) -> void:
	var crop: Dictionary = crops().get(str(plot.get("crop", "")), {})
	if crop.is_empty(): return
	var quality = str(plot.get("quality", "normal"))
	var multiplier = float(data().quality.get(quality, 1.0))
	var amount = maxi(1, roundi(float(crop.base_qty) * multiplier))
	Game.add(str(crop.produce), amount)
	Game.gain(8)
	Game.msg = "Panen %s: %d (%s)" % [crop.name, amount, quality.capitalize()]
	plot.crop = ""; plot.growth = 0.0; plot.watered = false; plot.fertilized = false; plot.quality = "normal"

static func fertilize(plot: Dictionary) -> bool:
	if str(plot.get("crop", "")) == "" or bool(plot.get("fertilized", false)):
		Game.msg = "Pupuk hanya bisa dipakai sekali pada tanaman yang tumbuh"; return false
	if Game.count("fertilizer") < 1: Game.msg = "Pupuk habis"; return false
	Game.add("fertilizer", -1); plot.fertilized = true; plot.quality = "good"
	Game.msg = "Pupuk diberikan: kualitas panen meningkat"; return true

static func new_day() -> void:
	for thing in Game.s.get("things", []):
		if bool(thing.get("constructing", false)): continue
		var crop_id = str(thing.get("crop", ""))
		if str(thing.get("k", "")) == "farm" and crops().has(crop_id):
			if bool(thing.get("watered", false)):
				thing.growth = float(thing.get("growth", 0.0)) + 1.0
				thing.watered = false
				if float(thing.growth) >= float(crops()[crop_id].days) and bool(thing.get("fertilized", false)):
					thing.quality = "excellent"
	for thing in Game.s.get("things", []):
		if bool(thing.get("constructing", false)): continue
		var animal = data().animals.get(str(thing.get("k", "")), {})
		if not animal.is_empty() and float(thing.get("hp", 1.0)) > 0.0: Game.add(str(animal.yield), int(animal.daily))
