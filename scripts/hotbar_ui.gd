class_name HotbarUI
extends Control
# Slot 1x6 di bawah tengah layar: lima slot bebas dan satu slot senjata.
# Ketuk slot 1-5 untuk memakai isinya; isinya diatur lewat layar tas.
const CELL := 80.0
const GAP := 8.0
const BOTTOM := 16.0
var bag: Bag

func setup(items: Bag) -> void:
	bag = items
	bag.changed.connect(queue_redraw)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func slot_rect(n: int) -> Rect2:
	var width := Bag.HOTBAR * CELL + (Bag.HOTBAR - 1) * GAP
	var at := Vector2((size.x - width) / 2.0, size.y - CELL - BOTTOM).floor()
	return Rect2(at + Vector2(n * (CELL + GAP), 0), Vector2(CELL, CELL))

func choose(n: int) -> void:
	bag.choose(n)
	State.save()

func _input(e: InputEvent) -> void:
	if not (e is InputEventScreenTouch and e.pressed and is_visible_in_tree()):
		return
	var at: Vector2 = make_input_local(e).position
	for n in Bag.HOTBAR - 1:
		if slot_rect(n).grow(GAP / 2.0).has_point(at):
			choose(n)
			get_viewport().set_input_as_handled() # joystick tidak ikut terpicu
			return

func _draw() -> void:
	for n in Bag.HOTBAR:
		var i := Bag.SIZE + n
		var r := slot_rect(n)
		SlotArt.cell(self, r, i)
		if n == bag.hand:
			draw_rect(r.grow(1), Color("f7b83c"), false, 6.0)
		if bag.slots[i] != null:
			SlotArt.stack(self, bag.slots[i], r)
		SlotArt.tag(self, r, i)
