extends Node2D
## v4 level controller: ONE junk-built hero plane, wave modules, parts that fall
## off and can be caught back, bosses, 3 medals, fair rewarded-only ads.
##
## Reuses the v3 world: SquadSky, SquadField (bullets/shots/lanes/coins),
## SquadEnemy, PigeonFlock, SquadHazard and SquadBoss.

enum State { READY, PLAY, BOSS, WIN, LOSE }

var state := State.READY
var view := Vector2(720, 1280)
var level := 1
var world_i := 1
var idx := 1
var meta: Dictionary = {}
var u := 1.0

var cam: Camera2D
var sky: SquadSky
var world: Node2D
var things: Node2D
var field: SquadField
var plane: HeroPlane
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
var parts_ui: Control
var results: Control
var pause_menu: Control

# run state
var plan: Array = []
var plan_i := 0
var plan_len := 1.0
var dist := 0.0
var scroll_speed := 190.0
var target := Vector2.ZERO
var fire_t := 0.0
var _volley := 0
var bolts := 0
var bolts_spawned := 0
var pigeons_shot := 0
var parts_lost := 0
var parts_caught := 0
var _pigeon_acc := 0.0
var _pending: Array = []
var _warns: Array = []
var _loose: Array = []
var _drag := false
var _drag0 := Vector2.ZERO
var _target0 := Vector2.ZERO
var _slowmo := 1.0
var lose_cause := "pigeon"
var revived := false
var _leaving := false
var _res: Dictionary = {}
var rng := RandomNumberGenerator.new()
## the sim bot sets this: no slow motion, no input needed
var bot := false
## the sim speeds the game up (1 = real time)
var time_mult := 1.0


func _ready() -> void:
	SquadThing.hero_mode = true
	view = get_viewport_rect().size
	level = GameState.level
	world_i = FlightCfg.world_of(level)
	idx = FlightCfg.index_in_world(level)
	meta = FlightLevels.make(level)
	u = float(meta["u"])
	plan = meta["events"]
	plan_len = float(meta["len"])
	scroll_speed = float(meta["scroll"])
	rng.seed = level * 104729 + 7

	cam = Camera2D.new()
	cam.position = view * 0.5
	add_child(cam)
	cam.make_current()

	sky = SquadSky.new()
	add_child(sky)
	sky.setup(ConfigBalance.THEMES[(world_i - 1) % ConfigBalance.THEMES.size()], view)

	world = Node2D.new()
	add_child(world)
	things = Node2D.new()
	world.add_child(things)
	field = SquadField.new()
	world.add_child(field)

	plane = HeroPlane.new()
	plane.setup(GameState.parts)
	plane.position = Vector2(view.x * 0.5, view.y - 260.0)
	target = plane.position
	world.add_child(plane)

	_build_hud()
	Juice.bind(world, cam)
	Audio.play_music("game")


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	SquadThing.hero_mode = false
	Juice.unbind()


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
			set_target(_target0 + (event.position - _drag0) * FlightCfg.DRAG_GAIN)
		return
	else:
		return
	if pressed:
		_drag = true
		_drag0 = pos
		_target0 = target
		if state == State.READY:
			start()
	elif released:
		_drag = false


func set_target(p: Vector2) -> void:
	target = Vector2(clampf(p.x, 50.0, view.x - 50.0),
		clampf(p.y, view.y * FlightCfg.PLANE_MIN_Y, view.y - FlightCfg.PLANE_BOTTOM_GAP))


func start() -> void:
	if state != State.READY:
		return
	state = State.PLAY
	var tw := create_tween()
	tw.tween_property(hint, "modulate:a", 0.0, 0.4)
	Audio.play("whistle", 1.6, -6.0)


# =================================================================== update ==

