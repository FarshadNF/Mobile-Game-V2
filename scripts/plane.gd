class_name PlayerPlane
extends Node2D
## The player aircraft: side view, correct flight physics, tier-dependent look,
## engine trail, shield bubble and roll-out after touchdown.
##
## Hold  -> climb (burns fuel)
## Release -> gravity pulls you down (saves fuel)

signal crashed(reason: String)
signal touched_down(gentle: bool)

enum Phase { READY, FLYING, LANDED, CRASHED }

var phase: Phase = Phase.READY
var velocity := Vector2.ZERO
var input_held := false

var fuel := 30.0
var fuel_cap := 30.0
var speed := 260.0
var lift := 1.0

var body_color := Color(0.95, 0.96, 1.0)
var accent := Color(0.7, 0.8, 0.92)
var is_jet := false

var shield_time := 0.0
var invuln_time := 0.0

var y_min := 96.0
var y_max := 1040.0

var _prop := 0.0
var _bank := 0.0
var _trail: Line2D
var _trail_pts: PackedVector2Array = PackedVector2Array()
var _t := 0.0


func configure(p_speed: float, p_fuel: float, p_lift: float,
		p_color: Color, p_accent: Color, p_jet: bool,
		p_y_min: float, p_y_max: float) -> void:
	speed = p_speed
	fuel_cap = p_fuel
	fuel = p_fuel
	lift = p_lift
	body_color = p_color
	accent = p_accent
	is_jet = p_jet
	y_min = p_y_min
	y_max = p_y_max
	queue_redraw()


func _ready() -> void:
	z_index = 30
	_trail = Line2D.new()
	_trail.top_level = true
	_trail.width = 16.0
	_trail.joint_mode = Line2D.LINE_JOINT_ROUND
	_trail.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_trail.end_cap_mode = Line2D.LINE_CAP_ROUND
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 0.0))
	grad.set_color(1, Color(1, 1, 1, 0.45))
	grad.add_point(0.45, Color(1, 1, 1, 0.16))
	_trail.gradient = grad
	_trail.z_index = -1
	add_child(_trail)
	queue_redraw()


# ------------------------------------------------------------------ state ---

func launch(charge: float) -> void:
	phase = Phase.FLYING
	var c := clampf(charge, 0.0, 1.0)
	var vy := -lerpf(ConfigBalance.LAUNCH_VY_MIN, ConfigBalance.LAUNCH_VY_MAX, c)
	velocity = Vector2(speed, vy)
	input_held = false
	_trail_pts = PackedVector2Array()


func crash(_reason: String = "") -> void:
	if phase == Phase.CRASHED:
		return
	phase = Phase.CRASHED
	input_held = false
	_trail_pts = PackedVector2Array()
	if _trail != null:
		_trail.clear_points()
	crashed.emit(_reason)


func land(_gentle: bool = true) -> void:
	if phase != Phase.FLYING:
		return
	phase = Phase.LANDED
	input_held = false
	velocity = Vector2(velocity.x * 0.30, 0.0)
	touched_down.emit(_gentle)


func is_flying() -> bool:
	return phase == Phase.FLYING


func add_fuel(v: float) -> void:
	fuel = minf(fuel + v, fuel_cap)


func grant_shield(seconds: float) -> void:
	shield_time = maxf(shield_time, seconds)


func grant_invuln(seconds: float) -> void:
	invuln_time = maxf(invuln_time, seconds)


func has_shield() -> bool:
	return shield_time > 0.0


## Returns true if the hit was absorbed by a shield.
func absorb_hit() -> bool:
	if shield_time > 0.0:
		shield_time = 0.0
		invuln_time = 1.1
		return true
	return false


# --------------------------------------------------------------- physics ---

func _physics_process(delta: float) -> void:
	_t += delta
	if shield_time > 0.0:
		shield_time = maxf(0.0, shield_time - delta)
	if invuln_time > 0.0:
		invuln_time = maxf(0.0, invuln_time - delta)

	match phase:
		Phase.FLYING:
			_fly(delta)
		Phase.LANDED:
			_roll_out(delta)
		_:
			pass

	if phase == Phase.FLYING or phase == Phase.LANDED:
		_update_trail()
		queue_redraw()


func _fly(delta: float) -> void:
	var holding := input_held and fuel > 0.0
	if holding:
		velocity.y += (ConfigBalance.GRAVITY + ConfigBalance.LIFT_ACCEL * lift) * delta
		fuel = maxf(0.0, fuel - ConfigBalance.FUEL_HOLD_DRAIN * delta)
	else:
		velocity.y += ConfigBalance.GRAVITY * delta
		fuel = maxf(0.0, fuel - ConfigBalance.FUEL_IDLE_DRAIN * delta)

	var climb_cap := ConfigBalance.MAX_CLIMB * lift
	velocity.y = clampf(velocity.y, climb_cap, ConfigBalance.MAX_FALL)
	position += velocity * delta

	# soft ceiling / floor so the plane can never leave the playfield
	if position.y < y_min:
		position.y = y_min
		velocity.y = maxf(velocity.y, 40.0)
	elif position.y > y_max:
		position.y = y_max
		velocity.y = maxf(velocity.y, 0.0)

	var target_bank := clampf(velocity.y / 1500.0, -ConfigBalance.BANK_MAX, ConfigBalance.BANK_MAX * 1.4)
	_bank = lerpf(_bank, target_bank, clampf(delta * 9.0, 0.0, 1.0))
	rotation = _bank
	_prop += delta * (18.0 if is_jet else 34.0)


