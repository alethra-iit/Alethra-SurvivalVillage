extends RefCounted
# Pengaturan pemain, terpisah dari save (user://settings.cfg).
const Save = preload("res://scripts/save.gd")
const INTERVALS = [30, 60, 180]  # detik
const ALPHAS = [["Tipis", 0.25], ["Normal", 0.45], ["Tebal", 0.7]]

static var interval = 60
static var alpha = 1
static var keep_on = true

static func file(): return Save.dir + "settings.cfg"

static func button_alpha(): return ALPHAS[alpha][1]

static func apply():
	DisplayServer.screen_set_keep_on(keep_on)

static func load_file():
	var c = ConfigFile.new()
	if FileAccess.file_exists(file()) and c.load(file()) == OK:
		var i = int(c.get_value("game", "interval", 60))
		interval = i if i in INTERVALS else 60
		alpha = clampi(int(c.get_value("game", "alpha", 1)), 0, ALPHAS.size() - 1)
		keep_on = bool(c.get_value("game", "keep_on", true))
	apply()

static func save_file():
	var c = ConfigFile.new()
	c.set_value("game", "interval", interval)
	c.set_value("game", "alpha", alpha)
	c.set_value("game", "keep_on", keep_on)
	c.save(file())
	apply()

static func next_interval():
	interval = INTERVALS[(INTERVALS.find(interval) + 1) % INTERVALS.size()]
	save_file()

static func next_alpha():
	alpha = (alpha + 1) % ALPHAS.size()
	save_file()

static func toggle_keep_on():
	keep_on = not keep_on
	save_file()
