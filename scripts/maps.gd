class_name Maps
# Isi tetap Desa Utama di pusat dunia (koordinat global). Bentuk tanah seluruh
# dunia ada di data/ (dibuat tools/build_world.py).
const DATA := {
	"desa": {"name": "Desa Utama", "grass": "86a24a",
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
}

# Posisi lama di map terpisah (versi sebelum dunia tersambung) -> titik di dunia.
const OLD := {"jalan_timur": Vector2(45, -1), "hutan": Vector2(-126, -66), "jalan_gunung": Vector2(-36, -45),
	"salju": Vector2(-32, -55), "jalan_pesisir": Vector2(-30, 12), "pantai": Vector2(-132, 36)}
