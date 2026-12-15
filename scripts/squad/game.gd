extends Node2D
## SKY SQUAD — one level:
##   drag to steer -> fly through math gates to grow the squad -> pies auto-fire
##   at pigeon gangs, balloon walls, mom's slippers, flying cows -> KING OF
##   PIGEONS boss -> land the squad on the x1..x10 runway -> results.

enum State { READY, PLAY, BOSS, RUNWAY, WIN, LOSE }

var view := Vector2(720, 1280)
var squad_y := 950.0
var state: State = State.READY
var level := 1

# nodes
var cam: Camera2D
var sky: SquadSky
var world: Node2D
var things: Node2D
var squad: Squad
var field: SquadField
var runway: SquadRunway
var boss: SquadBoss

# hud
var hud: Control
var level_lbl: Label
var progress_fill: Panel
var progress_bg: Panel
var coins_lbl: Label
var hint: Control
var banner_lbl: Label
var boss_bar: Control
var boss_fill: Panel
var boss_name_lbl: Label
var results: Control
var pause_menu: Control

# run state
var dist := 0.0
var scroll_speed := 300.0
var plan: Array = []
var plan_i := 0
var plan_len := 1.0
var level_coins := 0
var pigeons_shot := 0
var gates_good := 0
var cows_saved := 0
var peak_squad := 0
var fire_t := 0.0
var target_x := 360.0
var _drag := false
var _drag_x0 := 0.0
var _target_x0 := 0.0
var _rows_used := {}
var _clash: PigeonFlock = null
var _pending: Array = []            # timed spawns: slippers, crows
var _warns: Array = []              # {x, life}
var _runway_i := 0
var mult := 1
var lose_cause := "pigeon"
var revived := false
var _ad_busy := false
var _leaving := false
var _res: Dictionary = {}
var rng := RandomNumberGenerator.new()
var _pigeon_coin_acc := 0.0


func _ready() -> void:
	view = get_viewport_rect().size
	squad_y = view.y - ConfigBalance.SQUAD_Y_FROM_BOTTOM
	target_x = view.x * 0.5
	level = GameState.level
	scroll_speed = minf(ConfigBalance.SCROLL_SPEED + 2.5 * float(level - 1), ConfigBalance.SCROLL_SPEED_MAX)
	rng.seed = level * 7919 + 13

	cam = Camera2D.new()
	cam.position = view * 0.5
	add_child(cam)
	cam.make_current()

	sky = SquadSky.new()
	add_child(sky)
	sky.setup(ConfigBalance.theme_for(level), view)

	world = Node2D.new()
	add_child(world)
	things = Node2D.new()
	world.add_child(things)
	field = SquadField.new()
	world.add_child(field)

	squad = Squad.new()
	squad.position = Vector2(view.x * 0.5, squad_y)
	world.add_child(squad)
	squad.setup(GameState.start_squad(), GameState.tier)
	peak_squad = squad.count

	plan = _make_plan(level)
	plan_len = float(plan[-1]["at"]) + 400.0 if not plan.is_empty() else 1000.0

	_build_hud()
	Juice.bind(world, cam)
	Audio.play_music("game")


func _exit_tree() -> void:
	Juice.unbind()


# =============================================================== level plan ==

## Every threat is sized against E = the squad an attentive player is expected
## to have at that moment (tracked while the plan is generated). Good choices
## put you above E (easy), bad ones below (tense). Upgrades are NOT in E, so
## they genuinely make the game easier.
##
## v3 structure: ACT 1 warm-up -> ELITE (mid-level threat) -> ACT 2 -> treasure
## -> ACT 3 gauntlet with combos -> BOSS -> RUNWAY. A new enemy type unlocks on
## almost every early level so there is always something new to learn.
var e_end := 10.0
var e_best := 10.0
var runway_costs: Array = []
var boss_hp := 300.0
var boss_lane_cost := 3

const UNLOCK := {
	"flock": 1, "coins": 1, "cow": 1, "crow": 1, "wall": 2, "gunner": 2, "kite": 3,
	"slippers": 3, "bomber": 4, "chest": 2, "mystery": 5, "ufo": 5, "storm": 6, "flock_sway": 4,
}


func _assumed_power(lv: int) -> float:
	return 1.0 + 0.16 * float(lv - 1)


func _unlocked(kind: String, lv: int) -> bool:
	return lv >= int(UNLOCK.get(kind, 1))


