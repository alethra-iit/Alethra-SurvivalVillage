extends RefCounted
# Halaman "Media" di panel debug.
const ACTIONS = [["m_back","< Umum"],["m_sfx","Tes Suara"],["m_day","Musik Siang"],["m_night","Musik Malam"],["m_auto","Musik Otomatis"],["m_fx","Tes Efek"],["m_mons","+Semua Monster"]]
static var next := 0

static func run(panel, id: String):
	var main = panel.main
	var a = main.audio
	match id:
		"m_back": panel.page = 0
		"m_sfx":
			var n: String = a.SFX[next % a.SFX.size()]
			next += 1
			a.play(n)
			Game.msg = "Suara: " + n
		"m_day": a.forced = "day"
		"m_night": a.forced = "night"
		"m_auto": a.forced = ""
		"m_fx":
			var at: Vector2 = main.player.position
			main.fx.add("spark", at, 0.8, 30, Color("fff1a8"))
			main.fx.add("ring", at, 0.8, 70, Color("ffd94a"))
		"m_mons":
			var i := 0
			for k in Game.monsters:
				main.enemies.spawn(k, main.player.position + Vector2.from_angle(i * TAU / Game.monsters.size()) * 170, false)
				i += 1
