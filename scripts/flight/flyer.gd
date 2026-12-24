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

## ---- squad (formation) mode: enter -> hold & shoot -> dive at the player -> leave
## Members of one squad are spawned together, so their ages match and they
## share the formation centre without a shared object.
var slot := Vector2.ZERO        # offset from the formation centre
var hold_y := 300.0
var hold_secs := 10.0
var dive_at := -1.0             # age at which this member breaks off and dives
var pattern := "aim"            # aim | spread3 | ring
var leader := false
var burst2 := false             # members fire a 2-shot burst (later levels)
var _age := 0.0
var _st := "enter"              # enter, hold, dive, back, leave
var _from := Vector2.ZERO
var _dive_v := Vector2.ZERO
var _charge := 0.0              # telegraph glow before a shot (0..1)
## ---- aggression (they hunt, not just pass by)
var peck_chance := 0.0          # sweepers may break off and peck at the plane
var _peck := 0.0                # >0: winding up a peck (s left), -1: pecking
var _peck_done := false
var _track_x := -1.0            # formations slide to stay above the plane
const PECK_WIND := 0.4
const ENTER_SECS := 1.6
const CHARGE_SECS := 0.5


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
		"ambush_l", "ambush_r":
			# from BEHIND: up from the bottom corner, curving across the screen
			var d := 1.0 if path == "ambush_l" else -1.0
			var x0 := w * 0.5 - d * (w * 0.5 - 70.0)
			return Vector2(x0 + d * s * w * 0.8 + sin(s * PI) * d * 60.0, view.y + 80.0 - s * (view.y + 220.0))
		"snake":
			# a weaving column down the middle (each member follows the one ahead)
			return Vector2(w * 0.5 + sin(s * 3.0 * PI + 0.3) * w * 0.33, -60.0 + s * (view.y + 140.0))
	return Vector2(w * 0.5, -100.0)


func _process(delta: float) -> void:
	super(delta)
	if delay > 0.0:
		delay -= delta
		return
	visible = true
	if path == "squad":
		_squad(delta)
		return
	_prev = position
	_flap += delta * 16.0
	if _peck != 0.0:
		_tick_peck(delta)
		return
	life += delta * 0.16 * speed
	position = _at(life)
	if life >= 1.0:
		queue_free()
		return
	# a sweeper that ends up in front of the plane may break off and peck at it
	if not _peck_done and target != null and peck_chance > 0.0 and position.y > 120.0 \
			and position.y < target.position.y - 160.0 and absf(position.x - target.position.x) < 260.0:
		_peck_done = true
		if randf() < peck_chance:
			_peck = PECK_WIND
			Audio.play_gap("sfx_pigeon_dive", 0.3, randf_range(1.05, 1.2), -9.0)
			return
	if position.y > 60.0 and position.y < view.y * 0.72:
		_guns(delta)


## Wind up (hover + flash), then dive at where the plane is going.
func _tick_peck(delta: float) -> void:
	if _peck > 0.0:
		_peck -= delta
		_charge = 1.0 - _peck / PECK_WIND
		position += Vector2(0, -30.0) * delta          # pull up before the strike
		if _peck <= 0.0:
			_peck = -1.0
			_charge = 0.0
			var aim := target.position + (Vector2(target.vel.x * 0.3, 0) if target is HeroPlane else Vector2.ZERO) if target != null else position + Vector2.DOWN
			_dive_v = (aim - position).normalized() * 600.0
		return
	if target != null and position.y < target.position.y - 180.0:
		var want := (target.position - position).normalized() * _dive_v.length()
		_dive_v = _dive_v.lerp(want, clampf(delta * 1.4, 0.0, 1.0))
	position += _dive_v * delta
	if position.y > view.y + 60.0 or position.x < -80.0 or position.x > view.x + 80.0:
		queue_free()