func _process(delta: float) -> void:
	_tick_slowmo(delta)
	field.tick(delta)
	if state == State.READY or state == State.WIN or state == State.LOSE:
		sky.scroll(scroll_speed * 0.25 * delta)
		_update_hud()
		return
	var kv := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if kv != Vector2.ZERO:
		set_target(target + kv * 700.0 * delta)

	var dy := scroll_speed * delta
	dist += dy
	sky.scroll(dy)
	field.scroll(dy)
	for th in things.get_children():
		var s := th as SquadThing
		if s == null:
			continue
		var anchored := s is SquadEnemy and (s as SquadEnemy).anchored
		if not anchored:
			s.position.y += dy + s.extra_fall * delta
		if s.position.y > view.y + 200.0 and not anchored:
			s.queue_free()

	# fly: follow the finger, fight the drift of missing parts / boss wind
	var drift := plane.drift()
	if boss != null and is_instance_valid(boss):
		drift.x += boss.wind()
	set_target(target + drift * delta)
	var prev := plane.position
	plane.position = plane.position.lerp(target, clampf(delta * plane.steer_rate(), 0.0, 1.0))
	plane.vel = (plane.position - prev) / maxf(delta, 0.0001)

	_fire(delta)
	_move_bullets(delta)
	_contacts()
	if state == State.LOSE:
		return
	_tick_shots(delta)
	_tick_lanes()
	_collect(delta)
	_tick_loose()
	_tick_pending(delta)
	if state == State.PLAY:
		while plan_i < plan.size() and dist >= float(plan[plan_i]["at"]):
			_spawn(plan[plan_i])
			plan_i += 1
		if plan_i >= plan.size() and dist >= plan_len and _pending.is_empty() and not _enemies_alive():
			if str(meta["boss"]) != "":
				_start_boss()
			else:
				_checkpoint()
	elif state == State.BOSS and boss != null and is_instance_valid(boss):
		boss_fill.size.x = maxf(0.0, (boss_bar.size.x - 8.0) * boss.hp / boss.max_hp)
	_update_hud()


func _tick_slowmo(delta: float) -> void:
	var real := delta / maxf(Engine.time_scale, 0.01) * time_mult
	var active := _drag or bot or Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") != Vector2.ZERO
	var want := 1.0
	if (state == State.PLAY or state == State.BOSS) and not active:
		want = FlightCfg.SLOWMO_SCALE
	_slowmo = move_toward(_slowmo, want, real * 3.5)
	Engine.time_scale = _slowmo * time_mult


func _enemies_alive() -> bool:
	for th in things.get_children():
		if th is SquadEnemy and (th as SquadEnemy).alive and (th as SquadEnemy).anchored:
			return true
	return false


# ================================================================== weapons ==

func _fire(delta: float) -> void:
	fire_t -= delta
	if fire_t > 0.0:
		return
	fire_t = FlightCfg.FIRE_INTERVAL
	_volley += 1
	for s in plane.streams(_volley):
		var ang := float(s["ang"])
		field.pies.append({"p": plane.position + (s["off"] as Vector2), "dmg": float(s["dmg"]),
			"v": Vector2(sin(ang), -cos(ang)) * FlightCfg.BULLET_SPEED, "k": "spare" if s.has("spare") else "nail"})
	if _volley % 3 == 0:
		Audio.play("pie", randf_range(1.3, 1.6), -22.0)


func _move_bullets(delta: float) -> void:
	var targets: Array = []
	for th in things.get_children():
		var s := th as SquadThing
		if s != null and s.alive and s.shootable and s.position.y > -60.0 and s.position.y < view.y:
			targets.append(s)
	if boss != null and is_instance_valid(boss) and boss.alive:
		targets.append(boss)
	var keep: Array = []
	for b in field.pies:
		var p: Vector2 = (b["p"] as Vector2) + (b.get("v", Vector2(0, -FlightCfg.BULLET_SPEED)) as Vector2) * delta
		b["p"] = p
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
				consumed = s.hit(float(b["dmg"]))
				if consumed:
					field.splat(p, Color(1.0, 0.85, 0.5))
				break
		if not consumed and p.y > -40.0 and p.x > -40.0 and p.x < view.x + 40.0:
			keep.append(b)
	field.pies = keep


# ================================================================== contact ==

