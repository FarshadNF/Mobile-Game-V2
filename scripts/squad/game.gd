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
var _pending_slippers: Array = []   # {t, x}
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
var e_end := 10.0
var runway_costs: Array = []
var boss_hp := 300.0


func _assumed_power(lv: int) -> float:
	return 1.0 + 0.16 * float(lv - 1)


func _make_plan(lv: int) -> Array:
	var out: Array = []
	var d := 700.0
	var n := 9 + mini(lv, 9)
	var row := 0
	var hard := 1.0 + 0.05 * float(lv - 1)
	var pw := _assumed_power(lv) * ConfigBalance.DPS_PER_PLANE
	var e := float(ConfigBalance.BASE_START + lv)          # assumed start (some upgrades)
	var challenges := ["flock", "coins", "flock"]
	if lv >= 2: challenges.append("wall")
	if lv >= 2: challenges.append("cow")
	if lv >= 3: challenges.append("slippers")
	if lv >= 4: challenges.append("flock_sway")
	if lv >= 6: challenges.append("wall")
	for i in n:
		var progress := float(i) / float(maxi(n - 1, 1))
		if i % 2 == 0:
			var ops := _gate_row(lv, i, e)
			var best := 0.0
			for o in ops:
				best = maxf(best, float(_apply(str(o[0]), int(o[1]), int(e))))
			e = maxf(4.0, best)
			out.append({"at": d, "type": "gates", "row": row, "ops": ops, "step": e * pw * 0.22})
			row += 1
			d += 560.0
		else:
			var c: String = "flock" if i == 1 else str(challenges[rng.randi() % challenges.size()])
			if lv == 1 and i == 5:
				c = "cow"           # a cow on the very first level: the joke lands early
			var ev := {"at": d, "type": c, "e": e}
			match c:
				"flock", "flock_sway":
					var frac := (0.45 + 0.45 * progress) * hard
					ev["count"] = maxi(4, int(round(e * frac)))
					ev["hp"] = 2.6 * pw / maxf(frac, 0.3)          # ~2.6 s of focused fire clears it
					e -= float(ev["count"]) * 0.15
				"wall":
					ev["hp"] = maxf(8.0, e * pw * 1.1 * hard)       # ~1.1 s to shoot one block down
					ev["cost"] = maxi(2, int(round(e * 0.35)))
				"slippers":
					ev["n"] = 3 + lv / 3
					ev["hp"] = maxf(3.0, e * pw * 0.18)
					ev["cost"] = maxi(2, int(round(e * 0.08 * hard)))
					e -= float(ev["cost"])
				"cow":
					ev["hp"] = maxf(6.0, e * pw * 0.9)
			out.append(ev)
			d += 640.0 if c != "slippers" else 820.0
	e_end = maxf(6.0, e)
	boss_hp = e_end * pw * (3.5 + 0.2 * float(mini(lv, 20)))
	# runway: landing with E planes reaches ~x6; x10 needs ~1.5 E (great play)
	var w := [0.05, 0.07, 0.09, 0.11, 0.14, 0.16, 0.19, 0.22, 0.26, 0.34]
	runway_costs.clear()
	for k in w.size():
		# x1.25: attentive players also shoot "+" gates up, so they land with more than E
		runway_costs.append(maxi(k + 1, int(ceil(e_end * 1.25 * float(w[k]) * hard))))
	return out


func _apply(op: String, v: int, n: int) -> int:
	match op:
		"+": return n + v
		"-": return maxi(0, n - v)
		"x": return n * v
		"/": return n / maxi(v, 1)
	return n


