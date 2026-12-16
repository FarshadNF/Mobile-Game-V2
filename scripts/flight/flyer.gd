class_name FlightFlyer
extends SquadThing
## A single enemy that flies a PATH in screen space (not scrolled with the
## world): sweeps in from a side, V-dives, or loops. Groups of them follow the
## same path one after another, like classic arcade waves.

signal shoot(from: Vector2, vel: Vector2, kind: String, cost: int)
signal died(f: FlightFlyer)

var path := "sweep_l"       # sweep_l, sweep_r, dive, loop_l, loop_r
var delay := 0.0
var life := 0.0
var hp := 2.0
var max_hp := 2.0
var view := Vector2(720, 1280)
var target: Node2D
var gun_t := 2.0
var gun_interval := 0.0     # 0 = doesn't shoot
var speed := 1.0
var lane_x := 360.0         # for "dive"
var _prev := Vector2.ZERO
var _flap := 0.0


func setup(p_path: String, p_hp: float, p_delay: float, p_view: Vector2, p_target: Node2D) -> void:
	path = p_path
	hp = p_hp
	max_hp = p_hp
	delay = p_delay
	view = p_view
	target = p_target
	kind = "flyer"
	position = _at(0.0)
	_prev = position
	visible = false
	z_index = 8
	gun_t = randf_range(0.8, 2.0)


func _at(s: float) -> Vector2:
	var w := view.x
	match path:
		"sweep_l":
			return Vector2(-60.0 + s * (w + 120.0), 160.0 + 260.0 * s + sin(s * 6.0) * 60.0)
		"sweep_r":
			return Vector2(w + 60.0 - s * (w + 120.0), 160.0 + 260.0 * s + sin(s * 6.0) * 60.0)
		"dive":
			var y := -60.0 + s * 900.0
			var x := lane_x + (s - 0.55) * (s - 0.55) * (1.0 if lane_x < w * 0.5 else -1.0) * 1600.0 * float(s > 0.55)
			return Vector2(x, y)
		"loop_l", "loop_r":
			var dir := -1.0 if path == "loop_l" else 1.0
			if s < 0.3:
				return Vector2(w * 0.5 + dir * w * 0.3, -60.0 + s / 0.3 * 420.0)
			if s < 0.75:
				var a := (s - 0.3) / 0.45 * TAU
				return Vector2(w * 0.5 + dir * w * 0.3 * cos(a), 360.0 + 150.0 * sin(a))
			return Vector2(w * 0.5 + dir * w * 0.3 + dir * (s - 0.75) * 4.0 * w, 360.0 - (s - 0.75) * 1600.0)
	return Vector2(w * 0.5, -100.0)


func _process(delta: float) -> void:
	super(delta)
	if delay > 0.0:
		delay -= delta
		return
	visible = true
	life += delta * 0.16 * speed
	_prev = position
	position = _at(life)
	_flap += delta * 16.0
	if life >= 1.0:
		queue_free()
		return
	if gun_interval > 0.0 and target != null and position.y > 60.0 and position.y < view.y * 0.6:
		gun_t -= delta
		if gun_t <= 0.0:
			gun_t = gun_interval
			var dir := (target.position - position).normalized()
			shoot.emit(position + dir * 20.0, dir * 380.0, "seed", 1)


func hit_test(p: Vector2) -> bool:
	return alive and visible and p.distance_to(position) < 34.0


func hit(dmg: float) -> bool:
	if not alive or not visible:
		return false
	hp -= dmg
	hit_flash = 1.0
	if hp <= 0.0:
		alive = false
		died.emit(self)
		queue_free()
	return true


func extent() -> Vector2:
	return Vector2(24, 22) if visible else Vector2(-999, -999)


func _draw() -> void:
	if not visible:
		return
	var v := position - _prev
	var ang := atan2(v.y, v.x) - PI * 0.5 if v.length() > 0.1 else 0.0
	var tint := Color(1, 0.7, 0.7) if hit_flash > 0.5 else Color.WHITE
	var pk := "enemy_gunner_pigeon" if gun_interval > 0.0 and Art.has("enemy_gunner_pigeon") else "enemy_pigeon"
	if Art.has(pk):
		draw_set_transform(Vector2.ZERO, ang, Vector2.ONE)
		Art.draw_xf(self, pk, Transform2D(ang, Vector2.ZERO), 70.0, tint, 0.86 + 0.14 * sin(_flap))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	draw_set_transform(Vector2.ZERO, ang, Vector2(1.4, 1.4))
	var f := sin(_flap) * 5.0
	poly(PackedVector2Array([Vector2(-4, -2), Vector2(-20, -6 + f), Vector2(-14, 4), Vector2(-4, 6)]), Color(0.55, 0.6, 0.72), 2.0)
	poly(PackedVector2Array([Vector2(4, -2), Vector2(20, -6 + f), Vector2(14, 4), Vector2(4, 6)]), Color(0.55, 0.6, 0.72), 2.0)
	poly(ell(0, 0, 7, 11, 12), Color(0.7, 0.74, 0.84).lerp(Color.WHITE, hit_flash * 0.6), 2.0)
	draw_circle(Vector2(0, 12), 5.0, Color(0.45, 0.62, 0.55))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
