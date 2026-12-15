class_name Craft
extends RefCounted
## Top-down aircraft models, drawn in code. Every model faces UP (-y) and is
## ~64 px wide at scale 1. Used by the squad, the hangar and the menu.
##
##   Craft.draw(canvas_item, tier, position, scale, time, eyes)

const INK := Color(0.106, 0.149, 0.286)


static func tier_data(tier: int) -> Dictionary:
	return ConfigBalance.tier_data(tier)


static func draw(ci: CanvasItem, tier: int, pos: Vector2, sc: float, t: float,
		eyes: bool = true, mood: String = "normal") -> void:
	var key := "plane_%02d" % tier
	if Art.has(key):
		# hand-made sprite: soft shadow + sprite (faces are painted in)
		ci.draw_set_transform(pos + Vector2(7, 12) * sc, 0.0, Vector2(sc, sc * 0.5))
		ci.draw_circle(Vector2.ZERO, 30.0, Color(0.02, 0.05, 0.15, 0.20))
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var bob := sin(t * 3.0) * 1.5 * sc
		Art.draw_centered(ci, key, pos + Vector2(0, bob), 92.0 * sc,
			0.0, Color(1, 0.75, 0.75) if mood == "scared" else Color.WHITE)
		return
	var d := tier_data(tier)
	var model: String = d["model"]
	var col: Color = d["color"]
	var acc: Color = d["accent"]
	ci.draw_set_transform(pos, 0.0, Vector2(sc, sc))
	# drop shadow (a darker blob offset down-right reads as altitude)
	ci.draw_set_transform(pos + Vector2(6, 10) * sc, 0.0, Vector2(sc, sc))
	_shadow(ci, model)
	ci.draw_set_transform(pos, 0.0, Vector2(sc, sc))
	match model:
		"paper": _paper(ci, col, acc)
		"prop": _prop(ci, col, acc, t)
		"bathtub": _bathtub(ci, col, acc, t)
		"biplane": _biplane(ci, col, acc, t)
		"duck": _duck(ci, col, acc, t)
		"carpet": _carpet(ci, col, acc, t)
		"jet": _jet(ci, col, acc, t)
		"car": _car(ci, col, acc, t)
		"melon": _melon(ci, col, acc, t)
		"airliner": _airliner(ci, col, acc, t, int(d.get("engines", 2)))
		"ufo": _ufo(ci, col, acc, t)
		"rocket": _rocket(ci, col, acc, t)
		_: _prop(ci, col, acc, t)
	if eyes:
		_eyes(ci, Vector2(d.get("eye", Vector2(0, -14))), mood, t)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ----------------------------------------------------------------- helpers --

static func _poly(ci: CanvasItem, pts: PackedVector2Array, fill: Color, w: float = 3.0) -> void:
	ci.draw_colored_polygon(pts, fill)
	var c := pts.duplicate()
	c.append(pts[0])
	ci.draw_polyline(c, INK, w, true)


static func _ell(cx: float, cy: float, rx: float, ry: float, n: int = 18) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		p.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	return p


static func _mirror(half: Array) -> PackedVector2Array:
	## half: points on the right side (x >= 0) from nose to tail.
	var p := PackedVector2Array()
	for v in half:
		p.append(v)
	for i in range(half.size() - 1, -1, -1):
		var v: Vector2 = half[i]
		if absf(v.x) > 0.01:
			p.append(Vector2(-v.x, v.y))
	return p


static func _shadow(ci: CanvasItem, model: String) -> void:
	var c := Color(0.02, 0.05, 0.15, 0.22)
	match model:
		"carpet":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-26, -34), Vector2(26, -34), Vector2(26, 34), Vector2(-26, 34)]), c)
		"ufo", "melon":
			ci.draw_colored_polygon(_ell(0, 0, 30, 30), c)
		_:
			ci.draw_colored_polygon(_ell(0, 4, 30, 12), c)
			ci.draw_colored_polygon(_ell(0, 0, 9, 30), c)


static func _prop_disc(ci: CanvasItem, at: Vector2, r: float, t: float) -> void:
	ci.draw_circle(at, r, Color(1, 1, 1, 0.28))
	var a := t * 40.0
	ci.draw_line(at + Vector2(cos(a), sin(a) * 0.3) * r, at - Vector2(cos(a), sin(a) * 0.3) * r, INK, 2.5, true)
	ci.draw_circle(at, 3.0, INK)


