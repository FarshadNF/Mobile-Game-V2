class_name SquadSky
extends Node2D
## Top-down scrolling terrain + a faster cloud layer for depth.
## Everything is generated from a hash of the row index, so it is endless,
## deterministic and costs no memory.

const INK := Color(0.106, 0.149, 0.286)
const ROW := 180.0

var theme: Dictionary = {}
var view := Vector2(720, 1280)
var offset := 0.0           # total scrolled distance
var _t := 0.0
var clouds := true


func setup(p_theme: Dictionary, p_view: Vector2) -> void:
	theme = p_theme
	view = p_view
	z_index = -50
	queue_redraw()


func scroll(dy: float) -> void:
	offset += dy


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _h(a: int, b: int = 0) -> float:
	var x := (a * 374761393 + b * 668265263) & 0x7fffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0x7fffffff
	return float(x % 100000) / 100000.0


func _row_y(k: int, par: float = 1.0) -> float:
	# screen y of the TOP of row k
	return view.y + offset * par - float(k + 1) * ROW


func _draw() -> void:
	var kind: String = theme.get("kind", "meadow")
	draw_rect(Rect2(Vector2.ZERO, view), theme["ground"])
	var first := int(floor(offset / ROW)) - 1
	var rows := int(ceil(view.y / ROW)) + 2
	# winding road / river across the whole level
	_draw_ribbon(kind)
	for k in range(first, first + rows):
		var y := _row_y(k)
		match kind:
			"meadow": _row_meadow(k, y)
			"desert": _row_desert(k, y)
			"sea": _row_sea(k, y)
			"snow": _row_snow(k, y)
			"city": _row_city(k, y)
			"space": _row_space(k, y)
	if clouds and kind != "space":
		_draw_clouds()


func _ribbon_x(world_y: float) -> float:
	return view.x * 0.5 + sin(world_y * 0.0016) * view.x * 0.28 + sin(world_y * 0.0041) * 40.0


func _draw_ribbon(kind: String) -> void:
	if kind == "sea" or kind == "space":
		return
	var col: Color = theme["water"] if kind == "meadow" or kind == "snow" else theme["road"]
	var pts_l := PackedVector2Array()
	var pts_r := PackedVector2Array()
	var y := -40.0
	while y < view.y + 40.0:
		var wy := offset + (view.y - y)
		var x := _ribbon_x(wy)
		pts_l.append(Vector2(x - 34, y))
		pts_r.append(Vector2(x + 34, y))
		y += 40.0
	var poly := pts_l.duplicate()
	var rev := pts_r.duplicate()
	rev.reverse()
	poly.append_array(rev)
	draw_colored_polygon(poly, col)
	draw_polyline(pts_l, col.darkened(0.2), 4.0)
	draw_polyline(pts_r, col.darkened(0.2), 4.0)
	if kind == "desert" or kind == "city":
		var y2 := fmod(offset, 80.0) - 80.0
		while y2 < view.y:
			var wy2 := offset + (view.y - y2)
			var x2 := _ribbon_x(wy2)
			draw_line(Vector2(x2, y2), Vector2(x2, y2 + 34), Color(1, 1, 1, 0.6), 4.0)
			y2 += 80.0
	else:
		for i in 6:
			var yy := fmod(offset * 1.0 + i * 220.0, view.y + 100.0) - 50.0
			var wy3 := offset + (view.y - yy)
			draw_line(Vector2(_ribbon_x(wy3) - 10, yy), Vector2(_ribbon_x(wy3) + 6, yy), Color(1, 1, 1, 0.45), 3.0)


func _far_from_ribbon(x: float, y: float, gap: float = 70.0) -> bool:
	var wy := offset + (view.y - y)
	return absf(x - _ribbon_x(wy)) > gap


func _tree(p: Vector2, r: float, col: Color) -> void:
	draw_circle(p + Vector2(5, 7), r, Color(0, 0, 0, 0.15))
	draw_circle(p, r, col.darkened(0.25))
	draw_circle(p + Vector2(-r * 0.2, -r * 0.2), r * 0.75, col)
	draw_circle(p + Vector2(-r * 0.35, -r * 0.4), r * 0.3, col.lightened(0.25))


