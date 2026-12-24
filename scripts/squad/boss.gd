class_name SquadBoss
extends SquadThing
## End-of-level bosses, rotating by level. Each has 2 phases (the second
## starts at 50% HP, 65% on MEGA levels) — intro, baseline attacks, escalation,
## "it's ON!" (after Mike Stout's boss-battle beats).
##   king   - KING OF PIGEONS: egg drops -> egg fans + summons pigeon guards
##   mama   - MAMA: aimed slipper throws -> slipper storms + rolling-pin slams
##   mother - UFO MOTHERSHIP: laser lanes -> SHIELD; shoot the 3 pods to break it
##   storm  - STORM KING: lightning lanes -> hail + wind that drags your squad
##   coo    - LIEUTENANT SERGEANT COO (World 1, level 4): whistles squads into
##            formation dives + slow aimed shots -> megaphone "COO!" rings with
##            a gap to slip through

signal drop(at: Vector2, kind: String, vx: float)
signal lane(x: float, w: float, warn: float, kind: String, cost: int)
signal shoot(from: Vector2, vel: Vector2, kind: String, cost: int)
signal summon(kind: String, at: Vector2)
signal defeated()
signal phase_changed(phase: int)

const KINDS := ["king", "mama", "mother", "storm"]

var hp := 500.0
var max_hp := 500.0
var level := 1
var mega := false
var phase := 1
var target_y := 250.0
var view_w := 720.0
var target: Node2D
var lane_cost := 3
var interval := 1.6
var _atk_t := 1.4
var _summon_t := 4.0
var _enter := 0.0
var _hurt := 0.0
var _throw := 0.0
# mothership shield
var shield := false
var allow_phase2 := true      # false = "preview" fight: phase 1 only
var pods: Array = []          # [{a: angle, hp: float}]
var _last_pod := -1
# King Pigeon moveset: every attack is announced first (telegraph), then done
var _cycle := 0
var _tele := -1.0               # >= 0 while a warning is showing (0..1)
var _tele_kind := ""
var _tele_x := 0.0
var _swoop := -1.0              # >= 0 while swooping (0..1)
var _swoop_from := Vector2.ZERO
var _swoop_to := Vector2.ZERO
var _swoop_eggs := 0
const TELE_SECS := 0.7
const SWOOP_SECS := 1.7


## True when a boss/lieutenant kind is fully built (its art is in).
static func ready(k: String) -> bool:
	match k:
		"coo": return Art.has("lt_coo_body")
		"scarecrow": return Art.has("lt_scare_body")
		"hotair": return Art.has("lt_hot_balloon")
		"lid": return Art.has("lt_lid_body")
		"gnome": return Art.has("lt_gnome_cart")
		"king", "mama", "mother", "storm": return true
	return false


static func kind_for_level(lv: int) -> String:
	return KINDS[(maxi(lv, 1) - 1) % KINDS.size()]


func setup(p_kind: String, p_hp: float, p_level: int, p_view_w: float, p_target: Node2D, p_lane_cost: int) -> void:
	kind = p_kind
	level = p_level
	mega = p_level % 5 == 0
	hp = p_hp * (1.6 if mega else 1.0)
	max_hp = hp
	view_w = p_view_w
	target = p_target
	lane_cost = p_lane_cost
	interval = maxf(0.85, 1.9 - 0.05 * float(level))
	z_index = 12
	if kind == "coo":
		target_y = 310.0
	elif kind == "scarecrow":
		target_y = 450.0
	elif kind == "hotair":
		target_y = 400.0
	elif kind == "lid" or kind == "gnome":
		target_y = 365.0
	if mega:
		scale = Vector2(1.15, 1.15)


func extent() -> Vector2:
	return Vector2(130, 90)


func phase_threshold() -> float:
	return 0.65 if mega else 0.5


func hit_test(p: Vector2) -> bool:
	if not alive:
		return false
	var lp := (p - global_position) / scale.x
	_last_pod = -1
	if shield:
		for i in pods.size():
			if float(pods[i]["hp"]) > 0.0 and lp.distance_to(_pod_pos(i)) < 30.0:
				_last_pod = i
				return true
		return lp.length() < 150.0       # bounce off the shield
	if kind == "mama" and Art.has("mom_machine"):
		return absf(lp.x) < 140.0 and lp.y > -150.0 and lp.y < 230.0
	match kind:
		"scarecrow": return absf(lp.x) < 130.0 and lp.y > -160.0 and lp.y < 175.0
		"hotair": return absf(lp.x) < 115.0 and lp.y > -270.0 and lp.y < 190.0
		"coo": return absf(lp.x) < 130.0 and absf(lp.y) < 140.0
		"lid":
			_blocked = _lid_held() and absf(lp.x - _lid_x()) < LID_R and lp.y > -20.0
			return absf(lp.x) < 130.0 and lp.y > -100.0 and lp.y < (150.0 if _blocked else 100.0)
		"gnome": return absf(lp.x) < 95.0 and lp.y > -110.0 and lp.y < 150.0
	return absf(lp.x) < 140.0 and absf(lp.y) < 100.0


func hit(dmg: float) -> bool:
	if not alive:
		return false
	if shield:
		if _last_pod >= 0:
			pods[_last_pod]["hp"] = float(pods[_last_pod]["hp"]) - dmg
			if float(pods[_last_pod]["hp"]) <= 0.0:
				Audio.play("pop", 0.7, 0.0)
				Juice.burst(global_position + _pod_pos(_last_pod) * scale.x, Color(0.5, 1.0, 0.8), 18, 300.0)
				var any := false
				for pd in pods:
					any = any or float(pd["hp"]) > 0.0
				if not any:
					shield = false
					Audio.play("boss", 1.3, -2.0)
		return true
	if _blocked:
		# CLANG: the dustbin lid eats most of the shot
		_blocked = false
		_lid_shake = 1.0
		dmg *= 0.15
		Audio.play_gap("sfx_plate_break", 0.16, 1.5, -12.0)
	else:
		hit_flash = 1.0
		_hurt = 0.4
	hp -= dmg
	if phase == 1 and allow_phase2 and hp <= max_hp * phase_threshold():
		_enter_phase2()
	if hp <= 0.0:
		hp = 0.0
		alive = false
		defeated.emit()
	return true


func _enter_phase2() -> void:
	phase = 2
	if kind == "scarecrow":
		_hat_t = 0.0          # the hat flies off
		Audio.play("sfx_plate_break", 0.8, -2.0)
	elif kind == "hotair":
		Audio.play("sfx_balloon_pop", 0.6, 0.0)
		Audio.play("boing", 0.6, -4.0)
	interval *= 0.75
	phase_changed.emit(2)
	if kind == "mother":
		shield = true
		pods.clear()
		for i in 3:
			pods.append({"a": TAU * float(i) / 3.0, "hp": max_hp * 0.07})


