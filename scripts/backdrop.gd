class_name Backdrop
extends Node2D
## Screen-space parallax scenery. Lives inside a CanvasLayer so it never moves
## with the camera; scrolling is faked with per-layer offsets.

var theme: Dictionary = {}
var ground_y := 1140.0
var view := Vector2(720, 1280)
var scroll := 0.0

var _sky_tex: Texture2D
var _stars: Array = []
var _clouds: Array = []
var _time := 0.0
var _flash := 0.0


func setup(p_theme: Dictionary, p_ground_y: float, p_view: Vector2) -> void:
	theme = p_theme
	ground_y = p_ground_y
	view = p_view
	_build_sky()
	_build_stars()
	_build_clouds()
	queue_redraw()


func _build_sky() -> void:
	var img := Image.create(4, 256, false, Image.FORMAT_RGBA8)
	var top: Color = theme["sky_top"]
	var bot: Color = theme["sky_bottom"]
	for y in 256:
		var t := float(y) / 255.0
		var c := top.lerp(bot, pow(t, 0.9))
		for x in 4:
			img.set_pixel(x, y, c)
	_sky_tex = ImageTexture.create_from_image(img)


func _build_stars() -> void:
	_stars.clear()
	if not bool(theme.get("night", false)):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 991
	for i in 70:
		_stars.append({
			"p": Vector2(rng.randf() * view.x, rng.randf() * ground_y * 0.8),
			"s": rng.randf_range(1.2, 3.0),
			"a": rng.randf_range(0.35, 1.0),
			"ph": rng.randf() * TAU,
		})


func _build_clouds() -> void:
	_clouds.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in 7:
		_clouds.append({
			"p": Vector2(rng.randf() * view.x, rng.randf_range(110.0, ground_y * 0.62)),
			"s": rng.randf_range(0.6, 1.5),
			"v": rng.randf_range(6.0, 20.0),
		})


func set_flash(v: float) -> void:
	_flash = clampf(v, 0.0, 1.0)
	queue_redraw()


func update_scroll(cam_x: float, delta: float) -> void:
	scroll = cam_x
	_time += delta
	for c in _clouds:
		c["p"].x -= float(c["v"]) * delta
		if c["p"].x < -180.0:
			c["p"].x = view.x + 160.0
			c["p"].y = randf_range(110.0, ground_y * 0.62)
	queue_redraw()


func _draw() -> void:
	if _sky_tex != null:
		draw_texture_rect(_sky_tex, Rect2(Vector2.ZERO, view), false)

	_draw_stars()
	_draw_celestial()
	_draw_hills(theme["hill_far"], 0.22, ground_y - 250.0, 42.0, 0.0042, 0.0)
	_draw_hills(theme["hill_near"], 0.42, ground_y - 150.0, 58.0, 0.0061, 140.0)
	_draw_clouds()
	_draw_ground()

	if _flash > 0.001:
		draw_rect(Rect2(Vector2.ZERO, view), Color(1, 1, 1, _flash * 0.5))


func _draw_stars() -> void:
	if _stars.is_empty():
		return
	for s in _stars:
		var tw: float = 0.65 + 0.35 * sin(_time * 2.2 + float(s["ph"]))
		var col := Color(1, 1, 1, float(s["a"]) * tw)
		var p: Vector2 = s["p"]
		var sz: float = s["s"]
		draw_rect(Rect2(p.x - scroll * 0.05 - sz * 0.5, p.y - sz * 0.5, sz, sz), col)


func _draw_celestial() -> void:
	if bool(theme.get("night", false)):
		var mp := Vector2(view.x * 0.84, view.y * 0.30)
		draw_circle(mp, 64.0, Color(1, 1, 0.95, 0.08))
		draw_circle(mp, 44.0, Color(1, 1, 0.96, 0.14))
		draw_circle(mp, 34.0, Color(0.95, 0.97, 1.0, 0.92))
		draw_circle(mp + Vector2(-10, -8), 26.0, Color(0.86, 0.90, 0.98, 0.55))
	else:
		# kept clear of the top band so titles and the coin pill stay readable
		var sp := Vector2(view.x * 0.84, view.y * 0.30)
		draw_circle(sp, 92.0, Color(1, 0.93, 0.62, 0.08))
		draw_circle(sp, 62.0, Color(1, 0.94, 0.66, 0.14))
		draw_circle(sp, 42.0, Color(1, 0.97, 0.82, 0.80))


func _draw_hills(col: Color, parallax: float, base_y: float, amp: float, freq: float, phase: float) -> void:
	var steps := 26
	var pts := PackedVector2Array()
	pts.append(Vector2(0, view.y))
	var off := scroll * parallax
	for i in steps + 1:
		var x := float(i) * view.x / float(steps)
		var wx := x + off + phase
		var y := base_y - sin(wx * freq) * amp - sin(wx * freq * 2.7 + 1.3) * amp * 0.35
		pts.append(Vector2(x, y))
	pts.append(Vector2(view.x, view.y))
	draw_colored_polygon(pts, col)


func _draw_clouds() -> void:
	var tint := Color(1, 1, 1, 0.55) if not bool(theme.get("night", false)) else Color(0.55, 0.62, 0.80, 0.28)
	for c in _clouds:
		var p: Vector2 = c["p"]
		var s: float = c["s"]
		# clouds drift independently, plus a small parallax nudge
		var x := p.x - fmod(scroll * 0.35, view.x * 2.0)
		if x < -220.0:
			x += view.x * 2.0
		var r := 42.0 * s
		draw_circle(Vector2(x - r * 0.85, p.y), r * 0.72, tint)
		draw_circle(Vector2(x + r * 0.15, p.y - r * 0.25), r * 0.95, tint)
		draw_circle(Vector2(x + r * 1.05, p.y + r * 0.10), r * 0.66, tint)


func _draw_ground() -> void:
	var g: Color = theme["ground"]
	var gd: Color = theme["ground_dark"]
	draw_rect(Rect2(0, ground_y, view.x, view.y - ground_y), g)
	# sunlit top edge
	draw_rect(Rect2(0, ground_y, view.x, 5), g.lightened(0.24))
	draw_rect(Rect2(0, ground_y + 5, view.x, 5), gd)

	# grass tufts, scrolling with the world so the ground reads as terrain
	var step := 34.0
	var base := int(floor(scroll / step))
	var off := -fmod(scroll, step)
	var i := 0
	var x := off - step
	while x < view.x + step:
		var idx := base + i
		var r1 := _hash(idx)
		var r2 := _hash(idx * 7 + 13)
		if r1 < 0.62:
			var tx := x + r2 * step
			var h := 7.0 + r1 * 22.0
			var col := g.lightened(0.10 + r2 * 0.12)
			draw_line(Vector2(tx, ground_y + 10), Vector2(tx + (r2 - 0.5) * 9.0, ground_y + 10 - h),
				col, 3.0, true)
			draw_line(Vector2(tx + 5, ground_y + 10),
				Vector2(tx + 5 + (r1 - 0.5) * 11.0, ground_y + 10 - h * 0.68), col, 2.5, true)
		i += 1
		x += step

	# soft shadow at the very bottom for depth
	var bottom := Rect2(0, view.y - 46.0, view.x, 46.0)
	draw_rect(bottom, Color(gd.r, gd.g, gd.b, 0.35))


func _hash(n: int) -> float:
	var v := sin(float(n) * 127.1 + 311.7) * 43758.5453
	return v - floor(v)