func _house(p: Vector2, s: float, roof: Color) -> void:
	draw_rect(Rect2(p + Vector2(4, 6), Vector2(s, s * 0.8)), Color(0, 0, 0, 0.15))
	draw_rect(Rect2(p, Vector2(s, s * 0.8)), roof)
	draw_rect(Rect2(p + Vector2(0, s * 0.4), Vector2(s, s * 0.4)), roof.darkened(0.2))
	draw_line(p + Vector2(0, s * 0.4), p + Vector2(s, s * 0.4), roof.darkened(0.4), 2.0)


func _row_meadow(k: int, y: float) -> void:
	# field patches
	if _h(k, 1) < 0.55:
		var w := 140.0 + _h(k, 2) * 160.0
		var x := _h(k, 3) * (view.x - w)
		var r := Rect2(x, y + 20, w, ROW - 40)
		draw_rect(r, theme["ground2"])
		for i in int(r.size.y / 16.0):
			draw_line(Vector2(r.position.x, r.position.y + i * 16 + 8), Vector2(r.end.x, r.position.y + i * 16 + 8),
				Color(theme["detail"], 0.35), 3.0)
	for i in 4:
		var px := _h(k, 10 + i) * view.x
		var py := y + _h(k, 20 + i) * ROW
		if _far_from_ribbon(px, py, 60.0):
			if _h(k, 30 + i) < 0.75:
				_tree(Vector2(px, py), 14.0 + _h(k, 40 + i) * 12.0, Color(0.30, 0.62, 0.28))
			else:
				_house(Vector2(px, py), 30.0, Color(0.85, 0.32, 0.28) if i % 2 == 0 else Color(0.95, 0.62, 0.25))


func _row_desert(k: int, y: float) -> void:
	for i in 3:
		var px := _h(k, 10 + i) * view.x
		var py := y + _h(k, 20 + i) * ROW
		var c: Color = theme["ground2"]
		draw_colored_polygon(_ellp(px, py, 70.0, 26.0), c)
		draw_colored_polygon(_ellp(px - 10, py - 6, 50.0, 14.0), (theme["ground"] as Color).lightened(0.12))
	for i in 2:
		var px := _h(k, 50 + i) * view.x
		var py := y + _h(k, 60 + i) * ROW
		if _far_from_ribbon(px, py):
			draw_circle(Vector2(px + 4, py + 6), 9, Color(0, 0, 0, 0.15))
			draw_rect(Rect2(px - 5, py - 16, 10, 32), Color(0.30, 0.60, 0.30))
			draw_rect(Rect2(px - 16, py - 6, 32, 8), Color(0.30, 0.60, 0.30))


func _row_sea(k: int, y: float) -> void:
	for i in 5:
		var px := fmod(_h(k, 10 + i) * view.x + _t * 12.0, view.x)
		var py := y + _h(k, 20 + i) * ROW
		draw_arc(Vector2(px, py), 12, PI * 1.15, PI * 1.85, 6, Color(1, 1, 1, 0.45), 3.0)
	if _h(k, 5) < 0.35:
		var px2 := 60.0 + _h(k, 6) * (view.x - 120.0)
		var py2 := y + ROW * 0.5
		draw_colored_polygon(_ellp(px2, py2, 62, 40), Color(0.96, 0.86, 0.55))
		draw_colored_polygon(_ellp(px2, py2, 48, 28), Color(0.45, 0.78, 0.36))
		_tree(Vector2(px2 - 10, py2 - 4), 12, Color(0.25, 0.60, 0.30))
	elif _h(k, 7) < 0.3:
		var bx := _h(k, 8) * view.x
		var by := y + ROW * 0.4
		draw_colored_polygon(PackedVector2Array([Vector2(bx - 10, by - 20), Vector2(bx + 10, by - 20),
			Vector2(bx + 8, by + 16), Vector2(bx, by + 24), Vector2(bx - 8, by + 16)]), Color(0.95, 0.4, 0.3))
		draw_line(Vector2(bx, by + 24), Vector2(bx, by + 70), Color(1, 1, 1, 0.4), 6.0)


