class_name FlightFoe
extends SquadThing
## Enemy archetypes that each ask the player for something DIFFERENT, so a
## level is not just "shoot the pigeons in front of you":
##
##   shield   - holds a pot lid under itself. Shots into the lid go CLANG; aim
##              past its edge, or dent it until it flies off. Then it panics.
##   thief    - eyes the plane ("!"), swoops, and if it touches you it grabs a
##              handful of bolts and runs. Shoot it before it escapes and the
##              sack bursts: everything back, plus interest.
##   splitter - a fat, slow bird. Pop it and three fast chicks scatter out.
##   chick    - tiny, quick, zig-zags at the plane once, then leaves.
##   turret   - sits on the GROUND (scrolls with the map) and lobs aimed
##              shots with a wind-up. Leaves a smoking wreck.
##   mine     - a spiky balloon drifting down. Shooting it pops a ring of
##              shots AND damages everything near it: pop it beside a crowd.
##
## Art (GPT pack 19): foe_<kind> (+ _w<world> per-world skin), foe_lid,
## foe_turret_gun, foe_sack. Until then everything is drawn here.

signal shoot(from: Vector2, vel: Vector2, kind: String, cost: int)
signal died(f: FlightFoe)
signal lid_off(f: FlightFoe)

const R := {"shield": 40.0, "thief": 34.0, "splitter": 52.0, "chick": 24.0, "turret": 42.0, "mine": 34.0}
const W := {"shield": 84.0, "thief": 86.0, "splitter": 132.0, "chick": 48.0, "turret": 96.0, "mine": 76.0}
const LID_HALF := 30.0          # shots within this x of the centre hit the lid
const CHARGE := 0.5

var hp := 3.0
var max_hp := 3.0
var lid := 0.0
var lid_max := 0.0
var view := Vector2(720, 1280)
var target: Node2D
var world := 1
var anchored := true
var gun_interval := 0.0
var gun_t := 2.0
var loot := 0
var hold_y := 280.0
var dents := 0
var _charge := 0.0
var _st := "enter"
var _age := 0.0
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _v := Vector2.ZERO
var _last_p := Vector2.ZERO
var _lp_ok := false
var _flap := 0.0
var _wreck := false
var _aim := PI * 0.5


func setup(k: String, p_hp: float, p_view: Vector2, p_target: Node2D, p_world: int) -> void:
	kind = k
	hp = p_hp
	max_hp = p_hp
	view = p_view
	target = p_target
	world = p_world
	anchored = not (k == "turret" or k == "mine")
	z_index = 2 if k == "turret" else 8
	gun_t = randf_range(1.0, 2.0)
	if k == "mine":
		extra_fall = -70.0          # drifts down slower than the ground


func start_at(p: Vector2) -> void:
	position = p
	_from = p
	_to = Vector2(p.x, hold_y)


## Contact with the plane. Returns "steal" (thief grabs bolts, no damage),
## "hit" (plane takes a hit, the foe is used up), or "" (no contact effect).
func ram() -> String:
	match kind:
		"turret":
			return ""
		"thief":
			if _st == "swoop":
				_st = "flee"
				_v = Vector2(signf(position.x - view.x * 0.5 + 0.01) * 260.0, -420.0)
				return "steal"
			return ""
	return "hit"


func _process(delta: float) -> void:
	super(delta)
	_age += delta
	_flap += delta * 16.0
	_open_t = maxf(0.0, _open_t - delta)
	if _wreck:
		return
	match kind:
		"shield": _tick_shield(delta)
		"thief": _tick_thief(delta)
		"splitter": _tick_splitter(delta)
		"chick": _tick_chick(delta)
		"turret": _tick_turret(delta)
		"mine":
			position.x += sin(_age * 1.3 + _from.x) * 40.0 * delta


func _tick_shield(delta: float) -> void:
	if _st == "enter":
		var k := clampf(_age / 1.4, 0.0, 1.0)
		position = _from.lerp(_to, 1.0 - pow(1.0 - k, 3.0))
		if k >= 1.0:
			_st = "hold"
		return
	if _st == "hold":
		if target != null:
			var tx := clampf(target.position.x, 90.0, view.x - 90.0)
			position.x = lerpf(position.x, tx, clampf(delta * (0.7 if lid > 0.0 else 2.2), 0.0, 1.0))
		position.y = hold_y + sin(_age * 1.4) * 14.0
		if lid > 0.0:
			_guns(delta, 1.0)
		elif _age > 2.5:
			_guns(delta, 0.6)
		if _age > 14.0:
			_st = "leave"
	elif _st == "leave":
		position.y -= 300.0 * delta
		if position.y < -90.0:
			queue_free()