func _make_plan(lv: int) -> Array:
	## Two expectations are tracked while the level is generated:
	##   eb = squad of a player who always picks the BEST gate   -> sizes the rewards (runway)
	##   ea = squad of a player who picks an AVERAGE gate        -> sizes the threats
	## Early levels size threats for the average player (anyone can finish);
	## later levels lean toward the best player (good choices become necessary).
	var out: Array = []
	var d := 700.0
	var n := 14 + mini(lv, 10)
	var row := 0
	var hard := difficulty(lv)
	var pw := _assumed_power(lv) * ConfigBalance.DPS_PER_PLANE
	var start := float(ConfigBalance.BASE_START + lv)
	var eb := start
	var ea := start
	var skill_need := clampf(0.06 * float(lv - 1), 0.0, 0.4)
	var pool := ["flock", "coins", "flock"]
	for k in ["crow", "wall", "gunner", "kite", "slippers", "bomber", "flock_sway", "gunner", "crow"]:
		if _unlocked(k, lv):
			pool.append(k)
	var elite_i := int(n * 0.5) | 1                     # an odd (challenge) slot
	var chest_i := int(n * 0.66) | 1
	if chest_i == elite_i:
		chest_i += 2
	for i in n:
		var progress := float(i) / float(maxi(n - 1, 1))
		if i % 2 == 0:
			var ops := _gate_row(lv, i, lerpf(ea, eb, 0.5))
			var best := 0.0
			var sum := 0.0
			for o in ops:
				best = maxf(best, float(_apply(str(o[0]), int(o[1]), int(eb))))
				sum += float(_apply(str(o[0]), int(o[1]), int(ea)))
			var floor_e := start * (1.0 + 0.45 * float(row + 1))
			eb = maxf(best, floor_e)
			ea = maxf(sum / float(ops.size()), floor_e * 0.8)
			out.append({"at": d, "type": "gates", "row": row, "ops": ops, "step": lerpf(ea, eb, 0.5) * pw * 0.22})
			row += 1
			d += 520.0
			continue
		var c := str(pool[rng.randi() % pool.size()])
		if i == 1:
			c = "flock"
		elif lv == 1 and i == 5:
			c = "cow"
		elif lv == 1 and i == n - 3:
			c = "crow"
		elif i == elite_i:
			c = _elite_for(lv)
		elif i == chest_i and _unlocked("chest", lv):
			c = "chest"
		var e := lerpf(ea, eb, skill_need)
		var ev := _event(c, e, pw, hard, progress, lv)
		var loss := e - float(ev.get("e_after", e))
		ea = maxf(3.0, ea - loss)
		eb = maxf(3.0, eb - loss)
		ev["at"] = d
		out.append(ev)
		d += float(ev.get("space", 620.0))
		if i == elite_i or i == chest_i:
			# REST BEAT: a calm stretch with just coins, so the player can breathe
			out.append({"at": d, "type": "coins", "e": e})
			d += 520.0
		# ACT 3 combos: a second threat right behind the first
		if progress > 0.7 and lv >= 3 and rng.randf() < 0.55:
			var c2 := str(pool[rng.randi() % pool.size()])
			if c2 != "coins":
				e = lerpf(ea, eb, skill_need)
				var ev2 := _event(c2, e, pw, hard * 0.8, progress, lv)
				loss = e - float(ev2.get("e_after", e))
				ea = maxf(3.0, ea - loss)
				eb = maxf(3.0, eb - loss)
				ev2["at"] = d - 260.0
				out.append(ev2)
				d += 160.0
	var e_threat := lerpf(ea, eb, skill_need)
	e_end = maxf(6.0, e_threat)
	e_best = maxf(6.0, eb)
	boss_hp = e_threat * pw * (5.0 + 0.25 * float(mini(lv, 20))) * hard
	boss_lane_cost = maxi(2, int(round(e_threat * 0.05 * hard)))
	# runway is sized on the BEST player: x10 needs near-perfect choices
	var w := [0.04, 0.06, 0.08, 0.10, 0.12, 0.14, 0.16, 0.19, 0.22, 0.28]
	runway_costs.clear()
	for k in w.size():
		runway_costs.append(maxi(k + 1, int(ceil(e_best * float(w[k])))))
	out.sort_custom(func(a, b): return float(a["at"]) < float(b["at"]))
	return out


## Sawtooth difficulty: gentle onboarding, a spike on every 5th (MEGA boss)
## level, and a breather right after it.
static func difficulty(lv: int) -> float:
	var d := 1.0 + 0.04 * float(lv - 5)
	if lv <= 4:
		d = [0.55, 0.7, 0.85, 0.95][lv - 1]
	if lv % 5 == 0:
		d *= 1.15
	elif lv % 5 == 1 and lv > 1:
		d *= 0.88
	return d


func _elite_for(lv: int) -> String:
	if lv >= 6 and lv % 3 == 0:
		return "storm"
	if lv >= 5 and lv % 2 == 1:
		return "ufo"
	if lv >= 4:
		return "bomber"
	return "big_gunner" if lv >= 2 else "big_flock"


func _event(c: String, e: float, pw: float, hard: float, progress: float, lv: int) -> Dictionary:
	var ev := {"type": c, "e": e, "space": 620.0}
	match c:
		"flock", "flock_sway", "big_flock":
			var frac := (0.45 + 0.45 * progress) * hard * (1.4 if c == "big_flock" else 1.0)
			ev["count"] = maxi(4, int(round(e * frac)))
			ev["hp"] = 2.6 * pw / maxf(frac, 0.3)
			ev["e_after"] = e - float(ev["count"]) * 0.15
		"gunner", "big_gunner":
			var frac2 := (0.35 + 0.35 * progress) * hard * (1.5 if c == "big_gunner" else 1.0)
			ev["count"] = maxi(4, int(round(e * frac2)))
			ev["hp"] = 2.4 * pw / maxf(frac2, 0.3)
			ev["gun"] = maxf(0.45, 1.3 - 0.05 * float(lv)) * (0.7 if c == "big_gunner" else 1.0)
			ev["e_after"] = e - float(ev["count"]) * 0.12 - 2.0
			ev["space"] = 760.0 if c == "big_gunner" else 660.0
		"wall":
			ev["hp"] = maxf(8.0, e * pw * 1.1 * hard)
			ev["cost"] = maxi(2, int(round(e * 0.35)))
		"slippers":
			ev["n"] = 3 + lv / 3
			ev["hp"] = maxf(3.0, e * pw * 0.18)
			ev["cost"] = maxi(2, int(round(e * 0.08 * hard)))
			ev["e_after"] = e - float(ev["cost"])
			ev["space"] = 820.0
		"cow":
			ev["hp"] = maxf(6.0, e * pw * 0.9)
		"crow":
			ev["n"] = mini(1 + lv / 3, 4)
			ev["hp"] = maxf(3.0, e * pw * 0.25)
			ev["cost"] = maxi(2, int(round(e * 0.10 * hard)))
			ev["e_after"] = e - 0.3 * float(ev["cost"]) * float(ev["n"])
			ev["space"] = 700.0
		"kite":
			ev["hp"] = maxf(5.0, e * pw * 0.35)
			ev["cost"] = maxi(3, int(round(e * 0.25 * hard)))
			ev["e_after"] = e - 0.15 * float(ev["cost"])
		"bomber":
			ev["hp"] = maxf(10.0, e * pw * 1.2)
			ev["cost"] = maxi(1, int(round(e * 0.04 * hard)))
			ev["e_after"] = e - 1.5 * float(ev["cost"])
			ev["space"] = 900.0
		"ufo":
			ev["hp"] = maxf(15.0, e * pw * 2.0)
			ev["rate"] = maxf(2.0, e * 0.12 * hard)
			ev["e_after"] = e * 0.95
			ev["space"] = 1100.0
		"storm":
			ev["hp"] = maxf(15.0, e * pw * 2.5)
			ev["cost"] = maxi(2, int(round(e * 0.12 * hard)))
			ev["e_after"] = e - 0.4 * float(ev["cost"])
			ev["space"] = 1150.0
		"chest":
			ev["hp"] = maxf(12.0, e * pw * 2.2)
			ev["reward"] = 30 + 10 * lv
			ev["guard"] = maxi(4, int(round(e * 0.4 * hard)))
			ev["ghp"] = 2.6 * pw / 0.4
			ev["e_after"] = e - float(ev["guard"]) * 0.15
			ev["space"] = 760.0
	return ev


