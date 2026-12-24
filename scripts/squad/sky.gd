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
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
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
	var ground := Art.tex("ground_" + kind)
	if ground != null:
		# seamless tile, scrolled with the world (tile=true repeats it)
		var tsz := ground.get_size() * 0.75
		var oy := fmod(offset, tsz.y)
		draw_set_transform(Vector2(0, oy - tsz.y), 0.0, Vector2(0.75, 0.75))
		draw_texture_rect(ground, Rect2(Vector2.ZERO, Vector2(view.x, view.y + tsz.y * 2.0) / 0.75), true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# painted map chunks (nature + objects as one painting) replace tiles & props
	var nch := _count_art("map_%s_" % kind, 16)
	if nch > 0:
		_draw_chunks(kind, nch)
		if clouds:
			_draw_clouds()
		return
	var first := int(floor(offset / ROW)) - 1
	var rows := int(ceil(view.y / ROW)) + 2
	# winding road / river across the whole level
	_draw_ribbon(kind)
	var art_props := Art.has("env_%s_01" % kind)
	for k in range(first, first + rows):
		var y := _row_y(k)
		if art_props:
			_row_art(kind, k, y)
			continue
		match kind:
			"meadow": _row_meadow(k, y)
			"desert": _row_desert(k, y)
			"sea": _row_sea(k, y)
			"snow": _row_snow(k, y)
			"city": _row_city(k, y)
			"space": _row_space(k, y)
	if clouds and kind != "space":
		_draw_clouds()


var _chunk_seq: Array = []


## Chunk j (0 = the start of the level) -> [texture index, mirrored].
## Chunk 01 is the "home" painting (the yard they take off from): it opens
## world-1 levels only. The rest never repeat back to back; mirroring doubles
## the variety.
var home_start := true
var chunk_seed := 0          # the level number, so each level has its own order


var finish_j := -1            # chunk index replaced by the world's finish tile
var finish_key := ""


## Put the finish tile (finish_w<N>) into the first chunk that is still off
## screen. Returns the screen y of its painted finish line (40% from the
## tile's top), or NAN when this level does not use painted chunks.
func plant_finish(key: String) -> float:
	var kind: String = theme.get("kind", "meadow")
	if not Art.has(key) or _count_art("map_%s_" % kind, 16) == 0:
		return NAN
	var t0 := Art.tex("map_%s_01" % kind)
	var ch := view.x * t0.get_size().y / t0.get_size().x
	var pitch := ch - SEAM
	var j := int(floor((offset + view.y) / pitch)) + 1
	finish_j = j
	finish_key = key
	var bottom := view.y + offset - float(j) * pitch
	return bottom - ch + 0.4 * ch


func _chunk_at(j: int, n: int) -> Array:
	while _chunk_seq.size() <= j:
		var i := _chunk_seq.size()
		var pool := n - 1 if n > 2 else n
		var lo := 1 if n > 2 else 0
		if i == 0 and home_start:
			_chunk_seq.append([0, false])
		elif i == 0:
			_chunk_seq.append([lo + int(_h(7 + chunk_seed, 3) * float(pool)) % pool, false])
		else:
			var prev: int = _chunk_seq[i - 1][0] - lo
			var nxt := lo + ((maxi(prev, 0) + 1 + int(_h(i + chunk_seed * 131, 5) * float(maxi(pool - 1, 1)))) % pool) if pool > 1 else lo
			_chunk_seq.append([nxt, _h(i + chunk_seed * 131, 9) < 0.5])
	return _chunk_seq[j]


## Painted map pieces stacked up the screen. Neighbours OVERLAP by SEAM px and
## the upper piece fades out over the lower one, so the plain margins the
## pictures have at their edges melt into one continuous landscape.
const SEAM := 220.0

func _draw_chunks(kind: String, n: int) -> void:
	var t0 := Art.tex("map_%s_01" % kind)
	var ch := view.x * t0.get_size().y / t0.get_size().x
	var pitch := ch - SEAM
	var j0 := maxi(0, int(floor((offset - SEAM) / pitch)))
	var j1 := int(floor((offset + view.y) / pitch)) + 1
	for j in range(j0, j1 + 1):                 # lower pieces first, upper fade over them
		var c := _chunk_at(j, n)
		var tex := Art.tex("map_%s_%02d" % [kind, int(c[0]) + 1])
		if j == finish_j:
			tex = Art.tex(finish_key)
			c = [0, false]
		var bottom := view.y + offset - float(j) * pitch
		var top := bottom - ch
		var flip := bool(c[1])
		var u0 := 1.0 if flip else 0.0
		var u1 := 0.0 if flip else 1.0
		var fy := bottom - SEAM                  # where the fade starts
		var vfade := 1.0 - SEAM / ch
		var solid := Color(1, 1, 1, 1)
		var clear := Color(1, 1, 1, 0) if j > 0 else solid
		draw_polygon(PackedVector2Array([Vector2(0, top), Vector2(view.x, top), Vector2(view.x, fy + 1.0), Vector2(0, fy + 1.0)]),
			PackedColorArray([solid, solid, solid, solid]),
			PackedVector2Array([Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, vfade), Vector2(u0, vfade)]), tex)
		draw_polygon(PackedVector2Array([Vector2(0, fy), Vector2(view.x, fy), Vector2(view.x, bottom), Vector2(0, bottom)]),
			PackedColorArray([solid, solid, clear, clear]),
			PackedVector2Array([Vector2(u0, vfade), Vector2(u1, vfade), Vector2(u1, 1), Vector2(u0, 1)]), tex)
	_draw_connectors(kind, j0, j1, ch, pitch)