func wind() -> float:
	## Storm King phase 2 drags the squad toward itself (px/s, signed).
	if kind != "storm" or phase < 2 or not alive or target == null:
		return 0.0
	return clampf(position.x - target.position.x, -1.0, 1.0) * 150.0


func _pod_pos(i: int) -> Vector2:
	var a: float = float(pods[i]["a"]) + t * 1.2
	return Vector2(cos(a) * 165.0, sin(a) * 70.0)


func _process(delta: float) -> void:
	super(delta)
	_hurt = maxf(0.0, _hurt - delta)
	_throw = maxf(0.0, _throw - delta * 3.0)
	if not alive:
		rotation += delta * 4.0
		scale = scale.move_toward(Vector2.ZERO, delta * 1.2)
		position.y += delta * 120.0
		if scale.x <= 0.05:
			queue_free()
		return
	_enter = minf(1.0, _enter + delta * 0.6)
	if kind == "king" and _swoop >= 0.0:
		_tick_swoop(delta)
		return
	position.y = lerpf(-220.0, target_y, ease(_enter, 0.4))
	var sway := 0.30 if kind == "mama" or kind == "storm" else 0.22
	var fq := 0.9 if phase == 1 else 1.3
	if kind == "hotair" and phase == 2:
		sway = 0.33          # leaking: zig-zags fast
		fq = 2.3
	position.x = view_w * 0.5 + sin(t * fq) * (view_w * sway)
	if kind == "scarecrow":
		rotation = lerp_angle(rotation, _droop + 0.06 * sin(t * 1.7), clampf(delta * 3.0, 0.0, 1.0))
	if _enter < 1.0:
		return
	_lid_away = maxf(0.0, _lid_away - delta)
	_lid_shake = maxf(0.0, _lid_shake - delta * 6.0)
	_tick_gnome_burst(delta)
	if kind in ["king", "coo", "scarecrow", "hotair", "lid", "gnome"] and _tele >= 0.0:
		_tele += delta / TELE_SECS
		if _tele >= 1.0:
			_tele = -1.0
			match kind:
				"coo": _coo_do(_tele_kind)
				"scarecrow": _scare_do(_tele_kind)
				"hotair": _hot_do(_tele_kind)
				"lid": _lid_do(_tele_kind)
				"gnome": _gnome_do(_tele_kind)
				_: _king_do(_tele_kind)
		return
	_atk_t -= delta
	if _atk_t <= 0.0:
		# enrage: an under-powered plane can't stall a boss forever
		_atk_t = interval * (0.55 if t > (55.0 if kind in ["coo", "scarecrow", "hotair", "lid", "gnome"] else 75.0) else 1.0)
		_attack()
	if phase == 2 and kind == "king":
		_summon_t -= delta
		if _summon_t <= 0.0:
			_summon_t = 5.0
			summon.emit("guards", global_position + Vector2(0, 90))


func _aim_x() -> float:
	return target.position.x if target != null else view_w * 0.5


## King Pigeon: four different attacks in rotation, each warned first.
##   eggs  - a fan of eggs dropped from the royal belly
##   fan   - beak glows, then an aimed spread of feather darts
##   swoop - a red line marks his lane, then he dives at you, dropping eggs
##   ring  - (angry phase) crown spins, then a spinning ring of feathers
func _king_next() -> String:
	var seq := ["eggs", "fan", "swoop"] if phase == 1 else ["fan", "ring", "swoop", "eggs", "ring"]
	var k: String = seq[_cycle % seq.size()]
	_cycle += 1
	if level <= 3 and k == "swoop" and phase == 1:
		k = "fan" if _cycle % 2 == 0 else "eggs"     # the first King fight stays gentle
	return k


func _king_do(k: String) -> void:
	match k:
		"eggs":
			var n := mini(1 + level / 3, 4) + (2 if phase == 2 else 0)
			for i in n:
				var spread := 0.0 if n == 1 else (float(i) / float(n - 1) - 0.5) * (240.0 if phase == 2 else 140.0)
				drop.emit(global_position + Vector2(spread * 0.4, 70.0), "egg", spread * 0.5)
			Audio.play("sfx_king_coo", randf_range(0.95, 1.1), -6.0)
		"fan":
			var beak := global_position + Vector2(0, 70)
			var dir := ((target.position if target else beak + Vector2.DOWN) - beak).normalized()
			var nf := 5 if phase == 1 else 7
			for i in nf:
				var a := (float(i) / float(nf - 1) - 0.5) * (0.75 if phase == 1 else 1.0)
				shoot.emit(beak, dir.rotated(a) * 380.0, "seed", 1)
			Audio.play("sfx_enemy_shot", 0.8, -4.0)
		"swoop":
			_swoop = 0.0
			_swoop_from = position
			_swoop_to = Vector2(_tele_x, 860.0)
			_swoop_eggs = 3
			Audio.play("sfx_pigeon_dive", 0.7, 0.0)
		"ring":
			var nr := 14
			for i in nr:
				var a := TAU * float(i) / float(nr) + t
				shoot.emit(global_position + Vector2(0, 20), Vector2.DOWN.rotated(a) * 230.0, "seed", 1)
			Audio.play("sfx_king_angry", 1.0, -4.0)


## Sergeant Coo: drill whistle (squads dive in formation), slow aimed bursts;
## angry: megaphone rings with one gap aimed NEAR (not at) the plane.
func _coo_next() -> String:
	var seq := ["whistle", "shots", "shots"] if phase == 1 else ["whistle", "ring", "shots", "ring"]
	var k: String = seq[_cycle % seq.size()]
	_cycle += 1
	return k


func _coo_do(k: String) -> void:
	var beak := global_position + Vector2(0, -20) * scale.x
	match k:
		"whistle":
			Audio.play("whistle", 1.0 if phase == 1 else 0.8, -2.0)
			summon.emit("drill", global_position)
		"shots":
			var dir := ((target.position if target else beak + Vector2.DOWN) - beak).normalized()
			for i in 3:
				shoot.emit(beak, dir.rotated((float(i) - 1.0) * 0.16) * 300.0, "seed", 1)
			Audio.play("sfx_enemy_shot", 0.75, -4.0)
		"ring":
			var nr := 20
			var mouth := global_position + Vector2(120, 10) * scale.x
			var to_p := ((target.position if target else mouth + Vector2.DOWN) - mouth).angle()
			var gap := to_p + randf_range(-0.5, 0.5)
			for i in nr:
				var a := TAU * float(i) / float(nr)
				if absf(wrapf(a - gap, -PI, PI)) < 0.42:
					continue
				shoot.emit(mouth, Vector2.from_angle(a) * 200.0, "seed", 1)
			Audio.play("coo", 0.6, 2.0)
			Juice.shake(0.25)


