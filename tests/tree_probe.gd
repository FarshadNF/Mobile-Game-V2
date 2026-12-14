extends Node

var out: FileAccess

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var which := "main" if args.size() == 0 else args[0]
	out = FileAccess.open("res://tests/tree_probe.txt", FileAccess.WRITE)
	var node = load("res://scenes/%s.tscn" % which).instantiate()
	add_child(node)
	await get_tree().process_frame
	await get_tree().process_frame
	if which == "main":
		node.charging = true
		node.charge = 0.85
		node._launch()
		for i in 30:
			await get_tree().process_frame
	_dump(node, 0)
	out.close()
	get_tree().quit()

func _dump(n: Node, depth: int) -> void:
	for c in n.get_children():
		if c is CanvasLayer:
			out.store_line("%s[CanvasLayer layer=%d]" % ["  ".repeat(depth), c.layer])
			_dump(c, depth + 1)
			continue
		if c is Control:
			var txt := ""
			if c is Label:
				txt = " '" + c.text + "'"
			elif c is Button:
				txt = " '" + c.text + "'"
			out.store_line("%s%s %s vis=%s rect=%s%s" % [
				"  ".repeat(depth), c.get_class(), c.name, c.visible,
				c.get_global_rect(), txt])
		elif c is Node2D:
			out.store_line("%s%s %s pos=%s" % ["  ".repeat(depth), c.get_class(), c.name, c.position])
		_dump(c, depth + 1)