func _apply(op: String, v: int, n: int) -> int:
	match op:
		"+": return n + v
		"-": return maxi(0, n - v)
		"x": return n * v
		"/": return n / maxi(v, 1)
	return n


var _mul_rows := 0


func _gate_row(lv: int, i: int, e: float) -> Array:
	var r := _gate_row_raw(lv, i, e)
	# multipliers compound fast: cap them per level so levels stay comparable
	for o in r:
		if str(o[0]) == "x":
			_mul_rows += 1
			if _mul_rows > (2 if lv < 8 else 3):
				o[0] = "+"
				o[1] = maxi(3 + lv, int(round(e * 0.6)))
			break
	return r


func _gate_row_raw(lv: int, i: int, e: float) -> Array:
	var add := maxi(3 + lv, int(round(e * rng.randf_range(0.30, 0.55))))
	var sub := maxi(2 + lv / 2, int(round(e * rng.randf_range(0.25, 0.45))))
	var roll := rng.randf()
	if i == 0:
		return _shuffle([["+", add + 3], ["+", maxi(2, add / 2)]])  # friendly opener
	if _unlocked("mystery", lv) and roll < 0.14:
		return _shuffle([["?", add], ["+", maxi(2, add / 2)]])      # gamble vs. sure thing
	if lv >= 5 and roll < 0.30:
		return _shuffle([["+", add], ["x", 2], ["-", sub]])
	if lv >= 3 and roll < 0.42:
		return _shuffle([["-", sub], ["/", 2]])                     # lesser evil
	if roll < 0.70:
		return _shuffle([["+", add], ["-", sub]])
	var m := 3 if (lv >= 6 and rng.randf() < 0.25) else 2
	return _shuffle([["+", int(round(e * 0.8)) + 2], ["x", m]])    # + vs x: think!


func _shuffle(a: Array) -> Array:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = a[i]
		a[i] = a[j]
		a[j] = tmp
	return a


func _spawn(ev: Dictionary) -> void:
	var c := str(ev["type"])
	_announce(c)
	match c:
		"gates":
			var ops: Array = ev["ops"]
			var w := view.x / float(ops.size())
			for k in ops.size():
				var g := SquadGate.new()
				g.setup(str(ops[k][0]), int(ops[k][1]), w, int(ev["row"]), float(ev["step"]))
				g.position = Vector2(w * (float(k) + 0.5), -90.0)
				things.add_child(g)
		"flock", "flock_sway", "big_flock":
			_add_flock(int(ev["count"]), float(ev["hp"]), 120.0 if c == "flock_sway" else 0.0, 0.0,
				Vector2(rng.randf_range(160.0, view.x - 160.0), -120.0))
		"gunner", "big_gunner":
			_add_flock(int(ev["count"]), float(ev["hp"]), 90.0, float(ev["gun"]),
				Vector2(rng.randf_range(170.0, view.x - 170.0), -120.0))
		"wall":
			var lane_w := view.x / 3.0
			var free := rng.randi() % 3
			for k in 3:
				if k == free:
					continue
				var wl := SquadHazard.new()
				wl.setup("wall", float(ev["hp"]), lane_w - 16.0)
				wl.max_cost = int(ev["cost"])
				wl.cost = wl.max_cost
				wl.position = Vector2(lane_w * (float(k) + 0.5), -80.0)
				wl.destroyed.connect(_on_hazard_destroyed)
				things.add_child(wl)
		"cow":
			var cw := SquadHazard.new()
			cw.setup("cow", float(ev["hp"]))
			cw.position = Vector2(rng.randf_range(140.0, view.x - 140.0), -120.0)
			cw.destroyed.connect(_on_hazard_destroyed)
			things.add_child(cw)
		"slippers":
			for k in int(ev["n"]):
				_pending.append({"t": 0.9 + float(k) * 0.55, "x": -1.0, "kind": "slipper",
					"hp": float(ev["hp"]), "cost": int(ev["cost"])})
			Audio.play("whistle", 1.0, -4.0)
		"crow":
			for k in int(ev["n"]):
				_pending.append({"t": float(k) * 0.6, "kind": "crow", "hp": float(ev["hp"]), "cost": int(ev["cost"])})
		"kite":
			var kt := _add_enemy("kite", float(ev["hp"]), int(ev["cost"]))
			kt.span = view.x * rng.randf_range(0.5, 0.62)
			kt.position = Vector2(view.x * 0.5, -60.0)
		"bomber":
			_add_enemy("bomber", float(ev["hp"]), int(ev["cost"]))
		"ufo":
			var u := _add_enemy("ufo", float(ev["hp"]), 0)
			u.steal_rate = float(ev["rate"])
			u.position = Vector2(view.x * 0.5, -80.0)
		"storm":
			var st := _add_enemy("storm", float(ev["hp"]), int(ev["cost"]))
			st.position = Vector2(view.x * 0.5, -160.0)
		"chest":
			var ch := _add_enemy("chest", float(ev["hp"]), 0)
			ch.reward = int(ev["reward"])
			ch.position = Vector2(rng.randf_range(150.0, view.x - 150.0), -100.0)
			_add_flock(int(ev["guard"]), float(ev["ghp"]), 0.0, 0.0, ch.position + Vector2(0, 150.0))
		"coins":
			var x0 := rng.randf_range(120.0, view.x - 120.0)
			var zig := rng.randf() < 0.5
			for k in 10:
				var x := x0 + (sin(float(k) * 0.6) * 110.0 if zig else 0.0)
				field.add_coin(Vector2(clampf(x, 60.0, view.x - 60.0), -60.0 - float(k) * 48.0))


func _add_flock(count: int, hp: float, sway: float, gun: float, at: Vector2) -> PigeonFlock:
	var f := PigeonFlock.new()
	f.setup(count, hp, sway)
	f.gun_interval = gun
	f.target = squad
	f.position = at
	f.shooed.connect(_on_shooed)
	f.shoot.connect(_on_enemy_shoot)
	things.add_child(f)
	return f


func _add_enemy(kind: String, hp: float, cost: int) -> SquadEnemy:
	var e := SquadEnemy.new()
	e.setup(kind, hp, cost, view, squad)
	if kind == "crow" or kind == "kite":
		e.position = Vector2(rng.randf_range(100.0, view.x - 100.0), -60.0)
	e.shoot.connect(_on_enemy_shoot)
	e.lane.connect(_on_enemy_lane)
	e.steal.connect(_on_steal)
	e.returned.connect(_on_returned)
	e.destroyed.connect(_on_enemy_destroyed)
	things.add_child(e)
	return e


