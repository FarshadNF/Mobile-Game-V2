class_name Obstacle
extends Node2D
## Hazards. Six types, each with its own silhouette, motion and hit radius.

const BIRD := 0
const BALLOON := 1
const DRONE := 2
const UFO := 3
const STORM := 4
const METEOR := 5
const SLIPPER := 6   # mom's flying slipper: thrown in an arc, never misses (almost)
const COW := 7       # a cow on party balloons. don't ask.

const NAMES := ["bird", "balloon", "drone", "ufo", "storm", "meteor", "slipper", "cow"]

var kind: int = BIRD
var hit_radius: float = 24.0
var vel := Vector2(-60, 0)
var base_y := 0.0
var t: float = 0.0
var counted: bool = false
var min_dist: float = 99999.0

var _flash: float = 0.0
var _bolt_seed: int = 0


static func kind_from_name(n: String) -> int:
	var i := NAMES.find(n)
	return i if i >= 0 else BIRD


func setup(kind_name: String, pos: Vector2, tough: float = 1.0) -> void:
	kind = kind_from_name(kind_name)
	position = pos
	base_y = pos.y
	t = randf() * TAU
	_bolt_seed = randi()
	var data: Dictionary = ConfigBalance.OBSTACLES.get(kind_name, ConfigBalance.OBSTACLES["bird"])
	hit_radius = float(data["r"])
	var spd := float(data["speed"]) * (0.85 + 0.25 * tough)
	match kind:
		BIRD:
			vel = Vector2(spd, 0.0)
		BALLOON:
			vel = Vector2(spd, -26.0)
		DRONE:
			vel = Vector2(spd, 0.0)
		UFO:
			vel = Vector2(spd, 0.0)
		STORM:
			vel = Vector2(spd, 0.0)
		METEOR:
			vel = Vector2(spd, 250.0)
		SLIPPER:
			vel = Vector2(spd, -170.0)
		COW:
			vel = Vector2(spd, 0.0)
	z_index = 20
	queue_redraw()


func _ready() -> void:
	z_index = 20


func _physics_process(delta: float) -> void:
	t += delta
	position += vel * delta
	match kind:
		BIRD:
			position.y = base_y + sin(t * 3.4) * 46.0
		BALLOON:
			position.x += sin(t * 1.7) * 24.0 * delta
			position.y = base_y - t * 26.0
		UFO:
			position.y = base_y + sin(t * 1.9) * 30.0
		DRONE:
			position.y = base_y + sin(t * 4.6) * 18.0
		STORM:
			position.y = base_y + sin(t * 0.9) * 12.0
			if randf() < delta * 2.2:
				_flash = 1.0
		METEOR:
			rotation += delta * 5.0
		SLIPPER:
			vel.y += 300.0 * delta          # thrown arc
			rotation += delta * 13.0
		COW:
			position.y = base_y + sin(t * 1.4) * 22.0
			rotation = sin(t * 1.1) * 0.12
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta * 6.0)
	queue_redraw()


# ------------------------------------------------------------------ draw ---

func _draw() -> void:
	match kind:
		BIRD:
			_draw_bird()
		BALLOON:
			_draw_balloon()
		DRONE:
			_draw_drone()
		UFO:
			_draw_ufo()
		STORM:
			_draw_storm()
		METEOR:
			_draw_meteor()
		SLIPPER:
			_draw_slipper()
		COW:
			_draw_cow()


func _draw_bird() -> void:
	var flap := sin(t * 11.0)
	var body := Color(0.99, 0.99, 1.00)
	var ink := Color(0.13, 0.16, 0.24)
	var shade := Color(0.74, 0.79, 0.90)

	# wings: filled, flapping, outlined so they read against sky and ground
	for s in [-1.0, 1.0]:
		# clamp so the tip never dips below the trailing edge (self-intersecting
		# polygons fail to triangulate)
		var tip := Vector2(30.0 * s, minf(-4.0 - flap * 20.0 * s, 1.5))
		var mid := Vector2(16.0 * s, minf(-2.0 - flap * 9.0 * s, 1.0))
		var wing := PackedVector2Array([
			Vector2(2.0 * s, -2), mid, tip, Vector2(26.0 * s, 6.0), Vector2(6.0 * s, 5),
		])
		draw_colored_polygon(wing, body if s > 0.0 else shade)
		var closed := wing.duplicate()
		closed.append(wing[0])
		draw_polyline(closed, ink, 2.6, true)

	# body
	var b := PackedVector2Array()
	for i in 14:
		var a := TAU * float(i) / 14.0
		b.append(Vector2(cos(a) * 13.0, sin(a) * 8.5) + Vector2(2, 1))
	draw_colored_polygon(b, body)
	var bc := b.duplicate()
	bc.append(b[0])
	draw_polyline(bc, ink, 2.6, true)

	# tail
	draw_colored_polygon(PackedVector2Array([
		Vector2(-11, -1), Vector2(-24, -6), Vector2(-22, 3), Vector2(-11, 4),
	]), shade)

	# beak + eye
	draw_colored_polygon(PackedVector2Array([
		Vector2(13, -2), Vector2(24, 1), Vector2(13, 4),
	]), Color(1.0, 0.68, 0.16))
	draw_circle(Vector2(8, -3), 2.6, ink)
	draw_circle(Vector2(8.7, -3.7), 1.0, Color(1, 1, 1))