static func _flame(ci: CanvasItem, at: Vector2, w: float, t: float) -> void:
	var f := 0.75 + 0.25 * sin(t * 30.0 + at.x)
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-w, 0), at + Vector2(0, 16.0 * f), at + Vector2(w, 0)]),
		Color(1.0, 0.55, 0.15, 0.9))
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-w * 0.5, 0), at + Vector2(0, 9.0 * f), at + Vector2(w * 0.5, 0)]),
		Color(1.0, 0.95, 0.6))


static func _eyes(ci: CanvasItem, at: Vector2, mood: String, t: float) -> void:
	var white := Color(1, 1, 1)
	for s: float in [-1.0, 1.0]:
		var c := at + Vector2(6.0 * s, 0)
		match mood:
			"dizzy":
				ci.draw_line(c + Vector2(-3.5, -3.5), c + Vector2(3.5, 3.5), INK, 2.2, true)
				ci.draw_line(c + Vector2(-3.5, 3.5), c + Vector2(3.5, -3.5), INK, 2.2, true)
			"happy":
				ci.draw_circle(c, 5.2, white)
				ci.draw_arc(c + Vector2(0, 2), 3.4, PI * 1.1, PI * 1.9, 8, INK, 2.2, true)
			_:
				var blink := fmod(t + s * 0.05 + at.x * 0.01, 3.7) < 0.12
				if blink:
					ci.draw_line(c + Vector2(-4, 0), c + Vector2(4, 0), INK, 2.2, true)
				else:
					var big := 1.25 if mood == "scared" else 1.0
					ci.draw_circle(c, 5.2 * big, INK)
					ci.draw_circle(c, 4.2 * big, white)
					var pr := 1.6 if mood == "scared" else 2.4
					ci.draw_circle(c + Vector2(0, -1.0), pr, INK)
					ci.draw_circle(c + Vector2(-0.8, -1.8), 0.8, white)


# ------------------------------------------------------------------ models --

static func _paper(ci: CanvasItem, col: Color, acc: Color) -> void:
	var wing := PackedVector2Array([Vector2(0, -34), Vector2(30, 26), Vector2(4, 18), Vector2(0, 28),
		Vector2(-4, 18), Vector2(-30, 26)])
	_poly(ci, wing, col)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(0, -34), Vector2(4, 18), Vector2(0, 28), Vector2(-4, 18)]), acc)
	ci.draw_line(Vector2(0, -30), Vector2(0, 26), INK, 2.0, true)
	ci.draw_line(Vector2(0, -20), Vector2(18, 18), Color(INK, 0.35), 1.5, true)
	ci.draw_line(Vector2(0, -20), Vector2(-18, 18), Color(INK, 0.35), 1.5, true)


static func _prop(ci: CanvasItem, col: Color, acc: Color, t: float) -> void:
	_poly(ci, PackedVector2Array([Vector2(-14, 22), Vector2(14, 22), Vector2(12, 30), Vector2(-12, 30)]), acc)
	_poly(ci, PackedVector2Array([Vector2(-32, -6), Vector2(32, -6), Vector2(30, 8), Vector2(-30, 8)]), acc)
	_poly(ci, _mirror([Vector2(0, -30), Vector2(7, -26), Vector2(8, 10), Vector2(5, 30), Vector2(0, 32)]), col)
	ci.draw_colored_polygon(_ell(0, -6, 4.5, 7), Color(0.55, 0.82, 1.0))
	_prop_disc(ci, Vector2(0, -32), 14, t)


static func _biplane(ci: CanvasItem, col: Color, acc: Color, t: float) -> void:
	_poly(ci, PackedVector2Array([Vector2(-16, 22), Vector2(16, 22), Vector2(14, 30), Vector2(-14, 30)]), acc)
	_poly(ci, PackedVector2Array([Vector2(-36, -2), Vector2(36, -2), Vector2(35, 10), Vector2(-35, 10)]), acc.darkened(0.15))
	_poly(ci, _mirror([Vector2(0, -28), Vector2(7, -24), Vector2(8, 12), Vector2(5, 30), Vector2(0, 32)]), col)
	_poly(ci, PackedVector2Array([Vector2(-38, -16), Vector2(38, -16), Vector2(37, -4), Vector2(-37, -4)]), acc)
	for x: float in [-24.0, 24.0]:
		ci.draw_line(Vector2(x, -4), Vector2(x, -2), INK, 3.0)
	_prop_disc(ci, Vector2(0, -30), 15, t)


