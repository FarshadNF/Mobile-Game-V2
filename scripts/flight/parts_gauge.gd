class_name PartsGauge
extends Control
## HUD corner: a tiny silhouette of the plane. Attached parts are cream,
## missing parts red and blinking, armour plates as small pips. It replaces a
## health bar: you read it at a glance.

var plane: HeroPlane
var t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	if plane == null or not is_instance_valid(plane):
		return
	var c := size * 0.5
	draw_circle(c, 58.0, Color(0.1, 0.08, 0.14, 0.55))
	var on := Color(0.95, 0.9, 0.78)
	var off := Color(1.0, 0.3, 0.3, 0.35 + 0.65 * absf(sin(t * 6.0)))
	var ol := HeroPlane.OUT
	# wings
	for side: float in [-1.0, 1.0]:
		var part := "wing_l" if side < 0.0 else "wing_r"
		var col := on if plane.attached[part] else off
		var r := Rect2(c + Vector2(-46 if side < 0.0 else 12, -6), Vector2(34, 14))
		draw_rect(r, col)
		draw_rect(r, ol, false, 2.0)
	# body
	draw_rect(Rect2(c + Vector2(-10, -24), Vector2(20, 50)), on)
	draw_rect(Rect2(c + Vector2(-10, -24), Vector2(20, 50)), ol, false, 2.0)
	# engine
	draw_circle(c + Vector2(0, -34), 9.0, ol)
	draw_circle(c + Vector2(0, -34), 7.0, on if plane.attached["engine"] else off)
	# gun
	var g := Rect2(c + Vector2(12, -30), Vector2(7, 16))
	draw_rect(g, on if plane.attached["gun"] else off)
	draw_rect(g, ol, false, 2.0)
	# armour pips
	for i in plane.max_plates:
		var p := c + Vector2(-18 + i * 12, 40)
		draw_circle(p, 5.0, ol)
		draw_circle(p, 3.6, Color(0.6, 0.62, 0.66) if i < plane.plates else Color(0.25, 0.22, 0.28))