## Connector strips (conn_<kind>_NN: a river, a rail line, a road...) laid over
## every other seam so neighbouring paintings read as one landscape. Their top
## and bottom 28% are plain ground in the chunks' own colour; those bands fade
## out, so only the feature in the middle is seen crossing the seam.
const CONN_FADE := 0.28

func _draw_connectors(kind: String, j0: int, j1: int, ch: float, pitch: float) -> void:
	var nc := _count_art("conn_%s_" % kind, 12)
	if nc == 0:
		return
	var t0 := Art.tex("conn_%s_01" % kind)
	var hh := view.x * t0.get_size().y / t0.get_size().x
	for j in range(maxi(j0 - 1, 0), j1 + 1):
		if (j + chunk_seed) % 2 == 0:
			continue
		var tex := Art.tex("conn_%s_%02d" % [kind, 1 + int(_h(j + chunk_seed * 17, 21) * float(nc)) % nc])
		var top_j := view.y + offset - float(j) * pitch - ch
		var cy := top_j + SEAM * 0.5
		var flip := _h(j + chunk_seed * 17, 23) < 0.5
		var u0 := 1.0 if flip else 0.0
		var u1 := 0.0 if flip else 1.0
		var ys := [cy - hh * 0.5, cy - hh * (0.5 - CONN_FADE), cy + hh * (0.5 - CONN_FADE), cy + hh * 0.5]
		var vs := [0.0, CONN_FADE, 1.0 - CONN_FADE, 1.0]
		var al := [0.0, 1.0, 1.0, 0.0]
		for b in 3:
			var ca := Color(1, 1, 1, al[b])
			var cb := Color(1, 1, 1, al[b + 1])
			draw_polygon(PackedVector2Array([Vector2(0, ys[b]), Vector2(view.x, ys[b]), Vector2(view.x, ys[b + 1]), Vector2(0, ys[b + 1])]),
				PackedColorArray([ca, ca, cb, cb]),
				PackedVector2Array([Vector2(u0, vs[b]), Vector2(u1, vs[b]), Vector2(u1, vs[b + 1]), Vector2(u0, vs[b + 1])]), tex)


## Painted props (from the art packs): env_<kind>_01..12 small props scattered,
## env_<kind>_big_01..04 landmarks every few rows. Deterministic per row.
var _prop_count := {}

func _count_art(prefix: String, maxn: int) -> int:
	if _prop_count.has(prefix):
		return int(_prop_count[prefix])
	var n := 0
	for i in range(1, maxn + 1):
		if Art.has("%s%02d" % [prefix, i]):
			n = i
		else:
			break
	_prop_count[prefix] = n
	return n