static func _jet(ci: CanvasItem, col: Color, acc: Color, t: float) -> void:
	_flame(ci, Vector2(0, 30), 6, t)
	_poly(ci, PackedVector2Array([Vector2(0, -8), Vector2(34, 16), Vector2(32, 22), Vector2(0, 16),
		Vector2(-32, 22), Vector2(-34, 16)]), acc)
	_poly(ci, PackedVector2Array([Vector2(-14, 24), Vector2(14, 24), Vector2(12, 32), Vector2(-12, 32)]), acc.darkened(0.1))
	_poly(ci, _mirror([Vector2(0, -38), Vector2(6, -24), Vector2(8, 20), Vector2(5, 30), Vector2(0, 30)]), col)
	ci.draw_colored_polygon(_ell(0, -20, 4, 9), Color(0.45, 0.78, 1.0))


static func _airliner(ci: CanvasItem, col: Color, acc: Color, t: float, engines: int) -> void:
	_poly(ci, PackedVector2Array([Vector2(0, -10), Vector2(40, 14), Vector2(39, 20), Vector2(0, 8),
		Vector2(-39, 20), Vector2(-40, 14)]), acc)
	var eng_x := [16.0] if engines <= 2 else [13.0, 28.0]
	for ex in eng_x:
		for s: float in [-1.0, 1.0]:
			var p := Vector2(ex * s, 2.0 + ex * 0.5)
			_poly(ci, _ell(p.x, p.y, 4.5, 8, 12), acc.darkened(0.2), 2.0)
	_poly(ci, PackedVector2Array([Vector2(-16, 28), Vector2(16, 28), Vector2(14, 35), Vector2(-14, 35)]), acc)
	_poly(ci, _mirror([Vector2(0, -42), Vector2(6, -36), Vector2(7, 30), Vector2(4, 38), Vector2(0, 39)]), col)
	for i in 7:
		ci.draw_circle(Vector2(0, -26 + i * 7), 1.4, Color(0.4, 0.7, 1.0))


static func _bathtub(ci: CanvasItem, col: Color, acc: Color, t: float) -> void:
	_poly(ci, PackedVector2Array([Vector2(-34, 0), Vector2(34, 0), Vector2(32, 10), Vector2(-32, 10)]), acc)
	_poly(ci, _ell(0, 4, 20, 30), col)
	ci.draw_colored_polygon(_ell(0, 6, 15, 24), Color(0.55, 0.85, 1.0))
	# bubbles + tiny duck
	for i in 4:
		ci.draw_circle(Vector2(-8 + i * 5, 14 + sin(t * 3.0 + i) * 2.0), 2.6, Color(1, 1, 1, 0.9))
	ci.draw_circle(Vector2(6, 12), 4.5, Color(1.0, 0.85, 0.2))
	ci.draw_circle(Vector2(6, 8), 3.0, Color(1.0, 0.85, 0.2))
	_prop_disc(ci, Vector2(0, -28), 13, t)


static func _duck(ci: CanvasItem, col: Color, acc: Color, t: float) -> void:
	var flap := sin(t * 14.0) * 4.0
	_poly(ci, PackedVector2Array([Vector2(-14, 0), Vector2(-36, 6 + flap), Vector2(-14, 14)]), acc)
	_poly(ci, PackedVector2Array([Vector2(14, 0), Vector2(36, 6 + flap), Vector2(14, 14)]), acc)
	_poly(ci, _ell(0, 8, 18, 24), col)
	_poly(ci, _ell(0, -18, 12, 12), col)
	_poly(ci, PackedVector2Array([Vector2(-6, -30), Vector2(6, -30), Vector2(0, -38)]), Color(1.0, 0.55, 0.15), 2.0)