## First time the player meets something: a big "NEW!" banner teaches it.
func _announce(c: String) -> void:
	var key := c.trim_prefix("big_")
	if key == "flock_sway":
		key = "flock"
	if not Loc.S.has("new_" + key):
		return
	if GameState.seen.has(key):
		if c == "slippers":
			_banner(Loc.t("slipper_warn"), UIKit.PINK)
		return
	GameState.seen[key] = true
	_banner(Loc.t("new_" + key), UIKit.GOLD)


# ==================================================================== input ==

func _unhandled_input(event: InputEvent) -> void:
	var pressed := false
	var released := false
	var pos := Vector2.ZERO
	if event is InputEventScreenTouch:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	elif event is InputEventScreenDrag or (event is InputEventMouseMotion and _drag):
		if _drag:
			target_x = clampf(_target_x0 + (event.position.x - _drag_x0) * ConfigBalance.STEER_GAIN,
				ConfigBalance.SQUAD_MARGIN, view.x - ConfigBalance.SQUAD_MARGIN)
		return
	else:
		return
	if pressed:
		_drag = true
		_drag_x0 = pos.x
		_target_x0 = target_x
		if state == State.READY:
			_start()
	elif released:
		_drag = false


func _start() -> void:
	state = State.PLAY
	var tw := create_tween()
	tw.tween_property(hint, "modulate:a", 0.0, 0.4)
	Audio.play("whistle", 1.6, -6.0)


# =================================================================== update ==

func _process(delta: float) -> void:
	field.tick(delta)
	if state == State.READY or state == State.WIN or state == State.LOSE:
		sky.scroll(scroll_speed * 0.25 * delta)
		_update_hud()
		return
	# keyboard steering for desktop testing
	var kx := Input.get_axis("ui_left", "ui_right")
	if kx != 0.0:
		target_x = clampf(target_x + kx * 700.0 * delta, ConfigBalance.SQUAD_MARGIN, view.x - ConfigBalance.SQUAD_MARGIN)

	var dy := scroll_speed * delta
	dist += dy
	sky.scroll(dy)
	field.scroll(dy)
	for th in things.get_children():
		var s := th as SquadThing
		if s == null:
			continue
		var prev_y := s.position.y
		var anchored := s is SquadEnemy and (s as SquadEnemy).anchored
		if not (s == _clash) and not anchored:
			s.position.y += dy + s.extra_fall * delta
		if s is SquadGate:
			_check_gate(s as SquadGate, prev_y)
		if s.position.y > view.y + 200.0 and not anchored:
			s.queue_free()

	if state == State.RUNWAY:
		_tick_runway(delta, dy)
	else:
		if boss != null and is_instance_valid(boss):
			target_x = clampf(target_x + boss.wind() * delta, ConfigBalance.SQUAD_MARGIN, view.x - ConfigBalance.SQUAD_MARGIN)
		squad.position.x = lerpf(squad.position.x, target_x, clampf(delta * ConfigBalance.STEER_LERP, 0.0, 1.0))
		_fire(delta)
		_move_pies(delta)
		_contacts(delta)
		_tick_shots(delta)
		_tick_lanes()
		_collect_coins(delta)
		_tick_pending(delta)
		if state == State.PLAY:
			while plan_i < plan.size() and dist >= float(plan[plan_i]["at"]):
				_spawn(plan[plan_i])
				plan_i += 1
			if plan_i >= plan.size() and dist >= plan_len and _pending.is_empty() and not _enemies_alive():
				_start_boss()
		elif state == State.BOSS and boss != null and is_instance_valid(boss):
			boss_fill.size.x = maxf(0.0, (boss_bar.size.x - 8.0) * boss.hp / boss.max_hp)
	_update_hud()


func _enemies_alive() -> bool:
	for th in things.get_children():
		if th is SquadEnemy and (th as SquadEnemy).alive and (th as SquadEnemy).anchored:
			return true
	return false


func _fire(delta: float) -> void:
	fire_t -= delta
	if fire_t > 0.0 or squad.count <= 0:
		return
	fire_t = ConfigBalance.FIRE_INTERVAL
	var vis := squad.visible_count()
	var n := mini(ConfigBalance.PIES_PER_VOLLEY, vis)
	var total := float(squad.count) * ConfigBalance.DPS_PER_PLANE * GameState.power_mult() * ConfigBalance.FIRE_INTERVAL
	var each := total / float(n)
	for i in n:
		var idx := randi() % vis
		var p := squad.position + (squad._slots[idx] as Vector2) + Vector2(0, -16)
		field.add_pie(p, each)
	if randf() < 0.35:
		Audio.play("pie", randf_range(0.9, 1.2), -18.0)


func _move_pies(delta: float) -> void:
	var targets: Array = []
	for th in things.get_children():
		var s := th as SquadThing
		if s != null and s.alive and s.shootable and s.position.y > -60.0 and s.position.y < squad_y:
			targets.append(s)
	if boss != null and is_instance_valid(boss) and boss.alive:
		targets.append(boss)
	var keep: Array = []
	for pie in field.pies:
		var p: Vector2 = (pie["p"] as Vector2) + Vector2(0, -ConfigBalance.PIE_SPEED * delta)
		pie["p"] = p
		var consumed := false
		for sh in field.shots:
			if str(sh["kind"]) == "water" and p.distance_to(sh["p"]) < float(sh["r"]) + 8.0:
				sh["dead"] = true
				consumed = true
				field.splat(p, Color(0.5, 0.8, 1.0))
				break
		if consumed:
			continue
		for s in targets:
			if is_instance_valid(s) and s.alive and s.hit_test(p):
				consumed = s.hit(float(pie["dmg"]))
				if consumed:
					field.splat(p)
					if randf() < 0.15:
						Audio.play("splat", randf_range(0.85, 1.25), -12.0)
				break
		if not consumed and p.y > -40.0:
			keep.append(pie)
	field.pies = keep


