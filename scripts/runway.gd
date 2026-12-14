class_name Runway
extends Node2D
## The landing strip that ends every stage. Touching down here gently refuels
## the plane and pays a bonus; hitting the ground anywhere else is fatal.

var length := 780.0
var ground_y := 1140.0
var active := true
var t := 0.0


func setup(x: float, p_ground_y: float, p_length: float) -> void:
	position = Vector2(x, p_ground_y)
	ground_y = p_ground_y
	length = p_length
	active = true
	queue_redraw()


func contains_x(x: float) -> bool:
	return active and x >= position.x and x <= position.x + length


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	if not active:
		return
	var w := length

	# approach beacon: dashed vertical guide above the threshold so the player
	# can judge the descent from far away
	for i in 14:
		var yy := -30.0 - float(i) * 78.0
		var a := 0.42 - float(i) * 0.026
		if a <= 0.0:
			break
		draw_rect(Rect2(-4, yy, 8, 40), Color(1.0, 0.86, 0.38, a))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16, -18), Vector2(16, -18), Vector2(0, 6),
	]), Color(1.0, 0.86, 0.38, 0.75))

	# asphalt
	draw_rect(Rect2(0, 2, w, 96), Color(0.24, 0.26, 0.32))
	draw_rect(Rect2(0, 2, w, 5), Color(0.40, 0.43, 0.50))
	draw_rect(Rect2(0, 92, w, 6), Color(0.16, 0.17, 0.22))
	# edge lines
	draw_rect(Rect2(0, 10, w, 3), Color(1, 1, 1, 0.42))
	draw_rect(Rect2(0, 86, w, 3), Color(1, 1, 1, 0.30))
	# threshold: a row of stripes, reads as a runway rather than two bars
	for i in 6:
		draw_rect(Rect2(24.0 + float(i) * 30.0, 24, 16, 50), Color(1, 1, 1, 0.88))
	# centre dashes
	var x := 240.0
	while x < w - 70.0:
		draw_rect(Rect2(x, 45, 48, 9), Color(1, 1, 1, 0.70))
		x += 96.0
	# edge lights, blinking in sequence
	var n := int(w / 78.0)
	for i in n + 1:
		var lx := 20.0 + float(i) * 78.0
		if lx > w - 12.0:
			break
		var on := int(t * 3.0 + float(i)) % 3 != 0
		var col := Color(1.0, 0.85, 0.35, 0.95) if on else Color(0.35, 0.30, 0.18, 0.6)
		draw_circle(Vector2(lx, -6), 5.0, col)
	# approach chevrons before the strip
	for i in 3:
		var cx := -60.0 - float(i) * 46.0
		var a := 0.75 - float(i) * 0.2
		draw_polyline(PackedVector2Array([
			Vector2(cx, 20), Vector2(cx + 22, 44), Vector2(cx, 68),
		]), Color(1.0, 0.9, 0.4, a), 6.0)
	# "LAND" marking
	var f := ThemeDB.fallback_font
	draw_string(f, Vector2(w * 0.5 - 46.0, 88.0), "LAND", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1, 1, 1, 0.30))
