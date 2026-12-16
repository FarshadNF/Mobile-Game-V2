class_name BuddyDrone
extends Node2D
## Nut's helper gadget: a little RC plane that flies beside the brothers and
## shoots on its own. Picked up from supply crates; lasts for the level.

var plane: HeroPlane
var side := -1.0
var t := 0.0
var fire_t := 0.0


func _process(delta: float) -> void:
	t += delta
	if plane == null or not is_instance_valid(plane):
		return
	var want := plane.position + Vector2(side * 92.0, 34.0 + sin(t * 3.0 + side) * 8.0)
	position = position.lerp(want, clampf(delta * 8.0, 0.0, 1.0))
	visible = plane.visible
	queue_redraw()


func _draw() -> void:
	var ol := HeroPlane.OUT
	if Art.has("drone_rc"):
		Art.draw_centered(self, "drone_rc", Vector2.ZERO, 54.0)
		return
	draw_colored_polygon(PackedVector2Array([Vector2(-22, 2), Vector2(22, 2), Vector2(22, 10), Vector2(-22, 10)]), Color(0.75, 0.6, 1.0))
	draw_polyline(PackedVector2Array([Vector2(-22, 2), Vector2(22, 2), Vector2(22, 10), Vector2(-22, 10), Vector2(-22, 2)]), ol, 2.0)
	draw_colored_polygon(HeroPlane._ellipse(Vector2(0, 4), 7, 18, 12), Color(0.95, 0.95, 1.0))
	draw_circle(Vector2(0, -2), 4.0, Color(0.4, 0.7, 1.0))
	var a := t * 40.0
	draw_line(Vector2(0, -16) + Vector2(cos(a), 0) * 12.0, Vector2(0, -16) - Vector2(cos(a), 0) * 12.0, Color(0.3, 0.25, 0.22, 0.7), 3.0)
