extends RefCounted
# Posisi NPC menurut jadwal (data/schedules.json), serta gambarnya. Posisi tidak
# disimpan: saat dimuat NPC langsung berada di tempat sesuai jam permainan.
const Quests = preload("res://scripts/quest/quests.gd")
const Art = preload("res://scripts/npc/art.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const Weather = preload("res://scripts/time/weather.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Path = preload("res://scripts/world/path.gd")
const Village = preload("res://scripts/village_system.gd")
var path := Path.new()
var residents := {}  # indeks penduduk -> Vector2
var spots := {}  # id -> Vector2
# Memeriksa semua misi untuk tiap warga mahal; cukup beberapa kali per detik.
const MARK_MS = 250
var marks := {}  # id -> [waktu, tanda]

func mark(id: String) -> String:
	var now := Time.get_ticks_msec()
	if not marks.has(id) or now - marks[id][0] >= MARK_MS: marks[id] = [now, Quests.marker(id)]
	return marks[id][1]

# Bagian hari (Pagi/Siang/Sore/Malam), dipakai panel debug.
static func phase() -> int:
	var out := 0
	for i in Game.npcs.phases.size():
		if float(Game.s.t) >= float(Game.npcs.phases[i].from): out = i
	return out

# NPC tanpa "area" tinggal di desa pemain.
static func area_of(id: String) -> String:
	return str(Game.npcs.people[id].get("area", Areas.HOME))

static func here(id: String) -> bool:
	return area_of(id) == Areas.current()

# Nama, ditambah tempat tinggalnya bila bukan warga desa sendiri.
static func who(id: String) -> String:
	var name := str(Game.npcs.people[id].name)
	var home := area_of(id)
	return name if home == Areas.HOME else "%s (%s)" % [name, Game.areas[home].name]

static func raid_on() -> bool:
	return Game.s.raid.get("phase", "") == "active"

static func market_on() -> bool:
	var m: Dictionary = Game.schedules.market
	var h := Calendar.hour()
	return Calendar.weekday_index() == int(m.weekday) and h >= float(m.from) and h < float(m.to)

# Baris jadwal yang berlaku sekarang. Prioritas: cuaca buruk siang hari,
# Hari Pasar, lalu rutinitas per jam.
static func entry(id: String) -> Dictionary:
	var d: Dictionary = Game.schedules.people[id]
	var since := fposmod(Calendar.hour() - float(Game.calendar.day_hour), 24.0)
	var out: Dictionary = d.routine[0]
	for row in d.routine:
		if since >= fposmod(float(row.from) - float(Game.calendar.day_hour), 24.0) - 0.001: out = row
	if Game.night() or out.get("sleep", false): return out
	if Weather.bad(): return d.wet
	if market_on(): return d.market
	return out

static func asleep(id: String) -> bool:
	return not raid_on() and entry(id).get("sleep", false)

static func activity(id: String) -> String:
	if raid_on(): return "Bersiaga menghadapi raid"
	return str(entry(id).act)

static func target(id: String) -> Vector2:
	if raid_on():
		var shelter: Array = Game.npcs.people[id].shelter
		return Vector2(shelter[0], shelter[1])
	var spot := entry(id)
	return Vector2(spot.x, spot.y)

func reset() -> void:
	spots = {}
	marks = {}
	residents = {}
	path.reset()
	for id in Game.npcs.people: spots[id] = target(id)

func tick(delta: float) -> void:
	for id in Game.npcs.people:
		var goal := target(id)
		var from: Vector2 = spots.get(id, goal)
		var far := float(Game.npcs.speed) * delta
		# Di wilayah lain tidak terlihat, jadi tidak perlu mencari jalur.
		spots[id] = path.step(id, from, goal, far) if here(id) else from.move_toward(goal, far)

# Warga (selain penjaga) berjalan ke tempat kerjanya, rumah, atau mengikuti pemain.
func tick_residents(delta: float, player: Vector2) -> void:
	for i in Game.s.residents.size():
		var resident: Dictionary = Game.s.residents[i]
		if str(resident.get("profession", "farmer")) == "guard": continue
		var goal: Vector2 = Village.activity_target(resident, i, player)
		if not residents.has(i): residents[i] = goal
		var far: float = maxf(float(Game.npcs.speed), residents[i].distance_to(goal)) * delta
		residents[i] = path.step("res%d" % i, residents[i], goal, minf(far, 220.0 * delta))

func at(id: String) -> Vector2:
	return spots.get(id, target(id))

# Id NPC terdekat dalam jangkauan bicara, atau "".
func nearest(p: Vector2) -> String:
	var best := ""
	var reach := float(Game.npcs.talk_range)
	for id in Game.npcs.people:
		if not here(id): continue
		var d := p.distance_to(at(id))
		if d < reach:
			reach = d
			best = id
	return best

func draw_one(w: Node2D, id: String) -> void:
	Art.paint(w, Game.npcs.people[id], at(id))

func draw_label(w: Node2D, id: String) -> void:
	var p := at(id)
	Art.label(w, Game.npcs.people[id], p, mark(id))
	if asleep(id) and p.distance_to(target(id)) < 40.0:
		w.draw_string(ThemeDB.fallback_font, p + Vector2(14, -40), "Zzz", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("cfe0ff"))
