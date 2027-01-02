class_name InventoryUI
extends Control
# Layar tas. Ketuk slot lalu ketuk tujuan, atau seret langsung.
# Sentuhan ditangani sendiri; selama terbuka tidak diteruskan ke kontrol di bawahnya.
signal closed
const COLS := 6
const CELL := 88.0
const GAP := 10.0
const PANEL := Vector2(698, 694)
const GRID := Vector2(60, 80)
const HOTBAR_Y := 504.0 # di bawah slot tas, dipisah garis
const DRAG_START := 18.0 # geser sejauh ini baru dianggap menyeret, bukan mengetuk
const CLOSE := -2
const SPLIT := -3
const TIDY := -4
const OUTSIDE := -5
const NONE := -1
var bag: Bag
var selected := NONE
var finger := -1
var pressed_on := NONE
var press_at := Vector2.ZERO
var drag_at := Vector2.ZERO
var dragging := false
var warning := ""

func setup(items: Bag) -> void:
	bag = items
	bag.changed.connect(queue_redraw)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	hide()

func open() -> void:
	selected = NONE
	warning = ""
	cancel()
	show()
	get_tree().quit_on_go_back = false # tombol kembali Android menutup tas
	queue_redraw()

func close() -> void:
	cancel()
	hide()
	get_tree().set_deferred("quit_on_go_back", true)
	closed.emit()

func cancel() -> void:
	finger = -1
	pressed_on = NONE
	dragging = false
	queue_redraw()

func panel_rect() -> Rect2:
	return Rect2(((size - PANEL) / 2.0).floor(), PANEL)

func slot_rect(i: int) -> Rect2:
	var at := panel_rect().position + GRID
	var cell := Vector2(i % COLS, i / COLS) * (CELL + GAP)
	if i >= Bag.SIZE:
		cell = Vector2((i - Bag.SIZE) * (CELL + GAP), HOTBAR_Y - GRID.y)
	return Rect2(at + cell, Vector2(CELL, CELL))

func button_rect(id: int) -> Rect2:
	var p := panel_rect()
	match id:
		CLOSE:
			return Rect2(p.position + Vector2(PANEL.x - 100, 10), Vector2(76, 60))
		SPLIT:
			return Rect2(p.end - Vector2(364, 82), Vector2(164, 66))
	return Rect2(p.end - Vector2(188, 82), Vector2(164, 66))

func hit(at: Vector2) -> int:
	for id: int in [CLOSE, SPLIT, TIDY]:
		if button_rect(id).has_point(at):
			return id
	for i in Bag.ALL:
		# Celah antarslot ikut dihitung agar jari tidak mudah meleset.
		if slot_rect(i).grow(GAP / 2.0).has_point(at):
			return i
	return NONE if panel_rect().has_point(at) else OUTSIDE

func _input(e: InputEvent) -> void:
	if not visible:
		return
	if e is InputEventScreenTouch:
		get_viewport().set_input_as_handled()
		var at: Vector2 = make_input_local(e).position
		if e.pressed:
			# Hanya satu jari yang diikuti. Indeks sama = kejadian lepas hilang.
			if finger == -1 or finger == e.index:
				finger = e.index
				pressed_on = hit(at)
				press_at = at
				dragging = false
				queue_redraw()
		elif e.index == finger:
			if e.canceled:
				cancel()
			else:
				release(hit(at))
	elif e is InputEventScreenDrag:
		get_viewport().set_input_as_handled()
		if e.index != finger:
			return
		drag_at = make_input_local(e).position
		if pressed_on >= 0 and bag.slots[pressed_on] != null and drag_at.distance_to(press_at) > DRAG_START:
			dragging = true
		queue_redraw()

func release(on: int) -> void:
	var from := pressed_on
	var was_dragging := dragging
	cancel()
	if was_dragging:
		if on >= 0 and on != from:
			try_move(from, on)
			selected = NONE
		return
	if on != from: # jari bergeser ke luar sasaran: batal
		return
	warning = ""
	if on == CLOSE or on == OUTSIDE:
		close()
	elif on == SPLIT:
		if bag.can_split(selected):
			bag.split(selected)
			selected = NONE
			State.save()
	elif on == TIDY:
		bag.tidy()
		selected = NONE
		State.save()
	elif on >= 0:
		if selected == NONE:
			selected = on if bag.slots[on] != null else NONE
		else:
			if selected != on:
				try_move(selected, on)
			selected = NONE

