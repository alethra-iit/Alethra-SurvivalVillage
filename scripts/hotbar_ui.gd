class_name HotbarUI
extends Control
# Slot 1x6 di bawah tengah layar: lima slot bebas dan satu slot senjata.
# Hanya tampilan; isinya diatur lewat layar tas.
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

func _draw() -> void:
	for n in Bag.HOTBAR:
		var i := Bag.SIZE + n
		var r := slot_rect(n)
		SlotArt.cell(self, r, i)
		if bag.slots[i] != null:
			SlotArt.stack(self, bag.slots[i], r)
		SlotArt.tag(self, r, i)