func _row_snow(k: int, y: float) -> void:
	for i in 5:
		var px := _h(k, 10 + i) * view.x
		var py := y + _h(k, 20 + i) * ROW
		if _far_from_ribbon(px, py, 60.0):
			var r := 14.0 + _h(k, 30 + i) * 10.0
			draw_circle(Vector2(px + 5, py + 7), r, Color(0, 0, 0, 0.12))
			for j in 3:
				var rr := r * (1.0 - j * 0.28)
				draw_colored_polygon(_starp(px, py, rr, 6), Color(0.20, 0.45, 0.35).lightened(j * 0.08))
			draw_circle(Vector2(px, py), r * 0.18, Color(1, 1, 1, 0.9))


func _row_city(k: int, y: float) -> void:
	for i in 3:
		var w := 90.0 + _h(k, 10 + i) * 80.0
		var h := 60.0 + _h(k, 20 + i) * 70.0
		var px := float(i) * view.x / 3.0 + _h(k, 30 + i) * 40.0
		var py := y + _h(k, 40 + i) * (ROW - h)
		if not _far_from_ribbon(px + w * 0.5, py + h * 0.5, w * 0.5 + 40.0):
			continue
		draw_rect(Rect2(px + 8, py + 10, w, h), Color(0, 0, 0, 0.3))
		draw_rect(Rect2(px, py, w, h), Color(0.22, 0.25, 0.42))
		draw_rect(Rect2(px + 6, py + 6, w - 12, h - 12), Color(0.18, 0.20, 0.34))
		var lit: Color = theme["detail"]
		for wx in int((w - 16) / 14.0):
			for wy in int((h - 16) / 14.0):
				if _h(k * 97 + i, wx * 13 + wy) < 0.4:
					draw_rect(Rect2(px + 10 + wx * 14, py + 10 + wy * 14, 7, 7), Color(lit, 0.85))


func _row_space(k: int, y: float) -> void:
	for i in 10:
		var px := _h(k, 10 + i) * view.x
		var py := y + _h(k, 30 + i) * ROW
		var tw := 0.5 + 0.5 * sin(_t * 3.0 + i + k)
		draw_circle(Vector2(px, py), 1.2 + _h(k, 50 + i) * 2.0, Color(1, 1, 1, 0.4 + 0.6 * tw))
	if _h(k, 3) < 0.08:
		var px2 := _h(k, 4) * view.x
		var c := Color.from_hsv(_h(k, 5), 0.5, 0.9)
		draw_circle(Vector2(px2, y + 60), 46, c.darkened(0.3))
		draw_circle(Vector2(px2 - 8, y + 52), 40, c)
		draw_arc(Vector2(px2, y + 60), 64, 2.6, 3.7, 12, Color(1, 1, 1, 0.5), 5.0)


func _draw_clouds() -> void:
	var par := 1.5
	var first := int(floor(offset * par / 420.0)) - 1
	for k in range(first, first + 5):
		var cy := view.y + offset * par - float(k + 1) * 420.0
		var cx := _h(k, 99) * view.x
		var s := 0.8 + _h(k, 98) * 0.7
		var a := 0.55 if theme.get("kind") != "city" else 0.18
		for j in 5:
			var ox := (float(j) - 2.0) * 40.0 * s
			var oy := sin(float(j) * 1.7) * 14.0 * s
			draw_circle(Vector2(cx + ox, cy + oy), (40.0 - absf(float(j) - 2.0) * 7.0) * s, Color(1, 1, 1, a))


func _ellp(cx: float, cy: float, rx: float, ry: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 16:
		var a := TAU * float(i) / 16.0
		p.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	return p


func _starp(cx: float, cy: float, r: float, n: int) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n * 2:
		var a := TAU * float(i) / float(n * 2)
		var rr := r if i % 2 == 0 else r * 0.55
		p.append(Vector2(cx + cos(a) * rr, cy + sin(a) * rr))
	return p
