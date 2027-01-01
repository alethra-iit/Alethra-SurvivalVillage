class_name Maps
# Satu dunia tersambung. "cell" = posisi di peta dunia (x timur, y selatan).
# Map yang bersebelahan dan saling tercantum di "links" tersambung lewat tepinya.
const DATA := {
	"desa": {"name": "Desa Utama", "cell": Vector2i(0, 0), "links": ["jalan_timur", "jalan_pesisir"],
		"grass": "86a24a", "amp": 0.0, "water": false, "border": "tree",
		"bush": 26, "scatter": {"tree": 30, "rock": 12, "grass": 220, "flower": 70},
		"fixed": [["house_tile", -5, -3], ["house_thatch", 5, -4], ["house_plank", -7, 4],
			["windmill", -10.5, -5.5], ["stall", 6.2, 4.2], ["well", -3.6, 1.7], ["banner", 1.9, -3.4],
			["lamp", 1.7, -1.7], ["lamp", -1.7, -1.7], ["lamp", 1.7, 4.0],
			["barrel", -2.9, -2.6], ["barrel", -2.4, -3.2], ["crate", 7.4, -3.4], ["crate", 8.2, -3.0], ["chest", 2.9, -3.6],
			["hay", -9.4, 4.2], ["hay", -9.0, 5.2], ["woodpile", -5.0, 4.9], ["crate", 8.0, 4.4], ["barrel", 4.5, 4.4]],
		# Pagar: [awal, akhir], lurus mendatar atau tegak.
		"fences": [[Vector2(-9, -7), Vector2(-2, -7)], [Vector2(2, -7), Vector2(9, -7)],
			[Vector2(-10.5, 1.6), Vector2(-10.5, 7)], [Vector2(-10, 7), Vector2(-3.5, 7)],
			[Vector2(3.5, 8), Vector2(9.5, 8)], [Vector2(9.5, 2), Vector2(9.5, 8)]],
		"boxes": [Vector2(2.6, -1.9), Vector2(4.0, -1.9), Vector2(5.4, -1.9), Vector2(2.6, 2.0), Vector2(4.0, 2.0),
			Vector2(-2.0, 3.2), Vector2(-2.0, 4.6), Vector2(2.0, 5.4), Vector2(2.0, 6.8)]},
	"jalan_timur": {"name": "Jalan Setapak Timur", "cell": Vector2i(1, 0), "links": ["desa", "hutan"],
		"grass": "7b9a47", "amp": 2.0, "water": false, "border": "tree", "clear": 3.0,
		"bush": 40, "scatter": {"tree": 80, "rock": 20, "grass": 220, "flower": 60}, "fixed": []},
	"hutan": {"name": "Hutan Rindang", "cell": Vector2i(2, 0), "links": ["jalan_timur", "jalan_gunung"],
		"grass": "5b7d41", "amp": 2.4, "water": false, "border": "tree",
		"bush": 70, "scatter": {"tree": 150, "rock": 30, "grass": 260, "flower": 30}, "fixed": []},
	"jalan_gunung": {"name": "Tanjakan Gunung", "cell": Vector2i(2, -1), "links": ["hutan", "salju"],
		"grass": "98a079", "amp": 4.0, "water": false, "border": "pine", "clear": 3.0,
		"bush": 15, "scatter": {"pine": 60, "rock": 80, "grass": 60}, "fixed": []},
	"salju": {"name": "Pegunungan Salju", "cell": Vector2i(2, -2), "links": ["jalan_gunung"],
		"grass": "e4eef7", "road": "b6ab9a", "amp": 3.5, "water": false, "border": "pine",
		"scatter": {"pine": 70, "rock": 60}, "fixed": []},
	"jalan_pesisir": {"name": "Jalan Pesisir", "cell": Vector2i(0, 1), "links": ["desa", "pantai"],
		"grass": "a5a95c", "amp": 1.2, "water": false, "border": "tree", "clear": 3.0,
		"bush": 30, "scatter": {"tree": 35, "rock": 35, "grass": 200, "flower": 40}, "fixed": []},
	"pantai": {"name": "Pantai Nelayan", "cell": Vector2i(0, 2), "links": ["jalan_pesisir"],
		"grass": "dcc283", "road": "c0a06c", "amp": 0.8, "water": true, "border": "tree",
		"bush": 10, "scatter": {"tree": 12, "rock": 25, "grass": 60}, "fixed": [["house_plank", 6, 0], ["barrel", 8.4, 0.4], ["crate", 3.9, 0.3], ["woodpile", 8.6, -2.0]],
		"fences": [[Vector2(3, 3), Vector2(10, 3)]]},
}

# Titik keluar di tepi map, dihitung dari posisi peta dunia.
static func exits(id: String) -> Dictionary:
	var out := {}
	for other: String in DATA[id].links:
		out[other] = Vector2(DATA[other].cell - DATA[id].cell) * 19.0
	return out