func _contacts(delta: float) -> void:
	var sp := squad.position
	var sr := squad.radius()
	# ongoing pigeon battle
	if _clash != null:
		if not is_instance_valid(_clash) or not _clash.alive or squad.count <= 0:
			_clash = null
		else:
			var rate := 40.0 + float(_clash.count) * 3.0
			var k := maxi(1, int(rate * delta))
			k = mini(k, mini(_clash.count, squad.count))
			_clash.remove(k)
			_lose_planes(k, "pigeon", false)
			Juice.shake(0.25)
			if randf() < 0.3:
				Audio.play("coo", randf_range(0.9, 1.3), -6.0)
			return
	for th in things.get_children():
		var s := th as SquadThing
		if s == null or not s.alive or s is SquadGate:
			continue
		if s is SquadEnemy:
			var en := s as SquadEnemy
			var c := en.contact(squad)
			if c > 0:
				_lose_planes(c, en.kind)
				field.pop(squad.position + Vector2(0, -90), "-" + Loc.num(c), UIKit.CORAL, 50)
				Audio.play("thwack" if en.kind == "crow" else "pop", 0.9, 0.0)
				Juice.shake(0.5)
				Juice.haptic(30)
				if squad.count <= 0:
					return
			continue
		var e := s.extent()
		if absf(s.position.y - sp.y) > e.y + sr * 0.6 or absf(s.position.x - sp.x) > e.x + sr * 0.6:
			continue
		if s is PigeonFlock:
			_clash = s as PigeonFlock
			_clash.clashing = true
			Audio.play("coo", 1.0, -2.0)
			squad.react("scared", 1.0)
			return
		var hz := s as SquadHazard
		if hz == null or hz.kind == "cow":
			continue
		match hz.kind:
			"wall":
				_lose_planes(hz.cost, "wall")
				Audio.play("pop", 0.8, 0.0)
				field.pop(hz.position, "-" + Loc.num(hz.cost), UIKit.CORAL, 50)
			"slipper":
				_lose_planes(hz.cost, "slipper")
				Audio.play("thwack", 1.0, 0.0)
				field.pop(hz.position, Loc.t("thwack"), UIKit.PINK, 46)
			"egg":
				_lose_planes(hz.cost, "boss")
				Audio.play("splat", 0.7, 0.0)
		hz.kill()
		Juice.shake(0.45)
		Juice.haptic(30)
		if squad.count <= 0:
			return


func _check_gate(g: SquadGate, prev_y: float) -> void:
	if g.used or _rows_used.has(g.row_id):
		g.used = g.used or _rows_used.has(g.row_id)
		return
	if not (prev_y < squad_y and g.position.y >= squad_y):
		return
	if absf(squad.position.x - g.position.x) > g.width * 0.5:
		return
	_rows_used[g.row_id] = true
	for other in things.get_children():
		if other is SquadGate and (other as SquadGate).row_id == g.row_id:
			(other as SquadGate).used = true
	if g.mystery():
		g.reveal()
		field.pop(Vector2(g.position.x, squad_y - 200), g.label(), Color(0.8, 0.6, 1.0), 72)
		Audio.play("boing", 1.0, 0.0)
	var before := squad.count
	var after := g.apply(before)
	var delta := after - before
	if after > before:
		squad.set_count(after, g.position)
		gates_good += 1
		Audio.play("gate_good", 1.0 + minf(0.4, float(delta) / 200.0), -2.0)
		field.pop(Vector2(squad.position.x, squad_y - 120), "+" + Loc.num(delta), UIKit.GREEN, 58)
		Juice.haptic(15)
	elif after < before:
		_lose_planes(before - after, "gate")
		Audio.play("gate_bad", 1.0, -2.0)
		field.pop(Vector2(squad.position.x, squad_y - 120), "-" + Loc.num(before - after), UIKit.CORAL, 58)
	peak_squad = maxi(peak_squad, squad.count)


func _lose_planes(n: int, cause: String, pop_text: bool = false) -> void:
	if n <= 0:
		return
	squad.set_count(squad.count - n)
	if pop_text:
		field.pop(squad.position + Vector2(0, -80), "-" + Loc.num(n), UIKit.CORAL, 44)
	if squad.count <= 0 and state != State.LOSE:
		lose_cause = cause
		_lose()


func _collect_coins(delta: float) -> void:
	var sp := squad.position
	var rr := squad.radius() + 40.0
	var keep: Array = []
	var got := 0
	for c in field.coins:
		var p: Vector2 = c["p"]
		var d := p.distance_to(sp)
		if d < rr + 70.0:
			p = p.move_toward(sp, 900.0 * delta)
			c["p"] = p
			d = p.distance_to(sp)
		if d < rr * 0.6:
			got += int(c["v"])
		elif p.y < view.y + 40.0:
			keep.append(c)
	field.coins = keep
	if got > 0:
		level_coins += got * ConfigBalance.COIN_VALUE
		Audio.play("coin", randf_range(1.0, 1.25), -10.0)


func _tick_pending(delta: float) -> void:
	for s in _pending:
		s["t"] = float(s["t"]) - delta
		if str(s["kind"]) == "slipper":
			if float(s["x"]) < 0.0 and float(s["t"]) < 0.75:
				# aim at where the squad is NOW, then warn
				s["x"] = clampf(squad.position.x + randf_range(-70.0, 70.0), 50.0, view.x - 50.0)
				_warns.append({"x": float(s["x"]), "life": 0.75})
			if float(s["t"]) <= 0.0:
				var sl := SquadHazard.new()
				sl.setup("slipper", float(s.get("hp", 4.0)))
				sl.cost = int(s.get("cost", 3))
				sl.position = Vector2(float(s["x"]), -60.0)
				sl.destroyed.connect(_on_hazard_destroyed)
				things.add_child(sl)
		elif float(s["t"]) <= 0.0:
			_add_enemy("crow", float(s["hp"]), int(s["cost"]))
	_pending = _pending.filter(func(s): return float(s["t"]) > 0.0)
	for w in _warns:
		w["life"] = float(w["life"]) - delta
	_warns = _warns.filter(func(w): return float(w["life"]) > 0.0)
	field.set_meta("warns", _warns)


func _tick_shots(delta: float) -> void:
	var sp := squad.position
	var hit_r := squad.radius() * 0.8
	var keep: Array = []
	for sh in field.shots:
		if sh.get("dead", false):
			continue
		var p: Vector2 = (sh["p"] as Vector2) + (sh["v"] as Vector2) * delta
		sh["p"] = p
		if p.distance_to(sp) < hit_r + float(sh["r"]):
			var k := str(sh["kind"])
			_lose_planes(int(sh["cost"]), {"seed": "seed", "water": "water", "hail": "bolt"}.get(k, "boss"))
			field.splat(p, Color(0.5, 0.8, 1.0) if k == "water" else Color(0.9, 0.9, 1.0))
			Audio.play("splat", 1.3 if k == "seed" else 0.8, -8.0)
			if squad.count <= 0:
				return
			continue
		if p.y < view.y + 40.0 and p.x > -40.0 and p.x < view.x + 40.0:
			keep.append(sh)
	field.shots = keep


