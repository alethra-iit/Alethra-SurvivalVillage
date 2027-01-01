class_name Maps
# Satu dunia tersambung. "cell" = posisi di peta dunia (x timur, y selatan).
# Map yang bersebelahan dan saling tercantum di "links" tersambung lewat tepinya.
const DATA := {
	"desa": {"name": "Desa Utama", "cell": Vector2i(0, 0), "links": ["jalan_timur", "jalan_pesisir"],
		"grass": "7fc25a", "amp": 1.6, "water": false, "border": "tree",
		"scatter": {"tree": 30, "rock": 12, "grass": 220, "flower": 70},
		"fixed": [["house", -5, -3], ["house", 5, -4], ["house", -7, 4]]},
	"jalan_timur": {"name": "Jalan Setapak Timur", "cell": Vector2i(1, 0), "links": ["desa", "hutan"],
		"grass": "70b557", "amp": 2.0, "water": false, "border": "tree", "clear": 3.0,
		"scatter": {"tree": 80, "rock": 20, "grass": 220, "flower": 60}, "fixed": []},
	"hutan": {"name": "Hutan Rindang", "cell": Vector2i(2, 0), "links": ["jalan_timur", "jalan_gunung"],
		"grass": "4f9a55", "amp": 2.4, "water": false, "border": "tree",
		"scatter": {"tree": 150, "rock": 30, "grass": 260, "flower": 30}, "fixed": []},
	"jalan_gunung": {"name": "Tanjakan Gunung", "cell": Vector2i(2, -1), "links": ["hutan", "salju"],
		"grass": "a9bfa0", "amp": 4.0, "water": false, "border": "pine", "clear": 3.0,
		"scatter": {"pine": 60, "rock": 80, "grass": 60}, "fixed": []},
	"salju": {"name": "Pegunungan Salju", "cell": Vector2i(2, -2), "links": ["jalan_gunung"],
		"grass": "e4eef7", "amp": 3.5, "water": false, "border": "pine",
		"scatter": {"pine": 70, "rock": 60}, "fixed": []},
	"jalan_pesisir": {"name": "Jalan Pesisir", "cell": Vector2i(0, 1), "links": ["desa", "pantai"],
		"grass": "b5c96e", "amp": 1.2, "water": false, "border": "tree", "clear": 3.0,
		"scatter": {"tree": 35, "rock": 35, "grass": 200, "flower": 40}, "fixed": []},
	"pantai": {"name": "Pantai Nelayan", "cell": Vector2i(0, 2), "links": ["jalan_pesisir"],
		"grass": "e8d28c", "amp": 0.8, "water": true, "border": "tree",
		"scatter": {"tree": 12, "rock": 25, "grass": 60}, "fixed": [["house", 6, 0]]},
}

# Titik keluar di tepi map, dihitung dari posisi peta dunia.
static func exits(id: String) -> Dictionary:
	var out := {}
	for other: String in DATA[id].links:
		out[other] = Vector2(DATA[other].cell - DATA[id].cell) * 19.0
	return out