func _row_art(kind: String, k: int, y: float) -> void:
	var spin := kind == "space"
	if spin:
		_stars(k, y)
	var small := _count_art("env_%s_" % kind, 16)
	var big := _count_art("env_%s_big_" % kind, 8)
	if big > 0 and _landmark(k):
		var key := "env_%s_big_%02d" % [kind, 1 + int(_h(k, 90) * big) % big]
		var bx := _h(k, 91) * (view.x - 260.0) + 130.0
		draw_set_transform(Vector2(bx + 10, y + ROW * 0.5 + 14), 0.0, Vector2.ONE)
		Art.draw_centered(self, key, Vector2.ZERO, 210.0, 0.0, Color(0, 0, 0, 0.22))
		Art.draw_centered(self, key, Vector2(bx, y + ROW * 0.5), 210.0, 0.0, Color(0.86, 0.86, 0.84))
		return
	var n := int(_h(k, 80) * 2.2)
	for i in n:
		var key2 := "env_%s_%02d" % [kind, 1 + int(_h(k, 81 + i) * small) % maxi(small, 1)]
		var px := _h(k, 84 + i) * (view.x - 120.0) + 60.0
		var py := y + _h(k, 87 + i) * ROW
		if not _far_from_ribbon(px, py, 70.0):
			continue
		var w := 48.0 + _h(k, 95 + i) * 40.0
		var rot := 0.0
		if spin:
			# space junk tumbles slowly and drifts sideways
			rot = _t * (0.25 + _h(k, 96 + i) * 0.5) * (1.0 if _h(k, 97 + i) < 0.5 else -1.0)
			px = fposmod(px + _t * (_h(k, 98 + i) - 0.5) * 30.0, view.x)
		else:
			Art.draw_centered(self, key2, Vector2(px + 5, py + 7), w, 0.0, Color(0, 0, 0, 0.18))
		Art.draw_centered(self, key2, Vector2(px, py), w, rot, Color(0.86, 0.86, 0.84))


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
	if Art.has("prop_tree"):
		Art.draw_centered(self, "prop_tree", p, r * 2.9)
		return
	draw_circle(p + Vector2(5, 7), r, Color(0, 0, 0, 0.15))
	draw_circle(p, r, col.darkened(0.25))
	draw_circle(p + Vector2(-r * 0.2, -r * 0.2), r * 0.75, col)
	draw_circle(p + Vector2(-r * 0.35, -r * 0.4), r * 0.3, col.lightened(0.25))


func _house(p: Vector2, s: float, roof: Color) -> void:
	if Art.has("prop_house"):
		Art.draw_centered(self, "prop_house", p + Vector2(s, s) * 0.5, s * 2.0)
		return
	draw_rect(Rect2(p + Vector2(4, 6), Vector2(s, s * 0.8)), Color(0, 0, 0, 0.15))
	draw_rect(Rect2(p, Vector2(s, s * 0.8)), roof)
	draw_rect(Rect2(p + Vector2(0, s * 0.4), Vector2(s, s * 0.4)), roof.darkened(0.2))
	draw_line(p + Vector2(0, s * 0.4), p + Vector2(s, s * 0.4), roof.darkened(0.4), 2.0)


# -------------------------------------------------------------- set pieces --
# Every theme mixes static scenery with little MOVING lives (tractors, camels,
# boats, skiers, cars, asteroids) and an occasional LANDMARK, so the ground
# below is a place, not a wallpaper.

func _landmark(k: int) -> bool:
	return posmod(k, 9) == 4


func _mover_x(k: int, salt: int, speed: float) -> float:
	## x that drifts with time and wraps around the screen
	return fposmod(_h(k, salt) * view.x + _t * speed * (1.0 if _h(k, salt + 1) < 0.5 else -1.0), view.x + 160.0) - 80.0


