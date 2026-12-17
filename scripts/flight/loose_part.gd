class_name LoosePart
extends Node2D
## A part that was knocked off the plane (or a wrench pickup). It pops up,
## tumbles and falls. Fly under it to bolt it back on.

var part := "wing_l"          # wing_l / wing_r / engine / gun / plate / wrench
var tier := 1
var vel := Vector2.ZERO
var spin := 0.0
var age := 0.0
var view_h := 1280.0
var scroll := 0.0             # wrenches ride the world scroll; parts fall on their own
var t := 0.0


func launch(p_part: String, p_tier: int, at: Vector2, p_view_h: float) -> void:
	part = p_part
	tier = p_tier
	position = at
	view_h = p_view_h
	z_index = 18
	if part == "wrench":
		vel = Vector2(randf_range(-30, 30), 40.0)
		spin = randf_range(-3.0, 3.0)
	else:
		var side := -1.0 if part == "wing_l" else (1.0 if part == "wing_r" else randf_range(-1.0, 1.0))
		# flung far enough that catching it means leaving your line
		vel = Vector2(side * randf_range(150.0, 230.0), -randf_range(220.0, 300.0))
		spin = side * randf_range(5.0, 8.0)


func catchable() -> bool:
	return age > FlightCfg.PART_CATCH_DELAY


func _process(delta: float) -> void:
	t += delta
	age += delta
	if part == "wrench":
		position += (vel + Vector2(0, scroll)) * delta
	else:
		vel.y = minf(vel.y + 660.0 * delta, 500.0)
		vel.x *= 1.0 - 0.6 * delta
		position += vel * delta
	rotation += spin * delta
	if position.y > view_h + 120.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	if part == "wrench":
		var glow := 0.5 + 0.5 * sin(t * 8.0)
		draw_circle(Vector2.ZERO, 26.0, Color(1.0, 0.85, 0.3, 0.25 + 0.2 * glow))
		if Art.has("pickup_wrench"):
			Art.draw_centered(self, "pickup_wrench", Vector2.ZERO, 64.0)
			return
		draw_line(Vector2(-14, 14), Vector2(10, -10), HeroPlane.OUT, 9.0)
		draw_line(Vector2(-14, 14), Vector2(10, -10), Color(0.78, 0.8, 0.84), 5.0)
		draw_circle(Vector2(12, -12), 9.0, HeroPlane.OUT)
		draw_circle(Vector2(12, -12), 7.0, Color(0.78, 0.8, 0.84))
		draw_circle(Vector2(15, -15), 4.0, Color(0.35, 0.28, 0.22))
		return
	# blink faster near the bottom so the player knows time is running out
	if position.y > view_h - 260.0 and int(t * 14.0) % 2 == 0:
		modulate.a = 0.55
	else:
		modulate.a = 1.0
	draw_circle(Vector2.ZERO, 40.0, Color(1.0, 0.9, 0.4, 0.16))
	HeroPlane.draw_part(self, part, tier, Transform2D(0.0, Vector2(0.82, 0.82), 0.0, Vector2.ZERO), Vector2.ZERO, t)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
