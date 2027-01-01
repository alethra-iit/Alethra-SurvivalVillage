class_name Maps
# Tambah wilayah baru cukup di sini. Portal harus berpasangan di sisi berlawanan.
const DATA := {
	"desa": {"name": "Desa Utama", "grass": "7fc25a", "amp": 1.6, "water": false,
		"portals": {"hutan": Vector2(17, 0), "pantai": Vector2(0, 17)},
		"scatter": {"tree": 45, "rock": 15, "grass": 220, "flower": 70},
		"fixed": [["house", -5, -3], ["house", 5, -4], ["house", -7, 4]]},
	"hutan": {"name": "Hutan Rindang", "grass": "4f9a55", "amp": 2.4, "water": false,
		"portals": {"desa": Vector2(-17, 0), "salju": Vector2(0, -17)},
		"scatter": {"tree": 170, "rock": 30, "grass": 260, "flower": 30}, "fixed": []},
	"pantai": {"name": "Pantai Nelayan", "grass": "e8d28c", "amp": 0.8, "water": true,
		"portals": {"desa": Vector2(0, -17)},
		"scatter": {"tree": 12, "rock": 25, "grass": 60}, "fixed": [["house", 6, 0]]},
	"salju": {"name": "Pegunungan Salju", "grass": "e4eef7", "amp": 3.5, "water": false,
		"portals": {"hutan": Vector2(0, 17)},
		"scatter": {"pine": 70, "rock": 60}, "fixed": []},
}