func _tick_lanes() -> void:
	for l in field.lanes:
		if bool(l["struck"]) or float(l["t"]) < float(l["warn"]):
			continue
		l["struck"] = true
		Juice.shake(0.35)
		Audio.play("thwack" if str(l["kind"]) == "pin" else "zap", 1.0, -4.0)
		if absf(squad.position.x - float(l["x"])) < float(l["w"]) * 0.5 + squad.radius() * 0.35:
			_lose_planes(int(l["cost"]), "bolt" if str(l["kind"]) != "pin" else "boss")
			field.pop(squad.position + Vector2(0, -90), "ZAP! -" + Loc.num(int(l["cost"])), UIKit.GOLD, 48)
			Juice.haptic(40)
			if squad.count <= 0:
				return


# ================================================================ callbacks ==

func _on_shooed(n: int, at: Vector2) -> void:
	pigeons_shot += n
	_pigeon_coin_acc += float(n) * ConfigBalance.PIGEON_COINS
	if _pigeon_coin_acc >= 1.0:
		level_coins += int(_pigeon_coin_acc)
		_pigeon_coin_acc -= floorf(_pigeon_coin_acc)
	if randf() < 0.08:
		field.pop(at + Vector2(randf_range(-30, 30), -20), "+" + Loc.num(n), UIKit.GOLD, 30)
	if randf() < 0.15:
		Audio.play("coo", randf_range(1.2, 1.6), -14.0)


func _on_enemy_shoot(from: Vector2, vel: Vector2, kind: String, cost: int) -> void:
	field.add_shot(from, vel, kind, cost)


func _on_enemy_lane(x: float, w: float, warn: float, kind: String, cost: int) -> void:
	field.add_lane(x, w, warn, kind, cost)


func _on_steal(n: int) -> void:
	_lose_planes(mini(n, squad.count), "ufo")
	if randf() < 0.3:
		Audio.play("whistle", 2.0, -10.0)


func _on_returned(n: int, at: Vector2) -> void:
	squad.set_count(squad.count + n, at)
	field.pop(Vector2(squad.position.x, squad_y - 140), "+" + Loc.num(n), UIKit.GREEN, 60)
	Audio.play("gate_good", 1.2, 0.0)


func _on_enemy_destroyed(e: SquadEnemy) -> void:
	var coins := 0
	match e.kind:
		"crow": coins = 2
		"kite": coins = 3
		"bomber": coins = 8
		"ufo": coins = 12
		"storm": coins = 12
		"chest": coins = e.reward
	level_coins += coins
	if coins > 0:
		field.pop(e.position + Vector2(0, -40), "+" + Loc.num(coins), UIKit.GOLD, 40 if e.kind != "chest" else 58)
	if e.kind == "chest":
		Audio.play("win", 1.4, -2.0)
		Juice.flash(Color(1.0, 0.9, 0.5), 0.15, 0.4)
		for k in 12:
			field.add_coin(e.position + Vector2(randf_range(-70, 70), randf_range(-40, 40)), 2)
	else:
		Audio.play("pop", randf_range(0.7, 1.0), -2.0)
	Juice.burst(e.position, Color(1, 1, 1), 16, 280.0)


func _on_hazard_destroyed(h: SquadHazard) -> void:
	match h.kind:
		"wall":
			Audio.play("pop", randf_range(0.9, 1.2), -4.0)
			field.pop(h.position, "POP!", UIKit.GOLD, 40)
		"cow":
			cows_saved += 1
			level_coins += ConfigBalance.COW_COINS
			Audio.play("moo", 1.0, 0.0)
			field.pop(h.position + Vector2(0, -40), "+" + Loc.num(ConfigBalance.COW_COINS), UIKit.GOLD, 44)
			for k in 6:
				field.add_coin(h.position + Vector2(randf_range(-50, 50), randf_range(-30, 30)), 2)
		"slipper":
			Audio.play("thwack", 1.3, -6.0)
			field.pop(h.position, Loc.t("thwack"), UIKit.GOLD, 36)
		"egg":
			Audio.play("splat", 1.4, -8.0)
			field.pop(h.position, Loc.t("omelette"), Color(1.0, 0.9, 0.4), 32)


# ===================================================================== boss ==

var squad_at_boss := 0


func _start_boss() -> void:
	state = State.BOSS
	squad_at_boss = squad.count
	boss = SquadBoss.new()
	var bk := SquadBoss.kind_for_level(level)
	boss.setup(bk, boss_hp, level, view.x, squad, boss_lane_cost)
	boss.position = Vector2(view.x * 0.5, -200)
	boss.drop.connect(_on_boss_drop)
	boss.lane.connect(_on_enemy_lane)
	boss.shoot.connect(_on_enemy_shoot)
	boss.summon.connect(_on_boss_summon)
	boss.phase_changed.connect(_on_boss_phase)
	boss.defeated.connect(_on_boss_defeated)
	world.add_child(boss)
	boss_bar.visible = true
	boss_name_lbl.text = Loc.t("boss_" + bk) + ("  ·  MEGA" if boss.mega else "")
	_banner(Loc.t("boss_" + bk + "_intro"), UIKit.CORAL)
	Audio.play("boss", 1.0, 0.0)
	Juice.shake(0.5)


func _on_boss_drop(at: Vector2, kind: String, vx: float) -> void:
	var e := SquadHazard.new()
	var pw := _assumed_power(level) * ConfigBalance.DPS_PER_PLANE
	var hard := difficulty(level)
	e.setup(kind, maxf(3.0, e_end * pw * (0.08 if kind == "egg" else 0.12)))
	e.cost = maxi(1, int(round(e_end * (0.03 if kind == "egg" else 0.045) * hard)))
	e.vel_x = vx
	e.position = at
	e.destroyed.connect(_on_hazard_destroyed)
	things.add_child(e)


func _on_boss_summon(kind: String, at: Vector2) -> void:
	var pw := _assumed_power(level) * ConfigBalance.DPS_PER_PLANE
	match kind:
		"guards":
			var f := _add_flock(maxi(4, int(e_end * 0.25)), 2.4 * pw / 0.4, 60.0, 1.1, at)
			f.position = at
		"thief":
			var u := _add_enemy("ufo", maxf(15.0, e_end * pw * 1.2), 0)
			u.steal_rate = maxf(2.0, e_end * 0.10)
			u.life = 6.0
			u.position = at


