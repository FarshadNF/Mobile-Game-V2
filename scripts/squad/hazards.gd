class_name SquadHazard
extends SquadThing
## Simple hazards & bonuses with an HP number:
##   "wall"    - bunch of party balloons blocking a lane. Touch = lose planes.
##   "cow"     - cow floating on balloons. Pop the balloons = rescue (coins).
##   "slipper" - Mom's flying slipper. Falls fast, spins. Touch = lose planes.
##   "egg"     - boss egg. Falls. Shoot it for an omelette.

var hp := 10.0
var max_hp := 10.0
var width := 200.0
var cost := 3              # planes lost on contact
var max_cost := 3
var _spin := 0.0
var rescued := false
var vel_x := 0.0
signal destroyed(thing: SquadHazard)


func setup(p_kind: String, p_hp: float, p_width: float = 200.0) -> void:
	kind = p_kind
	hp = p_hp
	max_hp = p_hp
	width = p_width
	match kind:
		"wall":
			z_index = 6
			cost = int(ceil(hp / 2.0))
		"cow":
			z_index = 7
			cost = 0
		"slipper":
			z_index = 9
			extra_fall = 330.0
			cost = 3
		"egg":
			z_index = 9
			extra_fall = 260.0
			cost = 2


func extent() -> Vector2:
	match kind:
		"wall": return Vector2(width * 0.5, 46)
		"cow": return Vector2(40, 40)
		"slipper": return Vector2(22, 30)
		"egg": return Vector2(16, 20)
	return Vector2(30, 30)


func hit_test(p: Vector2) -> bool:
	if not alive or rescued:
		return false
	var e := extent()
	var lp := p - global_position
	if kind == "cow":
		lp.y += 55.0          # the balloons are the target
		return absf(lp.x) < 40.0 and absf(lp.y) < 34.0
	return absf(lp.x) < e.x and absf(lp.y) < e.y + 10.0


func hit(dmg: float) -> bool:
	hp -= dmg
	hit_flash = 1.0
	if kind == "wall":
		cost = maxi(1, int(ceil(float(max_cost) * maxf(hp, 0.0) / max_hp)))
	if hp <= 0.0:
		destroyed.emit(self)
		if kind == "cow":
			rescued = true      # parachute away, keep drawing for a moment
			shootable = false
			var tw := create_tween()
			tw.tween_property(self, "modulate:a", 0.0, 1.0)
			tw.tween_callback(queue_free)
			alive = false
		else:
			kill()
	return true


func _process(delta: float) -> void:
	super(delta)
	if vel_x != 0.0:
		position.x += vel_x * delta
	if kind == "slipper":
		_spin += delta * 10.0
	if kind == "cow" and rescued:
		position.y -= delta * 200.0      # drift up and away (net of scroll)


func _draw() -> void:
	match kind:
		"wall": _draw_wall()
		"cow": _draw_cow()
		"slipper": _draw_slipper()
		"egg": _draw_egg()


func _draw_wall() -> void:
	if art("hazard_balloons", width, Vector2(0, sin(t * 2.0) * 3.0)):
		return
	var cols := [Color(1.0, 0.35, 0.45), Color(0.35, 0.70, 1.0), Color(1.0, 0.82, 0.25),
		Color(0.55, 0.90, 0.40), Color(0.75, 0.45, 1.0)]
	var n := int(width / 34.0)
	for row in 2:
		for i in n:
			var x := -width * 0.5 + 17.0 + float(i) * (width - 34.0) / float(maxi(n - 1, 1))
			var y := -18.0 + float(row) * 30.0 + sin(t * 2.0 + i) * 3.0
			var c: Color = cols[(i + row * 2) % cols.size()]
			c = c.lerp(Color(1, 1, 1), hit_flash * 0.5)
			poly(ell(x + float(row) * 8.0, y, 17, 20, 14), c, 2.5)
			draw_circle(Vector2(x + float(row) * 8.0 - 5, y - 7), 4.0, Color(1, 1, 1, 0.55))
	if not hero_mode:
		text("-" + Loc.num(cost), Vector2(0, -62), 40, Color(1.0, 0.8, 0.8))


