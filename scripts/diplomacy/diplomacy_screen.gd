extends VBoxContainer
# Meja perundingan: reputasi, upeti, pakta dagang, aliansi, dan status semua wilayah.
const W = preload("res://scripts/menu/widgets.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")

var main
var id := ""
var confirm_cancel := false
var buttons := {}
var grid: GridContainer

func _ready():
	add_theme_constant_override("separation", 6)
	refresh()

func btn(key: String, text: String, problem: String, action: Callable) -> Button:
	var b = W.button(text if problem == "" else "%s\n(%s)" % [text, problem], func():
		action.call()
		main.hud.queue_redraw()
		refresh.call_deferred())
	b.custom_minimum_size = Vector2(396, 62)
	b.add_theme_font_size_override("font_size", 14)
	b.disabled = problem != ""
	buttons[key] = b
	return b

func refresh():
	for c in get_children():
		remove_child(c)
		c.queue_free()
	buttons = {}
	var cfg := Diplomacy.cfg()
	var lines := []
	for other in Diplomacy.ids():
		lines.append("%s: %s (%d) · %s" % [Diplomacy.data(other).name, Diplomacy.level_name(other),
			Diplomacy.rep(other), Diplomacy.status(other)])
	if Game.s.diplo.peace: lines.append("Tirta dan Karang sudah berdamai.")
	add_child(W.label("\n".join(lines), 14, 800))
	add_child(W.label("Koin: %d · Village Level %d" % [int(Game.s.coins), int(Game.s.village_level)]
		+ ("\n" + Game.msg if Game.msg != "" else ""), 13, 800))
	grid = GridContainer.new()
	grid.columns = 2
	add_child(grid)
	grid.add_child(btn("gift", "Kirim upeti (%d koin)\nreputasi +%d" % [int(cfg.gift_cost), int(cfg.gift_rep)],
		Diplomacy.gift_problem(id), func(): Diplomacy.gift(id)))
	grid.add_child(btn("pact", "Pakta Dagang (%d koin)\nharga dan stok lebih baik" % int(cfg.pact_cost),
		Diplomacy.pact_problem(id), func(): Diplomacy.make_pact(id)))
	var text := "Aliansi (%d koin)\nkiriman harian, raid -%d%%" % [int(cfg.ally_cost), roundi(float(cfg.ally_raid) * 100)]
	var rival := Diplomacy.offended(id)
	if rival != "" and not Diplomacy.has_ally(id):
		text += ", %s -%d" % [Diplomacy.data(rival).name.trim_prefix("Desa "), int(cfg.rival_penalty)]
	grid.add_child(btn("ally", text, Diplomacy.ally_problem(id), func(): Diplomacy.make_ally(id)))
	if Diplomacy.has_pact(id) or Diplomacy.has_ally(id):
		# Dua ketukan agar perjanjian tidak batal karena salah pencet.
		grid.add_child(btn("cancel", ("Ketuk lagi untuk batal\n(reputasi -%d)" if confirm_cancel
			else "Batalkan perjanjian\n(reputasi -%d)") % int(cfg.break_penalty), "", func():
				if confirm_cancel: Diplomacy.cancel(id)
				confirm_cancel = not confirm_cancel))
	var close = W.button("Tutup", main.menu.close)
	close.custom_minimum_size = Vector2(200, 44)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	buttons["close"] = close
	add_child(close)