func _row_meadow(k: int, y: float) -> void:
	if _h(k, 1) < 0.55 and not Art.has("ground_meadow"):   # painted ground already has fields
		var w := 140.0 + _h(k, 2) * 160.0
		var x := _h(k, 3) * (view.x - w)
		var r := Rect2(x, y + 20, w, ROW - 40)
		var crop: Color = theme["ground2"]
		if _h(k, 4) < 0.3:
			crop = Color(0.95, 0.85, 0.35)       # wheat
		elif _h(k, 4) < 0.45:
			crop = Color(0.85, 0.55, 0.75)       # lavender
		draw_rect(r, crop)
		for i in int(r.size.y / 16.0):
			draw_line(Vector2(r.position.x, r.position.y + i * 16 + 8), Vector2(r.end.x, r.position.y + i * 16 + 8),
				Color(crop.darkened(0.25), 0.5), 3.0)
	if _landmark(k):
		_windmill(Vector2(_h(k, 70) * (view.x - 200.0) + 100.0, y + ROW * 0.5))
		return
	# sheep flock
	if _h(k, 50) < 0.4:
		var c := Vector2(_h(k, 51) * view.x, y + _h(k, 52) * ROW)
		if _far_from_ribbon(c.x, c.y, 80.0):
			for i in 6:
				var sp := c + Vector2(cos(i * 2.4) * 22.0 * sqrt(i), sin(i * 2.4) * 16.0 * sqrt(i)) + Vector2(sin(_t + i) * 3.0, 0)
				if Art.has("prop_sheep"):
					Art.draw_centered(self, "prop_sheep", sp, 26.0, sin(_t * 0.5 + i) * 0.3)
					continue
				draw_circle(sp + Vector2(2, 3), 8, Color(0, 0, 0, 0.12))
				draw_circle(sp, 8, Color(0.98, 0.98, 0.95))
				draw_circle(sp + Vector2(0, -7), 3.5, Color(0.2, 0.2, 0.25))
	# tractor on a dirt track
	if _h(k, 60) < 0.3:
		var ty := y + ROW * 0.82
		draw_line(Vector2(0, ty), Vector2(view.x, ty), Color(0.70, 0.55, 0.35, 0.8), 10.0)
		var tx := _mover_x(k, 61, 40.0)
		draw_rect(Rect2(tx - 14, ty - 10, 28, 20), Color(0.85, 0.2, 0.2))
		draw_rect(Rect2(tx - 4, ty - 8, 10, 16), Color(0.6, 0.85, 1.0))
		draw_circle(Vector2(tx - 10, ty - 12), 5, INK)
		draw_circle(Vector2(tx - 10, ty + 12), 5, INK)
		for j in 3:
			draw_circle(Vector2(tx - 22 - j * 10, ty + sin(_t * 8.0 + j) * 3.0), 5.0 - j, Color(0.9, 0.8, 0.6, 0.6))
	for i in 4:
		var px := _h(k, 10 + i) * view.x
		var py := y + _h(k, 20 + i) * ROW
		if _far_from_ribbon(px, py, 60.0):
			if _h(k, 30 + i) < 0.75:
				_tree(Vector2(px, py), 14.0 + _h(k, 40 + i) * 12.0, Color(0.30, 0.62, 0.28))
			else:
				_house(Vector2(px, py), 30.0, Color(0.85, 0.32, 0.28) if i % 2 == 0 else Color(0.95, 0.62, 0.25))
	# flower dots
	for i in 6:
		var fp := Vector2(_h(k, 80 + i) * view.x, y + _h(k, 90 + i) * ROW)
		draw_circle(fp, 3.0, [Color(1, 0.4, 0.5), Color(1, 0.9, 0.3), Color(1, 1, 1)][i % 3])


func _windmill(c: Vector2) -> void:
	draw_circle(c + Vector2(6, 8), 24, Color(0, 0, 0, 0.15))
	draw_circle(c, 22, Color(0.95, 0.92, 0.85))
	draw_arc(c, 22, 0, TAU, 20, INK, 3.0)
	for i in 4:
		var a := _t * 2.0 + i * PI * 0.5
		var tip := c + Vector2(cos(a), sin(a)) * 70.0
		draw_line(c, tip, INK, 9.0)
		draw_line(c, tip, Color(0.95, 0.95, 1.0), 5.0)
		draw_line(c + Vector2(cos(a), sin(a)) * 30.0 + Vector2(-sin(a), cos(a)) * 10.0, tip + Vector2(-sin(a), cos(a)) * 10.0,
			Color(0.85, 0.3, 0.3), 6.0)
	draw_circle(c, 7, INK)


