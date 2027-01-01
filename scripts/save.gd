extends RefCounted
# Baca/tulis save dan migrasi antar versi.
# v1 = save lama tanpa "version". v2 = tambah monster, status raid, timer spawn.
# v3 = tambah "saved_at" (waktu simpan, untuk Lanjutkan dan daftar slot).
# v4 = tambah "quick" (4 quick slot). Jumlah di "inv" tidak diubah; item baru mulai dari 0.
# v5 = "sword" (level) menjadi item pedang di "equip"; tambah "gear", "stats", "points".
# v6 = monster menyimpan keadaan AI ("st", "ag"); item baru "bone" mulai dari 0.
# v7 = tambah "depleted" (sumber daya menunggu muncul), sumber daya baru, panah untuk pemilik busur.
# v8 = data lahan, tanaman, ternak dan hasil harian; item baru otomatis diisi 0.
# v9 = metadata konstruksi, level, rotasi, biaya refund dan gudang; inventaris lama tidak dipotong.
# v10 = penduduk, profesi, happiness, village level dan XP; save lama mendapat desa kosong.
# v11 = keadaan raid, kekuatan monster raid, bangunan hancur (puing). Desa v10 dipertahankan.
# v12 = koin, hubungan NPC, misi, dan misi yang dilacak. Data v11 tidak diubah.
# v13 = skill, poin skill (1 per level), MP, cooldown ability, dan buff. Data v12 tidak diubah.
# v14 = awal kalender, cuaca hari ini, dan prakiraan besok. Data v13 tidak diubah.
# v15 = wilayah aktif, isi wilayah, wilayah yang dikunjungi, dan boss. Data v14 tidak diubah.
# v16 = reputasi, perjanjian, pasar desa lain. Sumber daya yang menutupi pintu baru dipindah.
# v17 = pilihan cerita dan boss terakhir. Sumber daya yang menutupi pintu Retakan dipindah.
const Gapura = preload("res://scripts/world/gapura.gd")
const VERSION = 21
const SLOTS = 3
const Decor = preload("res://scripts/world/decor.gd")
const Chest = preload("res://scripts/chest.gd")
const Gen = preload("res://scripts/world/gen.gd")
const Drops = preload("res://scripts/drops.gd")
const Story = preload("res://scripts/quest/story_save.gd")
const SkillSave = preload("res://scripts/skills/skill_save.gd")
const TimeSave = preload("res://scripts/time/time_save.gd")
const AreaSave = preload("res://scripts/areas/area_save.gd")
const DiploSave = preload("res://scripts/diplomacy/diplo_save.gd")
const ArcSave = preload("res://scripts/story/arc_save.gd")
const Hero = preload("res://scripts/character/hero.gd")
const STARTER_ARROWS = 50

# Tes mengganti folder ini agar save pemain tidak tersentuh.
static var dir = "user://"

static func path(slot): return dir + "slot%d.json" % slot

static func write(slot, state) -> bool:
	# Tulis ke file sementara dulu agar save lama tidak rusak bila app dimatikan.
	var tmp = path(slot) + ".tmp"
	var f = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(state))
	var ok = f.get_error() == OK
	f.close()
	return ok and DirAccess.rename_absolute(tmp, path(slot)) == OK

# Mengosongkan slot (termasuk sisa file sementara). true bila slot kini kosong.
static func remove(slot) -> bool:
	for file in [path(slot), path(slot) + ".tmp"]:
		if FileAccess.file_exists(file): DirAccess.remove_absolute(file)
	return not FileAccess.file_exists(path(slot))

# Mengembalikan state versi terbaru, atau {} bila tidak bisa dibaca.
static func read(slot, defaults) -> Dictionary:
	if not FileAccess.file_exists(path(slot)): return {}
	var json = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path(slot))) != OK: return {}
	return migrate(json.data, defaults)

