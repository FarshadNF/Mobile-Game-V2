class_name Launcher
extends Node2D
## Catapult on the ground. The arm winds back as you charge and snaps forward
## on release, which is the main feedback for the launch power.

var charge := 0.0
var snap := 0.0
var ground_y := 1140.0


func setup(x: float, p_ground_y: float) -> void:
	position = Vector2(x, p_ground_y)
	ground_y = p_ground_y
	queue_redraw()


func set_charge(v: float) -> void:
	charge = clampf(v, 0.0, 1.0)
	queue_redraw()


func fire() -> void:
	snap = 1.0


func _process(delta: float) -> void:
	if snap > 0.0:
		snap = maxf(0.0, snap - delta * 4.5)
		queue_redraw()


func _draw() -> void:
	# base
	draw_rect(Rect2(-52, -18, 104, 20), Color(0.32, 0.24, 0.17))
	draw_rect(Rect2(-52, -18, 104, 6), Color(0.44, 0.34, 0.24))
	draw_rect(Rect2(-14, -46, 28, 30), Color(0.38, 0.29, 0.20))
	# arm: wound back by charge, flung forward by snap
	var angle := -0.95 + charge * 0.55 - snap * 1.5
	var arm_len := 74.0
	var origin := Vector2(0, -44)
	var tip := origin + Vector2(cos(angle), sin(angle)) * arm_len
	draw_line(origin, tip, Color(0.55, 0.42, 0.28), 12.0)
	draw_circle(origin, 10.0, Color(0.30, 0.22, 0.15))
	draw_circle(tip, 7.0, Color(0.72, 0.56, 0.36))
	# power gauge on the base
	if charge > 0.01:
		draw_rect(Rect2(-48, 6, 96, 10), Color(0, 0, 0, 0.45))
		draw_rect(Rect2(-48, 6, 96.0 * charge, 10), Color(1.0, 0.55, 0.15).lerp(Color(0.35, 1.0, 0.45), charge))
