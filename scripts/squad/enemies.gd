class_name SquadEnemy
extends SquadThing
## Enemies that FIGHT BACK. Each has one clear verb the player learns to read:
##   crow    - hovers, aims (red line), then DIVES at where you were
##   kite    - two kites sweep a string across the sky; shoot a kite to cut it
##   bomber  - hot-air balloon crossing the top, dropping water balloons
##   ufo     - follows you and STEALS planes with its beam; kill it to get them back
##   storm   - grumpy cloud calling lightning down on lanes (yellow = move!)
##   chest   - treasure chest; tanky, pays big. Usually guarded.
## The game calls contact(squad) every frame and connects the signals below.

signal shoot(from: Vector2, vel: Vector2, kind: String, cost: int)
signal lane(x: float, w: float, warn: float, kind: String, cost: int)
signal steal(n: int)
signal returned(n: int, at: Vector2)
signal destroyed(e: SquadEnemy)

var hp := 10.0
var max_hp := 10.0
var cost := 3
var anchored := false        # true = moves itself; the world scroll is NOT applied
var target: Node2D           # the squad
var view := Vector2(720, 1280)
var reward := 10

var _state := 0
var _st := 0.0               # state timer
var _aim_x := 0.0
var _dir := 1.0
var _fire_t := 0.0
var stolen := 0
var _steal_acc := 0.0
var steal_rate := 4.0
var life := 9.0
var span := 360.0            # kite string length
var _home_y := 220.0


func setup(p_kind: String, p_hp: float, p_cost: int, p_view: Vector2, p_target: Node2D) -> void:
	if p_kind == "chest":                      # treasure glows so it is never missed
		Glow.add_layer(self, func(l: CanvasItem) -> void:
			if alive:
				Glow.halo(l, Vector2.ZERO, 120.0 + 10.0 * sin(t * 4.0), Color(1.0, 0.8, 0.3, 0.6)))
	kind = p_kind
	hp = p_hp
	max_hp = p_hp
	cost = p_cost
	view = p_view
	target = p_target
	z_index = 10
	match kind:
		"crow":
			anchored = true
			_home_y = randf_range(180.0, 300.0)
		"bomber":
			anchored = true
			_dir = 1.0 if randf() < 0.5 else -1.0
			position = Vector2(-90.0 if _dir > 0.0 else view.x + 90.0, 170.0)
		"ufo":
			anchored = true
			_home_y = view.y - ConfigBalance.SQUAD_Y_FROM_BOTTOM - 430.0
		"storm":
			anchored = true
			_home_y = 165.0
		"kite":
			anchored = false
		"chest":
			anchored = false
			z_index = 6


func is_anchored() -> bool:
	return anchored


func radius() -> float:
	match kind:
		"ufo": return 46.0
		"storm": return 80.0
		"bomber": return 44.0
		"chest": return 42.0
	return 30.0


func kite_points() -> Array:
	var cx := position.x
	return [Vector2(cx - span * 0.5, position.y), Vector2(cx + span * 0.5, position.y)]


func hit_test(p: Vector2) -> bool:
	if not alive:
		return false
	if kind == "kite":
		for k in kite_points():
			if p.distance_to(k) < 34.0:
				return true
		return false
	return p.distance_to(global_position) < radius()


func hit(dmg: float) -> bool:
	if not alive:
		return false
	hp -= dmg
	hit_flash = 1.0
	if hp <= 0.0:
		_die()
	return true


func _die() -> void:
	alive = false
	if kind == "ufo" and stolen > 0:
		returned.emit(stolen, global_position)
		stolen = 0
	destroyed.emit(self)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.4, 1.4), 0.08)
	tw.tween_property(self, "modulate:a", 0.0, 0.25)
	tw.tween_callback(queue_free)