func _contacts() -> void:
	var pp := plane.position
	var pr := plane.radius()
	for th in things.get_children():
		var s := th as SquadThing
		if s == null or not s.alive:
			continue
		if s is SquadEnemy:
			var en := s as SquadEnemy
			if en.contact(plane) > 0:
				_hit(en.kind)
			if state == State.LOSE:
				return
			continue
		var e := s.extent()
		if absf(s.position.y - pp.y) > e.y + pr or absf(s.position.x - pp.x) > e.x + pr:
			continue
		if s is PigeonFlock:
			var f := s as PigeonFlock
			if _hit("pigeon"):
				f.remove(mini(3, f.count))
				Audio.play("coo", 1.0, -2.0)
		else:
			var hz := s as SquadHazard
			if hz == null or hz.kind == "cow":
				continue
			if _hit(hz.kind if hz.kind != "egg" else "boss"):
				hz.kill()
		if state == State.LOSE:
			return


## Returns true if the hit landed (not blinking).
func _hit(cause: String) -> bool:
	var r := plane.take_hit()
	if r == "":
		return false
	lose_cause = cause
	Juice.shake(0.5)
	Juice.haptic(35)
	Audio.play("thwack", randf_range(0.9, 1.1), -2.0)
	if r == "crash":
		_lose()
		return true
	parts_lost += 1
	field.pop(plane.position + Vector2(0, -90), Loc.t("part_lost"), UIKit.CORAL, 48)
	var lp := LoosePart.new()
	var mount: Vector2 = HeroPlane.mount_for(r, plane.tier(HeroPlane.socket_of(r))) if r != "plate" else Vector2(randf_range(-22, 22), 0)
	lp.launch(r, plane.tier(HeroPlane.socket_of(r)) if r != "plate" else 1, plane.position + mount * plane.plane_scale, view.y)
	world.add_child(lp)
	_loose.append(lp)
	return true


func _tick_loose() -> void:
	var keep: Array = []
	for lp: LoosePart in _loose.filter(func(x): return is_instance_valid(x)):
		if lp.part == "wrench":
			lp.scroll = scroll_speed
		if lp.catchable() and lp.position.distance_to(plane.position) < FlightCfg.CATCH_RADIUS:
			_catch(lp)
			lp.queue_free()
		else:
			keep.append(lp)
	_loose = keep


func _catch(lp: LoosePart) -> void:
	if lp.part == "wrench":
		var miss := plane.missing()
		if not miss.is_empty():
			plane.attach(str(miss[0]))
		else:
			plane.attach("plate")
		field.pop(plane.position + Vector2(0, -90), Loc.t("wrench_fixed"), UIKit.GREEN, 46)
		Audio.play("gate_good", 1.3, -2.0)
	else:
		plane.attach(lp.part)
		parts_caught += 1
		field.pop(plane.position + Vector2(0, -90), Loc.t("part_caught"), UIKit.GOLD, 52)
		Audio.play("land", 1.4, 0.0)
	Juice.haptic(20)


func _tick_shots(delta: float) -> void:
	var pp := plane.position
	var keep: Array = []
	for sh in field.shots:
		if sh.get("dead", false):
			continue
		var p: Vector2 = (sh["p"] as Vector2) + (sh["v"] as Vector2) * delta
		sh["p"] = p
		if p.distance_to(pp) < plane.radius() + float(sh["r"]) * 0.7:
			var k := str(sh["kind"])
			field.splat(p, Color(0.5, 0.8, 1.0) if k == "water" else Color(0.9, 0.9, 1.0))
			if _hit({"seed": "seed", "water": "water", "hail": "bolt"}.get(k, "boss")):
				if state == State.LOSE:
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
		if absf(plane.position.x - float(l["x"])) < float(l["w"]) * 0.5 + plane.radius():
			_hit("bolt" if str(l["kind"]) != "pin" else "boss")
			if state == State.LOSE:
				return


func _collect(delta: float) -> void:
	var pp := plane.position
	var mag := plane.magnet()
	var keep: Array = []
	var got := 0
	for c in field.coins:
		var p: Vector2 = c["p"]
		var d := p.distance_to(pp)
		if d < mag:
			p = p.move_toward(pp, 1000.0 * delta)
			c["p"] = p
			d = p.distance_to(pp)
		if d < 34.0:
			got += int(c["v"])
		elif p.y < view.y + 40.0:
			keep.append(c)
	field.coins = keep
	if got > 0:
		bolts += got * FlightCfg.BOLT_VALUE
		Audio.play("coin", randf_range(1.0, 1.25), -10.0)


func _coin(p: Vector2, v: int = 1) -> void:
	bolts_spawned += v
	field.add_coin(p, v)