static func _carpet(ci: CanvasItem, col: Color, acc: Color, t: float) -> void:
	var pts := PackedVector2Array()
	var pts2 := PackedVector2Array()
	for i in 9:
		var y := -32.0 + i * 8.0
		var wv := sin(t * 6.0 + i * 0.7) * 3.0
		pts.append(Vector2(24 + wv, y))
		pts2.append(Vector2(-24 + wv, y))
	pts2.reverse()
	pts.append_array(pts2)
	_poly(ci, pts, col)
	# border + medallion pattern (Persian rug)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(0, -16), Vector2(12, 0), Vector2(0, 16), Vector2(-12, 0)]), acc)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(0, -8), Vector2(6, 0), Vector2(0, 8), Vector2(-6, 0)]), Color(1.0, 0.9, 0.55))
	for i in 6:
		var y2 := -28.0 + i * 11.0
		var wv2 := sin(t * 6.0 + i) * 3.0
		ci.draw_circle(Vector2(18 + wv2, y2), 2.2, acc.lightened(0.3))
		ci.draw_circle(Vector2(-18 + wv2, y2), 2.2, acc.lightened(0.3))
	for x: float in [-18.0, -9.0, 0.0, 9.0, 18.0]:
		ci.draw_line(Vector2(x, 32), Vector2(x + sin(t * 8.0 + x) * 2.0, 40), Color(1.0, 0.9, 0.55), 2.0)


static func _car(ci: CanvasItem, col: Color, acc: Color, t: float) -> void:
	_poly(ci, PackedVector2Array([Vector2(-38, -2), Vector2(38, -2), Vector2(36, 8), Vector2(-36, 8)]), Color(0.85, 0.85, 0.9))
	_poly(ci, PackedVector2Array([Vector2(-17, -30), Vector2(17, -30), Vector2(19, 28), Vector2(-19, 28)]), col)
	_poly(ci, PackedVector2Array([Vector2(-13, -14), Vector2(13, -14), Vector2(14, 12), Vector2(-14, 12)]), acc)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-11, -12), Vector2(11, -12), Vector2(9, -6), Vector2(-9, -6)]), Color(0.6, 0.85, 1.0))
	for s: float in [-1.0, 1.0]:
		ci.draw_circle(Vector2(12 * s, -30), 3.0, Color(1.0, 1.0, 0.7))
	_prop_disc(ci, Vector2(0, -34), 14, t)


static func _melon(ci: CanvasItem, col: Color, acc: Color, t: float) -> void:
	_poly(ci, PackedVector2Array([Vector2(-36, 2), Vector2(36, 2), Vector2(34, 12), Vector2(-34, 12)]), Color(0.95, 0.95, 1.0))
	_poly(ci, _ell(0, 0, 27, 27), acc)
	ci.draw_colored_polygon(_ell(0, 0, 22, 22), col)
	ci.draw_colored_polygon(_ell(0, 0, 19, 19), Color(1.0, 0.32, 0.38))
	for i in 7:
		var a := TAU * float(i) / 7.0 + 0.3
		ci.draw_colored_polygon(_ell(cos(a) * 11, sin(a) * 11, 1.6, 2.6, 8), INK)
	_prop_disc(ci, Vector2(0, -30), 13, t)


static func _ufo(ci: CanvasItem, col: Color, acc: Color, t: float) -> void:
	_poly(ci, _ell(0, 0, 32, 32, 24), col)
	for i in 8:
		var a := TAU * float(i) / 8.0 + t * 2.0
		ci.draw_circle(Vector2(cos(a), sin(a)) * 25.0, 3.2, Color(1.0, 0.9, 0.3) if i % 2 == 0 else Color(0.4, 1.0, 0.8))
	_poly(ci, _ell(0, 0, 15, 15, 18), acc)
	ci.draw_circle(Vector2(-5, -5), 4.0, Color(1, 1, 1, 0.6))


static func _rocket(ci: CanvasItem, col: Color, acc: Color, t: float) -> void:
	_flame(ci, Vector2(0, 32), 8, t)
	for s: float in [-1.0, 1.0]:
		_poly(ci, PackedVector2Array([Vector2(8 * s, 10), Vector2(24 * s, 26), Vector2(24 * s, 34), Vector2(8 * s, 28)]), acc)
	_poly(ci, _mirror([Vector2(0, -42), Vector2(7, -30), Vector2(10, -6), Vector2(10, 30), Vector2(0, 32)]), col)
	ci.draw_circle(Vector2(0, -12), 5.5, INK)
	ci.draw_circle(Vector2(0, -12), 4.2, Color(0.5, 0.8, 1.0))
	ci.draw_colored_polygon(_mirror([Vector2(0, -42), Vector2(7, -30), Vector2(0, -30)]), acc)
