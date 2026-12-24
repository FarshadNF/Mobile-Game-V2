class_name FinishGate
extends Node2D
## The end of every normal level: a finish gate the plane flies through.
## Art "finish_gate_w<world>" (a 720-wide banner arch, poles at the sides)
## is used when present; otherwise a hand-drawn rally gate: two striped
## poles, a chequered banner and a string of bunting.
##
## Also the mid-level PIT STOP balloon (mode "pit"): Nut hangs under a
## patched balloon with a wrench. Touch it: one part is fixed and the bolts
## you carry are banked (kept in full if you crash later).

const INK := Color(0.106, 0.149, 0.286)
var mode := "finish"        # "finish" | "pit"
var world := 1
var t := 0.0
var used := false
var painted := false          # the finish line is painted into the ground tile
var crossed := false


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	if mode == "pit":
		_draw_pit()
	else:
		_draw_gate()


## The finish line on the ground. When the world's finish tile is painted
## (finish_w<N>) only the flags and confetti are drawn here; otherwise a
## chequered strip across the whole width with a pole and flag at each end.
func _draw_gate() -> void:
	var half := 360.0
	if not painted:
		draw_rect(Rect2(-half, -30.0 + 8.0, half * 2.0, 60.0), Color(0, 0, 0, 0.18))
		var n := 24
		for i in n:
			for j in 2:
				var c := Color(0.98, 0.95, 0.88) if (i + j) % 2 == 0 else Color(0.16, 0.17, 0.22)
				draw_rect(Rect2(-half + half * 2.0 * float(i) / float(n), -30.0 + 30.0 * float(j), half * 2.0 / float(n) + 0.5, 30.0), c)
		draw_line(Vector2(-half, -32.0), Vector2(half, -32.0), INK, 4.0)
		draw_line(Vector2(-half, 32.0), Vector2(half, 32.0), INK, 4.0)
	# a pole with a waving chequered flag at each end
	for sx: float in [-1.0, 1.0]:
		var base := Vector2(sx * (half - 34.0), 10.0)
		draw_circle(base + Vector2(8, 10), 16.0, Color(0, 0, 0, 0.22))
		draw_line(base, base + Vector2(0, -120.0), INK, 9.0)
		draw_line(base, base + Vector2(0, -120.0), Color(0.93, 0.24, 0.2), 5.0)
		var wave := sin(t * 6.0 + sx) * 8.0
		var fl := base + Vector2(0, -118.0)
		var dirx := -sx
		for i in 4:
			for j in 3:
				var c2 := Color(0.98, 0.95, 0.88) if (i + j) % 2 == 0 else Color(0.16, 0.17, 0.22)
				var p0 := fl + Vector2(dirx * float(i) * 13.0, float(j) * 12.0 + sin(t * 6.0 + float(i)) * 3.0 + wave * float(i) / 4.0)
				draw_rect(Rect2(p0 - Vector2(6.5 if dirx < 0 else 0.0, 0), Vector2(13, 12)), c2)
		draw_circle(base + Vector2(0, -124.0), 7.0, Color(1.0, 0.8, 0.25))


func _draw_pit() -> void:
	if Art.has("pit_stop_balloon"):
		Art.draw_centered(self, "pit_stop_balloon", Vector2(0, sin(t * 2.0) * 6.0), 170.0, sin(t * 1.3) * 0.05)
		return
	var bob := sin(t * 2.0) * 6.0
	var c := Vector2(0, -60.0 + bob)
	draw_circle(c + Vector2(16, 26), 70.0, Color(0, 0, 0, 0.18))
	draw_circle(c, 72.0, INK)
	draw_circle(c, 67.0, Color(1.0, 0.8, 0.25))
	for k in 3:
		var x := (float(k) - 1.0) * 34.0
		draw_line(c + Vector2(x * 0.6, -64), c + Vector2(x, 64), Color(0.93, 0.24, 0.2), 10.0)
	draw_circle(c + Vector2(-24, -28), 14.0, Color(1, 1, 1, 0.55))
	for sx: float in [-1.0, 1.0]:
		draw_line(c + Vector2(sx * 40.0, 56.0), Vector2(sx * 26.0, 46.0 + bob), INK, 3.0)
	draw_rect(Rect2(-30.0, 44.0 + bob, 60.0, 34.0), INK)
	draw_rect(Rect2(-26.0, 48.0 + bob, 52.0, 26.0), Color(0.62, 0.42, 0.24))
	# the wrench sign
	draw_line(Vector2(-14, 61 + bob), Vector2(14, 61 + bob), Color(0.85, 0.87, 0.9), 6.0)
	draw_circle(Vector2(16, 61 + bob), 7.0, Color(0.85, 0.87, 0.9))
	if not used:
		var ph := fmod(t * 0.8, 1.0)
		draw_arc(Vector2(0, 10 + bob), 90.0 + 30.0 * ph, 0.0, TAU, 48, Color(1, 1, 1, 0.5 * (1.0 - ph)), 4.0, true)