## Called by the game every frame. Returns planes lost this frame (0 if none).
func contact(sq: Node2D) -> int:
	if not alive:
		return 0
	var sp := sq.position
	var sr: float = sq.call("radius")
	match kind:
		"crow":
			if _state == 2 and sp.distance_to(position) < sr * 0.8 + 26.0:
				alive = false
				queue_free()
				return cost
		"kite":
			if absf(position.y - sp.y) < 16.0:
				var pts := kite_points()
				if sp.x > (pts[0] as Vector2).x - sr * 0.3 and sp.x < (pts[1] as Vector2).x + sr * 0.3:
					alive = false
					var tw := create_tween()
					tw.tween_property(self, "modulate:a", 0.0, 0.3)
					tw.tween_callback(queue_free)
					return cost
	return 0


func _process(delta: float) -> void:
	super(delta)
	if not alive:
		return
	_st += delta
	match kind:
		"crow": _tick_crow(delta)
		"bomber": _tick_bomber(delta)
		"ufo": _tick_ufo(delta)
		"storm": _tick_storm(delta)
		"kite":
			position.x = view.x * 0.5 + sin(t * 1.3) * (view.x * 0.5 - span * 0.5 - 30.0)
			_fire_t -= delta
			if _fire_t <= 0.0 and cost > 0 and position.y > 60.0:
				_fire_t = 2.4
				for sx: float in [-1.0, 1.0]:
					shoot.emit(global_position + Vector2(sx * span * 0.3, 30), Vector2(0, 250), "ribbon", cost)


func _tick_crow(delta: float) -> void:
	match _state:
		0:   # fly in
			position.y = lerpf(position.y, _home_y, clampf(delta * 4.0, 0.0, 1.0))
			if target != null:
				position.x = lerpf(position.x, target.position.x, clampf(delta * 2.0, 0.0, 1.0))
			if _st > 0.7:
				_state = 1
				_st = 0.0
				Audio.play_gap("sfx_crow_caw", 0.3, randf_range(0.9, 1.1), -6.0)
		1:   # aim
			if target != null and _st < 0.8:
				_aim_x = target.position.x
				position.x = lerpf(position.x, _aim_x, clampf(delta * 6.0, 0.0, 1.0))
			if _st > 1.15:
				_state = 2
				_st = 0.0
				Audio.play_gap("sfx_pigeon_dive", 0.3, 1.2, -8.0)
				# as it tips into the dive it flicks three feathers ahead
				if target != null and cost > 0:
					var fd := (target.position - global_position).normalized()
					for a: float in [-0.28, 0.0, 0.28]:
						shoot.emit(global_position + fd * 30.0, fd.rotated(a) * 340.0, "feather", cost)
		2:   # dive
			position.y += 1100.0 * delta
			if position.y > view.y + 80.0:
				alive = false
				queue_free()


func _tick_bomber(delta: float) -> void:
	position.x += _dir * 95.0 * delta
	position.y = 170.0 + sin(t * 1.5) * 10.0
	_fire_t -= delta
	if _fire_t <= 0.0 and position.x > 40.0 and position.x < view.x - 40.0:
		_fire_t = 1.25
		# water bombs lobbed where the plane is heading: a target ring shows the spot
		var aim := global_position + Vector2(0, 360)
		if target != null:
			var lead := Vector2(target.vel.x * 0.55, 0) if target is HeroPlane else Vector2.ZERO
			aim = target.position + lead
		shoot.emit(global_position + Vector2(0, 40), aim - (global_position + Vector2(0, 40)), "waterbomb", cost)
	if (_dir > 0.0 and position.x > view.x + 120.0) or (_dir < 0.0 and position.x < -120.0):
		alive = false
		queue_free()