func _row_desert(k: int, y: float) -> void:
	for i in 3:
		var px := _h(k, 10 + i) * view.x
		var py := y + _h(k, 20 + i) * ROW
		draw_colored_polygon(_ellp(px, py, 70.0, 26.0), theme["ground2"])
		draw_colored_polygon(_ellp(px - 10, py - 6, 50.0, 14.0), (theme["ground"] as Color).lightened(0.12))
	if _landmark(k):
		_caravanserai(Vector2(_h(k, 70) * (view.x - 260.0) + 130.0, y + ROW * 0.5))
		return
	if _h(k, 40) < 0.25:
		# oasis
		var o := Vector2(_h(k, 41) * (view.x - 160.0) + 80.0, y + ROW * 0.5)
		if _far_from_ribbon(o.x, o.y, 110.0):
			draw_colored_polygon(_ellp(o.x, o.y, 58, 36), theme["water"])
			draw_arc(o, 50, 0.4, 2.6, 10, Color(1, 1, 1, 0.5), 3.0)
			for j in 4:
				var pp := o + Vector2(cos(j * 1.6) * 62.0, sin(j * 1.6) * 40.0)
				_palm(pp)
	elif _h(k, 42) < 0.45:
		# qanat: a line of well shafts
		var qx := _h(k, 43) * view.x
		for j in 5:
			var qp := Vector2(qx + j * 34.0, y + ROW * 0.3 + j * 18.0)
			draw_circle(qp, 11, (theme["ground"] as Color).darkened(0.2))
			draw_circle(qp, 6, Color(0.25, 0.18, 0.12))
	# camel caravan
	if _h(k, 60) < 0.35:
		var cy := y + ROW * 0.7
		var cx := _mover_x(k, 61, 22.0)
		for j in 4:
			var cp := Vector2(cx - j * 34.0, cy)
			draw_colored_polygon(_ellp(cp.x, cp.y, 15, 8), Color(0.75, 0.55, 0.32))
			draw_circle(cp + Vector2(-3, 0), 5, Color(0.62, 0.42, 0.24))
			draw_circle(cp + Vector2(5, 0), 5, Color(0.62, 0.42, 0.24))
			draw_circle(cp + Vector2(16, -3), 4, Color(0.75, 0.55, 0.32))
	for i in 2:
		var px := _h(k, 50 + i) * view.x
		var py := y + _h(k, 60 + i) * ROW
		if _far_from_ribbon(px, py):
			draw_circle(Vector2(px + 4, py + 6), 9, Color(0, 0, 0, 0.15))
			draw_rect(Rect2(px - 5, py - 16, 10, 32), Color(0.30, 0.60, 0.30))
			draw_rect(Rect2(px - 16, py - 6, 32, 8), Color(0.30, 0.60, 0.30))


func _palm(p: Vector2) -> void:
	draw_circle(p + Vector2(4, 6), 14, Color(0, 0, 0, 0.15))
	for i in 5:
		var a := i * TAU / 5.0 + 0.3
		draw_line(p, p + Vector2(cos(a), sin(a)) * 20.0, Color(0.25, 0.6, 0.3), 7.0)
	draw_circle(p, 4, Color(0.55, 0.38, 0.2))


func _caravanserai(c: Vector2) -> void:
	var r := Rect2(c - Vector2(110, 70), Vector2(220, 140))
	draw_rect(Rect2(r.position + Vector2(8, 10), r.size), Color(0, 0, 0, 0.18))
	draw_rect(r, Color(0.85, 0.68, 0.45))
	draw_rect(r.grow(-26), (theme["ground"] as Color).lightened(0.05))
	draw_rect(r, INK, false, 3.0)
	for i in 7:
		draw_rect(Rect2(r.position.x + 14 + i * 29, r.position.y + 6, 14, 14), Color(0.55, 0.38, 0.25))
		draw_rect(Rect2(r.position.x + 14 + i * 29, r.end.y - 20, 14, 14), Color(0.55, 0.38, 0.25))
	draw_circle(c, 18, Color(0.35, 0.65, 0.85))
	draw_circle(c, 18, INK, false, 3.0)
	for corner in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		draw_circle(corner, 14, Color(0.75, 0.55, 0.35))
		draw_circle(corner, 14, INK, false, 3.0)


