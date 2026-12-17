class_name BaronFlyby
extends Node2D
## The Baron overtakes the brothers: his golden racer comes from behind
## (bottom of the screen), roars past at speed, wobbles in their wake,
## and sheds a few gold trim pieces that turn into coins. Not a target.

signal shed(at: Vector2)

var view := Vector2(720, 1280)
var t := 0.0
var lane_x := 200.0
var _shed_at := [0.35, 0.55, 0.75]
const DUR := 2.6


func _ready() -> void:
	z_index = 24
	position = Vector2(lane_x, view.y + 220.0)


func _process(delta: float) -> void:
	t += delta
	var k := t / DUR
	# fast overtake with a cheeky sideways weave
	position = Vector2(lane_x + sin(k * PI * 2.0) * 70.0, lerpf(view.y + 240.0, -300.0, ease(k, 0.75)))
	while not _shed_at.is_empty() and k >= float(_shed_at[0]):
		_shed_at.pop_front()
		shed.emit(position + Vector2(randf_range(-40, 40), 60))
	if k >= 1.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var bank := cos((t / DUR) * PI * 2.0) * 0.18
	# shadow on the ground, then the plane slightly narrowed by its bank
	Art.draw_xf(self, "baron_plane", Transform2D(0.0, Vector2(26, 40)), 250.0, Color(0, 0, 0, 0.22), cos(bank))
	Art.draw_xf(self, "baron_plane", Transform2D(sin(t * 6.0) * 0.03, Vector2.ZERO), 250.0, Color.WHITE, cos(bank))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# prop blur at the nose
	draw_circle(Vector2(0, -118), 26.0, Color(1, 1, 1, 0.12))
	# engine trail
	for i in 5:
		draw_circle(Vector2(randf_range(-6, 6), 120.0 + float(i) * 26.0), 10.0 + float(i) * 3.0, Color(1, 0.95, 0.8, 0.18 - float(i) * 0.03))