# ================================================================== spawning ==

func _spawn(ev: Dictionary) -> void:
	var c := str(ev["type"])
	if bool(ev.get("teach", false)) or c == meta.get("new", ""):
		_announce(c)
	match c:
		"flock":
			_add_flock(int(ev["count"]), float(ev["hp"]) , 120.0 if bool(ev.get("sway", false)) else 0.0, 0.0,
				Vector2(rng.randf_range(150.0, view.x - 150.0), -120.0))
		"flock_pair":
			for sx: float in [0.27, 0.73]:
				_add_flock(int(ev["count"]), float(ev["hp"]), 0.0, 0.0, Vector2(view.x * sx, -120.0))
		"gunner":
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
				_pending.append({"t": 0.9 + float(k) * 0.6, "x": -1.0, "kind": "slipper", "hp": float(ev["hp"])})
			Audio.play("whistle", 1.0, -4.0)
		"crow":
			for k in int(ev["n"]):
				_pending.append({"t": float(k) * 0.7, "kind": "crow", "hp": float(ev["hp"])})
		"kite":
			var kt := _add_enemy("kite", float(ev["hp"]))
			kt.span = view.x * rng.randf_range(0.5, 0.62)
			kt.position = Vector2(view.x * 0.5, -60.0)
		"bomber":
			_add_enemy("bomber", float(ev["hp"]))
		"ufo":
			var uf := _add_enemy("ufo", float(ev["hp"]))
			uf.steal_rate = 1.0
			uf.position = Vector2(view.x * 0.5, -80.0)
		"storm":
			var st := _add_enemy("storm", float(ev["hp"]))
			st.position = Vector2(view.x * 0.5, -160.0)
		"chest":
			var ch := _add_enemy("chest", float(ev["hp"]))
			ch.reward = int(ev["reward"])
			ch.position = Vector2(rng.randf_range(150.0, view.x - 150.0), -100.0)
			_add_flock(int(ev["guard"]), float(ev["ghp"]), 0.0, 0.0, ch.position + Vector2(0, 150.0))
		"coins":
			var x0 := rng.randf_range(120.0, view.x - 120.0)
			var zig := str(ev.get("pattern", "line")) == "zigzag"
			for k in 10:
				var x := x0 + (sin(float(k) * 0.6) * 110.0 if zig else 0.0)
				_coin(Vector2(clampf(x, 60.0, view.x - 60.0), -60.0 - float(k) * 48.0))
		"wrench":
			var wr := LoosePart.new()
			wr.launch("wrench", 1, Vector2(rng.randf_range(120.0, view.x - 120.0), -60.0), view.y)
			world.add_child(wr)
			_loose.append(wr)


func _add_flock(count: int, hp: float, sway: float, gun: float, at: Vector2) -> PigeonFlock:
	var f := PigeonFlock.new()
	f.setup(count, hp, sway)
	f.gun_interval = gun
	f.target = plane
	f.position = at
	f.shooed.connect(_on_shooed)
	f.shoot.connect(_on_enemy_shoot)
	things.add_child(f)
	return f


func _add_enemy(kind: String, hp: float) -> SquadEnemy:
	var e := SquadEnemy.new()
	e.setup(kind, hp, 1, view, plane)
	if kind == "crow" or kind == "kite":
		e.position = Vector2(rng.randf_range(100.0, view.x - 100.0), -60.0)
	e.shoot.connect(_on_enemy_shoot)
	e.lane.connect(_on_enemy_lane)
	e.steal.connect(_on_steal)
	e.returned.connect(_on_returned)
	e.destroyed.connect(_on_enemy_destroyed)
	things.add_child(e)
	return e


func _announce(c: String) -> void:
	var key := c
	if key == "flock_pair":
		key = "flock"
	if not Loc.S.has("new_" + key) or GameState.seen.has(key):
		return
	GameState.seen[key] = true
	_banner(Loc.t("new_" + key), UIKit.GOLD)