func _tick_swoop(delta: float) -> void:
	_swoop += delta / SWOOP_SECS
	var k := clampf(_swoop, 0.0, 1.0)
	# out and back: dive to the lane, then climb back to the throne
	var d := sin(k * PI)
	position = _swoop_from.lerp(_swoop_to, d)
	position.x += sin(k * TAU) * 40.0
	if _swoop_eggs > 0 and k > 0.25 + 0.12 * float(3 - _swoop_eggs):
		_swoop_eggs -= 1
		drop.emit(global_position + Vector2(0, 60), "egg", randf_range(-60.0, 60.0))
	if _swoop >= 1.0:
		_swoop = -1.0


## True while the King's body is low enough to hit the plane on a swoop.
func swooping() -> bool:
	return kind == "king" and _swoop >= 0.15 and _swoop <= 0.85


func _attack() -> void:
	var tx := _aim_x()
	match kind:
		"king":
			_tele_kind = _king_next()
			_tele_x = clampf(tx, 90.0, view_w - 90.0)
			_tele = 0.0
		"coo":
			_tele_kind = _coo_next()
			_tele = 0.0
		"scarecrow":
			_tele_kind = "crows" if phase == 1 or _cycle % 2 == 0 else "hay"
			_cycle += 1
			_tele = 0.0
		"hotair":
			_tele_kind = "eggs"
			_tele = 0.0
		"lid":
			if _lid_away > 0.0:
				return                     # wait for the lid to come back
			var ls := ["throw", "pans", "throw"] if phase == 1 else ["throw", "ring", "throw", "pans"]
			_tele_kind = ls[_cycle % ls.size()]
			_cycle += 1
			_tele = 0.0
		"gnome":
			var gs := ["volley", "rocket", "volley"] if phase == 1 else ["mortar", "volley", "rocket", "mortar"]
			_tele_kind = gs[_cycle % gs.size()]
			_cycle += 1
			_tele = 0.0
			if _tele_kind == "volley":
				# the gunners lock their aim: red sight lines first, then the nuts
				for g in GUNNERS:
					var from := global_position + (g as Vector2) * scale.x + Vector2(0, 30)
					shoot.emit(from, _gnome_dir(from), "sight", int(TELE_SECS * 100.0))
		"mama":
			_throw = 1.0
			Audio.play("sfx_mom_throw", randf_range(0.95, 1.05), -6.0)
			var n2 := 1 + mini(level / 4, 2) + (2 if phase == 2 else 0)
			var hand := global_position + _mom_hand()
			for i in n2:
				var off := 0.0 if n2 == 1 else (float(i) / float(n2 - 1) - 0.5) * 220.0
				var travel := maxf(0.6, ((target.position.y if target else 1000.0) - hand.y) / 630.0)
				drop.emit(hand, "slipper", (tx + off - hand.x) / travel)
			Audio.play("sfx_slipper_whoosh", randf_range(0.9, 1.1), -4.0)
			if phase == 2 and randf() < 0.55:
				lane.emit(clampf(tx + randf_range(-90.0, 90.0), 90.0, view_w - 90.0), 130.0, 0.9, "pin", lane_cost)
		"mother":
			var lanes := 1 if phase == 1 else 2
			for i in lanes:
				var x := tx if i == 0 else clampf(tx + (200.0 if randf() < 0.5 else -200.0), 80.0, view_w - 80.0)
				lane.emit(x, 120.0, 1.0, "laser", lane_cost)
			if phase == 1 and randf() < 0.25:
				summon.emit("thief", global_position + Vector2(0, 80))
		"storm":
			var n3 := 1 if phase == 1 else 2
			for i in n3:
				var x2 := tx if i == 0 else randf_range(90.0, view_w - 90.0)
				lane.emit(clampf(x2 + randf_range(-40, 40), 80.0, view_w - 80.0), 140.0, 0.9, "bolt", lane_cost)
			if phase == 2:
				for k in 5:
					var vx := (float(k) - 2.0) * 90.0
					shoot.emit(global_position + Vector2(0, 80), Vector2(vx, 430.0), "hail", 1)


# ------------------------------------------------------------------ draw ---

func _draw() -> void:
	if alive:
		Glow.shadow(self, Vector2(26, 118), 260.0, 80.0, 0.22)
	match kind:
		"king": _draw_king()
		"mama": _draw_mama()
		"mother": _draw_mother()
		"storm": _draw_storm()
		"coo": _draw_coo()
		"scarecrow": _draw_scarecrow()
		"hotair": _draw_hotair()
		"lid": _draw_lid()
		"gnome": _draw_gnome()
	if mega and alive:
		text("MEGA", Vector2(0, -130), 34, Color(1.0, 0.85, 0.3))


func _draw_king_tele() -> void:
	if _tele < 0.0:
		return
	var k := _tele
	match _tele_kind:
		"fan":
			draw_circle(Vector2(0, 70), 10.0 + 26.0 * k, Color(1.0, 0.35, 0.2, 0.25 + 0.4 * k))
			draw_circle(Vector2(0, 70), 5.0 + 10.0 * k, Color(1, 0.9, 0.6, 0.6 + 0.4 * k))
		"swoop":
			# a red lane on the ground where he will dive
			var lx := to_local(Vector2(_tele_x, 0)).x
			var a := 0.15 + 0.35 * k * (0.6 + 0.4 * sin(t * 30.0))
			draw_rect(Rect2(lx - 60.0, 40.0, 120.0, 900.0), Color(1.0, 0.25, 0.2, a))
			draw_line(Vector2(lx - 60.0, 40), Vector2(lx - 60.0, 940), Color(1, 0.3, 0.2, 0.8), 3.0)
			draw_line(Vector2(lx + 60.0, 40), Vector2(lx + 60.0, 940), Color(1, 0.3, 0.2, 0.8), 3.0)
		"ring":
			draw_arc(Vector2(0, 20), 60.0 + 80.0 * k, 0.0, TAU, 40, Color(1.0, 0.85, 0.3, 0.8 * k), 6.0)
		"eggs":
			draw_circle(Vector2(0, 60), 18.0 * k, Color(1, 1, 0.85, 0.5 * k))