func _on_boss_phase(_p: int) -> void:
	_banner(Loc.t("boss_angry"), UIKit.CORAL)
	Audio.play("boss", 0.8, 2.0)
	Juice.shake(0.8)
	Juice.flash(Color(1.0, 0.3, 0.3), 0.15, 0.4)


func _on_boss_defeated() -> void:
	level_coins += ConfigBalance.BOSS_COINS + ConfigBalance.BOSS_COINS_GROWTH * level
	boss_bar.visible = false
	_banner(Loc.t("boss_down"), UIKit.GOLD)
	Audio.play("boss", 1.5, 0.0)
	Juice.shake(0.9)
	Juice.flash(Color(1, 1, 1), 0.2, 0.5)
	Juice.burst(boss.position, Color(0.85, 0.88, 0.95), 50, 500.0)
	Juice.burst(boss.position, UIKit.GOLD, 30, 400.0)
	for k in 14:
		field.add_coin(boss.position + Vector2(randf_range(-140, 140), randf_range(-60, 60)), 3)
	for th in things.get_children():
		if th is SquadHazard and ((th as SquadHazard).kind == "egg" or (th as SquadHazard).kind == "slipper"):
			(th as SquadHazard).kill()
		elif th is SquadEnemy or th is PigeonFlock:
			(th as SquadThing).kill()
	field.shots.clear()
	field.lanes.clear()
	await get_tree().create_timer(1.6).timeout
	if not is_inside_tree() or state != State.BOSS:
		return
	_start_runway()


# =================================================================== runway ==

func _start_runway() -> void:
	state = State.RUNWAY
	field.pies.clear()
	runway = SquadRunway.new()
	runway.setup(view.x, GameState.tier, runway_costs)
	runway.position = Vector2(view.x * 0.5, -40.0)
	world.add_child(runway)
	world.move_child(runway, 0)
	_runway_i = 0
	mult = 1
	_banner(Loc.t("runway"), UIKit.GREEN)
	Audio.play("whistle", 0.8, -4.0)


func _tick_runway(delta: float, dy: float) -> void:
	runway.position.y += dy
	squad.position.x = lerpf(squad.position.x, view.x * 0.5, clampf(delta * 3.0, 0.0, 1.0))
	_collect_coins(delta)
	if _runway_i >= runway.strip_count():
		_finish_runway()
		return
	var strip_y := runway.position.y + runway.strip_local_y(_runway_i)
	if strip_y < squad_y:
		return
	var cost: int = runway_costs[_runway_i]
	if squad.count >= cost:
		squad.set_count(squad.count - cost)
		runway.parked[_runway_i] = cost
		runway.reached = _runway_i
		mult = int(ConfigBalance.RUNWAY_MULTS[_runway_i])
		Audio.play("land", 1.0 + 0.08 * float(_runway_i), -3.0)
		field.pop(Vector2(view.x * 0.5, squad_y - 140), "x" + Loc.num(mult), Color.from_hsv(0.33 - 0.033 * _runway_i, 0.6, 1.0), 64 + _runway_i * 3)
		Juice.haptic(12)
		_runway_i += 1
		if squad.count <= 0:
			_finish_runway()
	else:
		_finish_runway()


func _finish_runway() -> void:
	if state != State.RUNWAY:
		return
	if squad.count > 0 and runway.reached >= 0:
		runway.parked[runway.reached] = int(runway.parked.get(runway.reached, 0)) + squad.count
	squad.landing = true
	squad.visible = false
	scroll_speed = 0.0
	state = State.WIN
	await get_tree().create_timer(0.6).timeout
	if is_inside_tree():
		_win()


# ================================================================== results ==

func _win() -> void:
	state = State.WIN
	var base := level_coins + ConfigBalance.LEVEL_BONUS + ConfigBalance.LEVEL_BONUS_GROWTH * level
	var streak := GameState.streak_mult(GameState.win_streak + 1)
	var total := int(round(float(base) * float(mult) * GameState.income_mult() * streak))
	var stars := 1 + (1 if mult >= 4 else 0) + (1 if mult >= 7 else 0)
	_res = {"win": true, "total": total, "mult": mult, "stars": stars, "streak": GameState.win_streak + 1,
		"streak_mult": streak}
	Audio.play("win", 1.0, 0.0)
	_show_results()


func _lose() -> void:
	state = State.LOSE
	field.pies.clear()
	_clash = null
	squad.react("dizzy", 99.0)
	# losing hurts: you keep only a slice of what you picked up, and the streak breaks
	var total := int(round(float(level_coins) * GameState.income_mult() * ConfigBalance.LOSE_KEEP))
	_res = {"win": false, "total": total, "mult": 1, "stars": 0, "streak": 0, "lost_streak": GameState.win_streak}
	Audio.play("lose", 1.0, 0.0)
	Juice.shake(0.8)
	await get_tree().create_timer(0.7).timeout
	if is_inside_tree() and state == State.LOSE:
		_show_results()


func _quip() -> String:
	if bool(_res.get("win", false)):
		return Loc.pick("quip_win")
	return Loc.pick("quip_lose_" + lose_cause)


func _show_results() -> void:
	if results != null:
		results.queue_free()
	results = ResultsPanel.new()
	hud.add_child(results)
	results.build(self, _res, _quip(), not revived and not bool(_res["win"]))


## Called by ResultsPanel. Pays out exactly once.
func bank(m: int) -> void:
	if bool(_res.get("banked", false)):
		return
	_res["banked"] = true
	var total := int(_res["total"]) * maxi(m, 1)
	GameState.total_runs += 1
	GameState.add_coins(total)
	GameState.report_stat("pigeons", pigeons_shot)
	GameState.report_stat("gates", gates_good)
	GameState.report_stat("cows", cows_saved)
	GameState.report_stat("coins", total)
	GameState.report_stat("squad", peak_squad)
	if bool(_res["win"]):
		GameState.report_stat("bosses", 1)
		GameState.report_stat("levels", 1)
		GameState.report_stat("mult", mult)
		GameState.level = level + 1
		GameState.best_level = maxi(GameState.best_level, GameState.level)
		GameState.win_streak += 1
		GameState.add_stars(int(_res["stars"]))
	else:
		GameState.win_streak = 0
	GameState.save_game()
	_res["paid"] = total