func _tick_pending(delta: float) -> void:
	for s in _pending:
		s["t"] = float(s["t"]) - delta
		if str(s["kind"]) == "slipper":
			if float(s["x"]) < 0.0 and float(s["t"]) < 0.8:
				s["x"] = clampf(plane.position.x + randf_range(-60.0, 60.0), 50.0, view.x - 50.0)
				_warns.append({"x": float(s["x"]), "life": 0.8})
			if float(s["t"]) <= 0.0:
				var sl := SquadHazard.new()
				sl.setup("slipper", float(s.get("hp", 3.0)))
				sl.position = Vector2(float(s["x"]), -60.0)
				sl.destroyed.connect(_on_hazard_destroyed)
				things.add_child(sl)
		elif float(s["t"]) <= 0.0:
			_add_enemy("crow", float(s["hp"]))
	_pending = _pending.filter(func(s): return float(s["t"]) > 0.0)
	for w in _warns:
		w["life"] = float(w["life"]) - delta
	_warns = _warns.filter(func(w): return float(w["life"]) > 0.0)
	field.set_meta("warns", _warns)


# ================================================================ callbacks ==

func _on_shooed(n: int, at: Vector2) -> void:
	pigeons_shot += n
	_pigeon_acc += float(n) * 0.5
	while _pigeon_acc >= 1.0:
		_pigeon_acc -= 1.0
		_coin(at + Vector2(randf_range(-30, 30), randf_range(-20, 20)))
	if randf() < 0.12:
		Audio.play("coo", randf_range(1.2, 1.6), -14.0)


func _on_enemy_shoot(from: Vector2, vel: Vector2, kind: String, cost: int) -> void:
	field.add_shot(from, vel, kind, cost)


func _on_enemy_lane(x: float, w: float, warn: float, kind: String, cost: int) -> void:
	field.add_lane(x, w, warn, kind, cost)


func _on_steal(_n: int) -> void:
	_hit("ufo")


func _on_returned(_n: int, at: Vector2) -> void:
	var miss := plane.missing()
	if not miss.is_empty():
		var lp := LoosePart.new()
		lp.launch(str(miss[0]), plane.tier(HeroPlane.socket_of(str(miss[0]))), at, view.y)
		world.add_child(lp)
		_loose.append(lp)


func _on_enemy_destroyed(e: SquadEnemy) -> void:
	var n := 0
	match e.kind:
		"crow": n = 2
		"kite": n = 3
		"bomber": n = 6
		"ufo": n = 8
		"storm": n = 8
		"chest": n = e.reward
	for k in n:
		_coin(e.position + Vector2(randf_range(-50, 50), randf_range(-30, 30)), 1 if e.kind != "chest" else 2)
	if e.kind == "chest":
		Audio.play("win", 1.4, -2.0)
		Juice.flash(Color(1.0, 0.9, 0.5), 0.15, 0.4)
		if rng.randf() < 0.5:
			var wr := LoosePart.new()
			wr.launch("wrench", 1, e.position, view.y)
			world.add_child(wr)
			_loose.append(wr)
	else:
		Audio.play("pop", randf_range(0.7, 1.0), -2.0)
	Juice.burst(e.position, Color(1, 1, 1), 16, 280.0)


func _on_hazard_destroyed(h: SquadHazard) -> void:
	match h.kind:
		"wall":
			Audio.play("pop", randf_range(0.9, 1.2), -4.0)
			field.pop(h.position, "POP!", UIKit.GOLD, 40)
		"cow":
			Audio.play("moo", 1.0, 0.0)
			for k in 8:
				_coin(h.position + Vector2(randf_range(-50, 50), randf_range(-30, 30)), 2)
		"slipper":
			Audio.play("thwack", 1.3, -6.0)
			field.pop(h.position, Loc.t("thwack"), UIKit.GOLD, 36)
		"egg":
			Audio.play("splat", 1.4, -8.0)
			field.pop(h.position, Loc.t("omelette"), Color(1.0, 0.9, 0.4), 32)


# ===================================================================== boss ==