static func migrate(d, defaults) -> Dictionary:
	if not d is Dictionary or not d.get("inv") is Dictionary or not d.get("things") is Array:
		return {}
	var version = int(d.get("version", 1))
	if version > VERSION: return {}
	if version < 2:
		d.enemies = []
		# 0 = raid belum muncul; save malam v1 akan memunculkan raid lagi.
		d.raid_day = 0
		d.spawn_timer = 0.0
	if version < 3:
		d.saved_at = 0  # tidak diketahui; info() memakai waktu file
	if version < 4 or not d.get("quick") is Array or d.quick.size() != defaults.quick.size():
		d.quick = defaults.quick.duplicate()
	for key in ["equip", "stats"]:
		if not d.get(key) is Dictionary: d[key] = defaults[key].duplicate()
		d[key].merge(defaults[key])
	if not d.get("gear") is Array: d.gear = []
	if version < 5:
		var sword = int(d.get("sword", 0))
		if sword > 0: d.equip.main_hand = {"id":"sword", "lv":sword}
		# Level yang sudah dicapai tetap mendapat poin atribut (3 per level).
		d.points = maxi(0, int(d.get("lvl", 1)) - 1) * 3
	d.erase("sword")
	if version < 6 and d.get("enemies") is Array:
		for e in d.enemies:
			if e is Dictionary:
				e.st = "patrol"
				e.ag = 0.0
	if not d.get("depleted") is Array: d.depleted = []
	if version < 7: _add_resources(d)
	if version < 8: _add_farming(d)
	if version < 9: _add_building_metadata(d)
	if version < 10: _add_village(d)
	for thing in d.things:
		if thing is Dictionary and thing.get("k", "") == "farm":
			thing.merge({"soil":false,"crop":"","growth":0.0,"water":0.0,"fertilized":false}, false)
		if thing is Dictionary and str(thing.get("k", "")) in ["farm","house","tower","wall","workbench","blacksmith","chicken_coop","cow_shed","kitchen","warehouse","stone_wall","gate","archer_tower","barracks"]:
			thing.merge({"level":1,"paid":{},"rotation":0,"under_construction":false,"construction_left":0.0}, false)
	if version < 12: Story.reset(d, defaults)
	if version < 13: SkillSave.reset(d)
	if version < 14: TimeSave.reset(d)
	if version < 15: AreaSave.reset(d)
	if version < 16: DiploSave.reset(d)
	if version < 17: ArcSave.reset(d)
	if version < 18: d.drops = []
	if version < 19: Chest.add_village(d.things)
	if version < 20: Decor.add_village(d.things, d.depleted)
	if version < 21: Gapura.add_village(d.things)
	d.version = VERSION
	d.merge(defaults)
	d.inv.merge(defaults.inv)
	_drop_legs(d)
	Drops.clean(d, defaults.inv)
	if not d.get("residents") is Array: d.residents = []
	# JSON membaca semua angka sebagai float; dulu nilai ini ikut ter-reset tiap dimuat.
	d.village_level = maxi(1, _number(d.get("village_level"), 1))
	d.village_xp = maxi(0, _number(d.get("village_xp"), 0))
	if not d.get("raid") is Dictionary or not d.raid.get("phase") in ["none", "warning", "active"]:
		d.raid = {"phase":"none"}
	Story.clean(d, defaults)
	SkillSave.clean(d)
	TimeSave.clean(d)
	AreaSave.clean(d)
	DiploSave.clean(d)
	ArcSave.clean(d)
	Hero.clean(d)  # save lama tanpa "hero" memakai penampilan bawaan
	return d

# Slot celana sudah dihapus: celana milik save lama dibuang, bahannya dikembalikan.
static func _drop_legs(d):
	var refund = {"leather_pants":{"leather":5}, "stone_greaves":{"stone":14, "leather":2}}
	for item in d.equip.values() + d.gear:
		if item is Dictionary and refund.has(item.get("id")):
			for k in refund[item.id]: d.inv[k] = int(d.inv.get(k, 0)) + refund[item.id][k]
	d.equip.erase("legs")
	d.gear = d.gear.filter(func(i): return not (i is Dictionary and refund.has(i.get("id"))))

static func _number(value, fallback: int) -> int:
	return int(value) if value is float or value is int else fallback

static func _add_village(d):
	# Tidak mengubah inventaris atau bangunan lama; penduduk dimulai kosong.
	d.residents = []
	d.village_level = 1
	d.village_xp = 0

static func _add_building_metadata(d):
	# Bangunan lama langsung dianggap selesai; tidak dikenakan biaya atau dihapus.
	for thing in d.things:
		if not thing is Dictionary: continue
		if str(thing.get("k", "")) in ["farm","house","tower","wall","workbench","blacksmith","chicken_coop","cow_shed","kitchen"]:
			thing.merge({"level":1,"paid":{},"rotation":0,"under_construction":false,"construction_left":0.0}, false)

static func _add_farming(d):
	# Petak lama tetap ada dan bisa dicangkul ulang; item baru diisi default.
	for thing in d.things:
		if thing is Dictionary and thing.get("k", "") == "farm":
			thing.merge({"soil":false,"crop":"","growth":0.0,"water":0.0,"fertilized":false}, false)

static func _add_resources(d):
	var res = JSON.parse_string(FileAccess.get_file_as_string("res://data/resources.json"))
	d.depleted = Gen.missing(res, d.things)
	d.things.append_array(Gen.extra(res, d.things + d.depleted))
	# Pemilik busur (terpasang atau di tas) mendapat panah awal.
	var owned = d.equip.values() + d.gear
	if owned.any(func(i): return i is Dictionary and i.get("id") == "bow"):
		d.inv.arrow = int(d.inv.get("arrow", 0)) + STARTER_ARROWS

# Ringkasan slot. status: "kosong", "ok", atau "rusak" (termasuk versi lebih baru).
static func info(slot, defaults) -> Dictionary:
	if not FileAccess.file_exists(path(slot)): return {"status":"kosong"}
	var d = read(slot, defaults.duplicate(true))
	if d.is_empty(): return {"status":"rusak"}
	var when = float(d.saved_at)
	if when <= 0: when = float(FileAccess.get_modified_time(path(slot)))
	return {"status":"ok", "name":d.hero.name, "day":int(d.day), "lvl":int(d.lvl), "when":when}

# Slot dengan save terbaru yang bisa dibaca, atau 0.
static func latest(defaults) -> int:
	var best = 0
	var newest = -1.0
	for n in range(1, SLOTS + 1):
		var i = info(n, defaults)
		if i.status == "ok" and i.when > newest:
			newest = i.when
			best = n
	return best