func _centre(age: float) -> Vector2:
	# the formation drifts to stay over the plane (slowly, so it can be outflown)
	var cx := view.x * 0.5
	if _track_x >= 0.0:
		cx = _track_x
	cx = clampf(cx + sin(age * 0.55) * 80.0, 150.0, view.x - 150.0)
	var press := minf(maxf(age - ENTER_SECS, 0.0) * 9.0, 150.0)  # and creeps closer
	return Vector2(cx, hold_y + press + sin(age * 1.1) * 18.0)


## The squad keeps its shape: every member bobs with the SAME phase.
func _slot_pos(age: float) -> Vector2:
	return _centre(age) + slot + Vector2(sin(age * 1.7) * 5.0, cos(age * 2.2) * 4.0)


func _squad(delta: float) -> void:
	_age += delta
	_prev = position
	_flap += delta * 16.0
	if target != null:
		_track_x = target.position.x if _track_x < 0.0 else lerpf(_track_x, target.position.x, clampf(delta * 0.5, 0.0, 1.0))
	match _st:
		"enter":
			var k := clampf(_age / ENTER_SECS, 0.0, 1.0)
			var e := 1.0 - pow(1.0 - k, 3.0)
			var to := _slot_pos(_age)
			# swing in on a curve from the spawn point
			var mid := _from.lerp(to, 0.5) + Vector2((to.x - view.x * 0.5) * -0.6, 120.0)
			position = _from.lerp(mid, e).lerp(mid.lerp(to, e), e)
			if k >= 1.0:
				_st = "hold"
		"hold":
			position = _slot_pos(_age)
			_guns(delta)
			if dive_at > 0.0 and _age >= dive_at and target != null:
				_st = "dive"
				var aim := target.position + Vector2(target.vel.x * 0.25 if target is HeroPlane else 0.0, 0)
				_dive_v = (aim - position).normalized() * 620.0
				Audio.play_gap("sfx_pigeon_dive", 0.3, randf_range(0.95, 1.1), -8.0)
			elif _age >= ENTER_SECS + hold_secs:
				_st = "leave"
		"dive":
			# commit to the dive, curving slightly toward the plane early on
			if target != null and position.y < target.position.y - 200.0:
				var want := (target.position - position).normalized() * _dive_v.length()
				_dive_v = _dive_v.lerp(want, clampf(delta * 1.2, 0.0, 1.0))
			position += _dive_v * delta
			if position.y > view.y + 60.0 or position.x < -80.0 or position.x > view.x + 80.0:
				# loop round: re-enter from the top and fly back into the slot
				_st = "back" if _age < ENTER_SECS + hold_secs - 2.0 else "gone"
				position = Vector2(clampf(position.x, 60.0, view.x - 60.0), -60.0)
				_from = position
				if _st == "gone":
					queue_free()
		"back":
			position = position.move_toward(_slot_pos(_age), 420.0 * delta)
			if position.distance_to(_slot_pos(_age)) < 6.0:
				_st = "hold"
				dive_at = _age + 3.5
		"leave":
			position += Vector2(0, -320.0) * delta
			if position.y < -80.0:
				queue_free()


## Shoot with a visible wind-up glow so every shot is fair to dodge.
func _guns(delta: float) -> void:
	if gun_interval <= 0.0 or target == null:
		return
	gun_t -= delta
	var was := _charge
	_charge = clampf(1.0 - gun_t / CHARGE_SECS, 0.0, 1.0) if gun_t < CHARGE_SECS else 0.0
	if was <= 0.0 and _charge > 0.0:
		Audio.play_gap("sfx_enemy_charge", 0.25, randf_range(0.95, 1.1), -14.0)
	if gun_t > 0.0:
		return
	gun_t = gun_interval * randf_range(0.85, 1.2)
	_charge = 0.0
	var lead_v := Vector2(target.vel.x * 0.22, 0) if target is HeroPlane else Vector2.ZERO
	var dir := (target.position + lead_v - position).normalized()
	var muzzle := position + dir * 24.0
	match pattern:
		"spread3":
			for a: float in [-0.22, 0.0, 0.22]:
				shoot.emit(muzzle, dir.rotated(a) * 330.0, "feather", 1)
		"ring":
			for i in 8:
				shoot.emit(position, Vector2.DOWN.rotated(TAU * float(i) / 8.0 + _age) * 240.0, "spike", 1)
		_:
			if burst2:
				# gunner pigeon: a pair of fast cherry pits, the second leading the plane
				shoot.emit(muzzle, dir * 460.0, "cherry", 1)
				var lead := (target.position + Vector2(target.vel.x * 0.18 if target is HeroPlane else 0.0, 0) - position).normalized()
				shoot.emit(muzzle + lead * 14.0, lead * 460.0, "cherry", 1)
			else:
				shoot.emit(muzzle, dir * 420.0, "seed", 1)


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