func _tick_thief(delta: float) -> void:
	match _st:
		"enter":
			var k := clampf(_age / 1.0, 0.0, 1.0)
			position = _from.lerp(_to, 1.0 - pow(1.0 - k, 2.0))
			if k >= 1.0:
				_st = "eye"
				_age = 0.0
				Audio.play("sfx_crow_caw", 1.2, -4.0)
		"eye":
			_charge = clampf(_age / 0.8, 0.0, 1.0)
			if target != null:
				position.x = lerpf(position.x, target.position.x, clampf(delta * 1.5, 0.0, 1.0))
			if _age >= 0.8:
				_st = "swoop"
				_charge = 0.0
				var aim := target.position if target != null else position + Vector2.DOWN
				_v = (aim - position).normalized() * 640.0
				Audio.play_gap("sfx_pigeon_dive", 0.3, 0.85, -6.0)
		"swoop":
			if target != null and position.y < target.position.y - 140.0:
				var want := (target.position - position).normalized() * 640.0
				_v = _v.lerp(want, clampf(delta * 2.0, 0.0, 1.0))
			position += _v * delta
			if position.y > view.y + 60.0 or position.x < -90.0 or position.x > view.x + 90.0:
				queue_free()
		"flee":
			position += _v * delta
			_v.x *= 1.0 + delta * 0.6
			if position.y < -90.0 or position.x < -90.0 or position.x > view.x + 90.0:
				queue_free()


func _tick_splitter(delta: float) -> void:
	if _st == "enter":
		var k := clampf(_age / 2.0, 0.0, 1.0)
		position = _from.lerp(_to, 1.0 - pow(1.0 - k, 2.0))
		if k >= 1.0:
			_st = "drift"
		return
	position.y += 34.0 * delta
	position.x += sin(_age * 0.9) * 60.0 * delta
	_guns(delta, 1.3)
	if position.y > view.y + 80.0:
		queue_free()


func _tick_chick(delta: float) -> void:
	if _age < 0.45:
		position += _v * delta
		_v *= 1.0 - delta * 2.0
		return
	if _st == "enter":
		_st = "zig"
		var aim := target.position if target != null else position + Vector2.DOWN * 100.0
		_v = (aim - position).normalized() * 470.0
	position += _v * delta + Vector2(sin(_age * 14.0) * 160.0 * delta, 0)
	if position.y > view.y + 60.0 or position.y < -80.0 or position.x < -60.0 or position.x > view.x + 60.0:
		queue_free()


var _recoil := 0.0


func _tick_turret(delta: float) -> void:
	_recoil = maxf(0.0, _recoil - delta * 6.0)
	_tick_burst(delta)
	if target != null and _burst_n <= 0:        # the aim locks during the sight line + burst
		var d := target.position - position
		_aim = lerp_angle(_aim, atan2(d.y, d.x), clampf(delta * 4.0, 0.0, 1.0))
	if position.y > 90.0 and target != null and position.y < target.position.y - 170.0:
		_guns(delta, 1.0)
	else:
		_charge = 0.0


