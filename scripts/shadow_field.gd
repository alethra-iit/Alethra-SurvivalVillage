class_name ShadowField
# Bayangan benda diam seluruh dunia: satu ShadowMask per chunk yang memang berisi benda.
var masks := {} # Vector2i -> ShadowMask
var materials := {} # Vector2i -> material ground chunk
var items := {} # id -> Array[Vector2i] chunk yang terkena
var next := 0

func count() -> int:
	return next

func watch(c: Vector2i, mat: ShaderMaterial) -> void:
	materials[c] = mat
	mat.set_shader_parameter("shadow_origin", Vector2(c * Terrain.CHUNK))
	mat.set_shader_parameter("shadow_size", float(Terrain.CHUNK))
	if masks.has(c):
		mat.set_shader_parameter("shadow_tex", masks[c].texture)

func add(tex: Texture2D, at: Vector3) -> int:
	var s := ShadowMask.stamp(tex)
	var corner: Vector2i = Vector2i((Vector2(at.x, at.z) * ShadowMask.RES).round()) + s.rect.position
	var id := next
	next += 1
	items[id] = []
	var lo := Vector2i((Vector2(corner) / ShadowMask.SIDE).floor())
	var hi := Vector2i((Vector2(corner + s.rect.size) / ShadowMask.SIDE).floor())
	for y in range(lo.y, hi.y + 1):
		for x in range(lo.x, hi.x + 1):
			var c := Vector2i(x, y)
			if not masks.has(c):
				masks[c] = ShadowMask.new()
				if materials.has(c):
					materials[c].set_shader_parameter("shadow_tex", masks[c].texture)
			masks[c].add(id, s, corner - c * ShadowMask.SIDE)
			items[id].append(c)
	return id

func hide(id: int, off: bool) -> void:
	for c: Vector2i in items.get(id, []):
		masks[c].hide(id, off)

func remove(id: int) -> void:
	for c: Vector2i in items.get(id, []):
		masks[c].remove(id)
	items.erase(id)

func refresh() -> void:
	for c: Vector2i in masks.keys():
		var m: ShadowMask = masks[c]
		m.refresh()
		if m.stamps.is_empty(): # chunk sudah dilepas: bebaskan memorinya
			masks.erase(c)
			if materials.has(c):
				materials[c].set_shader_parameter("shadow_tex", null)
