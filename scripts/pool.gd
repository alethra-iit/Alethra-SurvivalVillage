extends RefCounted
# Object pool: node dipakai ulang, tidak dibuat/dihapus terus-menerus.
var make: Callable
var parent: Node
var idle = []
var created = 0

func _init(p: Node, factory: Callable):
	parent = p
	make = factory

func take():
	var n = idle.pop_back()
	if n == null:
		n = make.call()
		parent.add_child(n)
		created += 1
	n.visible = true
	return n

func give(n):
	n.visible = false
	if n not in idle: idle.append(n)
