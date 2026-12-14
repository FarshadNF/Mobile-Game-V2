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
var boost_time := 0.0

# visible evolution: every upgrade level changes the silhouette
var wing_lvl := 0
var engine_lvl := 0
var tank_lvl := 0

# personality: "normal" | "scared" | "happy" | "dizzy" | "wow"
var mood := "normal"
var _mood_t := 0.0
var _ambient := "normal"
var _blink := 0.0
var _look := Vector2.ZERO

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


func set_parts(p_wings: int, p_engine: int, p_tank: int) -> void:
	wing_lvl = clampi(p_wings, 0, ConfigBalance.UPGRADE_MAX)
	engine_lvl = clampi(p_engine, 0, ConfigBalance.UPGRADE_MAX)
	tank_lvl = clampi(p_tank, 0, ConfigBalance.UPGRADE_MAX)
	queue_redraw()


## Short-lived expression (overrides the ambient one for `seconds`).
func react(p_mood: String, seconds: float = 1.2) -> void:
	mood = p_mood
	_mood_t = seconds
	queue_redraw()


## Baseline expression, set every frame by the game (scared near hazards...).
func set_ambient(p_mood: String) -> void:
	_ambient = p_mood


func current_mood() -> String:
	return mood if _mood_t > 0.0 else _ambient


## Rocket start: fly straight and fast, untouchable, no fuel used.
func boost(seconds: float) -> void:
	boost_time = maxf(boost_time, seconds)
	invuln_time = maxf(invuln_time, seconds + 0.8)
	react("wow", seconds)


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
	boost_time = 0.0
	react("dizzy", 9999.0)
	_trail_pts = PackedVector2Array()
	if _trail != null:
		_trail.clear_points()
	crashed.emit(_reason)


func land(_gentle: bool = true) -> void:
	if phase != Phase.FLYING:
		return
	phase = Phase.LANDED
	input_held = false
	boost_time = 0.0
	react("happy", 2.5)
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
	if _mood_t > 0.0:
		_mood_t = maxf(0.0, _mood_t - delta)
	_blink = fmod(_t, 3.4)
	_look = _look.lerp(Vector2(1.0, clampf(velocity.y / 700.0, -1.0, 1.0)), clampf(delta * 6.0, 0.0, 1.0))

	match phase:
		Phase.FLYING:
			_fly(delta)
		Phase.LANDED:
			_roll_out(delta)
		_:
			pass

	if phase == Phase.FLYING or phase == Phase.LANDED:
		_update_trail()
	queue_redraw()   # the face is alive in every phase (blink, dizzy stars)