## Aimed shot with a visible wind-up glow (fair to dodge).
func _guns(delta: float, rate: float) -> void:
	if gun_interval <= 0.0 or target == null:
		return
	gun_t -= delta * rate
	var was := _charge
	_charge = clampf(1.0 - gun_t / CHARGE, 0.0, 1.0) if gun_t < CHARGE else 0.0
	if was <= 0.0 and _charge > 0.0:
		Audio.play_gap("sfx_enemy_charge", 0.25, randf_range(0.9, 1.05), -14.0)
	if gun_t > 0.0:
		return
	gun_t = gun_interval * randf_range(0.85, 1.2)
	_charge = 0.0
	var dir := (target.position - position).normalized()
	match kind:
		"splitter":
			# lobs an egg where the plane is heading: a target ring shows the spot
			var lead := Vector2(target.vel.x * 0.5, 0) if target is HeroPlane else Vector2.ZERO
			shoot.emit(position + dir * 30.0, target.position + lead - position, "egg", 1)
		"turret":
			# sight line first (the aim locks), then three nuts that speed up
			_burst_dir = dir
			_burst_n = 3
			_burst_t = 0.7
			shoot.emit(position + dir * 46.0, dir, "sight", 70)
		"shield":
			# the lid flips: a ring of spike balls; shut, it only pings a seed
			if lid > 0.0:
				_open_t = 0.5                  # the helmet lifts to fire
				var off := randf() * TAU
				for i in 8:
					shoot.emit(position, Vector2.from_angle(off + TAU * float(i) / 8.0) * 230.0, "spike", 1)
			else:
				shoot.emit(position + dir * 30.0, dir * 360.0, "seed", 1)
		"thief":
			shoot.emit(position + dir * 30.0, dir * 210.0, "sock", 1)
		_:
			shoot.emit(position + dir * 30.0, dir * 400.0, "seed", 1)


var _burst_dir := Vector2.DOWN
var _open_t := 0.0
var _burst_n := 0
var _burst_t := 0.0


## The turret's burst after its sight line (called every frame).
func _tick_burst(delta: float) -> void:
	if _burst_n <= 0:
		return
	_burst_t -= delta
	if _burst_t > 0.0:
		return
	_burst_t = 0.09
	_burst_n -= 1
	shoot.emit(position + _burst_dir * 46.0, _burst_dir * 260.0, "nut", 1)
	_recoil = 1.0


func hit_test(p: Vector2) -> bool:
	if not alive:
		return false
	if p.distance_to(position) < float(R.get(kind, 34.0)):
		_last_p = p
		_lp_ok = true
		return true
	return false


func hit(dmg: float) -> bool:
	if not alive:
		return false
	var from_shot := _lp_ok
	_lp_ok = false
	if kind == "shield" and lid > 0.0:
		if from_shot and absf(_last_p.x - position.x) < LID_HALF and _last_p.y > position.y:
			lid -= dmg
			dents = mini(int((1.0 - lid / lid_max) * 5.0), 4)
			Audio.play_gap("thwack", 0.07, randf_range(1.5, 1.8), -10.0)
			if lid <= 0.0:
				_lose_lid()
			return true
		if not from_shot:
			_lose_lid()
	hp -= dmg
	hit_flash = 1.0
	if hp <= 0.0:
		_die()
	return true


func _lose_lid() -> void:
	lid = 0.0
	Audio.play("sfx_plate_break", 1.3, -2.0)
	lid_off.emit(self)


func _die() -> void:
	alive = false
	died.emit(self)
	if kind == "turret":
		_wreck = true          # the smoking wreck scrolls away with the ground
		shootable = false
		return
	queue_free()


func extent() -> Vector2:
	if not alive:
		return Vector2(-999, -999)
	var r: float = R.get(kind, 34.0)
	return Vector2(r * 0.7, r * 0.7)


# --------------------------------------------------------------------- draw ---

func _skin(base: String) -> String:
	var k := "%s_w%d" % [base, world]
	if Art.has(k):
		return k
	return base if Art.has(base) else ""


func _draw() -> void:
	if _charge > 0.0 and target != null:
		var mz := (target.position - position).normalized() * 34.0
		draw_circle(mz, 6.0 + 12.0 * _charge, Color(1.0, 0.35, 0.2, 0.25 + 0.35 * _charge))
		draw_circle(mz, 3.0 + 6.0 * _charge, Color(1.0, 0.9, 0.6, 0.5 + 0.5 * _charge))
	match kind:
		"shield": _draw_shield()
		"thief": _draw_thief()
		"splitter", "chick": _draw_bird(W[kind], Color(1, 0.92, 0.55) if kind == "chick" else Color(1, 1, 1))
		"turret": _draw_turret()
		"mine": _draw_mine()


func _bird_key() -> String:
	var k := SquadThing.bird_key(false)
	if Art.has(k + "_f1"):
		k = "%s_f%d" % [k, SquadThing.flap_frame(_flap * 0.55)]
	return k if Art.has(k) else ""


