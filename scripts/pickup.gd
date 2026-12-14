class_name Pickup
extends Node2D
## Collectables: coins plus three power-ups and a fuel can.

const COIN := 0
const FUEL := 1
const SHIELD := 2
const MAGNET := 3
const X2 := 4

const NAMES := ["coin", "fuel", "shield", "magnet", "x2"]

var kind: int = COIN
var value: int = 1
var t: float = 0.0
var base_y: float = 0.0
var magnetized: bool = false

var _phase: float = 0.0


static func kind_from_name(n: String) -> int:
	var i := NAMES.find(n)
	return i if i >= 0 else COIN


func setup(p_kind: int, pos: Vector2) -> void:
	kind = p_kind
	position = pos
	base_y = pos.y
	t = randf() * TAU
	_phase = randf() * TAU
	z_index = 15
	queue_redraw()


func _ready() -> void:
	z_index = 15


func _physics_process(delta: float) -> void:
	t += delta
	if kind == COIN:
		position.y = base_y + sin(t * 2.6 + _phase) * 5.0
	queue_redraw()


func _draw() -> void:
	match kind:
		COIN:
			_draw_coin()
		FUEL:
			_draw_fuel()
		SHIELD:
			_draw_shield()
		MAGNET:
			_draw_magnet()
		X2:
			_draw_x2()


func _glow(col: Color, r: float) -> void:
	draw_circle(Vector2.ZERO, r * 2.1, Color(col.r, col.g, col.b, 0.10))
	draw_circle(Vector2.ZERO, r * 1.5, Color(col.r, col.g, col.b, 0.14))


func _draw_coin() -> void:
	# A slow, shallow spin: the coin must always read as a coin, never a sliver.
	var squish := 0.58 + 0.42 * absf(cos(t * 2.1 + _phase))
	_glow(Color(1.0, 0.85, 0.25), 13.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(squish, 1.0))
	draw_circle(Vector2.ZERO, 15.0, Color(0.86, 0.60, 0.06))
	draw_circle(Vector2.ZERO, 12.6, Color(0.99, 0.78, 0.12))
	draw_circle(Vector2.ZERO, 8.6, Color(1.0, 0.89, 0.34))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# embossed bar, squashed with the disc
	if squish > 0.72:
		var a := (squish - 0.72) / 0.28
		draw_rect(Rect2(-2.4, -6.5, 4.8, 13.0), Color(1, 0.96, 0.70, 0.55 * a), true)
		draw_rect(Rect2(-6.0, -1.8, 12.0, 3.6), Color(1, 0.96, 0.70, 0.45 * a), true)


func _draw_fuel() -> void:
	_glow(Color(0.35, 0.90, 0.45), 15.0)
	var bob := sin(t * 2.2 + _phase) * 2.5
	var o := Vector2(0, bob)
	draw_rect(Rect2(o + Vector2(-11, -15), Vector2(22, 30)), Color(0.16, 0.62, 0.28), true)
	draw_rect(Rect2(o + Vector2(-11, -15), Vector2(22, 5)), Color(0.24, 0.80, 0.38), true)
	draw_rect(Rect2(o + Vector2(-5, -20), Vector2(10, 6)), Color(0.12, 0.45, 0.20), true)
	# fuel level stripe
	draw_rect(Rect2(o + Vector2(-6, -4), Vector2(12, 16)), Color(0.85, 1.0, 0.88, 0.85), true)
	draw_rect(Rect2(o + Vector2(-6, 2), Vector2(12, 10)), Color(1, 1, 1, 0.25), true)


func _draw_shield() -> void:
	_glow(Color(0.35, 0.88, 1.0), 16.0)
	var pts := PackedVector2Array()
	for i in 6:
		var a := -PI * 0.5 + TAU * float(i) / 6.0
		pts.append(Vector2(cos(a), sin(a)) * 16.0)
	draw_colored_polygon(pts, Color(0.30, 0.82, 0.98))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.85, 0.98, 1.0), 2.5)
	draw_circle(Vector2.ZERO, 7.0, Color(1, 1, 1, 0.75))
	draw_circle(Vector2.ZERO, 4.0, Color(0.55, 0.95, 1.0))


func _draw_magnet() -> void:
	_glow(Color(1.0, 0.40, 0.45), 15.0)
	var col := Color(0.92, 0.24, 0.32)
	draw_arc(Vector2(0, 2), 12.0, PI, TAU, 20, col, 8.0)
	draw_rect(Rect2(-16, 2, 8, 11), col, true)
	draw_rect(Rect2(8, 2, 8, 11), col, true)
	draw_rect(Rect2(-16, 9, 8, 6), Color(0.85, 0.88, 0.95), true)
	draw_rect(Rect2(8, 9, 8, 6), Color(0.85, 0.88, 0.95), true)


func _draw_x2() -> void:
	_glow(Color(1.0, 0.78, 0.25), 16.0)
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + TAU * float(i) / 10.0
		var r := 18.0 if i % 2 == 0 else 8.0
		pts.append(Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, Color(1.0, 0.80, 0.24))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(1, 1, 0.85), 2.0)
	draw_circle(Vector2.ZERO, 8.5, Color(0.12, 0.09, 0.03, 0.85))
	var f := ThemeDB.fallback_font
	draw_string(f, Vector2(-7, 5), "2x", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 0.88, 0.35))
