class_name InventoryUI
extends Control
# Layar tas. Ketuk slot lalu ketuk tujuan, atau seret langsung.
# Sentuhan ditangani sendiri; selama terbuka tidak diteruskan ke kontrol di bawahnya.
signal closed
const COLS := 6
const CELL := 100.0
const GAP := 10.0
const PANEL := Vector2(698, 644)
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

func setup(items: Bag) -> void:
	bag = items
	bag.changed.connect(queue_redraw)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	hide()

func open() -> void:
	selected = NONE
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
	var at := panel_rect().position + Vector2(24, 92)
	return Rect2(at + Vector2(i % COLS, i / COLS) * (CELL + GAP), Vector2(CELL, CELL))

func button_rect(id: int) -> Rect2:
	var p := panel_rect()
	match id:
		CLOSE:
			return Rect2(p.position + Vector2(PANEL.x - 100, 12), Vector2(76, 68))
		SPLIT:
			return Rect2(p.end - Vector2(364, 96), Vector2(164, 76))
	return Rect2(p.end - Vector2(188, 96), Vector2(164, 76))

func hit(at: Vector2) -> int:
	for id: int in [CLOSE, SPLIT, TIDY]:
		if button_rect(id).has_point(at):
			return id
	for i in Bag.SIZE:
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
			bag.move(from, on)
			selected = NONE
			State.save()
		return
	if on != from: # jari bergeser ke luar sasaran: batal
		return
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
				bag.move(selected, on)
				State.save()
			selected = NONE

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and visible:
		close()
	elif what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		cancel()

# --- gambar ---

func box(r: Rect2, fill: String, light: String, dark: String) -> void:
	draw_rect(r.grow(4), Color("3f2718"))
	draw_rect(r, Color(dark))
	draw_rect(Rect2(r.position, r.size - Vector2(4, 4)), Color(light))
	draw_rect(r.grow(-4), Color(fill))

func write(text: String, r: Rect2, px: int, align := HORIZONTAL_ALIGNMENT_CENTER, color := Color("fff4d6")) -> void:
	var font := ThemeDB.fallback_font
	var base := Vector2(r.position.x, r.get_center().y + (font.get_ascent(px) - font.get_descent(px)) / 2.0)
	draw_string_outline(font, base, text, align, r.size.x, px, 8, Color("4a3040"))
	draw_string(font, base, text, align, r.size.x, px, color)

func stack(s: Array, r: Rect2) -> void:
	if Art.KINDS.has(s[0]):
		var tex := Art.get_tex(s[0])
		var big := tex.get_size() * 2.0
		draw_texture_rect(tex, Rect2((r.get_center() - big / 2.0 - Vector2(0, 8)).floor(), big), false)
	write(str(s[1]), Rect2(r.position + Vector2(0, r.size.y - 36), Vector2(r.size.x - 8, 32)), 28, HORIZONTAL_ALIGNMENT_RIGHT)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.07, 0.12, 0.6))
	var p := panel_rect()
	box(p, "8d5f36", "bd8a4c", "5c3a24")
	write("Tas", Rect2(p.position + Vector2(24, 14), Vector2(200, 64)), 40, HORIZONTAL_ALIGNMENT_LEFT)
	write("%d/%d slot" % [bag.used(), Bag.SIZE], Rect2(p.position + Vector2(130, 14), Vector2(220, 64)), 24, HORIZONTAL_ALIGNMENT_LEFT)
	for i in Bag.SIZE:
		var r := slot_rect(i)
		box(r, "e2cb97", "c2a673", "f1dfb0") # cekung: terang di kanan bawah
		if i == selected or (dragging and i == hit(drag_at)):
			draw_rect(r.grow(1), Color("f7b83c"), false, 6.0)
		if bag.slots[i] != null and not (dragging and i == pressed_on):
			stack(bag.slots[i], r)

	var info := "Ketuk atau seret item"
	if selected != NONE and bag.slots[selected] != null:
		var name: String = bag.slots[selected][0]
		info = "%s (total %d)" % [Bag.NAMES.get(name, name), bag.total(name)]
	write(info, Rect2(p.position + Vector2(24, PANEL.y - 90), Vector2(300, 64)), 24, HORIZONTAL_ALIGNMENT_LEFT)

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
		stack(bag.slots[pressed_on], Rect2(drag_at - Vector2(CELL / 2.0, CELL), Vector2(CELL, CELL)))