# false = ditolak karena slot senjata hanya untuk senjata.
func try_move(from: int, to: int) -> bool:
	warning = ""
	if not bag.can_move(from, to):
		warning = "Khusus senjata"
		queue_redraw()
		return false
	bag.move(from, to)
	State.save()
	return true

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and visible:
		close()
	elif what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		cancel()

# --- gambar ---

func box(r: Rect2, fill: String, light: String, dark: String) -> void:
	SlotArt.box(self, r, fill, light, dark)

func write(text: String, r: Rect2, px: int, align := HORIZONTAL_ALIGNMENT_CENTER, color := Color("fff4d6")) -> void:
	SlotArt.write(self, text, r, px, align, color)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.07, 0.12, 0.6))
	var p := panel_rect()
	box(p, "8d5f36", "bd8a4c", "5c3a24")
	write("Tas", Rect2(p.position + Vector2(24, 14), Vector2(200, 64)), 40, HORIZONTAL_ALIGNMENT_LEFT)
	write("%d/%d slot" % [bag.used(), Bag.SIZE], Rect2(p.position + Vector2(130, 14), Vector2(220, 64)), 24, HORIZONTAL_ALIGNMENT_LEFT)
	# Pemisah antara slot tas dan slot cepat.
	var line := p.position + Vector2(24, HOTBAR_Y - 34)
	draw_rect(Rect2(line, Vector2(PANEL.x - 48, 4)), Color("5c3a24"))
	draw_rect(Rect2(line + Vector2(0, 4), Vector2(PANEL.x - 48, 2)), Color("dcae6a"))
	write("Slot cepat", Rect2(p.position + Vector2(GRID.x, HOTBAR_Y - 28), Vector2(240, 24)), 22, HORIZONTAL_ALIGNMENT_LEFT)
	for i in Bag.ALL:
		var r := slot_rect(i)
		SlotArt.cell(self, r, i)
		var aimed := dragging and i == hit(drag_at) and bag.can_move(pressed_on, i)
		if i == selected or aimed:
			draw_rect(r.grow(1), Color("f7b83c"), false, 6.0)
		if bag.slots[i] != null and not (dragging and i == pressed_on):
			SlotArt.stack(self, bag.slots[i], r)
		SlotArt.tag(self, r, i)

	var info := "Ketuk atau seret item"
	if selected != NONE and bag.slots[selected] != null:
		var name: String = bag.slots[selected][0]
		info = Bag.NAMES.get(name, name)
		if not name in Bag.WEAPONS:
			info += " (total %d)" % bag.total(name)
	if warning != "":
		info = warning
	write(info, Rect2(p.position + Vector2(24, PANEL.y - 82), Vector2(300, 66)), 24, HORIZONTAL_ALIGNMENT_LEFT)

	for b: Array in [[CLOSE, "X", true], [SPLIT, "Bagi dua", bag.can_split(selected)], [TIDY, "Rapikan", bag.used() > 0]]:
		var r := button_rect(b[0])
		var on: bool = b[2]
		if finger != -1 and pressed_on == b[0]:
			box(r, "dcae6a", "5c3a24", "f1dfb0")
		elif b[0] == CLOSE:
			box(r, "b8502f", "e98f52", "953a26")
		else:
			box(r, "bd8a4c" if on else "7d7566", "dcae6a" if on else "a39a86", "5c3a24")
		write(b[1], r, 30, HORIZONTAL_ALIGNMENT_CENTER, Color("fff4d6") if on else Color("c4bba2"))

	if dragging: # di atas jari agar tetap terlihat
		SlotArt.stack(self, bag.slots[pressed_on], Rect2(drag_at - Vector2(CELL / 2.0, CELL), Vector2(CELL, CELL)))
