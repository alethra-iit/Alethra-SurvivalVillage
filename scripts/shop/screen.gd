extends VBoxContainer
const Style = preload("res://scripts/character/style.gd")
# Layar toko: tab Beli dan Jual.
const W = preload("res://scripts/menu/widgets.gd")
const Icon = preload("res://scripts/inventory/icon.gd")
const Shop = preload("res://scripts/shop/shop.gd")

var main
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

func trade(id: String, n: int) -> void:
	if selling: Shop.sell(id, n)
	else: Shop.buy(id, n)
	main.hud.queue_redraw()
	refresh.call_deferred()

func refresh():
	# Simpan posisi gulir agar daftar tidak melompat setelah transaksi.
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
	var note := "Koin: %d · Gudang %d/%d" % [int(Game.s.coins), Game.inventory_used(), Game.storage_capacity()]
	if not selling and Shop.discount() > 0: note += " · potongan %d%%" % roundi(Shop.discount() * 100)
	add_child(W.label(note + ("\n" + Game.msg if Game.msg != "" else ""), 14, 800))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(800, 270)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var table: Dictionary = Game.shop.sell if selling else Game.shop.buy
	for item in table:
		var id: String = item
		if selling and Game.count(id) <= 0: continue
		var price := Shop.sell_price(id) if selling else Shop.buy_price(id)
		var row := HBoxContainer.new()
		row.add_child(Icon.make(id, 40))
		row.add_child(W.label("%s · %d koin (punya %d)" % [Game.items[id].name, price, Game.count(id)], 15, 420))
		for n in [1, 5]:
			var amount: int = n
			var b := btn("%s_%d" % [id, amount], ("Jual x%d" if selling else "Beli x%d") % amount, func(): trade(id, amount))
			b.disabled = Game.count(id) < amount if selling else int(Game.s.coins) < price * amount
			row.add_child(b)
		list.add_child(row)
	if list.get_child_count() == 0:
		list.add_child(W.label("Tidak ada barang untuk dijual.", 14, 780))
	scroll.set_deferred("scroll_vertical", offset)
	var close := btn("close", "Tutup", main.menu.close, 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(close)