func _gate_row(lv: int, i: int, e: float) -> Array:
	var add := maxi(3 + lv, int(round(e * rng.randf_range(0.30, 0.55))))
	var sub := maxi(2 + lv / 2, int(round(e * rng.randf_range(0.25, 0.45))))
	var roll := rng.randf()
	if i == 0:
		return _shuffle([["+", add + 3], ["+", maxi(2, add / 2)]])  # friendly opener
	if lv >= 5 and roll < 0.18:
		return _shuffle([["+", add], ["x", 2], ["-", sub]])
	if lv >= 3 and roll < 0.30:
		return _shuffle([["-", sub], ["/", 2]])                     # lesser evil
	if roll < 0.62:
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
	match str(ev["type"]):
		"gates":
			var ops: Array = ev["ops"]
			var w := view.x / float(ops.size())
			for k in ops.size():
				var g := SquadGate.new()
				g.setup(str(ops[k][0]), int(ops[k][1]), w, int(ev["row"]), float(ev["step"]))
				g.position = Vector2(w * (float(k) + 0.5), -90.0)
				things.add_child(g)
		"flock", "flock_sway":
			var f := PigeonFlock.new()
			f.setup(int(ev["count"]), float(ev["hp"]), 120.0 if ev["type"] == "flock_sway" else 0.0)
			f.position = Vector2(rng.randf_range(160.0, view.x - 160.0), -120.0)
			f.shooed.connect(_on_shooed)
			things.add_child(f)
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
				_pending_slippers.append({"t": 0.9 + float(k) * 0.55, "x": -1.0,
					"hp": float(ev["hp"]), "cost": int(ev["cost"])})
			_banner(Loc.t("slipper_warn"), UIKit.PINK)
			Audio.play("whistle", 1.0, -4.0)
		"coins":
			var x0 := rng.randf_range(120.0, view.x - 120.0)
			var zig := rng.randf() < 0.5
			for k in 10:
				var x := x0 + (sin(float(k) * 0.6) * 110.0 if zig else 0.0)
				field.add_coin(Vector2(clampf(x, 60.0, view.x - 60.0), -60.0 - float(k) * 48.0))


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
		if not (s == _clash):
			s.position.y += dy + s.extra_fall * delta
		if s is SquadGate:
			_check_gate(s as SquadGate, prev_y)
		if s.position.y > view.y + 200.0:
			s.queue_free()

	if state == State.RUNWAY:
		_tick_runway(delta, dy)
	else:
		squad.position.x = lerpf(squad.position.x, target_x, clampf(delta * ConfigBalance.STEER_LERP, 0.0, 1.0))
		_fire(delta)
		_move_pies(delta)
		_contacts(delta)
		_collect_coins(delta)
		_tick_slippers(delta)
		if state == State.PLAY:
			while plan_i < plan.size() and dist >= float(plan[plan_i]["at"]):
				_spawn(plan[plan_i])
				plan_i += 1
			if plan_i >= plan.size() and dist >= plan_len and _pending_slippers.is_empty():
				_start_boss()
		elif state == State.BOSS and boss != null and is_instance_valid(boss):
			boss_fill.size.x = maxf(0.0, (boss_bar.size.x - 8.0) * boss.hp / boss.max_hp)
	_update_hud()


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
		Audio.play("pie", randf_range(0.9, 1.2), -16.0)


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


func _tick_slippers(delta: float) -> void:
	for s in _pending_slippers:
		s["t"] = float(s["t"]) - delta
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
	_pending_slippers = _pending_slippers.filter(func(s): return float(s["t"]) > 0.0)
	for w in _warns:
		w["life"] = float(w["life"]) - delta
	_warns = _warns.filter(func(w): return float(w["life"]) > 0.0)
	field.set_meta("warns", _warns)


# ================================================================ callbacks ==

func _on_shooed(n: int, at: Vector2) -> void:
	pigeons_shot += n
	_pigeon_coin_acc += float(n) * ConfigBalance.PIGEON_COINS
	if _pigeon_coin_acc >= 1.0:
		level_coins += int(_pigeon_coin_acc)
		_pigeon_coin_acc -= floorf(_pigeon_coin_acc)
	if randf() < 0.25:
		field.pop(at + Vector2(randf_range(-30, 30), -20), "+" + Loc.num(n), UIKit.GOLD, 30)
	if randf() < 0.3:
		Audio.play("coo", randf_range(1.2, 1.6), -12.0)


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

func _start_boss() -> void:
	state = State.BOSS
	boss = SquadBoss.new()
	boss.setup(boss_hp, level, view.x)
	boss.position = Vector2(view.x * 0.5, -200)
	boss.drop_egg.connect(_on_drop_egg)
	boss.defeated.connect(_on_boss_defeated)
	world.add_child(boss)
	boss_bar.visible = true
	_banner(Loc.t("boss_incoming"), UIKit.CORAL)
	Audio.play("boss", 1.0, 0.0)
	Juice.shake(0.5)


func _on_drop_egg(at: Vector2) -> void:
	var e := SquadHazard.new()
	e.setup("egg", maxf(3.0, e_end * _assumed_power(level) * ConfigBalance.DPS_PER_PLANE * 0.08))
	e.cost = maxi(2, int(round(e_end * 0.05)))
	e.position = at
	e.destroyed.connect(_on_hazard_destroyed)
	things.add_child(e)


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
		if th is SquadHazard and (th as SquadHazard).kind == "egg":
			(th as SquadHazard).kill()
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
	var total := int(round(float(base) * float(mult) * GameState.income_mult()))
	_res = {"win": true, "total": total, "mult": mult}
	Audio.play("win", 1.0, 0.0)
	_show_results()


func _lose() -> void:
	state = State.LOSE
	field.pies.clear()
	_clash = null
	squad.react("dizzy", 99.0)
	var total := int(round(float(level_coins) * GameState.income_mult()))
	_res = {"win": false, "total": total, "mult": 1}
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
	_pending_slippers.clear()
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
	var bl := UIKit.label("KING OF PIGEONS" if not Loc.is_rtl() else "سلطان کفترها", 22)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_bar.add_child(bl)
	UIKit.fill_parent(bl)

	banner_lbl = UIKit.title("", 64)
	UIKit.span_top(banner_lbl, 330, 90)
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
	banner_lbl.pivot_offset = Vector2(view.x * 0.5, 45)
	banner_lbl.modulate.a = 0.0
	banner_lbl.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(banner_lbl, "modulate:a", 1.0, 0.15)
	tw.tween_property(banner_lbl, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(0.9)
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
