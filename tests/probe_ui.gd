extends Node

func _ready() -> void:
	var f := FileAccess.open("res://tests/ui_probe.txt", FileAccess.WRITE)
	var node = load("res://scenes/menu.tscn").instantiate()
	add_child(node)
	await get_tree().process_frame
	await get_tree().process_frame
	var ui: Control = node.ui
	f.store_line("viewport=%s" % get_viewport().get_visible_rect().size)
	f.store_line("ui rect=%s pos=%s size=%s anchors=(%.2f,%.2f,%.2f,%.2f)" % [
		ui.get_global_rect(), ui.position, ui.size,
		ui.anchor_left, ui.anchor_top, ui.anchor_right, ui.anchor_bottom])
	for c in ui.get_children():
		var r: Rect2 = c.get_global_rect()
		var extra := ""
		if c is Label:
			extra = " text='%s' align=%d" % [c.text, c.horizontal_alignment]
		elif c is Button:
			extra = " text='%s'" % c.text
		f.store_line("  %-16s %-18s rect=%s%s" % [c.name, c.get_class(), r, extra])
		for cc in c.get_children():
			if cc is Control:
				var s := ""
				if cc is Label:
					s = " text='%s' align=%d" % [cc.text, cc.horizontal_alignment]
				elif cc is Button:
					s = " text='%s'" % cc.text
				f.store_line("      %-14s %-14s rect=%s%s" % [cc.name, cc.get_class(), cc.get_global_rect(), s])
	f.close()
	get_tree().quit()
