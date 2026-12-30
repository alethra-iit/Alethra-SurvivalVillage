extends VBoxContainer
# Peta dunia: hubungan antar wilayah, posisi pemain, dan rincian tiap wilayah.
const W = preload("res://scripts/menu/widgets.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")
const NODE = Vector2(170, 62)

var main
var buttons := {}
var picked := ""
var info: Label

func _ready():
	add_theme_constant_override("separation", 8)
	picked = Areas.current()
	var board := Control.new()
	board.custom_minimum_size = Vector2(760, 330)
	add_child(board)
	board.draw.connect(func():
		for id in Game.areas:
			for e in Game.areas[id].exits:
				if shown(id) and shown(e.to): board.draw_line(_center(id), _center(e.to), Color("c9a86a"), 5))
	for id in Game.areas:
		var d: Dictionary = Game.areas[id]
		var label := str(d.name)
		if id == Areas.current(): label += "\n(Kamu di sini)"
		elif not Game.s.visited.get(id, false): label += "\n(belum dijelajahi)"
		var b := W.button(label, pick.bind(id))
		b.custom_minimum_size = NODE
		b.add_theme_font_size_override("font_size", 15)
		if id == Areas.current(): b.add_theme_color_override("font_color", Color("ffd94a"))
		var style := StyleBoxFlat.new()
		style.bg_color = Color("2c4a34") if id == Areas.current() else Color("26302a")
		style.border_color = Color("ffd94a") if id == Areas.current() else Color("c9a86a")
		style.set_border_width_all(2)
		style.set_corner_radius_all(8)
		for state in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(state, style)
		b.position = _center(id) - NODE / 2
		b.visible = shown(id)
		buttons[id] = b
		board.add_child(b)
	info = W.label("", 14, 760)
	info.custom_minimum_size.y = 62
	add_child(info)
	var close := W.button("Tutup", main.menu.close)
	close.custom_minimum_size = Vector2(200, 44)
	buttons["close"] = close
	add_child(close)
	pick(picked)

# Wilayah tersembunyi (Retakan) baru tampil setelah terbuka atau pernah dikunjungi.
static func shown(id: String) -> bool:
	return not Game.areas[id].get("hidden", false) or Areas.Arc.rift_open() or Game.s.visited.get(id, false)

func _center(id: String) -> Vector2:
	return Vector2(Game.areas[id].map[0], Game.areas[id].map[1])

func pick(id: String) -> void:
	picked = id
	info.text = describe(id)

static func describe(id: String) -> String:
	var d: Dictionary = Game.areas[id]
	var out := "%s: %s" % [d.name, d.desc]
	var links: Array = d.exits.filter(Areas.Arc.exit_open).map(func(e): return Game.areas[e.to].name)
	out += "\nTersambung ke: " + ", ".join(links)
	if d.has("settlement"):
		var town: String = d.settlement
		out += "\nReputasi: %s (%d) · %s" % [Diplomacy.level_name(town), Diplomacy.rep(town), Diplomacy.status(town)]
	if d.has("boss") and d.boss.get("story", false):
		out += "\nBoss terakhir: %s — %s" % [Game.monsters[d.boss.k].name, "sudah runtuh" if Areas.Arc.slain() else "menunggu"]
	elif d.has("boss"):
		var left := int(Game.s.boss.ready_day) - int(Game.s.day)
		out += "\nBoss: %s — %s (dikalahkan %d kali)" % [Game.monsters[d.boss.k].name,
			"siap dilawan" if left <= 0 else "muncul lagi dalam %d hari" % left, int(Game.s.boss.kills)]
	return out