func _fly(delta: float) -> void:
	if boost_time > 0.0:
		boost_time = maxf(0.0, boost_time - delta)
		velocity.x = speed * ConfigBalance.BOOST_SPEED_MULT
		# glide to mid-sky and hold it
		var mid := (y_min + y_max) * 0.5
		velocity.y = lerpf(velocity.y, (mid - position.y) * 2.2, clampf(delta * 4.0, 0.0, 1.0))
		position += velocity * delta
		_bank = lerpf(_bank, clampf(velocity.y / 1500.0, -0.2, 0.2), clampf(delta * 9.0, 0.0, 1.0))
		rotation = _bank
		_prop += delta * 40.0
		return
	velocity.x = speed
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
	var gold := Color(1.0, 0.80, 0.25)

	# --- silhouette parts (drawn back to front) ------------------------
	# root of every appendage sits *inside* the fuselage outline so nothing
	# looks detached at small sizes. WINGS level stretches the wing.
	var ws := 1.0 + 0.05 * float(wing_lvl)
	var root := Vector2(12, 5)
	var wing := PackedVector2Array()
	for p in [Vector2(9, 3), Vector2(-15, 15), Vector2(-5, 18), Vector2(19, 7)]:
		wing.append(root + (p - root) * Vector2(ws, ws * 0.92))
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

	# --- rocket start flame ----------------------------------------------
	if boost_time > 0.0:
		var f := 0.75 + 0.25 * sin(_t * 40.0)
		draw_circle(Vector2(-62, 0), 22.0 * f, Color(1.0, 0.45, 0.15, 0.45))
		draw_circle(Vector2(-56, 0), 13.0 * f, Color(1.0, 0.85, 0.35, 0.8))
		draw_circle(Vector2(-52, 0), 7.0, Color(1, 1, 1, 0.9))
		for i in 4:
			var y := -26.0 + float(i) * 17.0
			var x0 := -70.0 - fmod(_t * 900.0 + float(i) * 37.0, 90.0)
			draw_line(Vector2(x0, y), Vector2(x0 - 46.0, y), Color(1, 1, 1, 0.55), 2.5, true)

	# --- engine (ENGINE level = bigger flame / more blades / spinner) ----
	var e := float(engine_lvl)
	if is_jet:
		var flame := 0.6 + 0.4 * sin(_t * 26.0)
		var flen := 12.0 + 1.6 * e + 6.0 * flame
		var fh := 6.0 + 0.25 * e
		draw_colored_polygon(PackedVector2Array([
			Vector2(-42, -fh), Vector2(-42 - flen, 0), Vector2(-42, fh)]), Color(1.0, 0.55, 0.18, 0.75))
		draw_colored_polygon(PackedVector2Array([
			Vector2(-42, -fh * 0.55), Vector2(-42 - flen * 0.6, 0), Vector2(-42, fh * 0.55)]), Color(1.0, 0.92, 0.55, 0.95))
		if engine_lvl >= 6:   # afterburner core
			draw_colored_polygon(PackedVector2Array([
				Vector2(-42, -2.5), Vector2(-42 - flen * 0.85, 0), Vector2(-42, 2.5)]), Color(0.55, 0.82, 1.0, 0.95))
		var pod := PackedVector2Array([
			Vector2(-6, 9), Vector2(-30, 10), Vector2(-34, 16), Vector2(-8, 17),
		])
		_poly(pod, dark.darkened(0.22), ink)
		if engine_lvl >= 10:  # second engine pod on the spine
			var pod2 := PackedVector2Array([
				Vector2(-10, -9), Vector2(-30, -10), Vector2(-33, -16), Vector2(-12, -16),
			])
			_poly(pod2, gold.darkened(0.15), ink)
			draw_colored_polygon(PackedVector2Array([
				Vector2(-33, -16), Vector2(-46 - 6.0 * flame, -13), Vector2(-33, -10)]), Color(1.0, 0.7, 0.25, 0.85))
	else:
		var blades := 2 if engine_lvl < 4 else (3 if engine_lvl < 8 else 4)
		var blen := 14.0 + 0.9 * e
		for i in blades:
			var b := Vector2(blen, 0).rotated(_prop + TAU * float(i) / float(blades))
			draw_line(Vector2(48, 0), Vector2(48, 0) + b, ink, 3.0, true)
		if engine_lvl >= 6:   # spinner cone
			_poly(PackedVector2Array([Vector2(46, -5), Vector2(57, 0), Vector2(46, 5)]),
				gold if engine_lvl >= 10 else dark, ink, 2.0)
		draw_circle(Vector2(48, 0), 4.2, ink)
		draw_circle(Vector2(48, 0), 2.0, body.lightened(0.2))

	# --- top wing (WINGS 5+) --------------------------------------------
	if wing_lvl >= 5:
		var top := PackedVector2Array([
			Vector2(14, -10), Vector2(-8, -22), Vector2(0, -25), Vector2(22, -13),
		])
		draw_line(Vector2(4, -10), Vector2(4, -20), ink, 2.5, true)
		_poly(top, (gold if wing_lvl >= 10 else dark).lightened(0.05), ink, 3.0)

	# --- drop tanks (TANK 3+ / 7+ / 11 gold) ----------------------------
	if tank_lvl >= 3:
		var tank_col := gold if tank_lvl >= 11 else dark.lightened(0.25)
		_tank(Vector2(4, 16), 15.0, tank_col, ink)
		if tank_lvl >= 7:
			_tank(Vector2(-20, 15), 12.0, tank_col, ink)

	# --- airframe -------------------------------------------------------
	_poly(wing, dark, ink)
	if wing_lvl >= 10:
		draw_line(wing[1], wing[2], gold, 3.0, true)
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

	# --- tier stripe + side windows -------------------------------------
	draw_rect(Rect2(-14, -9, 18, 3), dark.darkened(0.3), true)
	for i in 3:
		draw_circle(Vector2(6 - i * 9, -3), 2.1, Color(0.52, 0.80, 0.98, 0.9))

	# --- face -----------------------------------------------------------
	_draw_face(ink)

	# --- shield bubble --------------------------------------------------
	if shield_time > 0.0:
		var pulse := 0.5 + 0.5 * sin(_t * 8.0)
		var a := 0.30 + 0.25 * pulse
		if shield_time < 2.0 and int(_t * 8.0) % 2 == 0:
			a *= 0.35
		draw_circle(Vector2(2, 0), 46.0, Color(0.35, 0.90, 1.0, a * 0.35))
		draw_arc(Vector2(2, 0), 46.0, 0.0, TAU, 40, Color(0.55, 0.95, 1.0, a), 3.0, true)

	# --- invulnerability blink -----------------------------------------
	if invuln_time > 0.0 and boost_time <= 0.0 and int(_t * 16.0) % 2 == 0:
		draw_circle(Vector2(2, 0), 32.0, Color(1, 1, 1, 0.20))