var _face := 0.0                 # smoothed heading (birds turn, they do not snap)


## Heading: along the flight path, smoothed; in formation toward the plane
## (a little); leaving, straight up.
func _update_face(delta: float) -> void:
	var v := position - _prev
	var want := _face
	if v.length() > 0.4:
		want = atan2(v.y, v.x) - PI * 0.5
	if path == "squad" and (_st == "hold" or _st == "back") and target != null:
		var d := target.position - position
		want = clampf(atan2(d.y, d.x) - PI * 0.5, -0.4, 0.4)
	elif path == "squad" and _st == "leave":
		want = PI
	_face = lerp_angle(_face, want, clampf(delta * 7.0, 0.0, 1.0))


func _draw() -> void:
	if not visible:
		return
	_update_face(get_process_delta_time())
	var ang := _face
	if _charge > 0.0:
		var mz := position + (target.position - position).normalized() * 26.0 if target != null else position
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_circle(to_local(mz), 6.0 + 12.0 * _charge, Color(1.0, 0.35, 0.2, 0.25 + 0.35 * _charge))
		draw_circle(to_local(mz), 3.0 + 6.0 * _charge, Color(1.0, 0.9, 0.6, 0.5 + 0.5 * _charge))
	Glow.shadow(self, Vector2(14, 34), 64.0, 26.0, 0.34)
	var tint := Color(1.0 + 1.8 * hit_flash, 1.0 + 1.8 * hit_flash, 1.0 + 1.8 * hit_flash)
	# squad members flap for real (rig frames); the leader and lone gunners keep the slingshot art
	# anyone who shoots wears the bandana and slingshot; all of them flap (rig frames)
	var gunner := gun_interval > 0.0
	var pk := SquadThing.bird_key(gunner)
	var squash := 0.86 + 0.14 * sin(_flap)
	if Art.has(pk + "_f1"):
		pk = "%s_f%d" % [pk, SquadThing.flap_frame(_flap * 0.55)]
		squash = 1.0
	if Art.has(pk):
		draw_set_transform(Vector2.ZERO, ang, Vector2.ONE)
		var wsz := (86.0 if leader else 74.0) * (1.0 + 0.1 * hit_flash)
		Art.draw_xf(self, pk, Transform2D(ang, Vector2.ZERO), wsz, tint, squash * (1.0 - 0.06 * hit_flash))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	draw_set_transform(Vector2.ZERO, ang, Vector2(1.4, 1.4))
	var f := sin(_flap) * 5.0
	poly(PackedVector2Array([Vector2(-4, -2), Vector2(-20, -6 + f), Vector2(-14, 4), Vector2(-4, 6)]), Color(0.55, 0.6, 0.72), 2.0)
	poly(PackedVector2Array([Vector2(4, -2), Vector2(20, -6 + f), Vector2(14, 4), Vector2(4, 6)]), Color(0.55, 0.6, 0.72), 2.0)
	poly(ell(0, 0, 7, 11, 12), Color(0.7, 0.74, 0.84).lerp(Color.WHITE, hit_flash * 0.6), 2.0)
	draw_circle(Vector2(0, 12), 5.0, Color(0.45, 0.62, 0.55))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