func revive() -> void:
	if revived or state != State.LOSE:
		return
	revived = true
	if results != null:
		results.queue_free()
		results = null
	var n := maxi(ConfigBalance.REVIVE_MIN_PLANES, peak_squad / 2)
	squad.set_count(n)
	squad.react("happy", 1.5)
	# clear the danger near the squad
	for th in things.get_children():
		if th is SquadThing and (th as SquadThing).position.y > squad_y - 500.0:
			(th as SquadThing).kill()
	_clash = null
	_pending.clear()
	state = State.BOSS if (boss != null and is_instance_valid(boss) and boss.alive) else State.PLAY
	Audio.play("gate_good", 1.2, 0.0)
	_banner("+" + Loc.num(n), UIKit.GREEN)


func leave(scene: String) -> void:
	if _leaving:
		return
	_leaving = true
	get_tree().paused = false
	if state == State.WIN or state == State.LOSE:
		bank(1)
	if scene == "":
		get_tree().reload_current_scene()
	else:
		get_tree().change_scene_to_file(scene)


# ====================================================================== HUD ==

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	hud = Control.new()
	hud.theme = UIKit.theme()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)
	UIKit.fill_parent(hud)

	var pause := UIKit.icon_button("", "pause", UIKit.PANEL_HI, 84, 30)
	UIKit.corner(pause, "tl", 84, 84, 18, 18)
	pause.pressed.connect(_toggle_pause)
	hud.add_child(pause)

	var cp: Array = UIKit.coin_pill(30)
	UIKit.corner(cp[0], "tr", 180, 60, 18, 22)
	coins_lbl = cp[1]
	hud.add_child(cp[0])

	level_lbl = UIKit.label(Loc.f("level_n", [level]) + "  ·  " + Loc.theme_name(level - 1), 26)
	level_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIKit.span_top(level_lbl, 16, 36, 200)
	hud.add_child(level_lbl)

	var bars: Array = UIKit.bar(270, 26, UIKit.GOLD)
	progress_bg = bars[0]
	progress_fill = bars[1]
	UIKit.span_center(progress_bg, 60, 26, 270)
	hud.add_child(progress_bg)
	var boss_ic := UIIcon.make("pigeon", 46)
	boss_ic.position = Vector2(248, -10)
	progress_bg.add_child(boss_ic)

	boss_bar = Control.new()
	UIKit.span_center(boss_bar, 120, 34, 520)
	boss_bar.visible = false
	hud.add_child(boss_bar)
	var bb: Array = UIKit.bar(520, 34, UIKit.CORAL)
	boss_bar.add_child(bb[0])
	UIKit.fill_parent(bb[0])
	boss_fill = bb[1]
	boss_fill.size.x = 512
	boss_name_lbl = UIKit.label("", 22)
	boss_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_bar.add_child(boss_name_lbl)
	UIKit.fill_parent(boss_name_lbl)

	banner_lbl = UIKit.title("", 50)
	banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UIKit.span_top(banner_lbl, 300, 150, 30)
	banner_lbl.modulate.a = 0.0
	hud.add_child(banner_lbl)

	# drag hint
	hint = VBoxContainer.new()
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.alignment = BoxContainer.ALIGNMENT_CENTER
	UIKit.span_bottom(hint, 90, 150)
	hud.add_child(hint)
	var hand_row := HBoxContainer.new()
	hand_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hand_row.add_theme_constant_override("separation", 160)
	hand_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.add_child(hand_row)
	var la := UIIcon.make("back", 56)
	hand_row.add_child(la)
	hand_row.add_child(UIIcon.make("fwd", 56))
	var hl := UIKit.label(Loc.t("drag_hint"), 30)
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_child(hl)
	var tw := create_tween().set_loops()
	tw.tween_property(hand_row, "position:x", 30.0, 0.5).set_trans(Tween.TRANS_SINE)
	tw.tween_property(hand_row, "position:x", -30.0, 0.5).set_trans(Tween.TRANS_SINE)

	_build_pause()


func _update_hud() -> void:
	coins_lbl.text = Loc.num(level_coins)
	var p := clampf(dist / plan_len, 0.0, 1.0)
	if state == State.BOSS or state == State.RUNWAY:
		p = 1.0
	progress_fill.size.x = maxf(16.0, (progress_bg.size.x - 8.0) * p)


func _banner(text: String, color: Color) -> void:
	banner_lbl.text = text
	banner_lbl.add_theme_color_override("font_color", color)
	banner_lbl.pivot_offset = Vector2(view.x * 0.5 - 30.0, 75)
	banner_lbl.modulate.a = 0.0
	banner_lbl.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(banner_lbl, "modulate:a", 1.0, 0.15)
	tw.tween_property(banner_lbl, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(0.9 + 0.02 * float(text.length()))
	tw.chain().tween_property(banner_lbl, "modulate:a", 0.0, 0.3)


func _build_pause() -> void:
	pause_menu = Control.new()
	pause_menu.visible = false
	pause_menu.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.add_child(pause_menu)
	UIKit.fill_parent(pause_menu)
	pause_menu.add_child(UIKit.dim(0.6))
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_menu.add_child(cc)
	UIKit.fill_parent(cc)
	var card := UIKit.card()
	card.custom_minimum_size = Vector2(500, 0)
	cc.add_child(card)
	var vb := UIKit.vbox(18)
	card.add_child(vb)
	vb.add_child(UIKit.title(Loc.t("paused"), 56))
	var r := UIKit.primary_button(Loc.t("resume"), 100, 38)
	r.pressed.connect(_toggle_pause)
	vb.add_child(r)
	var rs := UIKit.button(Loc.t("restart"), 88, 30)
	rs.pressed.connect(func() -> void: leave(""))
	vb.add_child(rs)
	var q := UIKit.button(Loc.t("quit"), 88, 30)
	q.pressed.connect(func() -> void: leave("res://scenes/menu.tscn"))
	vb.add_child(q)


func _toggle_pause() -> void:
	if state == State.WIN or state == State.LOSE:
		return
	var p := not get_tree().paused
	get_tree().paused = p
	pause_menu.visible = p
	if p:
		UIKit.pop_in(pause_menu.get_child(1).get_child(0))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if state == State.WIN or state == State.LOSE:
			leave("res://scenes/menu.tscn")
		else:
			_toggle_pause()
	elif what == NOTIFICATION_APPLICATION_PAUSED and (state == State.PLAY or state == State.BOSS):
		if not get_tree().paused:
			_toggle_pause()