func _roll_out(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 620.0 * delta)
	position.x += velocity.x * delta
	_bank = lerpf(_bank, 0.0, clampf(delta * 6.0, 0.0, 1.0))
	rotation = _bank
	_prop += delta * 22.0


func _update_trail() -> void:
	if _trail == null:
		return
	var tail := global_position + Vector2(-42, 4).rotated(rotation)
	_trail_pts.append(tail)
	while _trail_pts.size() > 16:
		_trail_pts.remove_at(0)
	_trail.points = _trail_pts


# ------------------------------------------------------------------ draw ---

func _draw() -> void:
	var body := body_color
	var dark := accent
	var ink := accent.darkened(0.62)          # outline colour
	var shade := body.darkened(0.16)

	# --- silhouette parts (drawn back to front) ------------------------
	# root of every appendage sits *inside* the fuselage outline so nothing
	# looks detached at small sizes
	var wing := PackedVector2Array([
		Vector2(9, 3), Vector2(-15, 15), Vector2(-5, 18), Vector2(19, 7),
	])
	var fin := PackedVector2Array([
		Vector2(-32, -7), Vector2(-43, -30), Vector2(-36, -30), Vector2(-23, -8),
	])
	var stab := PackedVector2Array([
		Vector2(-33, 3), Vector2(-50, 9), Vector2(-39, 11), Vector2(-28, 5),
	])
	var body_pts := PackedVector2Array([
		Vector2(48, 0), Vector2(41, -6), Vector2(16, -11), Vector2(-12, -11),
		Vector2(-34, -8), Vector2(-44, -3), Vector2(-44, 3), Vector2(-34, 8),
		Vector2(-12, 11), Vector2(16, 11), Vector2(38, 7), Vector2(44, 4),
	])

	# soft contact shadow so the aircraft separates from a bright sky
	_shadow(body_pts, wing, fin, stab)

	# --- engine ---------------------------------------------------------
	if is_jet:
		var flame := 0.6 + 0.4 * sin(_t * 26.0)
		draw_circle(Vector2(-48, 0), 9.0 + 3.0 * flame, Color(1.0, 0.66, 0.22, 0.55))
		draw_circle(Vector2(-47, 0), 5.0, Color(1.0, 0.94, 0.72, 0.9))
		var pod := PackedVector2Array([
			Vector2(-6, 9), Vector2(-30, 10), Vector2(-34, 16), Vector2(-8, 17),
		])
		_poly(pod, dark.darkened(0.22), ink)
	else:
		# propeller: two thin blades on a hub
		var blade := Vector2(14.0, 0).rotated(_prop)
		draw_line(Vector2(48, 0), Vector2(48, 0) + blade, ink, 3.0, true)
		draw_line(Vector2(48, 0), Vector2(48, 0) - blade, ink, 3.0, true)
		draw_circle(Vector2(48, 0), 4.2, ink)
		draw_circle(Vector2(48, 0), 2.0, body.lightened(0.2))

	# --- airframe -------------------------------------------------------
	_poly(wing, dark, ink)
	_poly(fin, dark.lightened(0.12), ink)
	_poly(stab, dark.darkened(0.12), ink)
	_poly(body_pts, body, ink)

	# belly shading
	var belly := PackedVector2Array([
		Vector2(-34, 6), Vector2(-12, 10), Vector2(16, 10), Vector2(36, 6),
		Vector2(16, 7), Vector2(-12, 7), Vector2(-32, 4),
	])
	draw_colored_polygon(belly, shade)
	# spine highlight
	draw_line(Vector2(42, -3), Vector2(-8, -9), body.lightened(0.4), 2.0, true)

	# --- cockpit: an elongated window, not a round "eye" -----------------
	draw_set_transform(Vector2(31, -5), 0.0, Vector2(1.75, 1.0))
	draw_circle(Vector2.ZERO, 5.4, ink)
	draw_circle(Vector2.ZERO, 4.0, Color(0.52, 0.80, 0.98, 0.95))
	draw_circle(Vector2(-1.0, -1.0), 1.7, Color(1, 1, 1, 0.75))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# --- tier stripe ----------------------------------------------------
	draw_rect(Rect2(-14, -9, 18, 3), dark.darkened(0.3), true)

	# --- shield bubble --------------------------------------------------
	if shield_time > 0.0:
		var pulse := 0.5 + 0.5 * sin(_t * 8.0)
		var a := 0.30 + 0.25 * pulse
		if shield_time < 2.0 and int(_t * 8.0) % 2 == 0:
			a *= 0.35
		draw_circle(Vector2(2, 0), 46.0, Color(0.35, 0.90, 1.0, a * 0.35))
		draw_arc(Vector2(2, 0), 46.0, 0.0, TAU, 40, Color(0.55, 0.95, 1.0, a), 3.0, true)

	# --- invulnerability blink -----------------------------------------
	if invuln_time > 0.0 and int(_t * 16.0) % 2 == 0:
		draw_circle(Vector2(2, 0), 32.0, Color(1, 1, 1, 0.20))


## Filled polygon with a cartoon outline so the shape stays readable on any sky.
func _poly(pts: PackedVector2Array, fill: Color, ink: Color, w: float = 3.5) -> void:
	draw_colored_polygon(pts, fill)
	var closed := pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed, ink, w, true)


func _shadow(body_pts: PackedVector2Array, wing: PackedVector2Array,
		fin: PackedVector2Array, stab: PackedVector2Array) -> void:
	var off := Vector2(2.5, 5.0)
	var c := Color(0.03, 0.10, 0.20, 0.14)
	for poly in [stab, wing, fin, body_pts]:
		var shifted := PackedVector2Array()
		for p in poly:
			shifted.append(p + off)
		draw_colored_polygon(shifted, c)
