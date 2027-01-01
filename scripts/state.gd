extends Node
# Progres pemain; tetap hidup saat map berganti.
const PATH := "user://save.json"
var map := "desa"
var pos := Vector2(0, 3)
var perspective := true
var zoom := 1.0
var items := {} # nama -> jumlah
var gone := {} # map -> {posisi: waktu muncul lagi}
var drops := {} # map -> [[nama, x, z]]

func _ready() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary:
		perspective = d.get("persp", true)
		zoom = float(d.get("zoom", 1.0)) # save lama tidak punya kunci ini
		items = d.get("items", {})
		gone = d.get("gone", {})
		drops = d.get("drops", {})
	if d is Dictionary and Maps.DATA.has(d.get("map")):
		map = d.map
		pos = Vector2(d.get("x", 0.0), d.get("z", 3.0))

var written := "" # isi terakhir, agar tidak menulis ulang saat tidak berubah

func save() -> void:
	var text := JSON.stringify({"map": map, "persp": perspective, "zoom": zoom, "items": items, "gone": gone, "drops": drops, "x": pos.x, "z": pos.y})
	if text == written:
		return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(text)
		written = text
