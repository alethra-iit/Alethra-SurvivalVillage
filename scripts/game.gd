extends Node
const Gapura = preload("res://scripts/world/gapura.gd")
const Decor = preload("res://scripts/world/decor.gd")
const Chest = preload("res://scripts/chest.gd")
const Trees = preload("res://scripts/world/trees.gd")
const Save = preload("res://scripts/save.gd")
const Gear = preload("res://scripts/character/gear.gd")
const Gen = preload("res://scripts/world/gen.gd")
const Lots = preload("res://scripts/world/lots.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Skills = preload("res://scripts/skills/skills.gd")
const Hero = preload("res://scripts/character/hero.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const NIGHT = 0.65
var monsters = _json("monsters")
var buildings = _json("buildings")
var items = _json("items")
var recipes = _json("recipes")
var meta = _json("item_meta")  # kategori dan rarity item
var gear = _json("equipment")
var attributes = _json("attributes")
var weapons = _json("weapons")
var loot = _json("loot")
var spawns = _json("spawns")
var resources = _json("resources")
var crops = _json("crops")
var animals = _json("animals")
var villagers = _json("villagers")
var raids = _json("raids")
var guards = _json("guards")
var npcs = _json("npcs")
var quests = _json("quests")
var shop = _json("shop")
var skills = _json("skills")
var calendar = _json("calendar")
var weather = _json("weather")
var schedules = _json("schedules")
var areas = _json("areas")
var fishing = _json("fishing")
var settlements = _json("settlements")
var story = _json("story")
var s = {}
var slot = 1  # slot pilihan untuk SIMPAN/MUAT
var active = 0  # slot milik permainan berjalan (tujuan autosave), 0 = tidak ada
var msg = ""

func _json(n): return JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % n))

func _ready(): fresh()

func base_state():
	var inv = {}
	for k in items: inv[k] = 0
	var equip = {}
	for k in Gear.SLOTS: equip[k] = null
	var stats = {}
	for k in attributes: stats[k] = 0
	return {"version":Save.VERSION,"pos":[0,60],"hp":100,"lvl":1,"xp":0,"equip":equip,"gear":[],"depleted":[],"stats":stats,"points":0,"day":1,"t":0.1,
		"inv":inv,"quick":["food","","",""],"things":[],"drops":[],"enemies":[],"raid_day":0,"spawn_timer":0.0,"saved_at":0,"residents":[],"village_level":1,"village_xp":0,"raid":{"phase":"none"},
		"coins":int(shop.start_coins),"npcs":{},"quests":{},"tracked":"",
		"skills":{},"skill_points":0,"mp":-1.0,"cooldowns":{},"buffs":{},
		"cal_start":1,"weather":"cerah","forecast":"cerah",
		"area":"village","areas":{},"visited":{"village":true},"boss":{"kills":0,"ready_day":1},
		"hero":Hero.blank(),"diplo":Diplomacy.blank(),"arc":{"choices":{}, "slain":false}}

func fresh():
	s = base_state()
	msg = ""
	s.inv.merge({"wood":15,"stone":8,"food":3}, true)
	s.things = Gen.trees_and_rocks()
	s.things.append_array(Gen.extra(resources, s.things))
	Trees.mix(s.things, s.depleted)
	Chest.add_village(s.things)
	Decor.add_village(s.things, s.depleted)
	Gapura.add_village(s.things)
	s.mp = max_mp()

func night(): return s.t > NIGHT
func max_hp(): return 100 + 12 * (int(s.lvl) - 1) + int(Gear.bonus("max_hp"))
func max_stamina(): return 100.0 + Gear.bonus("max_stamina")
func max_mp() -> float:
	return float(skills.mp.base) + float(skills.mp.per_level) * (int(s.lvl) - 1) + Gear.bonus("max_mp")
func atk(): return 10 + 2 * int(s.lvl) + int(Gear.bonus("atk"))
func damage_taken(raw): return raw * 20.0 / (20.0 + Gear.bonus("def"))
func count(k) -> int: return int(s.inv.get(k, 0))
func inventory_used() -> int:
	var total = 0
	for value in s.inv.values(): total += maxi(0, int(value))
	return total

func storage_capacity() -> int:
	return BuildingSystem.capacity()

func add(k, n, ignore_capacity := false):
	var amount = int(n)
	if amount > 0 and not ignore_capacity:
		var room = maxi(0, storage_capacity() - inventory_used())
		if room <= 0:
			msg = "Gudang penuh (%d/%d). Item lama tetap aman." % [inventory_used(), storage_capacity()]
			return 0
		if amount > room:
			amount = room
			msg = "Kapasitas gudang tercapai; sebagian hasil tidak tertampung"
	s.inv[k] = int(s.inv.get(k, 0)) + amount
	return amount

func pay(cost):
	for k in cost:
		if s.inv.get(k, 0) < cost[k]:
			msg = "Bahan kurang: " + items[k].name
			return false
	for k in cost: add(k, -int(cost[k]))
	return true

func craft_sword(): Gear.forge("sword")

func gain(x):
	s.xp += roundi(x * (1.0 + Gear.bonus("xp")))
	while s.xp >= int(s.lvl) * 50:
		s.xp -= int(s.lvl) * 50
		s.lvl += 1
		s.points = int(s.points) + Gear.POINTS_PER_LEVEL
		s.skill_points = int(s.skill_points) + int(skills.points_per_level)
		s.hp = max_hp()
		s.mp = max_mp()
		msg = "Naik level!"

func population():
	return s.things.filter(func(t): return t.k == "house" and BuildingSystem.working(t)).size()

func _write(n):
	s.saved_at = Time.get_unix_time_from_system()
	return Save.write(n, s)

func save_game():
	var ok = _write(slot)
	if ok: active = slot
	msg = ("Tersimpan di slot %d" if ok else "Gagal menyimpan slot %d") % slot
	return ok

# Hanya menulis ke slot milik permainan berjalan, tidak ke slot pilihan.
func autosave():
	return active > 0 and _write(active)

func load_game():
	var d = Save.read(slot, base_state())
	if d.is_empty():
		msg = ("Save slot %d tidak bisa dibaca" if FileAccess.file_exists(Save.path(slot)) else "Slot %d kosong") % slot
		return false
	s = d
	# -1 = save lama tanpa MP: mulai penuh.
	s.mp = max_mp() if s.mp < 0 else minf(s.mp, max_mp())
	active = slot
	msg = "Slot %d dimuat" % slot
	if Lots.tidy(s) > 0: msg += ". Bangunan digeser agar tidak tumpang tindih"
	return true