func _start_boss() -> void:
	state = State.BOSS
	var bk := str(meta["boss"])
	boss = SquadBoss.new()
	boss.setup(bk, FlightLevels.boss_hp(level, str(meta["role"])), 1 + world_i * 2 + idx / 12, view.x, plane, 1)
	boss.mega = false
	boss.scale = Vector2.ONE if str(meta["role"]) != "mini" else Vector2(0.85, 0.85)
	boss.allow_phase2 = bool(meta["phase2"])
	boss.position = Vector2(view.x * 0.5, -200)
	boss.drop.connect(_on_boss_drop)
	boss.lane.connect(_on_enemy_lane)
	boss.shoot.connect(_on_enemy_shoot)
	boss.summon.connect(_on_boss_summon)
	boss.phase_changed.connect(_on_boss_phase)
	boss.defeated.connect(_on_boss_defeated)
	world.add_child(boss)
	boss_bar.visible = true
	boss_name_lbl.text = Loc.t("boss_" + bk)
	_banner(Loc.t("boss_" + bk + "_intro"), UIKit.CORAL)
	Audio.play("boss", 1.0, 0.0)
	Juice.shake(0.5)


func _on_boss_drop(at: Vector2, kind: String, vx: float) -> void:
	var e := SquadHazard.new()
	e.setup(kind, u * (2.5 if kind == "egg" else 3.5))
	e.vel_x = vx
	e.position = at
	e.destroyed.connect(_on_hazard_destroyed)
	things.add_child(e)


func _on_boss_summon(kind: String, at: Vector2) -> void:
	match kind:
		"guards":
			_add_flock(5, 1.6 * u, 60.0, 1.4, at)
		"thief":
			var uf := _add_enemy("ufo", 10.0 * u)
			uf.steal_rate = 1.0
			uf.life = 6.0
			uf.position = at


func _on_boss_phase(_p: int) -> void:
	_banner(Loc.t("boss_angry"), UIKit.CORAL)
	Audio.play("boss", 0.8, 2.0)
	Juice.shake(0.8)
	Juice.flash(Color(1.0, 0.3, 0.3), 0.15, 0.4)


func _on_boss_defeated() -> void:
	boss_bar.visible = false
	_banner(Loc.t("boss_down"), UIKit.GOLD)
	Audio.play("boss", 1.5, 0.0)
	Juice.shake(0.9)
	Juice.flash(Color(1, 1, 1), 0.2, 0.5)
	Juice.burst(boss.position, Color(0.85, 0.88, 0.95), 50, 500.0)
	Juice.burst(boss.position, UIKit.GOLD, 30, 400.0)
	for k in 14:
		_coin(boss.position + Vector2(randf_range(-140, 140), randf_range(-60, 60)), 2 + FlightCfg.BOSS_BOLTS / 14)
	_clear_threats(false)
	await get_tree().create_timer(1.8).timeout
	if not is_inside_tree() or state != State.BOSS:
		return
	_win()


func _clear_threats(near_only: bool) -> void:
	for th in things.get_children():
		var s := th as SquadThing
		if s == null:
			continue
		if near_only and s.position.y < plane.position.y - 520.0:
			continue
		if s is SquadHazard and (s as SquadHazard).kind == "cow":
			continue
		s.kill()
	field.shots.clear()
	field.lanes.clear()
	_pending.clear()


# =================================================================== result ==

func _checkpoint() -> void:
	_banner(Loc.t("checkpoint"), UIKit.GREEN)
	Audio.play("whistle", 0.8, -4.0)
	state = State.WIN
	await get_tree().create_timer(1.0).timeout
	if is_inside_tree():
		_win()


func _win() -> void:
	state = State.WIN
	field.pies.clear()
	var medals := 1
	if bolts_spawned > 0 and float(bolts) >= 0.8 * float(bolts_spawned):
		medals |= 2
	if plane.intact():
		medals |= 4
	var streak := GameState.streak_mult(GameState.win_streak + 1)
	var base := bolts + FlightCfg.WIN_BONUS + FlightCfg.WIN_BONUS_GROWTH * level
	var total := int(round(float(base) * streak))
	_res = {"win": true, "total": total, "medals": medals, "stars": _bits(medals),
		"streak": GameState.win_streak + 1, "streak_mult": streak}
	Audio.play("win", 1.0, 0.0)
	_show_results()


static func _bits(m: int) -> int:
	var n := 0
	for b in 3:
		if (m & (1 << b)) != 0:
			n += 1
	return n