func _tick_ufo(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		# leave with the stolen planes
		position.y -= 380.0 * delta
		if position.y < -120.0:
			alive = false
			queue_free()
		return
	position.y = lerpf(position.y, _home_y, clampf(delta * 2.5, 0.0, 1.0))
	if target != null:
		position.x = move_toward(position.x, target.position.x, 115.0 * delta)
		if _st > 0.9 and absf(target.position.x - position.x) < 75.0:
			_steal_acc += steal_rate * delta
			var n := int(_steal_acc)
			if n > 0:
				_steal_acc -= float(n)
				stolen += n
				steal.emit(n)


func _tick_storm(delta: float) -> void:
	life -= delta
	position.y = lerpf(position.y, _home_y if life > 0.0 else -200.0, clampf(delta * 2.0, 0.0, 1.0))
	position.x = view.x * 0.5 + sin(t * 0.7) * view.x * 0.25
	if life <= -1.5:
		alive = false
		queue_free()
		return
	_fire_t -= delta
	if _fire_t <= 0.0 and life > 0.0 and target != null:
		_fire_t = 1.7
		lane.emit(clampf(target.position.x + randf_range(-60.0, 60.0), 80.0, view.x - 80.0), 150.0, 0.95, "bolt", cost)


# ------------------------------------------------------------------ draw ---

func _draw() -> void:
	if alive or kind == "chest":
		var rr := radius()
		Glow.shadow(self, Vector2(16, rr * 0.55 + 22.0), rr * 2.0, rr * 0.75, 0.32)
	match kind:
		"crow": _draw_crow()
		"kite": _draw_kite()
		"bomber": _draw_bomber()
		"ufo": _draw_ufo()
		"storm": _draw_storm()
		"chest": _draw_chest()
	if alive and hp < max_hp and kind != "kite":
		var w := 64.0
		var y := -radius() - 16.0
		draw_rect(Rect2(-w * 0.5 - 2, y - 2, w + 4, 10), INK)
		draw_rect(Rect2(-w * 0.5, y, w * clampf(hp / max_hp, 0.0, 1.0), 6), Color(1.0, 0.35, 0.4))


func _draw_crow() -> void:
	if _state == 1 and target != null and Art.has("enemy_crow"):
		var dash0 := 0.0
		while dash0 < view.y - position.y:
			draw_line(Vector2(0, dash0 + 30.0), Vector2(0, dash0 + 50.0), Color(1.0, 0.25, 0.3, 0.7), 4.0)
			dash0 += 36.0
	if Art.has("enemy_crow_f1"):
		# real wing beats; wings tucked in for the dive
		var fr := 3 if _state == 2 else 1 + int(t * (14.0 if _state == 1 else 8.0)) % 2      # frame 3 is the tucked dive pose
		if art("enemy_crow_f%d" % fr, 76.0 if _state == 2 else 96.0):
			return
	if art("enemy_crow", 70.0 if _state == 2 else 84.0, Vector2.ZERO, 0.0, 0.9 + 0.1 * sin(t * 12.0)):
		return
	if _state == 1 and target != null:
		var dash := 0.0
		while dash < view.y - position.y:
			draw_line(Vector2(0, dash + 30.0), Vector2(0, dash + 50.0), Color(1.0, 0.25, 0.3, 0.7), 4.0)
			dash += 36.0
	var flap := sin(t * (22.0 if _state == 2 else 12.0))
	var body := Color(0.18, 0.18, 0.24).lerp(Color.WHITE, hit_flash * 0.5)
	var wing_span := 34.0 if _state != 2 else 16.0
	for s: float in [-1.0, 1.0]:
		poly(PackedVector2Array([Vector2(6 * s, -4), Vector2(wing_span * s, -10 + flap * 6.0), Vector2((wing_span - 8) * s, 8), Vector2(6 * s, 8)]), body.lightened(0.1), 2.5)
	poly(ell(0, 0, 11, 18), body, 2.5)
	draw_circle(Vector2(0, 16), 9.0, body)
	draw_colored_polygon(PackedVector2Array([Vector2(-4, 22), Vector2(4, 22), Vector2(0, 34)]), Color(1.0, 0.75, 0.2))
	for s: float in [-1.0, 1.0]:
		draw_circle(Vector2(4 * s, 17), 3.0, Color(1.0, 0.85, 0.2))
		draw_circle(Vector2(4 * s, 18), 1.4, INK)
		draw_line(Vector2(8 * s, 12), Vector2(1 * s, 15), Color(1.0, 0.3, 0.3), 2.0)


func _draw_kite() -> void:
	var pts := kite_points()
	var a: Vector2 = (pts[0] as Vector2) - position
	var b: Vector2 = (pts[1] as Vector2) - position
	# the string: a sagging line with little bows
	var sag := PackedVector2Array()
	for i in 21:
		var f := float(i) / 20.0
		sag.append(a.lerp(b, f) + Vector2(0, sin(f * PI) * 18.0 + sin(t * 6.0 + f * 9.0) * 3.0))
	draw_polyline(sag, INK, 5.0, true)
	draw_polyline(sag, Color(1.0, 0.95, 0.85), 2.5, true)
	var cols := [Color(1.0, 0.35, 0.4), Color(0.3, 0.7, 1.0)]
	for i in 2:
		var k: Vector2 = a if i == 0 else b
		# the tail ribbon swings left / centre / right (frames), mirrored on the two kites
		var kk := SquadThing.frame_key("enemy_kite", SquadThing.flap_frame(t * 5.0 + float(i) * 2.0))
		if art(kk, SquadThing.frame_w("enemy_kite", kk, 70.0), k + Vector2(0, 14), sin(t * 2.0 + i) * 0.15):
			continue
		var c: Color = (cols[i] as Color).lerp(Color.WHITE, hit_flash * 0.5)
		var d := PackedVector2Array([k + Vector2(0, -32), k + Vector2(24, 0), k + Vector2(0, 28), k + Vector2(-24, 0)])
		poly(d, c, 3.0)
		draw_line(k + Vector2(0, -32), k + Vector2(0, 28), Color(INK, 0.5), 2.0)
		draw_line(k + Vector2(-24, 0), k + Vector2(24, 0), Color(INK, 0.5), 2.0)
		for j in 3:
			var tp := k + Vector2(sin(t * 5.0 + j) * 6.0, 32.0 + j * 12.0)
			draw_circle(tp, 4.0, Color(1.0, 0.85, 0.3))
	if not hero_mode:
		text("-" + Loc.num(cost), Vector2(0, -44), 34, Color(1.0, 0.8, 0.8))


func _draw_bomber() -> void:
	if Art.has("bomber_balloon") and Art.has("bomber_basket"):
		# the basket swings on its ropes under the balloon
		var sw := sin(t * 2.2) * 0.16
		var hf := hit_flash
		var tint := Color(1.0 + 0.7 * hf, 1.0 + 0.7 * hf, 1.0 + 0.7 * hf)
		var piv := Vector2(0, 18)
		Art.draw_xf(self, "bomber_basket", Transform2D(sw, piv) * Transform2D(0.0, Vector2(0, 36)), 62.0, tint)
		Art.draw_xf(self, "bomber_balloon", Transform2D(sin(t * 1.3) * 0.04, Vector2(0, -26)), 112.0 * (1.0 + 0.06 * hf), tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if art("enemy_bomber", 120.0):
		return
	var c := Color(1.0, 0.45, 0.3).lerp(Color.WHITE, hit_flash * 0.5)
	# basket ropes + basket (we look from above: balloon covers most)
	draw_rect(Rect2(-14, 30, 28, 20), Color(0.55, 0.35, 0.2))
	draw_rect(Rect2(-14, 30, 28, 20), INK, false, 3.0)
	poly(ell(0, 0, 44, 44, 24), c, 3.5)
	for i in 6:
		var ang := TAU * float(i) / 6.0 + t * 0.3
		draw_line(Vector2.ZERO, Vector2(cos(ang), sin(ang)) * 44.0, Color(1.0, 0.85, 0.3), 5.0)
	draw_circle(Vector2.ZERO, 12.0, Color(1.0, 0.85, 0.3))
	draw_circle(Vector2(-14, -14), 7.0, Color(1, 1, 1, 0.5))


func _draw_ufo() -> void:
	# tractor beam
	if life > 0.0 and _st > 0.9 and target != null:
		var beam_h := target.position.y - position.y + 40.0
		var on := absf(target.position.x - position.x) < 75.0
		var bc := Color(0.5, 1.0, 0.7, 0.22 if not on else 0.38 + 0.1 * sin(t * 20.0))
		draw_colored_polygon(PackedVector2Array([Vector2(-26, 10), Vector2(26, 10), Vector2(80, beam_h), Vector2(-80, beam_h)]), bc)
	var body := Color(0.7, 0.75, 0.85).lerp(Color.WHITE, hit_flash * 0.5)
	poly(ell(0, 0, 50, 22, 24), body, 3.5)
	poly(ell(0, -8, 22, 18, 18), Color(0.55, 1.0, 0.75, 0.9), 3.0)
	draw_circle(Vector2(0, -8), 9.0, Color(0.45, 0.85, 0.4))
	for s: float in [-1.0, 1.0]:
		draw_circle(Vector2(4 * s, -11), 3.2, Color.WHITE)
		draw_circle(Vector2(4 * s, -10), 1.6, INK)
	for i in 6:
		var ang := TAU * float(i) / 6.0 + t * 3.0
		draw_circle(Vector2(cos(ang) * 40.0, sin(ang) * 14.0), 4.0, Color(1.0, 0.9, 0.3) if i % 2 == 0 else Color(1.0, 0.4, 0.6))
	if stolen > 0 and not hero_mode:
		text("+" + Loc.num(stolen), Vector2(0, -50), 34, Color(0.6, 1.0, 0.7))


func _draw_storm() -> void:
	var c := Color(0.45, 0.48, 0.6).lerp(Color.WHITE, hit_flash * 0.4)
	for i in 6:
		var ox := (float(i) - 2.5) * 30.0
		draw_circle(Vector2(ox, sin(float(i) * 1.7) * 10.0), 40.0 - absf(float(i) - 2.5) * 4.0, c.darkened(0.15))
	for i in 5:
		var ox2 := (float(i) - 2.0) * 32.0
		draw_circle(Vector2(ox2, -8 + sin(float(i)) * 6.0), 34.0 - absf(float(i) - 2.0) * 3.0, c)
	# grumpy face
	for s: float in [-1.0, 1.0]:
		draw_circle(Vector2(22 * s, 0), 9.0, Color.WHITE)
		draw_circle(Vector2(22 * s, 3), 4.0, INK)
		draw_line(Vector2(36 * s, -16), Vector2(10 * s, -8), INK, 5.0, true)
	draw_arc(Vector2(0, 30), 14.0, PI * 1.15, PI * 1.85, 10, INK, 4.0, true)


func _draw_chest() -> void:
	if art("chest_crate", 120.0):
		return
	var gold := Color(1.0, 0.78, 0.2).lerp(Color.WHITE, hit_flash * 0.5)
	var wood := Color(0.62, 0.38, 0.2).lerp(Color.WHITE, hit_flash * 0.4)
	round_rect(Rect2(-40, -28, 80, 58), wood, 10, INK, 4)
	round_rect(Rect2(-40, -36, 80, 22), wood.lightened(0.1), 10, INK, 4)
	draw_rect(Rect2(-6, -36, 12, 66), gold)
	draw_rect(Rect2(-40, -6, 80, 8), gold)
	draw_circle(Vector2(0, 0), 8.0, gold.darkened(0.2))
	for i in 3:
		var sp := Vector2(sin(t * 2.0 + i * 2.1) * 40.0, -46.0 - absf(cos(t * 3.0 + i)) * 10.0)
		draw_circle(sp, 3.0, Color(1, 1, 0.7, 0.8))
