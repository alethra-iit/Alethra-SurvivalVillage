extends Node
# Progres pemain; tetap hidup saat map berganti.
const PATH := "user://save.json"
var map := "desa"
var pos := Vector2(0, 3)
var perspective := true
var zoom := 1.0
var bag := Bag.new() # isi tas per slot
var gone := {} # map -> {posisi: waktu muncul lagi}
var builds: Array = [] # bangunan pemain di Desa Utama: [jenis, x, z]
var farm := {} # ladang: "x,z" -> [tahap, waktu]
var drops := {} # map -> [[nama, x, z]]
var time := Survival.START # menit permainan sejak hari 1 pukul 00.00
var food := Survival.FULL # rasa kenyang 0..100
var quest := Quest.NEW # quest Pak Darma

func _ready() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary:
		perspective = d.get("persp", true)
		zoom = float(d.get("zoom", 1.0)) # save lama tidak punya kunci ini
		bag.read(d)
		builds = d.get("builds", [])
		gone = d.get("gone", {})
		drops = d.get("drops", {})
		farm = d.get("farm", {}) # save lama tidak punya kunci ini
		time = maxf(0.0, float(d.get("time", Survival.START)))
		food = clampf(float(d.get("food", Survival.FULL)), 0.0, Survival.FULL)
		quest = clampi(int(d.get("quest", Quest.NEW)), Quest.NEW, Quest.DONE) # save lama: belum diambil
	if d is Dictionary and Maps.DATA.has(d.get("map")):
		map = d.map
		pos = Vector2(d.get("x", 0.0), d.get("z", 3.0))

var written := "" # isi terakhir, agar tidak menulis ulang saat tidak berubah

func save() -> void:
	var text := JSON.stringify({"map": map, "persp": perspective, "zoom": zoom, "slots": bag.slots, "extra": bag.extra, "builds": builds, "gone": gone, "drops": drops, "farm": farm, "time": time, "food": food, "quest": quest, "x": pos.x, "z": pos.y})
	if text == written:
		return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(text)
		written = text