func _row_sea(k: int, y: float) -> void:
	for i in 5:
		var px := fmod(_h(k, 10 + i) * view.x + _t * 12.0, view.x)
		var py := y + _h(k, 20 + i) * ROW
		draw_arc(Vector2(px, py), 12, PI * 1.15, PI * 1.85, 6, Color(1, 1, 1, 0.45), 3.0)
	if _landmark(k):
		var lp := Vector2(_h(k, 70) * (view.x - 200.0) + 100.0, y + ROW * 0.5)
		draw_colored_polygon(_ellp(lp.x, lp.y, 70, 50), Color(0.96, 0.86, 0.55))
		draw_colored_polygon(_ellp(lp.x, lp.y, 52, 34), Color(0.55, 0.55, 0.6))
		for j in 4:
			draw_circle(lp, 26.0 - j * 6.0, Color(0.9, 0.2, 0.2) if j % 2 == 0 else Color.WHITE)
		var beam := _t * 1.5
		draw_colored_polygon(PackedVector2Array([lp, lp + Vector2(cos(beam - 0.15), sin(beam - 0.15)) * 260.0,
			lp + Vector2(cos(beam + 0.15), sin(beam + 0.15)) * 260.0]), Color(1, 1, 0.7, 0.18))
		return
	if _h(k, 5) < 0.35:
		var px2 := 60.0 + _h(k, 6) * (view.x - 120.0)
		var py2 := y + ROW * 0.5
		draw_colored_polygon(_ellp(px2, py2, 62, 40), Color(0.96, 0.86, 0.55))
		draw_colored_polygon(_ellp(px2, py2, 48, 28), Color(0.45, 0.78, 0.36))
		_palm(Vector2(px2 - 14, py2 - 6))
		_palm(Vector2(px2 + 18, py2 + 4))
		# beach umbrella
		draw_circle(Vector2(px2 + 40, py2 + 26), 10, Color(1.0, 0.4, 0.4))
		draw_arc(Vector2(px2 + 40, py2 + 26), 10, 0, PI, 6, Color.WHITE, 3.0)
	if _h(k, 7) < 0.45:
		# sailboat with a wake, actually sailing
		var bx := _mover_x(k, 8, 30.0)
		var by := y + ROW * 0.4
		for j in 4:
			draw_arc(Vector2(bx, by + 30 + j * 14.0), 10.0 + j * 7.0, 0.3, PI - 0.3, 8, Color(1, 1, 1, 0.5 - j * 0.1), 3.0)
		draw_colored_polygon(PackedVector2Array([Vector2(bx - 10, by - 20), Vector2(bx + 10, by - 20),
			Vector2(bx + 8, by + 16), Vector2(bx, by + 24), Vector2(bx - 8, by + 16)]), Color(0.95, 0.4, 0.3))
		draw_colored_polygon(PackedVector2Array([Vector2(bx, by - 18), Vector2(bx + 18, by + 6), Vector2(bx, by + 8)]), Color.WHITE)
	if _h(k, 30) < 0.12:
		# whale spout
		var wp := Vector2(_h(k, 31) * view.x, y + ROW * 0.6)
		draw_colored_polygon(_ellp(wp.x, wp.y, 40, 16), Color(0.25, 0.35, 0.55))
		var sp := fmod(_t, 2.0)
		if sp < 0.8:
			for j in 5:
				var a := -PI * 0.5 + (float(j) - 2.0) * 0.3
				draw_circle(wp + Vector2(cos(a), sin(a)) * sp * 50.0, 5.0, Color(1, 1, 1, 0.8 - sp))


