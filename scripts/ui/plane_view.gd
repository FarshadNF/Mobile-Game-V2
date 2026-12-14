class_name PlaneView
extends Control
## Draws a squad plane model inside UI (hangar showcase, menu, cards).

var tier := 1
var model_scale := 2.0
var silhouette := false
var bob := true
var mood := "normal"
var podium := false
var _t := 0.0


static func make(p_tier: int, p_scale: float, min_size: Vector2) -> PlaneView:
	var v := PlaneView.new()
	v.tier = p_tier
	v.model_scale = p_scale
	v.custom_minimum_size = min_size
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	if podium:
		var pr := minf(size.x, size.y) * 0.42
		draw_set_transform(c + Vector2(0, pr * 0.15), 0.0, Vector2(1.0, 0.55))
		draw_circle(Vector2.ZERO, pr, Color(0, 0, 0, 0.25))
		draw_circle(Vector2.ZERO, pr * 0.92, Color(1, 1, 1, 0.12))
		draw_arc(Vector2.ZERO, pr * 0.92, 0, TAU, 40, Color(1, 1, 1, 0.35), 4.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var off := Vector2(0, sin(_t * 2.0) * 6.0) if bob else Vector2.ZERO
	if silhouette:
		modulate = Color(0.05, 0.08, 0.2, 0.85)
	Craft.draw(self, tier, c + off, model_scale, _t, not silhouette, mood)
