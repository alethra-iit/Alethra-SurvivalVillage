extends Node
# Progres pemain; tetap hidup saat map berganti.
const PATH := "user://save.json"
var map := "desa"
var pos := Vector2(0, 3)
var perspective := true

func _ready() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary:
		perspective = d.get("persp", true)
	if d is Dictionary and Maps.DATA.has(d.get("map")):
		map = d.map
		pos = Vector2(d.get("x", 0.0), d.get("z", 3.0))

func save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"map": map, "persp": perspective, "x": pos.x, "z": pos.y}))
