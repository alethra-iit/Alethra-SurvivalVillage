class_name Night
extends CanvasLayer
# Siang-malam: satu lapisan warna (kali) di atas dunia 3D, di bawah tombol.
# Sprite dan ground tidak memakai lampu 3D, jadi satu lapisan ini mewarnai semuanya.
const MAX_SPOTS := 16
const DARK := Color(0.42, 0.48, 0.74)
# [jam, warna]
const KEYS := [[0.0, DARK], [5.0, DARK], [6.0, Color(0.95, 0.76, 0.7)], [7.5, Color.WHITE],
	[16.5, Color.WHITE], [18.0, Color(1.0, 0.76, 0.56)], [19.5, DARK], [24.0, DARK]]
var rect := ColorRect.new()
var mat := ShaderMaterial.new()

func _ready() -> void:
	layer = 0
	mat.shader = preload("res://scripts/night.gdshader")
	rect.material = mat
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.hide()

static func tint(hour: float) -> Color:
	for i in range(1, KEYS.size()):
		if hour <= KEYS[i][0]:
			var a: Array = KEYS[i - 1]
			return (a[1] as Color).lerp(KEYS[i][1], (hour - a[0]) / (KEYS[i][0] - a[0]))
	return DARK

# Kekuatan bayangan jatuh benda diam: memudar saat senja, hilang sejak sekitar 18.30.
static func shadows(hour: float) -> float:
	return clampf((tint(hour).get_luminance() - 0.7) / 0.2, 0.0, 1.0)

# Cahaya hangat dari lampu, jendela rumah, dan lentera kecil pemain.
func update(hour: float, cam: Camera3D, world: World, player: Vector3) -> void:
	var color := tint(hour)
	rect.visible = color != Color.WHITE # siang: tanpa biaya gambar
	if not rect.visible:
		return
	var dark := clampf((1.0 - color.get_luminance()) / 0.5, 0.0, 1.0)
	var view := get_viewport().get_visible_rect().size
	var right := cam.global_basis.x
	var up := cam.global_basis.y
	var spots: Array[Vector4] = []
	for l: Array in [[player, Vector2(0, 0.7), 2.4, 0.6]] + world.lights:
		var at: Vector3 = l[0] + right * l[1].x + up * l[1].y
		if cam.is_position_behind(at):
			continue
		var p := cam.unproject_position(at)
		var r := p.distance_to(cam.unproject_position(at + right * l[2]))
		if Rect2(Vector2.ZERO, view).grow(r).has_point(p) and spots.size() < MAX_SPOTS:
			spots.append(Vector4(p.x, p.y, r, l[3] * dark))
	var count := spots.size()
	spots.resize(MAX_SPOTS)
	mat.set_shader_parameter("tint", Vector3(color.r, color.g, color.b))
	mat.set_shader_parameter("view", view)
	mat.set_shader_parameter("spots", spots)
	mat.set_shader_parameter("count", count)