func _draw_balloon() -> void:
	var bob := sin(t * 1.7) * 3.0
	var col := Color(0.95, 0.36, 0.42)
	var col2 := Color(1.0, 0.62, 0.30)
	# envelope
	draw_circle(Vector2(0, bob), 24.0, col)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-24, bob), Vector2(-9, bob + 22), Vector2(9, bob + 22), Vector2(24, bob),
	]), col)
	draw_circle(Vector2(-7, bob - 6), 10.0, Color(1, 1, 1, 0.22))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9, bob + 4), Vector2(9, bob + 4), Vector2(9, bob + 22), Vector2(-9, bob + 22),
	]), col2)
	# ropes + basket
	draw_line(Vector2(-7, bob + 22), Vector2(-6, bob + 32), Color(0.3, 0.25, 0.2), 1.5)
	draw_line(Vector2(7, bob + 22), Vector2(6, bob + 32), Color(0.3, 0.25, 0.2), 1.5)
	draw_rect(Rect2(-9, bob + 32, 18, 12), Color(0.52, 0.38, 0.22), true)
	draw_rect(Rect2(-9, bob + 32, 18, 3), Color(0.68, 0.52, 0.32), true)


func _draw_drone() -> void:
	var body := Color(0.18, 0.20, 0.26)
	var metal := Color(0.38, 0.42, 0.52)
	# arms
	draw_line(Vector2(-18, -12), Vector2(18, 12), body, 4.0)
	draw_line(Vector2(-18, 12), Vector2(18, -12), body, 4.0)
	# rotors
	var spin := sin(t * 30.0)
	for p in [Vector2(-19, -13), Vector2(19, -13), Vector2(-19, 13), Vector2(19, 13)]:
		draw_circle(p, 10.0, Color(1, 1, 1, 0.13))
		draw_line(p + Vector2(-10 * spin, 0), p + Vector2(10 * spin, 0), metal, 2.0)
	# chassis
	draw_circle(Vector2.ZERO, 12.0, metal)
	draw_circle(Vector2.ZERO, 8.0, body)
	# camera eye
	draw_circle(Vector2(0, 2), 4.0, Color(0.95, 0.25, 0.25))
	draw_circle(Vector2(0, 2), 2.0, Color(1, 0.75, 0.75))
	# blinking nav light
	if int(t * 3.0) % 2 == 0:
		draw_circle(Vector2(0, -10), 2.5, Color(1, 0.3, 0.3))


func _draw_ufo() -> void:
	# beam
	var beam_a := 0.10 + 0.06 * sin(t * 5.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16, 8), Vector2(16, 8), Vector2(34, 78), Vector2(-34, 78),
	]), Color(0.55, 1.0, 0.75, beam_a))
	# saucer
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.7, 0.52))
	draw_circle(Vector2.ZERO, 22.0, Color(0.42, 0.46, 0.56))
	draw_circle(Vector2.ZERO, 16.0, Color(0.56, 0.61, 0.72))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# dome
	draw_circle(Vector2(0, -6), 13.0, Color(0.62, 0.88, 0.95, 0.92))
	draw_circle(Vector2(-4, -9), 6.0, Color(1, 1, 1, 0.55))
	# rim lights
	for i in 5:
		var x := -20.0 + i * 10.0
		var on := int(t * 4.0 + i) % 3 == 0
		draw_circle(Vector2(x, 3), 2.8, Color(1, 0.9, 0.35) if on else Color(0.35, 0.4, 0.5))


func _draw_storm() -> void:
	var base := Color(0.24, 0.26, 0.34, 0.94)
	var dark := Color(0.17, 0.18, 0.25, 0.95)
	draw_circle(Vector2(-30, 10), 28.0, base)
	draw_circle(Vector2(4, -8), 34.0, base)
	draw_circle(Vector2(34, 10), 26.0, base)
	draw_circle(Vector2(-2, 16), 24.0, dark)
	draw_circle(Vector2(20, 16), 20.0, dark)
	# lightning
	var flick := _flash
	if flick > 0.05:
		var rng := RandomNumberGenerator.new()
		rng.seed = _bolt_seed + int(t * 14.0)
		var pts := PackedVector2Array()
		var x := rng.randf_range(-18.0, 18.0)
		var y := 16.0
		pts.append(Vector2(x, y))
		for i in 4:
			x += rng.randf_range(-14.0, 14.0)
			y += 14.0
			pts.append(Vector2(x, y))
		draw_polyline(pts, Color(1.0, 1.0, 0.55, flick), 5.0)
		draw_polyline(pts, Color(1, 1, 1, flick), 2.0)
		draw_circle(Vector2(0, 0), 60.0, Color(1, 1, 0.8, flick * 0.12))