func _draw_cow() -> void:
	if not rescued and art("cow_balloons", 110.0, Vector2(0, -30 + sin(t * 2.0) * 4.0)):
		return
	if not rescued:
		var cols := [Color(1.0, 0.36, 0.40), Color(0.35, 0.75, 1.0), Color(1.0, 0.82, 0.25)]
		for i in 3:
			var bp := Vector2(-22.0 + i * 22.0, -62.0 - float(i % 2) * 10.0 + sin(t * 2.0 + i) * 3.0)
			draw_line(Vector2(-6.0 + i * 6.0, -18), bp + Vector2(0, 14), Color(1, 1, 1, 0.8), 1.5, true)
			poly(ell(bp.x, bp.y, 15, 18, 14), (cols[i] as Color).lerp(Color.WHITE, hit_flash * 0.5), 2.5)
	else:
		# parachute
		draw_colored_polygon(ell(0, -60, 46, 26, 16).slice(8, 16) + PackedVector2Array([Vector2(46, -60)]), Color(1, 1, 1))
		for x: float in [-40.0, 0.0, 40.0]:
			draw_line(Vector2(x, -60), Vector2(0, -16), Color(1, 1, 1, 0.8), 1.5)
	# cow, top-down-ish (seen from above, legs out)
	for lp: Vector2 in [Vector2(-20, -10), Vector2(20, -10), Vector2(-20, 18), Vector2(20, 18)]:
		draw_line(lp * 0.6, lp * 1.25, INK, 5.0, true)
	poly(ell(0, 4, 26, 30), Color(0.98, 0.98, 0.98), 3.0)
	draw_circle(Vector2(-8, 0), 7.0, INK)
	draw_circle(Vector2(10, 12), 5.0, INK)
	poly(ell(0, -30, 15, 13), Color(0.98, 0.98, 0.98), 3.0)
	draw_circle(Vector2(0, -24), 8.0, Color(1.0, 0.70, 0.75))
	draw_circle(Vector2(-6, -36), 4.0, Color.WHITE)
	draw_circle(Vector2(6, -36), 4.0, Color.WHITE)
	draw_circle(Vector2(-6, -36), 2.0, INK)
	draw_circle(Vector2(6, -36), 2.0, INK)
	draw_line(Vector2(-12, -40), Vector2(-18, -48), Color(0.95, 0.88, 0.7), 4.0, true)
	draw_line(Vector2(12, -40), Vector2(18, -48), Color(0.95, 0.88, 0.7), 4.0, true)
	if rescued:
		text(Loc.t("moo"), Vector2(0, -100), 36, Color(1.0, 0.9, 0.4))


func _draw_slipper() -> void:
	if art("hazard_slipper", 72.0, Vector2.ZERO, t * 9.0):
		return
	draw_set_transform(Vector2.ZERO, _spin, Vector2.ONE)
	var sole := Color(0.25, 0.55, 0.95).lerp(Color.WHITE, hit_flash * 0.5)
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * float(i) / 20.0
		var ry := 30.0
		var rx := 15.0 if sin(a) < 0.0 else 12.0     # toe wider than heel
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	poly(pts, sole, 3.0)
	draw_line(Vector2(0, -12), Vector2(-11, 2), Color(1.0, 0.85, 0.25), 5.0, true)
	draw_line(Vector2(0, -12), Vector2(11, 2), Color(1.0, 0.85, 0.25), 5.0, true)
	draw_circle(Vector2(0, -12), 3.0, INK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_egg() -> void:
	if art("hazard_egg", 54.0, Vector2.ZERO, sin(t * 6.0) * 0.3):
		return
	poly(ell(0, 0, 14, 19), Color(1.0, 0.98, 0.92).lerp(Color(1, 0.8, 0.8), hit_flash), 3.0)
	draw_circle(Vector2(-4, -6), 3.5, Color(1, 1, 1, 0.8))
	draw_circle(Vector2(5, 6), 2.0, Color(0.85, 0.75, 0.6))
