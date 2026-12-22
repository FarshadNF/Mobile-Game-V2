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


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	if mode == "pit":
		_draw_pit()
	else:
		_draw_gate()


func _draw_gate() -> void:
	var key := "finish_gate_w%d" % world
	if Art.has(key):
		Art.draw_centered(self, key, Vector2.ZERO, 720.0)
		return
	var half := 330.0
	# poles (shadow first)
	for sx: float in [-1.0, 1.0]:
		var x := sx * half
		draw_rect(Rect2(x - 10.0 + 14.0, -120.0 + 22.0, 20.0, 230.0), Color(0, 0, 0, 0.22))
		draw_rect(Rect2(x - 12.0, -122.0, 24.0, 234.0), INK)
		for i in 9:
			draw_rect(Rect2(x - 9.0, -119.0 + i * 25.0, 18.0, 12.5), Color(0.93, 0.24, 0.2))
			draw_rect(Rect2(x - 9.0, -106.5 + i * 25.0, 18.0, 12.5), Color(0.98, 0.95, 0.88))
		draw_circle(Vector2(x, -128.0), 16.0, INK)
		draw_circle(Vector2(x, -128.0), 12.0, Color(1.0, 0.8, 0.25))
	# bunting rope, sagging and swaying
	var sway := sin(t * 2.0) * 6.0
	var rope := PackedVector2Array()
	for i in 25:
		var u := float(i) / 24.0
		rope.append(Vector2(lerpf(-half, half, u), 40.0 + sin(u * PI) * (34.0 + sway)))
	draw_polyline(rope, INK, 3.0, true)
	var cols := [Color(0.93, 0.24, 0.2), Color(1.0, 0.8, 0.25), Color(0.3, 0.7, 0.95), Color(0.45, 0.8, 0.35)]
	for i in range(1, 24, 2):
		var a := rope[i]
		var b := rope[i + 1]
		var tip := (a + b) * 0.5 + Vector2(0, 26.0)
		draw_colored_polygon(PackedVector2Array([a, b, tip]), cols[(i / 2) % 4])
		draw_polyline(PackedVector2Array([a, tip, b]), INK, 2.0, true)
	# chequered banner
	var bw := half * 2.0 - 40.0
	var top := -118.0
	draw_rect(Rect2(-bw * 0.5 + 10.0, top + 12.0, bw, 64.0), Color(0, 0, 0, 0.2))
	draw_rect(Rect2(-bw * 0.5 - 4.0, top - 4.0, bw + 8.0, 64.0), INK)
	var n := 20
	for i in n:
		for j in 2:
			var c := Color(0.98, 0.95, 0.88) if (i + j) % 2 == 0 else Color(0.16, 0.17, 0.22)
			draw_rect(Rect2(-bw * 0.5 + bw * float(i) / float(n), top + 28.0 * float(j), bw / float(n) + 0.5, 28.0), c)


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