func _row_snow(k: int, y: float) -> void:
	if _landmark(k):
		var lc := Vector2(_h(k, 70) * (view.x - 220.0) + 110.0, y + ROW * 0.5)
		draw_colored_polygon(_ellp(lc.x, lc.y, 100, 60), Color(0.70, 0.85, 0.95))
		draw_arc(lc, 80, 0.2, 1.4, 10, Color(1, 1, 1, 0.7), 3.0)
		var sk := lc + Vector2(cos(_t * 1.3) * 70.0, sin(_t * 1.3) * 40.0)
		draw_circle(sk, 6, Color(0.9, 0.2, 0.3))
		draw_circle(sk + Vector2(0, -6), 4, Color(1.0, 0.85, 0.7))
		return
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
	if _h(k, 40) < 0.4:
		# skier carving down the slope, leaving a trail
		var sx := _mover_x(k, 41, 50.0)
		var sy := y + ROW * 0.5 + sin(_t * 2.0 + k) * 20.0
		for j in 8:
			draw_circle(Vector2(sx - j * 10.0 * (1.0 if _h(k, 42) < 0.5 else -1.0), sy + sin(_t * 2.0 + k - j * 0.3) * 20.0 - sin(_t * 2.0 + k) * 20.0),
				2.0, Color(0.6, 0.7, 0.85, 0.6))
		draw_circle(Vector2(sx, sy), 6, Color(0.2, 0.5, 1.0))
		draw_circle(Vector2(sx, sy - 6), 4, Color(1.0, 0.85, 0.7))
	if _h(k, 50) < 0.25:
		var sm := Vector2(_h(k, 51) * view.x, y + ROW * 0.3)
		draw_circle(sm, 16, Color.WHITE)
		draw_circle(sm, 16, Color(0.6, 0.7, 0.85), false, 2.0)
		draw_circle(sm + Vector2(0, -2), 9, Color.WHITE)
		draw_circle(sm + Vector2(0, -2), 3, Color(1.0, 0.5, 0.1))


func _row_city(k: int, y: float) -> void:
	for i in 3:
		var w := 90.0 + _h(k, 10 + i) * 80.0
		var h := 60.0 + _h(k, 20 + i) * 70.0
		var px := float(i) * view.x / 3.0 + _h(k, 30 + i) * 40.0
		var py := y + _h(k, 40 + i) * (ROW - h)
		if not _far_from_ribbon(px + w * 0.5, py + h * 0.5, w * 0.5 + 40.0):
			continue
		if _landmark(k) and i == 1:
			# TV tower, seen from above: rings around a glowing top
			var tc := Vector2(px + w * 0.5, py + h * 0.5)
			for j in 4:
				draw_circle(tc, 46.0 - j * 9.0, Color(0.30, 0.34, 0.55) if j % 2 == 0 else Color(0.85, 0.85, 0.95))
			draw_circle(tc, 8, Color(1.0, 0.3, 0.3, 0.6 + 0.4 * sin(_t * 4.0)))
			continue
		draw_rect(Rect2(px + 8, py + 10, w, h), Color(0, 0, 0, 0.3))
		draw_rect(Rect2(px, py, w, h), Color(0.22, 0.25, 0.42))
		draw_rect(Rect2(px + 6, py + 6, w - 12, h - 12), Color(0.18, 0.20, 0.34))
		var lit: Color = theme["detail"]
		for wx in int((w - 16) / 14.0):
			for wy in int((h - 16) / 14.0):
				if _h(k * 97 + i, wx * 13 + wy) < 0.4:
					draw_rect(Rect2(px + 10 + wx * 14, py + 10 + wy * 14, 7, 7), Color(lit, 0.85))
		if _h(k, 60 + i) < 0.4:   # blinking neon sign on the roof
			var on := int(_t * 2.0 + i) % 3 != 0
			draw_rect(Rect2(px + 10, py + h - 18, w * 0.5, 8), Color(1.0, 0.3, 0.7, 0.9 if on else 0.2))
	# cars with headlights on the road
	for j in 2:
		var wy := offset + (view.y - (y + ROW * (0.3 + j * 0.4)))
		var rx := _ribbon_x(wy)
		var cy := y + ROW * (0.3 + j * 0.4)
		var up := j == 0
		var cx := rx + (-14.0 if up else 14.0)
		var cyy := cy + fmod(_t * (60.0 if up else -60.0) + _h(k, 70 + j) * ROW, ROW)
		draw_rect(Rect2(cx - 8, cyy - 13, 16, 26), Color.from_hsv(_h(k, 72 + j), 0.6, 0.9))
		var front := -18.0 if up else 18.0
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 6, cyy + front * 0.7), Vector2(cx + 6, cyy + front * 0.7),
			Vector2(cx + 16, cyy + front * 3.0), Vector2(cx - 16, cyy + front * 3.0)]), Color(1, 1, 0.7, 0.25))