func _draw_bird(width: float, mod: Color, ang: float = 0.0) -> void:
	Glow.shadow(self, Vector2(14, 34) * width / 80.0, width * 0.8, width * 0.32, 0.3)
	var key := _skin("foe_" + kind)
	if key == "":
		key = _bird_key()
	elif key == "foe_" + kind:
		# real wing beats / the helmet lifting (frames line up on one canvas)
		var base := key
		match kind:
			"chick":
				key = SquadThing.frame_key(base, 1 + int(_flap * 0.7) % 2)
			"shield":
				key = SquadThing.frame_key(base, 3 if (lid <= 0.0 or _open_t > 0.18) else (2 if _open_t > 0.0 else 1))
			_:
				key = SquadThing.frame_key(base, SquadThing.flap_frame(_flap * 0.55))
		width = SquadThing.frame_w(base, key, width)
	var hf := hit_flash
	var tint := Color(mod.r + 0.7 * hf, mod.g + 0.7 * hf, mod.b + 0.7 * hf)
	if key != "":
		Art.draw_xf(self, key, Transform2D(ang, Vector2.ZERO), width * (1.0 + 0.1 * hf), tint, 1.0 - 0.06 * hf)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		poly(ell(0, 0, width * 0.3, width * 0.38, 14), Color(0.7, 0.74, 0.84) * mod, 3.0)


func _draw_shield() -> void:
	_draw_bird(W["shield"], Color(1, 1, 1))
	if lid <= 0.0:
		# panicking: sweat drops
		var s := sin(_age * 10.0)
		draw_circle(Vector2(-30, -26 + s * 3.0), 5.0, Color(0.6, 0.85, 1.0))
		draw_circle(Vector2(32, -20 - s * 3.0), 4.0, Color(0.6, 0.85, 1.0))
		return
	var lk := _skin("foe_lid")
	var c := Vector2(0, 34)
	if lk != "":
		Art.draw_xf(self, lk, Transform2D(0.0, c), 86.0, Color(1, 1, 1))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		poly(ell(c.x, c.y, 44, 16, 20), Color(0.72, 0.74, 0.78), 3.5)
		poly(ell(c.x, c.y - 2, 30, 9, 16), Color(0.84, 0.86, 0.9), 2.0)
		draw_rect(Rect2(c + Vector2(-9, -6), Vector2(18, 6)), Color(0.25, 0.25, 0.3))
	for i in dents:
		var dx: float = [-24.0, 18.0, -6.0, 28.0][i]
		draw_arc(c + Vector2(dx, 2), 6.0, 0.2, PI - 0.2, 6, INK, 2.5)


func _draw_thief() -> void:
	var ang := 0.0
	if _st == "swoop" or _st == "flee":
		ang = atan2(_v.y, _v.x) - PI * 0.5
	Glow.shadow(self, Vector2(14, 34), 70.0, 28.0, 0.3)
	var key := _skin("foe_thief")
	var framed := false
	if key == "":
		key = "enemy_crow" if Art.has("enemy_crow") else ""
	elif key == "foe_thief" and Art.has("foe_thief_f1"):
		key = SquadThing.frame_key("foe_thief", SquadThing.flap_frame(_flap * 0.55))
		framed = true                 # these frames carry the loot sack in its feet
	var hf := hit_flash
	if key != "":
		Art.draw_xf(self, key, Transform2D(ang, Vector2.ZERO), SquadThing.frame_w("foe_thief", key, W["thief"]) * (1.0 + 0.1 * hf),
			Color(1 + 0.7 * hf, 1 + 0.7 * hf, 1 + 0.7 * hf) if framed else Color(0.85 + 0.7 * hf, 0.8 + 0.7 * hf, 1.0 + 0.7 * hf))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		poly(ell(0, 0, 22, 30, 14), Color(0.2, 0.22, 0.3), 3.0)
	if _st == "eye" or _st == "enter":
		text("!", Vector2(0, -62), 48, Color(1, 0.85, 0.2))
	if loot > 0 and not framed:
		var sk := _skin("foe_sack")
		var sp := Vector2(0, 40).rotated(ang)
		if sk != "":
			Art.draw_xf(self, sk, Transform2D(0.0, sp), 52.0, Color(1, 1, 1))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			poly(ell(sp.x, sp.y, 20, 18, 14), Color(0.72, 0.52, 0.3), 3.0)
			text(str(loot), sp + Vector2(0, 2), 22, Color(1, 0.9, 0.4))


