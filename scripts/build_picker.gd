extends PanelContainer
const Style = preload("res://scripts/character/style.gd")
# Popup BANGUN: grid 2 baris bergambar. Ketuk kotak = bangunan terpilih (pratinjau di depan pemain).
# Ketuk di luar popup atau X = batal.
const W = preload("res://scripts/menu/widgets.gd")
const Art = preload("res://scripts/world/art.gd")
const Sprites = preload("res://scripts/art/sprites.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Icon = preload("res://scripts/inventory/icon.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const CELL := Vector2(100, 116)
const COLS := 8
const VIEW_H := 300.0  # dua baris lebih sedikit: baris berikutnya mengintip

var main
var cells := {}  # id -> Button
var opened := 0
var armed := false
var grids := []  # [bangunan, hiasan]
var tabs := []
var scroll: ScrollContainer

func _ready():
	opened = Time.get_ticks_msec()
	add_theme_stylebox_override("panel", Style.box("panel_gold", 14))
	var v := VBoxContainer.new()
	add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var title := W.label("Pilih bangunan", 18, 0)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var move := W.button("Pindah Bangunan", pick_move)
	move.custom_minimum_size = Vector2(170, 40)
	move.disabled = not Game.s.things.any(func(t): return Game.buildings.has(t.k) and not t.get("ruined", false))
	head.add_child(move)
	var x := W.button("X", cancel)
	x.custom_minimum_size = Vector2(52, 40)
	head.add_child(x)
	var bar := HBoxContainer.new()
	v.add_child(bar)
	# Geser ke atas/bawah (jari, roda tetikus, atau bilah gulir) bila barisnya banyak.
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(COLS * CELL.x + (COLS - 1) * 6 + 16, VIEW_H)
	scroll.scroll_deadzone = 12  # ketukan yang sedikit bergoyang tetap memilih
	v.add_child(scroll)
	var pages := VBoxContainer.new()
	scroll.add_child(pages)
	for i in 2:
		var ids: Array = Game.buildings.keys().filter(func(id): return Game.buildings[id].get("deco", false) == (i == 1))
		var tab := W.button(["Bangunan", "Hiasan"][i], show_tab.bind(i))
		tab.custom_minimum_size = Vector2(130, 36)
		bar.add_child(tab)
		tabs.append(tab)
		var grid := GridContainer.new()
		grid.columns = COLS
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		pages.add_child(grid)
		grids.append(grid)
		for id in ids:
			var b := cell(id)
			b.mouse_filter = Control.MOUSE_FILTER_PASS  # geseran di atas kotak ikut menggulir
			cells[id] = b
			grid.add_child(b)
	show_tab(0)
	main.menu.shade.gui_input.connect(outside)

func show_tab(i: int) -> void:
	for n in 2:
		grids[n].visible = n == i
		Style.tab(tabs[n], n == i)
	scroll.scroll_vertical = 0

func box(fill: Color, edge: Color, margin := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(2)
	s.set_corner_radius_all(6)
	s.set_content_margin_all(margin)
	return s

func cell(id: String) -> Button:
	var data: Dictionary = Game.buildings[id]
	var b := Button.new()
	b.custom_minimum_size = CELL
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = true
	for state in ["normal", "hover"]: b.add_theme_stylebox_override(state, Style.box("btn_item", 0))
	b.add_theme_stylebox_override("pressed", box(Color(1, 1, 1, 0.2), Color("ffd94a")))
	var art := Control.new()
	art.size = Vector2(CELL.x, 76)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.draw.connect(func(): paint(art, id))
	b.add_child(art)
	var name_label := W.label(str(data.name), 11, int(CELL.x))
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.position = Vector2(0, 76)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(name_label)
	var costs := HBoxContainer.new()
	costs.alignment = BoxContainer.ALIGNMENT_CENTER
	costs.position = Vector2(0, 94)
	costs.size = Vector2(CELL.x, 18)
	costs.add_theme_constant_override("separation", 1)
	costs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in data.cost:
		var icon = Icon.make(k, 18)
		icon.custom_minimum_size = Vector2(18, 18)
		costs.add_child(icon)
		var n := Label.new()
		n.text = str(int(data.cost[k]))
		n.add_theme_font_size_override("font_size", 11)
		if Game.count(k) < int(data.cost[k]): n.add_theme_color_override("font_color", Color("ff6b5a"))
		costs.add_child(n)
	b.add_child(costs)
	# Bahan kurang: seluruh kotak diredupkan (masih bisa dipilih untuk pratinjau).
	if data.cost.keys().any(func(k): return Game.count(k) < int(data.cost[k])):
		b.modulate = Color(0.55, 0.55, 0.6, 0.6)
	b.pressed.connect(func(): choose(id))
	return b

func paint(c: Control, id: String) -> void:
	var p := Vector2(CELL.x / 2, 50)
	var t := {"k": id, "level": 1, "hp": Game.buildings[id].hp, "rotation": 0}
	if id == "farm":
		c.draw_rect(Rect2(p - Vector2(24, 24), Vector2(48, 48)), Color("6b4a2c"))
		for i in 4: c.draw_rect(Rect2(p + Vector2(-22, -20 + i * 12), Vector2(44, 4)), Color("4a3220"))
		Sprites.crop(c, "wheat", 2, p)
	elif Art.Decor.is_deco(id):
		var area: Rect2 = Art.Decor.art(id, Vector2.ZERO)
		var k := minf(1.0, minf(72.0 / area.size.y, 92.0 / area.size.x))
		c.draw_set_transform(Vector2(CELL.x / 2, 38) - area.get_center() * k, 0, Vector2(k, k))
		Art.Decor.paint(c, Art.Decor.piece(id, Vector2.ZERO))
		c.draw_set_transform(Vector2.ZERO)
	elif Solid.is_wall(id): Art.Defense.wall_piece(c, t, p, Solid.E | Solid.W, 0, 32)
	elif id == "gapura":
		c.draw_set_transform(Vector2(CELL.x / 2, 56), 0, Vector2(0.55, 0.55))
		Art.Gapura.door(c, {"k": id, "x": 0, "y": 0})
		for s in [-60.0, 60.0]: Art.Defense.village_gate(c, Vector2(s, 0), 0)
		c.draw_set_transform(Vector2.ZERO)
	elif id == "gate": Art.Defense.gate_piece(c, t, p, false, 0, 40)
	elif Sprites.BIG.has(id):
		var cell: Vector2 = Sprites.BIG[id].get_size()
		var wide := 78.0 * cell.x / cell.y
		c.draw_texture_rect(Sprites.BIG[id], Rect2(p.x - wide / 2.0, -1, wide, 78), false)
	elif Art.Chest.KINDS.has(id): Art.Chest.paint(c, p, false, Color.WHITE, id)
	else: Sprites.prop(c, id, p)

func choose(id: String) -> void:
	BuildingSystem.begin_build(main.world, id)
	main.menu.close()
	main.hud.queue_redraw()

func pick_move() -> void:
	main.world.begin_pick()
	main.menu.close()
	main.hud.queue_redraw()

func cancel() -> void:
	main.world.build = ""
	main.menu.close()
	main.hud.queue_redraw()

# Jeda 250 ms: sentuhan yang membuka popup tidak boleh langsung menutupnya.
func outside(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	if e.pressed: armed = Time.get_ticks_msec() - opened > 250
	elif armed and main.menu.screen == "buildings": cancel()
