extends Node
# Progres pemain; tetap hidup saat map berganti.
const PATH := "user://save.json"
var map := "desa"
var pos := Vector2(0, 3)
var perspective := true
var zoom := 1.0
var stick_fixed := true # joystick tetap atau mengikuti jempol
var bag := Bag.new() # isi tas per slot
var gone := {} # map -> {posisi: waktu muncul lagi}
var builds: Array = [] # bangunan pemain di Desa Utama: [jenis, x, z]
var picked := {} # map -> {posisi: waktu berbuah lagi}
var plants := {} # tanaman beri yang ditanam: "x,z" -> [tahap, waktu]
var farm := {} # ladang: "x,z" -> [tahap, waktu]
var drops := {} # map -> [[nama, x, z]]
var time := Survival.START # menit permainan sejak hari 1 pukul 00.00
var food := Survival.FULL # rasa kenyang 0..100
var quest := Quest.NEW # quest Pak Darma
var level := 1
var xp := 0
var hp := float(Combat.BASE_HP)

func _ready() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary:
		perspective = d.get("persp", true)
		zoom = float(d.get("zoom", 1.0)) # save lama tidak punya kunci ini
		stick_fixed = bool(d.get("stick_fixed", true))
		bag.read(d)
		builds = d.get("builds", [])
		gone = d.get("gone", {})
		drops = d.get("drops", {})
		picked = d.get("picked", {})
		plants = d.get("plants", {})
		for m: String in d.get("dug", {}): # tunggul yang digali di versi sebelumnya
			for k: String in d.dug[m]:
				gone.get_or_add(m, {})[k] = Gather.FOREVER
		farm = d.get("farm", {}) # save lama tidak punya kunci ini
		time = maxf(0.0, float(d.get("time", Survival.START)))
		food = clampf(float(d.get("food", Survival.FULL)), 0.0, Survival.FULL)
		quest = clampi(int(d.get("quest", Quest.NEW)), Quest.NEW, Quest.DONE) # save lama: belum diambil
		level = maxi(1, int(d.get("level", 1))) # save lama: level 1, HP penuh
		xp = maxi(0, int(d.get("xp", 0)))
		hp = clampf(float(d.get("hp", Combat.BASE_HP + (level - 1) * Combat.HP_PER_LEVEL)), 1.0, Combat.BASE_HP + (level - 1) * Combat.HP_PER_LEVEL)
	if d is Dictionary:
		pos = Vector2(d.get("x", 0.0), d.get("z", 3.0))
		# Save versi map terpisah: pindahkan pemain dan item di tanah ke dunia tersambung.
		pos += Maps.OLD.get(d.get("map"), Vector2.ZERO)
		for old: String in Maps.OLD:
			for item: Array in drops.get(old, []):
				drops.get_or_add("desa", []).append([item[0], item[1] + Maps.OLD[old].x, item[2] + Maps.OLD[old].y])
			drops.erase(old)

var written := "" # isi terakhir, agar tidak menulis ulang saat tidak berubah

func save() -> void:
	var text := JSON.stringify({"map": map, "persp": perspective, "zoom": zoom, "stick_fixed": stick_fixed, "slots": bag.slots, "extra": bag.extra, "hand": bag.hand, "builds": builds, "gone": gone, "drops": drops, "picked": picked, "plants": plants, "farm": farm, "time": time, "food": food, "quest": quest, "level": level, "xp": xp, "hp": hp, "x": pos.x, "z": pos.y})
	if text == written:
		return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(text)
		written = text
