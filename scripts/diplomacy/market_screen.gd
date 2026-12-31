extends VBoxContainer
const Style = preload("res://scripts/character/style.gd")
# Pasar desa lain / kota: tab Beli dan Jual dengan stok harian.
const W = preload("res://scripts/menu/widgets.gd")
const Icon = preload("res://scripts/inventory/icon.gd")
const Market = preload("res://scripts/diplomacy/market.gd")
const Diplomacy = preload("res://scripts/diplomacy/diplomacy.gd")

var main
var id := ""
var selling := false
var buttons := {}

func _ready():
	add_theme_constant_override("separation", 6)
	refresh()

func btn(key: String, text: String, action: Callable, width := 150) -> Button:
	var b = W.button(text, action)
	b.custom_minimum_size = Vector2(width, 44)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_theme_font_size_override("font_size", 15)
	buttons[key] = b
	return b

func trade(item: String, n: int) -> void:
	if selling: Market.sell(id, item, n)
	else: Market.buy(id, item, n)
	main.hud.queue_redraw()
	refresh.call_deferred()

func refresh():
	var offset := 0
	for c in get_children():
		if c is ScrollContainer: offset = c.scroll_vertical
		remove_child(c)
		c.queue_free()
	buttons = {}
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	for tab in [["tab_buy", "Beli", false], ["tab_sell", "Jual", true]]:
		var mode: bool = tab[2]
		var b := btn(tab[0], tab[1], func():
			selling = mode
			refresh.call_deferred(), 180)
		Style.tab(b, selling == mode)
		top.add_child(b)
	add_child(top)
	var note := "Koin: %d · Gudang %d/%d · %s (%d) · harga %+d%%" % [int(Game.s.coins), Game.inventory_used(),
		Game.storage_capacity(), Diplomacy.level_name(id), Diplomacy.rep(id), roundi(Diplomacy.price_bonus(id) * 100)]
	add_child(W.label(note + ("\n" + Game.msg if Game.msg != "" else ""), 14, 800))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(800, 270)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var table: Dictionary = Diplomacy.data(id).buys if selling else Diplomacy.data(id).sells
	for key in table:
		var item: String = key
		var price := Market.sell_price(id, item) if selling else Market.buy_price(id, item)
		var left := Market.demand_left(id, item) if selling else Market.stock_left(id, item)
		var row := HBoxContainer.new()
		row.add_child(Icon.make(item, 40))
		row.add_child(W.label("%s · %d koin (punya %d, %s %d)" % [Game.items[item].name, price, Game.count(item),
			"mau beli" if selling else "stok", left], 15, 420))
		for n in [1, 5]:
			var amount: int = n
			var b := btn("%s_%d" % [item, amount], ("Jual x%d" if selling else "Beli x%d") % amount, func(): trade(item, amount))
			if selling: b.disabled = mini(Game.count(item), left) < amount
			else: b.disabled = left < amount or int(Game.s.coins) < price * amount
			row.add_child(b)
		list.add_child(row)
	scroll.set_deferred("scroll_vertical", offset)
	var close := btn("close", "Tutup", main.menu.close, 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(close)