func _draw_king() -> void:
	_draw_king_tele()
	if Art.has("boss_king_f1"):
		# wing beats from the cut-out rig; angrier = faster, redder, shakier
		var fr := 1 + int(t * (5.0 if phase == 1 else 9.0)) % 2
		var shake := Vector2(randf_range(-2, 2), randf_range(-2, 2)) if phase == 2 else Vector2.ZERO
		var hf := hit_flash * 0.4
		var tint := Color(1.0 + hf * 1.8, 1.0 + hf * 1.8, 1.0 + hf * 1.8)
		if phase == 2:
			tint = tint * Color(1.0, 0.82, 0.82)
		Art.draw_xf(self, "boss_king_f%d" % fr, Transform2D(sin(t * 1.3) * 0.04, Vector2(0, 10 + sin(t * 2.0) * 6.0) + shake), 380.0, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var kk := "boss_king_angry" if phase == 2 and Art.has("boss_king_angry") else "boss_king"
	if Art.has(kk):
		var pulse := 1.0 + (0.02 * sin(t * 18.0) if phase == 2 else 0.0)
		art(kk, 330.0 * pulse, Vector2(0, 10 + sin(t * 2.0) * 6.0), sin(t * 1.3) * 0.04)
		return
	var flap := sin(t * (7.0 if phase == 1 else 11.0))
	var body := Color(0.66, 0.70, 0.82).lerp(Color(1, 1, 1), hit_flash * 0.6)
	if phase == 2:
		body = body.lerp(Color(1.0, 0.55, 0.55), 0.35)
	var wing := body.darkened(0.2)
	for s: float in [-1.0, 1.0]:
		var span := 150.0 + flap * 20.0
		var w := PackedVector2Array([Vector2(30 * s, -30), Vector2(span * s, -60 + flap * 25.0),
			Vector2((span - 20) * s, -10 + flap * 10.0), Vector2((span - 50) * s, 20), Vector2(30 * s, 30)])
		poly(w, wing, 4.0)
		for k in 3:
			var fx := (span - 30.0 - k * 25.0) * s
			draw_line(Vector2(fx, -40 + flap * 20.0 + k * 10.0), Vector2(fx - 10 * s, 0), Color(INK, 0.4), 3.0)
	poly(PackedVector2Array([Vector2(-26, -60), Vector2(26, -60), Vector2(36, -100), Vector2(-36, -100)]), wing, 4.0)
	poly(ell(0, 0, 58, 72, 22), body, 4.0)
	draw_circle(Vector2(0, 36), 40.0, Color(0.42, 0.65, 0.58))
	poly(ell(0, 58, 42, 38, 20), body, 4.0)
	var crown := PackedVector2Array([Vector2(-28, 30), Vector2(-28, 6), Vector2(-14, 20), Vector2(0, 0),
		Vector2(14, 20), Vector2(28, 6), Vector2(28, 30)])
	poly(crown, Color(1.0, 0.82, 0.2), 3.0)
	draw_circle(Vector2(0, 18), 5.0, Color(1.0, 0.3, 0.4))
	for s: float in [-1.0, 1.0]:
		var e := Vector2(16 * s, 60)
		draw_circle(e, 11.0, INK)
		draw_circle(e, 9.0, Color(1.0, 0.95, 0.75) if phase == 1 else Color(1.0, 0.7, 0.6))
		draw_circle(e + Vector2(0, 2), 4.5 if _hurt <= 0.0 else 2.5, INK)
		draw_line(e + Vector2(-12 * s, -14), e + Vector2(6 * s, -8), INK, 5.0, true)
	poly(PackedVector2Array([Vector2(-12, 78), Vector2(12, 78), Vector2(0, 104)]), Color(1.0, 0.62, 0.18), 3.0)


## Mom rig (cut-out parts): washing machine, Mom, her throwing arm (pivots at
## the shoulder: winds back before a throw, flings on release), angry face
## and ear steam in phase 2. Units are relative to the machine width.
const MOM_M := 300.0
const MOM_BODY_W := 0.72
const MOM_BODY_CY := -104.0
const MOM_ARM_W := 0.42
const MOM_SHOULDER := Vector2(0.09, 0.45)     # on the body texture (0..1)
const MOM_JOINT := Vector2(0.90, 0.86)        # on the arm texture (0..1)
const MOM_HAND := Vector2(0.22, 0.18)         # on the arm texture (0..1)


func _mom_base() -> Transform2D:
	# the rig is taller than the old single image: sit it lower so her head clears the HUD
	return Transform2D(sin(t * 1.3) * 0.04, Vector2(0, 70.0 + sin(t * 2.2) * 6.0))


func _mom_arm_xf() -> Transform2D:
	var body := Art.tex("mom_body")
	var bw := MOM_M * MOM_BODY_W
	var bh := bw * body.get_size().y / body.get_size().x
	var sh := Vector2(-bw * 0.5 + MOM_SHOULDER.x * bw, MOM_BODY_CY - bh * 0.5 + MOM_SHOULDER.y * bh)
	var wind := clampf(1.0 - _atk_t / 0.45, 0.0, 1.0) if _enter >= 1.0 else 0.0
	var rot := sin(t * (2.0 if phase == 1 else 3.5)) * 0.10 + 0.45 * wind - 1.25 * _throw
	return _mom_base() * Transform2D(rot, sh)


## Where the slipper leaves her hand (boss-local).
func _mom_hand() -> Vector2:
	if not Art.has("mom_arm"):
		return Vector2(110.0, 40.0)
	var arm := Art.tex("mom_arm")
	var aw := MOM_M * MOM_ARM_W
	var asz := Vector2(aw, aw * arm.get_size().y / arm.get_size().x)
	return _mom_arm_xf() * ((MOM_HAND - MOM_JOINT) * asz)


func _draw_mama_rig() -> void:
	var tint := Color(1.0 + 0.7 * hit_flash, 1.0 + 0.7 * hit_flash, 1.0 + 0.7 * hit_flash)
	var base := _mom_base()
	var body := Art.tex("mom_body")
	var bw := MOM_M * MOM_BODY_W
	var bh := bw * body.get_size().y / body.get_size().x
	# arm behind her body (it comes out from the sleeve)
	var arm := Art.tex("mom_arm")
	var aw := MOM_M * MOM_ARM_W
	var asz := Vector2(aw, aw * arm.get_size().y / arm.get_size().x)
	Art.draw_xf(self, "mom_arm", _mom_arm_xf() * Transform2D(0.0, -(MOM_JOINT - Vector2(0.5, 0.5)) * asz), aw, tint)
	Art.draw_xf(self, "mom_body", base * Transform2D(0.0, Vector2(0, MOM_BODY_CY)), bw, tint)
	if phase == 2 and Art.has("mom_face"):
		var fc := Vector2(0, MOM_BODY_CY - bh * 0.5 + 0.20 * bh)
		var shake := Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))
		Art.draw_xf(self, "mom_face", base * Transform2D(0.0, fc + shake), bw * 0.60, tint)
		if Art.has("mom_steam"):
			for sd: float in [-1.0, 1.0]:
				var k := fmod(t * 1.6 + (0.5 if sd > 0.0 else 0.0), 1.0)
				var sp := fc + Vector2(sd * (bw * 0.34 + 30.0 * k), -10.0 - 50.0 * k)
				Art.draw_xf(self, "mom_steam", base * Transform2D(0.0, sp), 46.0 + 30.0 * k, Color(1, 1, 1, 1.0 - k), sd)
	Art.draw_xf(self, "mom_machine", base * Transform2D(0.0, Vector2(0, 30)), MOM_M, tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_mama() -> void:
	if Art.has("mom_machine") and Art.has("mom_body") and Art.has("mom_arm"):
		_draw_mama_rig()
		return
	var key := "boss_mama_angry" if phase == 2 and Art.has("boss_mama_angry") else "boss_mama"
	if Art.has(key):
		var pulse := 1.0 + 0.06 * _throw + (0.02 * sin(t * 18.0) if phase == 2 else 0.0)
		Art.draw_centered(self, key, Vector2(0, 10), 330.0 * pulse, sin(t * 1.3) * 0.04,
			Color(1.0 + 0.7 * hit_flash, 1.0 + 0.7 * hit_flash, 1.0 + 0.7 * hit_flash))
		return
	var skin := Color(1.0, 0.82, 0.66).lerp(Color(1, 1, 1), hit_flash * 0.5)
	if phase == 2:
		skin = skin.lerp(Color(1.0, 0.45, 0.4), 0.45 + 0.1 * sin(t * 10.0))
	var hair := Color(0.35, 0.22, 0.15)
	# hair puffs + curlers
	for i in 9:
		var a := PI + PI * float(i) / 8.0
		draw_circle(Vector2(cos(a) * 82.0, sin(a) * 72.0 - 4.0), 30.0, hair)
	for i in 4:
		var cx := -60.0 + i * 40.0
		round_rect(Rect2(cx - 13, -92, 26, 18), Color(1.0, 0.5, 0.7), 8, INK, 3)
	poly(ell(0, 0, 78, 86, 26), skin, 4.0)
	# glasses
	for s: float in [-1.0, 1.0]:
		var e := Vector2(30 * s, -8)
		draw_circle(e, 22.0, INK)
		draw_circle(e, 18.0, Color(0.85, 0.95, 1.0))
		draw_circle(e + Vector2(0, 3), 7.0 if _hurt <= 0.0 else 4.0, INK)
		draw_line(e + Vector2(-20 * s, -34), e + Vector2(14 * s, -24), INK, 7.0, true)    # furious brows
	draw_line(Vector2(-10, -8), Vector2(10, -8), INK, 4.0)
	# yelling mouth
	poly(ell(0, 46, 26 + 6.0 * _throw, 16 + 8.0 * _throw, 16), Color(0.6, 0.12, 0.18), 3.0)
	draw_rect(Rect2(-14, 34, 28, 6), Color.WHITE)
	if phase == 2:     # steam from the ears
		for s: float in [-1.0, 1.0]:
			for k in 3:
				var sp := Vector2((92.0 + k * 16.0) * s, -20.0 - k * 18.0 - fmod(t * 60.0, 18.0))
				draw_circle(sp, 10.0 - k * 2.0, Color(1, 1, 1, 0.7))
	# throwing hand with a slipper
	var hand := Vector2(112, 40 - 30.0 * _throw)
	draw_circle(hand, 26.0, INK)
	draw_circle(hand, 22.0, skin)
	if _throw < 0.3:
		draw_set_transform(hand + Vector2(16, -26), 0.5, Vector2.ONE)
		poly(ell(0, 0, 13, 28, 16), Color(0.25, 0.55, 0.95), 3.0)
		draw_line(Vector2(0, -10), Vector2(-9, 2), Color(1.0, 0.85, 0.25), 4.0)
		draw_line(Vector2(0, -10), Vector2(9, 2), Color(1.0, 0.85, 0.25), 4.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_mother() -> void:
	var body := Color(0.62, 0.67, 0.80).lerp(Color.WHITE, hit_flash * 0.5)
	if shield:
		draw_circle(Vector2.ZERO, 150.0, Color(0.4, 1.0, 0.8, 0.12 + 0.05 * sin(t * 6.0)))
		draw_arc(Vector2.ZERO, 150.0, 0, TAU, 48, Color(0.5, 1.0, 0.85, 0.7), 4.0, true)
	poly(ell(0, 0, 150, 58, 40), body, 4.5)
	poly(ell(0, 6, 120, 34, 32), body.darkened(0.15), 3.0)
	for i in 12:
		var a := TAU * float(i) / 12.0 + t * 1.5
		draw_circle(Vector2(cos(a) * 128.0, sin(a) * 46.0), 6.0, Color(1.0, 0.9, 0.3) if i % 2 == 0 else Color(1.0, 0.35, 0.55))
	poly(ell(0, -20, 54, 44, 24), Color(0.55, 1.0, 0.8, 0.9), 3.5)
	# the boss alien
	draw_circle(Vector2(0, -20), 26.0, Color(0.45, 0.85, 0.4))
	for s: float in [-1.0, 1.0]:
		poly(ell(11 * s, -24, 9, 13, 12), INK, 2.0)
		draw_circle(Vector2(13 * s, -28), 3.0, Color.WHITE)
		draw_line(Vector2(6 * s, -44), Vector2(16 * s, -60), Color(0.45, 0.85, 0.4), 4.0)
		draw_circle(Vector2(16 * s, -60), 5.0, Color(1.0, 0.4, 0.6))
	draw_arc(Vector2(0, -8), 8.0, 0.2, PI - 0.2, 8, INK, 3.0)
	if shield:
		for i in pods.size():
			if float(pods[i]["hp"]) > 0.0:
				var pp := _pod_pos(i)
				poly(ell(pp.x, pp.y, 24, 24, 16), Color(0.3, 0.95, 0.7), 3.0)
				draw_circle(pp, 9.0, Color(1, 1, 1, 0.8 + 0.2 * sin(t * 12.0)))


func _draw_storm() -> void:
	var c := Color(0.42, 0.45, 0.58).lerp(Color.WHITE, hit_flash * 0.4)
	if phase == 2:
		c = c.darkened(0.25)
		# tornado tail
		for k in 6:
			var w := 70.0 - k * 10.0
			var yy := 80.0 + k * 34.0
			var ox := sin(t * 6.0 + k) * 14.0
			draw_arc(Vector2(ox, yy), w, 0.0, TAU, 20, Color(0.75, 0.78, 0.9, 0.6), 7.0, true)
	for i in 8:
		var ox2 := (float(i) - 3.5) * 36.0
		draw_circle(Vector2(ox2, sin(float(i) * 1.7) * 14.0), 56.0 - absf(float(i) - 3.5) * 5.0, c.darkened(0.15))
	for i in 7:
		var ox3 := (float(i) - 3.0) * 38.0
		draw_circle(Vector2(ox3, -12 + sin(float(i)) * 8.0), 48.0 - absf(float(i) - 3.0) * 4.0, c)
	# crown of lightning
	for k in 3:
		var bx := -40.0 + k * 40.0
		draw_polyline(PackedVector2Array([Vector2(bx, -70), Vector2(bx + 10, -92), Vector2(bx - 4, -92), Vector2(bx + 8, -118)]),
			Color(1.0, 0.9, 0.3), 6.0, true)
	for s: float in [-1.0, 1.0]:
		draw_circle(Vector2(36 * s, 0), 14.0, Color.WHITE)
		draw_circle(Vector2(36 * s, 4), 6.0 if _hurt <= 0.0 else 3.0, INK)
		draw_line(Vector2(58 * s, -24), Vector2(16 * s, -12), INK, 7.0, true)
	poly(ell(0, 44, 30, 12, 14), INK, 2.0)
	for k in 5:
		draw_line(Vector2(-24 + k * 12, 36), Vector2(-24 + k * 12, 52), Color.WHITE, 3.0)


# ------------------------------------------------------ Sergeant Coo rig ---
# Part offsets are in the cut-out pixels (assets/art/lt_coo_*.png, sheet x0.6).
const COO_K := 0.68
const COO_BODY := Vector2(322, 401)
const COO_SH_L := Vector2(18, 219)     # shoulders on the body
const COO_SH_R := Vector2(304, 219)
const COO_HEAD := Vector2(161, 123)
const COO_ROOT := {"wing_lu": Vector2(234, 123), "wing_ru": Vector2(9, 123),
	"wing_ld": Vector2(216, 39), "wing_rd": Vector2(9, 39), "mega": Vector2(10, 94)}


func _coo_part(key: String, at: Vector2, tint: Color) -> void:
	var tx := Art.tex("lt_coo_" + key)
	if tx == null:
		return
	draw_texture(tx, at - COO_ROOT.get(key, tx.get_size() * 0.5), tint)


func _draw_coo() -> void:
	var tl := -COO_BODY * 0.5
	var hf := hit_flash * 0.5
	var tint := Color(1 + hf, 1 + hf, 1 + hf)
	var shake := Vector2(randf_range(-2, 2), randf_range(-2, 2)) if phase == 2 else Vector2.ZERO
	draw_set_transform(shake, 0.0, Vector2(COO_K, COO_K))
	var up := int(t * (6.0 if phase == 1 else 9.0)) % 2 == 0
	_coo_part("wing_lu" if up else "wing_ld", tl + COO_SH_L, tint)
	if phase == 2:
		_coo_part("mega", tl + COO_SH_R, tint)
	else:
		_coo_part("wing_ru" if up else "wing_rd", tl + COO_SH_R, tint)
	draw_texture(Art.tex("lt_coo_body"), tl, tint)
	if phase == 2:
		var ha := Art.tex("lt_coo_head_angry")
		draw_texture(ha, tl + COO_HEAD - ha.get_size() * 0.5 + Vector2(0, -6), tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# telegraphs
	if _tele >= 0.0:
		var k := _tele
		match _tele_kind:
			"whistle":
				for i in 3:
					var p := Vector2(-60.0 + 60.0 * float(i), -190.0 - 30.0 * sin(t * 10.0 + float(i)) - 40.0 * k)
					text("♪", p, 40, Color(1, 0.95, 0.5, 0.4 + 0.6 * k))
			"shots":
				draw_circle(Vector2(0, -20), 8.0 + 20.0 * k, Color(1.0, 0.35, 0.2, 0.25 + 0.4 * k))
				draw_circle(Vector2(0, -20), 4.0 + 8.0 * k, Color(1, 0.9, 0.6, 0.6 + 0.4 * k))
			"ring":
				var m := Vector2(120, 10)
				draw_arc(m, 30.0 + 90.0 * k, 0.0, TAU, 40, Color(1.0, 0.85, 0.3, 0.8 * k), 6.0)
				text("COO!", m + Vector2(0, -70), int(30.0 + 20.0 * k), Color(1, 0.4, 0.3, k))


# ----------------------------------------------- Scarecrow Baron (W1 L8) ---
# Four kites hold him up; every quarter of his health one string snaps, the
# kite spins away and he droops toward that side. Throws balled-up crows;
# angry (no hat): a ring of hay bales with one gap.
const SCARE_K := 0.72
const SCARE_HEAD := Vector2(155, 76)       # head centre on lt_scare_body (px)
const SCARE_BAR := [Vector2(10, 123), Vector2(307, 123)]
const SCARE_KITES := [Vector2(-150, -280), Vector2(-55, -335), Vector2(55, -335), Vector2(150, -280)]
var _droop := 0.0
var _hat_t := -1.0
var _kites_lost: Array = []               # {i, t}


func _kites_alive() -> int:
	return clampi(int(ceil(hp / max_hp * 4.0)), 1, 4)


func _scare_tick_kites() -> void:
	var want := 4 - _kites_alive()
	while _kites_lost.size() < want:
		var order := [0, 3, 1, 2]
		var i: int = order[_kites_lost.size()]
		_kites_lost.append({"i": i, "t": 0.0})
		_droop += -0.12 if i < 2 else 0.12
		Audio.play("sfx_balloon_pop", 1.3, -4.0)


func _scare_do(k: String) -> void:
	var hand := global_position + Vector2(-110, -40) * scale.x
	match k:
		"crows":
			var dir := ((target.position if target else hand + Vector2.DOWN) - hand).normalized()
			for i in (2 if phase == 1 else 3):
				shoot.emit(hand, dir.rotated((float(i) - 0.5) * 0.28) * 290.0, "crowball", 1)
			Audio.play("sfx_crow_caw", 0.9, -4.0)
		"hay":
			var n := 10
			var to_p := ((target.position if target else global_position + Vector2.DOWN) - global_position).angle()
			var gap := to_p + randf_range(-0.6, 0.6)
			for i in n:
				var a := TAU * float(i) / float(n) + _cycle * 0.3
				if absf(wrapf(a - gap, -PI, PI)) < 0.45:
					continue
				shoot.emit(global_position, Vector2.from_angle(a) * 210.0, "hay", 1)
			Audio.play("thwack", 0.6, -2.0)
			Juice.shake(0.2)


func _draw_scarecrow() -> void:
	_scare_tick_kites()
	var body := Art.tex("lt_scare_body")
	var tl := -body.get_size() * 0.5
	var hf := hit_flash * 0.5
	var tint := Color(1 + hf, 1 + hf, 1 + hf)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(SCARE_K, SCARE_K))
	var kite := Art.tex("lt_scare_kite")
	var lost := {}
	for l in _kites_lost:
		lost[int(l["i"])] = l
		l["t"] = float(l["t"]) + get_process_delta_time()
	for i in 4:
		var kp: Vector2 = SCARE_KITES[i] + Vector2(sin(t * 2.0 + float(i)) * 8.0, cos(t * 1.6 + float(i)) * 6.0)
		var bar: Vector2 = tl + SCARE_BAR[0 if i < 2 else 1]
		if lost.has(i):
			var lt: float = float(lost[i]["t"])
			if lt > 1.6:
				continue
			kp += Vector2((-1.0 if i < 2 else 1.0) * 260.0 * lt, -420.0 * lt)
			draw_set_transform(kp * SCARE_K, lt * 8.0, Vector2(SCARE_K * 0.55, SCARE_K * 0.55))
			draw_texture(kite, -kite.get_size() * 0.5, Color(1, 1, 1, 1.0 - lt / 1.6))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(SCARE_K, SCARE_K))
			continue
		draw_line(bar, kp + Vector2(0, 70), INK, 3.0)
		draw_set_transform(kp * SCARE_K, sin(t * 2.0 + float(i)) * 0.12, Vector2(SCARE_K * 0.55, SCARE_K * 0.55))
		draw_texture(kite, -kite.get_size() * 0.5, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(SCARE_K, SCARE_K))
	draw_texture(body, tl, tint)
	var head := tl + SCARE_HEAD
	if phase == 2:
		var fc := Art.tex("lt_scare_face")
		draw_texture(fc, head - fc.get_size() * 0.5 + Vector2(0, 4), tint)
	var hat := Art.tex("lt_scare_hat")
	if _hat_t < 0.0:
		draw_texture(hat, head + Vector2(0, -88) - hat.get_size() * 0.5, tint)
	elif _hat_t < 1.5:
		_hat_t += get_process_delta_time()
		draw_set_transform((head + Vector2(140.0 * _hat_t, -88.0 - 380.0 * _hat_t)) * SCARE_K, _hat_t * 7.0, Vector2(SCARE_K, SCARE_K))
		draw_texture(hat, -hat.get_size() * 0.5, Color(1, 1, 1, 1.0 - _hat_t / 1.5))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _tele >= 0.0:
		var k := _tele
		if _tele_kind == "crows":
			draw_circle(Vector2(-110, -40), 10.0 + 22.0 * k, Color(1.0, 0.35, 0.2, 0.2 + 0.4 * k))
		else:
			draw_arc(Vector2.ZERO, 40.0 + 120.0 * k, 0.0, TAU, 40, Color(1.0, 0.85, 0.3, 0.8 * k), 6.0)


# ---------------------------------------------- Captain Hot-Air (W1 L12) ---
# Drops fans of egg bombs (a shadow ring shows where first). At half health the
# patched balloon tears, squeaks and zig-zags fast; the eggs come thicker.
const HOT_K := 0.86


func _hot_do(_k: String) -> void:
	var bk := global_position + Vector2(0, 150) * scale.x
	var n := 5 if phase == 1 else 7
	var spread := 1.1 if phase == 1 else 1.45
	for i in n:
		var a := PI * 0.5 + (float(i) / float(n - 1) - 0.5) * spread
		shoot.emit(bk, Vector2.from_angle(a) * (240.0 if phase == 1 else 280.0), "eggbomb", 1)
	Audio.play("sfx_mom_throw", 1.3, -6.0)


func _draw_hotair() -> void:
	var hf := hit_flash * 0.5
	var tint := Color(1 + hf, 1 + hf, 1 + hf)
	var bal := Art.tex("lt_hot_leak" if phase == 2 else "lt_hot_balloon")
	var bas := Art.tex("lt_hot_basket")
	var swing := sin(t * (1.6 if phase == 1 else 4.0)) * (0.05 if phase == 1 else 0.12)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(HOT_K, HOT_K))
	var btop := Vector2(0, -150)
	draw_texture(bal, btop - bal.get_size() * 0.5 + Vector2(19 if phase == 2 else 0, 0), tint)
	draw_set_transform(Vector2(0, -10) * HOT_K, swing, Vector2(HOT_K, HOT_K))
	draw_texture(bas, Vector2(-bas.get_size().x * 0.5, 0), tint)
	if phase == 2:
		var hd := Art.tex("lt_hot_head")
		draw_texture(hd, Vector2(-bas.get_size().x * 0.5, 0) + Vector2(125, 50) - hd.get_size() * 0.5, tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _tele >= 0.0 and target != null:
		# where the eggs will go: a row of shadow rings on the way down
		var n := 5 if phase == 1 else 7
		var spread := 1.1 if phase == 1 else 1.45
		for i in n:
			var a := PI * 0.5 + (float(i) / float(n - 1) - 0.5) * spread
			var p := Vector2(0, 150) + Vector2.from_angle(a) * (120.0 + 140.0 * _tele)
			draw_arc(p, 16.0, 0.0, TAU, 18, Color(0.1, 0.1, 0.15, 0.25 + 0.4 * _tele), 4.0)


# ------------------------------------------------- Captain Lid (W1 L16) ---
# A colander-helmeted pigeon behind a dustbin lid. Shots into the lid go CLANG
# (15% damage): aim beside it, or punish him while the lid is in the air. He
# throws it like a boomerang; it comes back. Angry: he panics and throws faster.
const LID_R := 62.0
const LID_AWAY := 2.0
var _blocked := false
var _lid_away := 0.0
var _lid_shake := 0.0


func _lid_held() -> bool:
	return _lid_away <= 0.0


## The lid slides from side to side in front of him (local x).
func _lid_x() -> float:
	return sin(t * (1.1 if phase == 1 else 1.7)) * 78.0


func _lid_do(k: String) -> void:
	match k:
		"throw":
			var from := global_position + Vector2(_lid_x(), 60.0) * scale.x
			var dir := ((target.position if target else from + Vector2.DOWN) - from).normalized()
			shoot.emit(from, dir * 950.0, "lid", 1)
			_lid_away = LID_AWAY
			Audio.play("sfx_slipper_whoosh", 0.7, 0.0)
		"pans":
			for sx: float in [-1.0, 1.0]:
				var pf := global_position + Vector2(95.0 * sx, -20.0) * scale.x
				for a: float in [-0.25, 0.0, 0.25]:
					var pd := ((target.position if target else pf + Vector2.DOWN) - pf).normalized()
					shoot.emit(pf, pd.rotated(a) * 300.0, "spike", 1)
			Audio.play("sfx_enemy_shot", 0.7, -3.0)
		"ring":
			var off := randf() * TAU
			for i in 16:
				shoot.emit(global_position, Vector2.from_angle(off + TAU * float(i) / 16.0) * 210.0, "spike", 1)
			Audio.play("sfx_plate_break", 0.7, -3.0)
			Juice.shake(0.25)


func _draw_lid() -> void:
	var hf := hit_flash * 0.5
	var tint := Color(1 + hf, 1 + hf, 1 + hf)
	var flap := 1.0 + 0.045 * sin(t * 9.0)
	Art.draw_xf(self, "lt_lid_body", Transform2D(0.0, Vector2(0, -10)), 310.0 * flap, tint, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if phase == 2:
		Art.draw_xf(self, "lt_lid_panic", Transform2D(sin(t * 16.0) * 0.06, Vector2(4, -66)), 124.0, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _lid_held():
		var wind := _tele if _tele >= 0.0 and _tele_kind == "throw" else 0.0
		var lp := Vector2(_lid_x() + sin(t * 60.0) * 4.0 * _lid_shake, 62.0 - 26.0 * wind)
		draw_circle(lp + Vector2(8, 14), 60.0, Color(0, 0, 0, 0.2))
		Art.draw_xf(self, "lt_lid_lid", Transform2D(-wind * 2.4, lp), 128.0, Color.WHITE)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if wind > 0.0:
			draw_arc(lp, 74.0, -PI * 0.5, -PI * 0.5 + TAU * wind, 40, Color(1.0, 0.35, 0.2, 0.9), 6.0, true)
	elif _tele >= 0.0:
		pass
	if _tele >= 0.0 and _tele_kind != "throw":
		draw_arc(Vector2.ZERO, 60.0 + 100.0 * _tele, 0.0, TAU, 40, Color(1.0, 0.45, 0.2, 0.8 * _tele), 6.0, true)


# ------------------------------------------------ Gnome General (W1 L20) ---
# A trench on a wheelbarrow, seen from above: the General shouts orders, two
# gunners pop up from the sandbags. Sight-line volleys, gnome-ridden homing
# rockets; when the barrow breaks (phase 2) also mortar lobs on target rings.
const GUNNERS := [Vector2(-34, 44), Vector2(34, 44)]
var _vol_n := 0
var _vol_t := 0.0
var _vol_dirs: Array = []


func _gnome_dir(from: Vector2) -> Vector2:
	return ((target.position if target else from + Vector2.DOWN) - from).normalized()


func _gnome_do(k: String) -> void:
	match k:
		"volley":
			_vol_n = 3 if phase == 1 else 5
			_vol_t = 0.0
		"rocket":
			for sx: float in ([-1.0, 1.0] if phase == 2 else [1.0 if _cycle % 2 == 0 else -1.0]):
				var from := global_position + Vector2(70.0 * sx, 20.0) * scale.x
				shoot.emit(from, Vector2(sx * 0.5, 1.0).normalized() * 250.0, "rocketgnome", 1)
			Audio.play("sfx_rocket_shot", 0.8, -2.0)
		"mortar":
			var aim := target.position if target else global_position + Vector2(0, 600)
			for off: float in [-150.0, 0.0, 150.0]:
				var to := Vector2(clampf(aim.x + off, 60.0, view_w - 60.0), aim.y + randf_range(-60.0, 20.0))
				shoot.emit(global_position, to - global_position, "waterbomb", 1)
			Audio.play("sfx_mom_throw", 0.9, -4.0)


func _tick_gnome_burst(delta: float) -> void:
	if _vol_n <= 0:
		return
	_vol_t -= delta
	if _vol_t > 0.0:
		return
	_vol_t = 0.16
	_vol_n -= 1
	for g in GUNNERS:
		var from := global_position + (g as Vector2) * scale.x + Vector2(0, 30)
		shoot.emit(from, _gnome_dir(from) * 280.0, "nut", 1)
	Audio.play("sfx_enemy_shot", 1.2, -6.0)


func _draw_gnome() -> void:
	var hf := hit_flash * 0.5
	var tint := Color(1 + hf, 1 + hf, 1 + hf)
	var rattle := sin(t * 22.0) * (0.6 if phase == 1 else 2.2)
	Art.draw_xf(self, "lt_gnome_wreck" if phase == 2 else "lt_gnome_cart", Transform2D(sin(t * 1.3) * 0.03, Vector2(rattle, 0)), 196.0, tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var shout := 1.0 + 0.08 * maxf(0.0, sin(t * 7.0)) * (1.0 if _tele >= 0.0 else 0.2)
	Art.draw_xf(self, "lt_gnome_general", Transform2D(sin(t * 3.0) * 0.05, Vector2(rattle, -36)), 84.0 * shout, tint)
	for i in GUNNERS.size():
		# they duck behind the sandbags between volleys
		var up := 1.0 if _tele_kind == "volley" and (_tele >= 0.0 or _vol_n > 0) else 0.55 + 0.2 * sin(t * 2.0 + float(i) * PI)
		var at := (GUNNERS[i] as Vector2) + Vector2(rattle, 14.0 * up)
		Art.draw_xf(self, "lt_gnome_gunner", Transform2D(0.0, at), 46.0 * (0.8 + 0.2 * up), tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _tele >= 0.0 and _tele_kind != "volley":
		draw_arc(Vector2.ZERO, 60.0 + 90.0 * _tele, 0.0, TAU, 40, Color(1.0, 0.45, 0.2, 0.8 * _tele), 6.0, true)
