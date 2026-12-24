extends Node
## Automatic tidiness check. Opens every screen and popup in both languages on
## three screen shapes and reports every visible control that leaves the screen
## and every one-line text wider than its box.
##   godot --headless --path . res://tests/ui_audit.tscn

const SIZES := [Vector2i(720, 1280), Vector2i(720, 1600), Vector2i(720, 1000)]
var bad := 0
var seen := {}
var checked := 0


func _ready() -> void:
	GameState.reset_progress()
	GameState.level = 30
	GameState.best_level = 30
	GameState.coins = 128450
	GameState.gears = 312
	GameState.stars_total = 188
	GameState.star_chest = 11
	GameState.seen["intro"] = true
	for lang in ["fa", "en"]:
		Loc.set_lang(lang)
		UIKit.reset()
		for sz: Vector2i in SIZES:
			UIKit.test_insets = Vector2(66, 30) if sz.y >= 1500 else Vector2.ZERO
			await _menu(sz, lang)
			for sc in ["workshop", "arsenal", "shop"]:
				var n := await _open("res://scenes/%s.tscn" % sc, sz)
				_check(n, "%s %s %dx%d" % [sc, lang, sz.x, sz.y], sz)
				n.get_parent().queue_free()
			await _map(sz, lang)
			await _flight(sz, lang)
	var real := bad
	await _self_test()
	print("UI AUDIT: %d problem(s), %d controls checked, self-test %s" % [real, checked, "ok" if bad == real + 2 else "BROKEN"])
	bad = real
	get_tree().quit(1 if bad > 0 else 0)


func _open(path: String, sz: Vector2i) -> Node:
	var sv := SubViewport.new()
	sv.size = sz
	add_child(sv)
	var n: Node = load(path).instantiate()
	sv.add_child(n)
	for i in 12:
		await get_tree().process_frame
	return n


func _menu(sz: Vector2i, lang: String) -> void:
	var m := await _open("res://scenes/menu.tscn", sz)
	_check(m, "menu %s %dx%d" % [lang, sz.x, sz.y], sz)
	for f in ["_open_settings", "_open_missions", "_open_daily", "_open_event", "_open_spin", "_open_chest"]:
		m.call(f)
		for i in 8:
			await get_tree().process_frame
		_check(m, "menu%s %s %dx%d" % [f, lang, sz.x, sz.y], sz)
		m.call("_close_modal")
		await get_tree().process_frame
	m.get_parent().queue_free()


func _map(sz: Vector2i, lang: String) -> void:
	var m := await _open("res://scenes/rally_map.tscn", sz)
	_check(m, "map %s %dx%d" % [lang, sz.x, sz.y], sz)
	for lv in [30, 24, 3]:
		m._sheet_hard = lv == 3
		m._open_sheet(lv)
		for i in 6:
			await get_tree().process_frame
		_check(m, "map sheet %d %s %dx%d" % [lv, lang, sz.x, sz.y], sz)
	m.get_parent().queue_free()


func _flight(sz: Vector2i, lang: String) -> void:
	GameState.play_level = 20
	var g := await _open("res://scenes/flight.tscn", sz)
	g.bot = true
	g.start()
	g._start_boss()
	for i in 10:
		await get_tree().process_frame
	_check(g, "flight boss %s %dx%d" % [lang, sz.x, sz.y], sz)
	g._toggle_pause()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(g, "flight pause %s %dx%d" % [lang, sz.x, sz.y], sz)
	g._toggle_pause()
	g._win()
	for i in 10:
		await get_tree().process_frame
	_check(g, "flight win %s %dx%d" % [lang, sz.x, sz.y], sz)
	g.get_parent().queue_free()
	GameState.play_level = -1
	await get_tree().process_frame


func _check(root: Node, where: String, sz: Vector2i) -> void:
	var screen := Rect2(Vector2(-3, -3), Vector2(sz) + Vector2(6, 6))
	for c in root.find_children("*", "Control", true, false):
		var k := c as Control
		if not k.is_visible_in_tree() or k.modulate.a < 0.05:
			continue
		if not (k is Label or k is Button):
			continue
		checked += 1
		var in_scroll := false
		var p := k.get_parent()
		while p != null and p != root:
			in_scroll = in_scroll or p is ScrollContainer
			p = p.get_parent()
		var r := k.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, k.size)
		var txt := str(k.get("text"))
		if (k is Label and txt == ""):
			continue
		var out := r.position.x < screen.position.x or r.end.x > screen.end.x
		if not in_scroll:
			out = out or r.position.y < screen.position.y or r.end.y > screen.end.y
		if out:
			_say(where, "OFF SCREEN", k, txt, "%s of %s" % [r, sz])
		if txt != "":
			var fs := k.get_theme_font_size("font_size")
			var f := k.get_theme_font("font")
			var wraps := k is Label and (k as Label).autowrap_mode != TextServer.AUTOWRAP_OFF
			if not wraps:
				var need := 0.0
				for line in txt.split("\n"):
					need = maxf(need, f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
				var room := k.size.x
				if k is Button:
					var sb := k.get_theme_stylebox("normal")
					room -= sb.content_margin_left + sb.content_margin_right if sb != null else 0.0
				if need > room + 2.0:
					_say(where, "TEXT TOO WIDE", k, txt, "%d > %d" % [need, room])
			elif k.size.y + 2.0 < (k as Label).get_line_count() * (k as Label).get_line_height():
				_say(where, "TEXT TOO TALL", k, txt, "%d lines" % (k as Label).get_line_count())


func _say(where: String, what: String, k: Control, txt: String, how: String) -> void:
	bad += 1
	var id := where.get_slice(" ", 0) + what + txt
	if seen.has(id):
		return
	seen[id] = true
	print("  [%s] %s: \"%s\" (%s) %s" % [where, what, txt.replace("\n", " / "), k.get_class(), how])


## Two deliberate mistakes: the checker must catch both, or its "0" means nothing.
func _self_test() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(720, 1280)
	add_child(sv)
	var root := Control.new()
	sv.add_child(root)
	var a := UIKit.label("off screen", 30)
	a.position = Vector2(690, 100)
	root.add_child(a)
	var b := UIKit.label("much too wide for its box", 40)
	b.clip_text = true
	b.position = Vector2(100, 200)
	root.add_child(b)
	await get_tree().process_frame
	b.size = Vector2(60, 50)
	_check(root, "self-test", Vector2i(720, 1280))