func _draw_meteor() -> void:
	# flame tail
	for i in 4:
		var p := Vector2(14.0 + i * 11.0, -6.0 - i * 3.0)
		var r := 13.0 - i * 2.4
		draw_circle(p, maxf(r, 2.0), Color(1.0, 0.55, 0.15, 0.45 - i * 0.09))
	draw_circle(Vector2.ZERO, 20.0, Color(0.45, 0.24, 0.14))
	draw_circle(Vector2(-3, -3), 15.0, Color(0.62, 0.34, 0.18))
	draw_circle(Vector2(-6, -6), 9.0, Color(1.0, 0.60, 0.22))
	draw_circle(Vector2(-7, -7), 5.0, Color(1.0, 0.90, 0.62))


func _draw_slipper() -> void:
	var ink := Color(0.13, 0.16, 0.24)
	var sole := Color(0.25, 0.55, 0.95)
	var strap := Color(1.0, 0.85, 0.25)
	# motion streaks (drawn unrotated would be nicer, but spin sells the throw)
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * float(i) / 16.0
		var rx := 24.0
		var ry := 10.0 + (2.5 if cos(a) > 0.0 else 0.0)   # wider at the toe
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, sole)
	var closed := pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed, ink, 2.6, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, -6), Vector2(-4, -6), Vector2(-6, 6), Vector2(-14, 6)]), sole.darkened(0.2))
	# the V strap
	draw_line(Vector2(10, 0), Vector2(0, -8), strap, 4.0, true)
	draw_line(Vector2(10, 0), Vector2(0, 8), strap, 4.0, true)
	draw_circle(Vector2(10, 0), 2.8, ink)


func _draw_cow() -> void:
	var ink := Color(0.13, 0.16, 0.24)
	var white := Color(0.98, 0.98, 0.98)
	var spot := Color(0.15, 0.15, 0.18)
	var pink := Color(1.0, 0.70, 0.75)
	# balloons on strings
	var cols := [Color(1.0, 0.36, 0.40), Color(0.35, 0.75, 1.0), Color(1.0, 0.82, 0.25)]
	for i in 3:
		var bp := Vector2(-14.0 + float(i) * 14.0, -60.0 - float(i % 2) * 8.0 + sin(t * 2.0 + float(i)) * 2.0)
		draw_line(Vector2(-4.0 + float(i) * 4.0, -14), bp + Vector2(0, 10), Color(1, 1, 1, 0.8), 1.5, true)
		draw_circle(bp, 10.0, cols[i])
		draw_arc(bp, 10.0, 0.0, TAU, 18, ink, 2.0, true)
		draw_circle(bp + Vector2(-3, -3), 2.5, Color(1, 1, 1, 0.6))
	# legs dangling
	for lx in [-16.0, -6.0, 8.0, 18.0]:
		var sw := sin(t * 3.0 + lx) * 3.0
		draw_line(Vector2(lx, 8), Vector2(lx + sw, 24), ink, 4.0, true)
	# body
	var body := PackedVector2Array()
	for i in 18:
		var a := TAU * float(i) / 18.0
		body.append(Vector2(cos(a) * 26.0, sin(a) * 15.0))
	draw_colored_polygon(body, white)
	draw_circle(Vector2(-8, -3), 6.0, spot)
	draw_circle(Vector2(10, 5), 4.5, spot)
	var bc := body.duplicate()
	bc.append(body[0])
	draw_polyline(bc, ink, 2.6, true)
	# head (facing the player, i.e. left)
	draw_circle(Vector2(-28, -6), 11.0, white)
	draw_arc(Vector2(-28, -6), 11.0, 0.0, TAU, 20, ink, 2.4, true)
	draw_circle(Vector2(-33, 0), 6.0, pink)
	draw_circle(Vector2(-35, 0), 1.3, ink)
	draw_circle(Vector2(-31, 0), 1.3, ink)
	# surprised eyes
	draw_circle(Vector2(-30, -10), 3.4, Color(1, 1, 1))
	draw_arc(Vector2(-30, -10), 3.4, 0.0, TAU, 10, ink, 1.5, true)
	draw_circle(Vector2(-31, -10), 1.6, ink)
	# horns
	draw_line(Vector2(-24, -15), Vector2(-20, -21), Color(0.95, 0.88, 0.7), 3.0, true)
	draw_line(Vector2(-32, -16), Vector2(-34, -22), Color(0.95, 0.88, 0.7), 3.0, true)
	# tail
	draw_line(Vector2(25, -2), Vector2(33, -8 + sin(t * 5.0) * 3.0), ink, 2.0, true)