## Cartoon eyes + mouth on the nose. The expression is the plane's personality.
func _draw_face(ink: Color) -> void:
	var m := current_mood()
	var white := Color(1, 1, 1)
	var far_eye := Vector2(38, -3)
	var near_eye := Vector2(28, -3)

	match m:
		"happy":
			for c: Vector2 in [far_eye, near_eye]:
				var r := 5.0 if c == far_eye else 6.5
				_ellipse(c, r + 1.0, r + 1.5, Color(1, 1, 1), ink)
				draw_arc(c + Vector2(0, 3), r * 0.8, PI * 1.1, PI * 1.9, 10, ink, 3.2, true)
			draw_circle(Vector2(26, 4), 3.2, Color(1.0, 0.45, 0.5, 0.45))   # blush
			draw_arc(Vector2(41, 3), 4.5, 0.15, PI - 0.15, 10, ink, 2.4, true)
		"dizzy":
			for c: Vector2 in [far_eye, near_eye]:
				var r := 4.2 if c == far_eye else 5.6
				draw_line(c + Vector2(-r, -r), c + Vector2(r, r), ink, 2.4, true)
				draw_line(c + Vector2(-r, r), c + Vector2(r, -r), ink, 2.4, true)
			# wobbly mouth
			var pts := PackedVector2Array()
			for i in 6:
				pts.append(Vector2(36 + i * 2.2, 6 + (1.5 if i % 2 == 0 else -1.0)))
			draw_polyline(pts, ink, 2.0, true)
			# stars circling the head
			for i in 3:
				var a := _t * 4.0 + TAU * float(i) / 3.0
				var sp := Vector2(10, -26) + Vector2(cos(a) * 20.0, sin(a) * 6.0)
				_star(sp, 4.5, Color(1.0, 0.9, 0.3))
		_:
			var scared := m == "scared"
			var wow := m == "wow"
			var grow := 1.18 if (scared or wow) else 1.0
			var blink := (not scared) and (not wow) and _blink < 0.12
			for c: Vector2 in [far_eye, near_eye]:
				var near := c == near_eye
				var rx := (5.2 if not near else 7.0) * grow
				var ry := (6.0 if not near else 7.6) * grow
				if blink:
					draw_line(c + Vector2(-rx, 1), c + Vector2(rx, 1), ink, 2.4, true)
					continue
				_ellipse(c, rx, ry, white, ink)
				var pr := (2.0 if scared else (3.6 if not near else 4.0))
				var po := Vector2(_look.x * rx * 0.35, _look.y * ry * 0.35)
				draw_circle(c + po, pr, ink)
				draw_circle(c + po + Vector2(-1.0, -1.2), pr * 0.35, white)
			if scared:
				draw_circle(Vector2(42, 6), 2.6, ink)                     # "o" mouth
				_drop(Vector2(22, -17), Color(0.55, 0.85, 1.0))            # sweat
			elif wow:
				draw_circle(Vector2(42, 6), 3.4, ink)
				draw_circle(Vector2(42, 6), 1.8, Color(0.9, 0.35, 0.4))
			else:
				draw_arc(Vector2(41, 3), 3.8, 0.3, PI - 0.3, 8, ink, 2.2, true)


func _ellipse(c: Vector2, rx: float, ry: float, fill: Color, ink: Color) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * float(i) / 16.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	_poly(pts, fill, ink, 2.2)


func _tank(c: Vector2, half_len: float, fill: Color, ink: Color) -> void:
	draw_line(c + Vector2(0, -4), c + Vector2(0, -9), ink, 2.5, true)   # pylon
	var pts := PackedVector2Array()
	for i in 14:
		var a := TAU * float(i) / 14.0
		pts.append(c + Vector2(cos(a) * half_len, sin(a) * 4.6))
	_poly(pts, fill, ink, 2.4)


func _drop(c: Vector2, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(0, -6), c + Vector2(3.4, 0), c + Vector2(0, 3.6), c + Vector2(-3.4, 0),
	]), col)
	draw_circle(c + Vector2(0, 0.4), 3.4, col)


func _star(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + TAU * float(i) / 10.0
		var rr := r if i % 2 == 0 else r * 0.45
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, col)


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