func _draw_turret() -> void:
	if _wreck:
		poly(ell(0, 6, 46, 34, 16), Color(0.18, 0.16, 0.15, 0.85), 0.0)
		for i in 3:
			var a := float(i) * 2.1 + _age * 0.6
			draw_circle(Vector2(cos(a) * 14.0, -10.0 - fmod(_age * 30.0 + float(i) * 20.0, 60.0)), 10.0 + float(i) * 3.0,
				Color(0.4, 0.4, 0.42, 0.35))
		return
	Glow.shadow(self, Vector2(10, 16), 96.0, 40.0, 0.3)
	var hf := hit_flash
	var bk := _skin("foe_turret")
	if bk != "":
		Art.draw_xf(self, bk, Transform2D(0.0, Vector2.ZERO), W["turret"], Color(1 + 0.7 * hf, 1 + 0.7 * hf, 1 + 0.7 * hf))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		poly(ell(0, 0, 44, 38, 18), Color(0.55, 0.38, 0.22).lerp(Color.WHITE, hf * 0.5), 4.0)
		poly(ell(0, 0, 30, 26, 16), Color(0.66, 0.48, 0.3), 2.5)
		for i in 6:
			var a := TAU * float(i) / 6.0
			draw_circle(Vector2(cos(a) * 37.0, sin(a) * 32.0), 3.5, Color(0.45, 0.45, 0.5))
	var gk := _skin("foe_turret_gun")
	var dir := Vector2.from_angle(_aim)
	var gw := 26.0
	if gk == "foe_turret_gun" and Art.has("foe_turret_gun_f1"):
		# rest / recoil with a smoke ring / hot tip
		gk = SquadThing.frame_key("foe_turret_gun", 2 if _recoil > 0.55 else (3 if _recoil > 0.05 or _burst_n > 0 else 1))
		gw = 44.0
	if gk != "":
		Art.draw_xf(self, gk, Transform2D(_aim + PI * 0.5, -dir * _recoil * 12.0), gw, Color(1, 1, 1))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		var n := dir.orthogonal()
		var pts := PackedVector2Array([n * 11.0, n * 11.0 + dir * 50.0, -n * 11.0 + dir * 50.0, -n * 11.0])
		poly(pts, Color(0.3, 0.3, 0.34), 3.0)
		draw_circle(dir * 50.0, 9.0, Color(0.12, 0.12, 0.14))
		draw_circle(Vector2.ZERO, 14.0, Color(0.4, 0.4, 0.45))
		draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 16, INK, 3.0)


func _draw_mine() -> void:
	Glow.shadow(self, Vector2(16, 40), 60.0, 24.0, 0.25)
	var key := _skin("foe_mine")
	var mw: float = W["mine"]
	if key == "foe_mine" and Art.has("foe_mine_f1"):
		# light off / on, and swollen when it is about to go
		var fk := SquadThing.frame_key("foe_mine", 3 if hp < max_hp * 0.5 else (2 if fmod(_age, 0.9) < 0.3 else 1))
		mw = SquadThing.frame_w("foe_mine", fk, mw)
		key = fk
	var pulse := 1.0 + 0.06 * sin(_age * 6.0)
	var hf := hit_flash
	draw_line(Vector2(0, 30), Vector2(sin(_age * 2.0) * 8.0, 70), INK, 2.0)
	if key != "":
		Art.draw_xf(self, key, Transform2D(0.0, Vector2.ZERO), mw * pulse, Color(1 + 0.7 * hf, 1 + 0.7 * hf, 1 + 0.7 * hf))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		for i in 8:
			var a := TAU * float(i) / 8.0 + _age * 0.5
			var d := Vector2.from_angle(a)
			poly(PackedVector2Array([d * 26.0 + d.orthogonal() * 6.0, d * 40.0 * pulse, d * 26.0 - d.orthogonal() * 6.0]), Color(0.95, 0.85, 0.4), 2.0)
		poly(ell(0, 0, 30 * pulse, 30 * pulse, 18), Color(0.92, 0.25, 0.2).lerp(Color.WHITE, hf * 0.6), 3.5)
		draw_circle(Vector2(-10, -10), 7.0, Color(1, 1, 1, 0.55))
	var blink := fmod(_age, 0.9) < 0.3
	draw_circle(Vector2(0, -2), 6.0, Color(1, 0.95, 0.4) if blink else Color(0.5, 0.1, 0.1))
