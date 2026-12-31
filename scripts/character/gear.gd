extends RefCounted
# Peralatan dan atribut. s.equip = {slot: {id, lv} atau null}, s.gear = yang belum dipasang.
# Data: data/equipment.json, data/attributes.json, biaya di data/recipes.json.
const Skills = preload("res://scripts/skills/skills.gd")
const Arc = preload("res://scripts/story/arc.gd")
const SLOTS = {"head":"Kepala","body":"Badan","feet":"Telapak","main_hand":"Tangan Utama",
	"off_hand":"Tangan Kedua","acc1":"Aksesori 1","acc2":"Aksesori 2","acc3":"Aksesori 3"}
const STAT_NAMES = {"atk":"Serangan","def":"Pertahanan"}
const POINTS_PER_LEVEL = 3

static func kind(slot) -> String:
	return "accessory" if slot.begins_with("acc") else slot

static func valid(item) -> bool:
	return item is Dictionary and Game.gear.has(item.get("id", ""))

static func title(item) -> String:
	var name = Game.gear[item.id].name
	return "%s +%d" % [name, item.lv] if Game.gear[item.id].has("per_level") else name

static func is_weapon(item) -> bool:
	return valid(item) and Game.gear[item.id].slot == "main_hand"

# Tangan Kedua menerima perisai dan senjata (cadangan); slot lain hanya jenisnya sendiri.
static func accepts(slot, item) -> bool:
	return valid(item) and (Game.gear[item.id].slot == kind(slot) or (slot == "off_hand" and is_weapon(item)))

# Bonus yang benar-benar aktif bila "item" berada di "slot": senjata cadangan tidak dihitung.
static func active_stats(item, slot) -> Dictionary:
	return {} if slot == "off_hand" and is_weapon(item) else stats(item)

static func stats(item) -> Dictionary:
	if not valid(item): return {}
	var d = Game.gear[item.id]
	var out = d.get("stats", {}).duplicate()
	for k in d.get("per_level", {}): out[k] = d.per_level[k] * int(item.lv)
	return out

static func stat_name(k) -> String:
	return STAT_NAMES.get(k, Game.attributes.get(k, {}).get("name", k))

static func summary(item) -> String:
	var s = stats(item)
	return ", ".join(s.keys().map(func(k): return "%s +%d" % [stat_name(k), s[k]]))

static func worn(key) -> float:
	var sum = 0.0
	for slot in SLOTS: sum += active_stats(Game.s.equip.get(slot), slot).get(key, 0)
	return sum

# Nilai atribut = poin yang dibagikan + bonus peralatan.
static func attribute(a) -> int:
	return int(Game.s.stats.get(a, 0)) + int(worn(a))

# Bonus turunan (atk, def, max_hp, ...) dari peralatan, atribut, dan skill pasif.
static func bonus(key) -> float:
	var sum = worn(key) + Skills.bonus(key) + Arc.bonus(key)
	for a in Game.attributes: sum += attribute(a) * Game.attributes[a].per.get(key, 0)
	return sum

static func add_point(a) -> bool:
	if int(Game.s.points) <= 0 or not Game.attributes.has(a): return false
	Game.s.points = int(Game.s.points) - 1
	Game.s.stats[a] = int(Game.s.stats.get(a, 0)) + 1
	return true

static func owned() -> Array:
	return SLOTS.keys().map(func(k): return Game.s.equip.get(k)).filter(valid) + Game.s.gear.filter(valid)

static func find(id):
	var best = null
	for item in owned():
		if item.id == id and (best == null or item.lv > best.lv): best = item
	return best

static func level_of(id) -> int:
	var item = find(id)
	return 0 if item == null else int(item.lv)

static func sword_level() -> int: return level_of("sword")

static func weapon_of(item) -> String:
	return Game.gear[item.id].get("weapon", "fist") if valid(item) else "fist"

static func weapon_type() -> String:
	return weapon_of(Game.s.equip.get("main_hand"))

# Nama sheet sprite pemain; item tanpa "art" memakai gambar jenis senjatanya.
static func weapon_art() -> String:
	var item = Game.s.equip.get("main_hand")
	return Game.gear[item.id].get("art", weapon_of(item)) if valid(item) else "fist"

static func for_slot(slot) -> Array:
	return Game.s.gear.filter(func(i): return accepts(slot, i))

static func equip(item, slot):
	var i = Game.s.gear.find(item)
	if i < 0 or not accepts(slot, item): return
	Game.s.gear.remove_at(i)
	unequip(slot)
	Game.s.equip[slot] = item

static func unequip(slot):
	var item = Game.s.equip.get(slot)
	if item != null: Game.s.gear.append(item)
	Game.s.equip[slot] = null
	Game.s.hp = min(Game.s.hp, Game.max_hp())

# Tukar Tangan Utama dengan senjata cadangan. Gagal bila Tangan Kedua kosong atau berisi perisai.
static func swap_weapons() -> bool:
	var spare = Game.s.equip.get("off_hand")
	if not is_weapon(spare): return false
	Game.s.equip.off_hand = Game.s.equip.get("main_hand")
	Game.s.equip.main_hand = spare
	Game.s.hp = min(Game.s.hp, Game.max_hp())
	return true

# Perbedaan bila "item" menggantikan isi slot: [[nama, sekarang, baru]].
static func compare(item, slot) -> Array:
	var a = active_stats(Game.s.equip.get(slot), slot)
	var b = active_stats(item, slot)
	var keys = a.keys()
	for k in b:
		if k not in keys: keys.append(k)
	return keys.map(func(k): return [stat_name(k), int(a.get(k, 0)), int(b.get(k, 0))])

static func cost(id) -> Dictionary:
	var r = Game.recipes[id]
	var out = r.cost.duplicate()
	for k in r.get("per_level", {}): out[k] = out.get(k, 0) + r.per_level[k] * level_of(id)
	return Skills.discounted(out)

static func cost_text(id) -> String:
	var c = cost(id)
	return ", ".join(c.keys().map(func(k): return "%s %d" % [Game.items[k].name, c[k]]))

static func can_forge(id) -> bool:
	return Game.gear[id].has("per_level") or find(id) == null

# Stasiun tempat "id" boleh ditempa sekarang; kosong = di mana saja.
static func stations(id) -> Array:
	return Game.recipes[id].get("forge_at" if find(id) == null else "upgrade_at", [])

static func station_names(id) -> String:
	return " / ".join(stations(id).map(func(k): return Game.buildings[k].name))

static func at_station(id, world, at: Vector2) -> bool:
	var list := stations(id)
	return list.is_empty() or list.any(func(k): return world.near_station(at, k))

# Buat peralatan baru, atau tingkatkan senjata bertingkat. Langsung dipasang bila slotnya kosong.
static func forge(id) -> bool:
	if not can_forge(id):
		Game.msg = "Sudah punya " + Game.gear[id].name
		return false
	var item = find(id)
	if not Game.pay(cost(id)): return false
	if item != null:
		item.lv = int(item.lv) + 1
	else:
		item = {"id":id, "lv":1}
		Game.s.gear.append(item)
		for slot in SLOTS:
			if kind(slot) == Game.gear[id].slot and Game.s.equip.get(slot) == null:
				equip(item, slot)
				break
	Game.msg = "Ditempa: " + title(item)
	return true
