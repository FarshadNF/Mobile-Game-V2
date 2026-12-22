class_name SpinWheel
extends Control
## The lucky wheel (free spin per day + spins for a rewarded ad; never money).
## LiveOps decides the result first (weighted, odds shown under the wheel);
## the wheel then spins and lands on it. Painted art (spin_wheel_face,
## spin_pointer) replaces the drawn wheel when it arrives.

signal landed(index: int)

const INK := Color(0.106, 0.149, 0.286)
const COLS := [Color(0.98, 0.78, 0.25), Color(0.36, 0.72, 0.95), Color(0.95, 0.45, 0.35), Color(0.55, 0.85, 0.45)]

var segs: Array = []
var angle := 0.0          # wheel rotation (radians)
var _spinning := false


func _ready() -> void:
	custom_minimum_size = Vector2(420, 440)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	segs = LiveOps.spin_segments()
	if not segs.is_empty():
		angle = -PI / float(segs.size())     # at rest the pointer sits on a prize, not on a line


func spinning() -> bool:
	return _spinning


## Spin so that segment `index` ends under the pointer (top).
func spin_to(index: int) -> void:
	if segs.is_empty():
		return
	_spinning = true
	var n := float(segs.size())
	var seg := TAU / n
	# segment i is centred at angle -PI/2 + (i + 0.5) * seg (before rotation);
	# we want that centre at -PI/2 (the pointer): rotation = -(i + 0.5) * seg
	var jitter := randf_range(-0.35, 0.35) * seg
	var target := -(float(index) + 0.5) * seg + jitter
	var base := angle - fmod(angle, TAU)
	var end := base + TAU * 5.0 + target
	while end < angle + TAU * 4.0:
		end += TAU
	Audio.play("ui_click", 1.2, -6.0)
	var tw := create_tween()
	tw.tween_method(_set_angle, angle, end, 3.4).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void:
		_spinning = false
		landed.emit(index))


var _last_tick := 0

func _set_angle(a: float) -> void:
	angle = a
	var n := maxi(segs.size(), 1)
	var tick := int(floor(a / (TAU / float(n))))
	if tick != _last_tick:
		_last_tick = tick
		Audio.play_gap("ui_click", 0.03, 1.6, -14.0)
	queue_redraw()


func _draw() -> void:
	var c := Vector2(size.x * 0.5, 230)
	var r := 190.0
	draw_circle(c + Vector2(8, 10), r + 14.0, Color(0, 0, 0, 0.3))
	if Art.has("spin_wheel_face"):
		var tx := Art.tex("spin_wheel_face")
		var k := (r * 2.0 + 20.0) / tx.get_size().x
		# the painted face has segment 0 CENTRED at the top; ours starts there
		draw_set_transform(c, angle + PI / float(maxi(segs.size(), 1)), Vector2(k, k))
		draw_texture(tx, -tx.get_size() * 0.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_circle(c, r + 14.0, Color(0.55, 0.36, 0.2))
		draw_arc(c, r + 14.0, 0.0, TAU, 64, INK, 5.0)
		var n := segs.size()
		for i in n:
			var a0 := angle - PI * 0.5 + TAU * float(i) / float(n)
			var a1 := a0 + TAU / float(n)
			var pts := PackedVector2Array([c])
			for k in 13:
				pts.append(c + Vector2.from_angle(lerpf(a0, a1, float(k) / 12.0)) * r)
			draw_colored_polygon(pts, COLS[i % COLS.size()])
			draw_line(c, c + Vector2.from_angle(a0) * r, INK, 4.0)
		draw_arc(c, r, 0.0, TAU, 64, INK, 4.0)
		for i in 16:
			draw_circle(c + Vector2.from_angle(TAU * float(i) / 16.0 + angle) * (r + 7.0), 4.0, Color(1.0, 0.9, 0.5))
	# prizes: icon + amount on every segment
	var f := UIKit.font()
	var n2 := segs.size()
	for i in n2:
		var mid := angle - PI * 0.5 + TAU * (float(i) + 0.5) / float(n2)
		var p := c + Vector2.from_angle(mid) * r * 0.64
		var s: Dictionary = segs[i]
		var ik := "icon_star" if str(s["kind"]) == "stars" else "icon_bolt"
		if Art.has(ik):
			var it := Art.tex(ik)
			var k2 := 40.0 / it.get_size().x
			draw_set_transform(p + Vector2(0, -16).rotated(mid + PI * 0.5), mid + PI * 0.5, Vector2(k2, k2))
			draw_texture(it, -it.get_size() * 0.5)
		var txt := Loc.num(int(s["amount"]))
		var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		draw_set_transform(p + Vector2(0, 22).rotated(mid + PI * 0.5), mid + PI * 0.5, Vector2.ONE)
		draw_string_outline(f, Vector2(-w * 0.5, 8), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 6, INK)
		draw_string(f, Vector2(-w * 0.5, 8), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# hub and pointer
	draw_circle(c, 30.0, Color(0.98, 0.78, 0.25))
	draw_arc(c, 30.0, 0.0, TAU, 32, INK, 5.0)
	if Art.has("spin_pointer"):
		var pt := Art.tex("spin_pointer")
		var k3 := 46.0 / pt.get_size().x
		draw_set_transform(c + Vector2(0, -r - 40.0), 0.0, Vector2(k3, k3))
		draw_texture(pt, -Vector2(pt.get_size().x * 0.5, pt.get_size().y * 0.15))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		var tip := c + Vector2(0, -r + 18.0)
		var pts2 := PackedVector2Array([tip, tip + Vector2(-24, -52), tip + Vector2(24, -52)])
		draw_colored_polygon(pts2, Color(0.95, 0.3, 0.25))
		draw_polyline(pts2 + PackedVector2Array([tip]), INK, 4.0)