func _lose() -> void:
	state = State.LOSE
	field.pies.clear()
	# the wreck: everything still attached flies off, the tub tumbles
	for p in plane.PARTS:
		if plane.attached[p]:
			var lp := LoosePart.new()
			lp.launch(p, plane.tier(HeroPlane.socket_of(p)), plane.position + HeroPlane.mount_for(p, plane.tier(HeroPlane.socket_of(p))) * plane.plane_scale, view.y)
			world.add_child(lp)
	var tub := LoosePart.new()
	tub.launch("body", plane.tier("body"), plane.position, view.y)
	world.add_child(tub)
	plane.visible = false
	var total := int(round(float(bolts) * FlightCfg.LOSE_KEEP))
	_res = {"win": false, "total": total, "medals": 0, "stars": 0, "streak": 0, "lost_streak": GameState.win_streak}
	Audio.play("lose", 1.0, 0.0)
	Juice.shake(0.9)
	await get_tree().create_timer(1.1).timeout
	if is_inside_tree() and state == State.LOSE:
		_show_results()


func _show_results() -> void:
	Engine.time_scale = 1.0
	_slowmo = 1.0
	if results != null:
		results.queue_free()
	results = FlightResults.new()
	hud.add_child(results)
	var quip := Loc.pick("win_quips" if bool(_res["win"]) else "crash_quips")
	results.build(self, _res, quip, not revived and not bool(_res["win"]))


## Called by FlightResults. Pays out exactly once (m = 2 after the optional ad).
func bank(m: int) -> void:
	if bool(_res.get("banked", false)):
		return
	_res["banked"] = true
	var total := int(_res["total"]) * maxi(m, 1)
	GameState.total_runs += 1
	GameState.add_coins(total)
	GameState.report_stat("pigeons", pigeons_shot)
	GameState.report_stat("coins", total)
	if bool(_res["win"]):
		GameState.report_stat("levels", 1)
		if str(meta["boss"]) != "":
			GameState.report_stat("bosses", 1)
		GameState.level = level + 1
		GameState.best_level = maxi(GameState.best_level, GameState.level)
		GameState.win_streak += 1
		var gained := GameState.add_medals(level, int(_res["medals"]))
		if gained > 0:
			GameState.add_stars(gained)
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
	plane.rebuild()
	plane.visible = true
	plane.invuln = 2.5
	_clear_threats(true)
	state = State.BOSS if (boss != null and is_instance_valid(boss) and boss.alive) else State.PLAY
	Audio.play("gate_good", 1.2, 0.0)
	_banner(Loc.t("revive_tow"), UIKit.GREEN)


func leave(scene: String) -> void:
	if _leaving:
		return
	_leaving = true
	Engine.time_scale = 1.0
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

	var wname := Loc.t("world_%d" % world_i)
	level_lbl = UIKit.label(wname + "  ·  " + Loc.f("level_short", [Loc.digits(str(idx))]), 26)
	level_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIKit.span_top(level_lbl, 16, 36, 200)
	hud.add_child(level_lbl)

	var bars: Array = UIKit.bar(270, 26, UIKit.GOLD)
	progress_bg = bars[0]
	progress_fill = bars[1]
	UIKit.span_center(progress_bg, 60, 26, 270)
	hud.add_child(progress_bg)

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

	parts_ui = PartsGauge.new()
	parts_ui.plane = plane
	UIKit.corner(parts_ui, "bl", 120, 120, 14, 20)
	hud.add_child(parts_ui)

	banner_lbl = UIKit.title("", 50)
	banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UIKit.span_top(banner_lbl, 300, 150, 30)
	banner_lbl.modulate.a = 0.0
	hud.add_child(banner_lbl)

	hint = VBoxContainer.new()
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.alignment = BoxContainer.ALIGNMENT_CENTER
	UIKit.span_bottom(hint, 90, 150)
	hud.add_child(hint)
	var hl := UIKit.label(Loc.t("drag_hint"), 30)
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_child(hl)
	var tip := UIKit.small(Loc.pick("loading_tips"), 22, Color(1, 1, 1, 0.8))
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_child(tip)

	_build_pause()


func _update_hud() -> void:
	coins_lbl.text = Loc.num(bolts)
	var p := clampf(dist / plan_len, 0.0, 1.0)
	if state == State.BOSS:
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
	Engine.time_scale = 1.0 if p else _slowmo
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
