extends Node2D
# Ledakan serangan area bos, digambar di lapisan tanah supaya selalu di bawah pemain.
# z_index sama dengan tanah (-1); posisi y sangat besar agar urutan y-sort jatuh sesudah tanah.
const SORT := Vector2(0, 100000)
var enemies

func _init() -> void:
	z_index = -1
	position = SORT

func _process(_delta) -> void:
	queue_redraw()

func _draw() -> void:
	var e = enemies.boss()
	if e == null: return
	draw_set_transform(-SORT)  # gambar dalam koordinat dunia
	_area(e)

# Serangan area bos: ledakan di lingkaran hantaman dan di sepanjang cincin.
func _area(e) -> void:
	if e.burst_t > 0.0:
		var t: float = 1.0 - e.burst_t / e.BURST
		var at: Vector2 = e.burst_at
		var reach := float(e.d.boss.slam_radius)
		var crystal: bool = e.kind == "crystal_golem"
		var col := Color(0.45, 0.85, 0.98) if crystal else Color(0.82, 0.35, 1.0)
		var fade := 1.0 - t * t
		draw_circle(at, reach * minf(1.0, 0.4 + t * 1.5), Color(col, 0.35 * fade))
		draw_arc(at, reach * minf(1.0, 0.3 + t * 2.0), 0, TAU, 48, Color(1, 1, 1, fade), 4.0)
		_spike(at, t, col, 2.0)
		for i in 6: _spike(at + Vector2.from_angle(i * TAU / 6.0) * reach * 0.42, t, col, 1.2)
		for i in 11: _spike(at + Vector2.from_angle(i * TAU / 11.0 + 0.3) * reach * 0.8, t, col, 1.0)
	var left = e.get("wave_t")
	if left != null and left > 0.0:
		var t: float = 1.0 - left / e.BURST
		var at: Vector2 = e.wave_at
		var inner := float(e.d.boss.ring_inner)
		var outer := float(e.d.boss.ring_outer)
		var fade := 1.0 - t * t
		draw_arc(at, (inner + outer) / 2.0, 0, TAU, 64, Color(0.75, 0.3, 1.0, 0.35 * fade), outer - inner)
		draw_arc(at, lerpf(inner, outer, minf(1.0, t * 1.8)), 0, TAU, 64, Color(0.9, 1.0, 0.95, fade), 5.0)
		for ring in 3:  # letusan hanya di dalam daerah berbahaya
			var radius := lerpf(inner + 14.0, outer - 14.0, ring / 2.0)
			var count := 10 + ring * 7
			for i in count:
				_spike(at + Vector2.from_angle(i * TAU / count + ring * 0.4) * radius, t, Color(0.82, 0.35, 1.0), 1.0)

# Satu duri energi yang mencuat dari tanah.
func _spike(at: Vector2, t: float, col: Color, k: float) -> void:
	var fade := 1.0 - t * t
	var h := sin(PI * minf(1.0, t * 1.15 + 0.12)) * 24.0 * k
	var shape := PackedVector2Array([at + Vector2(-8 * k, 0), at + Vector2(0, -h - 1.0), at + Vector2(8 * k, 0)])
	draw_colored_polygon(shape, Color(col, fade))
	shape.append(shape[0])
	draw_polyline(shape, Color(0.1, 0.05, 0.2, fade), 2.0)
	draw_line(at, at + Vector2(0, -h), Color(0.96, 1.0, 1.0, fade), 2.0)
