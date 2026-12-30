extends Node2D
# Satu lapisan gambar. Posisi y node = kunci urutan depan/belakang (y-sort);
# isinya tetap digambar memakai koordinat dunia.
var painter: Callable

func _draw():
	if not painter.is_valid(): return
	draw_set_transform(-position)
	painter.call(self)