func _stars(k: int, y: float) -> void:
	for i in 10:
		var px := _h(k, 10 + i) * view.x
		var py := y + _h(k, 30 + i) * ROW
		var tw := 0.5 + 0.5 * sin(_t * 3.0 + i + k)
		draw_circle(Vector2(px, py), 1.2 + _h(k, 50 + i) * 2.0, Color(1, 1, 1, 0.4 + 0.6 * tw))


func _row_space(k: int, y: float) -> void:
	for i in 10:
		var px := _h(k, 10 + i) * view.x
		var py := y + _h(k, 30 + i) * ROW
		var tw := 0.5 + 0.5 * sin(_t * 3.0 + i + k)
		draw_circle(Vector2(px, py), 1.2 + _h(k, 50 + i) * 2.0, Color(1, 1, 1, 0.4 + 0.6 * tw))
	if _landmark(k):
		var sc := Vector2(_h(k, 70) * (view.x - 240.0) + 120.0, y + ROW * 0.5)
		draw_set_transform(sc, _t * 0.3, Vector2.ONE)
		draw_rect(Rect2(-90, -10, 180, 20), Color(0.3, 0.45, 0.8))
		for j in 4:
			draw_rect(Rect2(-86 + j * 46, -26, 36, 52), Color(0.25, 0.35, 0.7))
			draw_rect(Rect2(-86 + j * 46, -26, 36, 52), Color(0.6, 0.75, 1.0), false, 2.0)
		draw_circle(Vector2.ZERO, 26, Color(0.85, 0.87, 0.92))
		draw_circle(Vector2.ZERO, 10, Color(1.0, 0.4, 0.4, 0.6 + 0.4 * sin(_t * 5.0)))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if _h(k, 3) < 0.12:
		var px2 := _h(k, 4) * view.x
		var c := Color.from_hsv(_h(k, 5), 0.5, 0.9)
		draw_circle(Vector2(px2, y + 60), 46, c.darkened(0.3))
		draw_circle(Vector2(px2 - 8, y + 52), 40, c)
		draw_arc(Vector2(px2, y + 60), 64, 2.6, 3.7, 12, Color(1, 1, 1, 0.5), 5.0)
	if _h(k, 20) < 0.5:
		# tumbling asteroids drifting sideways
		var ax := _mover_x(k, 21, 25.0)
		var ay := y + _h(k, 22) * ROW
		draw_set_transform(Vector2(ax, ay), _t * (0.6 + _h(k, 23)), Vector2.ONE)
		var r := 12.0 + _h(k, 24) * 14.0
		var pts := PackedVector2Array()
		for j in 8:
			var a := j * TAU / 8.0
			pts.append(Vector2(cos(a), sin(a)) * r * (0.75 + 0.25 * _h(k * 7 + j, 25)))
		draw_colored_polygon(pts, Color(0.55, 0.48, 0.45))
		draw_circle(Vector2(r * 0.2, -r * 0.2), r * 0.25, Color(0.42, 0.36, 0.34))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_clouds() -> void:
	var par := 1.5
	var first := int(floor(offset * par / 420.0)) - 1
	for k in range(first, first + 5):
		var cy := view.y + offset * par - float(k + 1) * 420.0
		var cx := _h(k, 99) * view.x
		var s := 0.8 + _h(k, 98) * 0.7
		var a := 0.55 if theme.get("kind") != "city" else 0.18
		var nc := _count_art("cloud_", 8)
		if nc > 0:
			var key := "cloud_%02d" % (1 + int(_h(k, 97) * nc) % nc)
			var cw := 260.0 * s
			Art.draw_centered(self, key, Vector2(cx + 70.0, cy + 120.0), cw, 0.0, Color(0, 0, 0, 0.10))   # its shadow on the ground
			Art.draw_centered(self, key, Vector2(cx, cy), cw, 0.0, Color(1, 1, 1, 0.62 if theme.get("kind") != "city" else 0.35))
			continue
		a *= 0.6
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
