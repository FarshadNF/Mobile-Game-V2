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
var hard := false
static var _force_hard := false      # tests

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
var progress_bg: KitBar
var _marks: Control
var coins_lbl: Label
var hint: Control
var banner_lbl: Label
var boss_bar: KitBar
var boss_name_lbl: Label
var parts_ui: Control
var results: Control
var pause_menu: Control

# run state
var plan: Array = []
var plan_i := 0
var plan_len := 1.0
var dist := 0.0
var _gate: FinishGate          # the finish gate at the end of a normal level
var _pit: FinishGate           # the mid-level pit stop balloon
var _pit_done := false
var _banked := 0               # bolts kept in full after the pit stop
var scroll_speed := 190.0
var target := Vector2.ZERO
var fire_t := 0.0
var side_t := 0.0
var spare_t := 0.0
var _volley := 0
## in-level arsenal
var weapon := "nails"
var power := 1
var bombs := FlightCfg.BOMB_START
var drones: Array = []
var pickups: PickupLayer
var fx: FxLayer
var dlg: DialogueBox
var _cs_on := false
## Repair "pity": the more the plane is broken, the sooner a wrench shows up;
## after 3 lost parts without one, the next comes for sure.
var _heal_t := 0.0
var _lost_since_wrench := 0
var _baron_radio := false
## The Baron's one radio taunt per world (story step 3)
const BARON_RADIO := {22: "r_baron_farm", 44: "r_baron_desert", 68: "r_baron_sea",
	92: "r_baron_snow", 116: "r_baron_city", 140: "r_baron_space"}
## Comic cutscenes (Cutscenes.DATA) by level: before the level / after the win.
const CS_PRE := {20: "BARON-FIRST", 24: "MOM-PRE", 25: "W2-OPEN", 48: "MIRAGE-PRE", 49: "W3-OPEN",
	72: "ADMIRAL-PRE", 73: "W4-OPEN", 96: "STORM-PRE", 97: "W5-OPEN", 120: "KING-PRE",
	121: "W6-OPEN", 132: "UFO-PRE", 144: "BARON-PRE"}
const CS_POST := {6: ["LOOK2"], 12: ["LOOK3"], 18: ["LOOK4"], 24: ["MOM-POST"], 48: ["MIRAGE-POST"],
	72: ["ADMIRAL-POST"], 96: ["STORM-POST"], 120: ["KING-POST"], 132: ["UFO-POST"],
	144: ["FINALE", "ENDING", "EPILOGUE"]}
var _play_t := 0.0
var fx_top: FxLayer     # above the plane (its flames, hits on it)
var _hitfx_t := 0
var _st := {}                  # status effects per enemy (instance id -> dict)
var _stfx: Node2D              # draws wet / glue / burn / stun marks
var _kills_for_cog := 0
var _cows := 0
var _crates := 0
var score := 0
var combo := 0
var combo_t := 0.0
var best_combo := 0
var score_lbl: Label
var combo_lbl: Label
var _drag_idx := -1
var weapon_ui: Control
var bomb_btn: Button
var bomb_lbl: Label
var aura: BombAura
var _last_tap := -10.0
var _last_tap_pos := Vector2.ZERO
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
	level = GameState.play_level if GameState.play_level > 0 else GameState.level
	world_i = FlightCfg.world_of(level)
	idx = FlightCfg.index_in_world(level)
	meta = FlightLevels.make(level)
	hard = GameState.play_hard and level < GameState.level and not bot or _force_hard
	u = float(meta["u"]) * (FlightCfg.HARD_HP if hard else 1.0)
	plan = meta["events"]
	plan_len = float(meta["len"])
	scroll_speed = float(meta["scroll"])
	rng.seed = level * 104729 + 7

	cam = Camera2D.new()
	cam.position = view * 0.5
	add_child(cam)
	cam.make_current()

	sky = SquadSky.new()
	sky.home_start = world_i == 1
	sky.chunk_seed = level
	add_child(sky)
	sky.setup(ConfigBalance.THEMES[(world_i - 1) % ConfigBalance.THEMES.size()], view)

	world = Node2D.new()
	add_child(world)
	things = Node2D.new()
	world.add_child(things)
	field = SquadField.new()
	world.add_child(field)
	pickups = PickupLayer.new()
	world.add_child(pickups)
	fx = FxLayer.new()
	world.add_child(fx)
	fx_top = FxLayer.new()
	world.add_child(fx_top)
	fx_top.z_index = 22

	plane = HeroPlane.new()
	plane.setup(GameState.parts)
	plane.fx = fx
	plane.fx_top = fx_top
	plane.position = Vector2(view.x * 0.5, view.y - 260.0)
	target = plane.position
	world.add_child(plane)

	_build_hud()
	dlg = DialogueBox.new()
	add_child(dlg)
	Juice.bind(world, cam)
	var cs_pre: String = CS_PRE.get(level, "")
	if not bot and cs_pre != "" and not CutscenePlayer.seen(cs_pre):
		DialogueBox.mark("pre_%d" % level)          # the comic replaces the old pre-beat
		hint.visible = false
		_cs_on = true
		CutscenePlayer.play_once.call_deferred(self, cs_pre, func() -> void:
			_cs_on = false
			_play_level_music()
			hint.visible = true
			hint.modulate.a = 0.0
			hint.create_tween().tween_property(hint, "modulate:a", 1.0, 0.3), world_i)
	elif not bot and Story.has_beat("pre_%d" % level) and not DialogueBox.seen("pre_%d" % level):
		hint.visible = false
		dlg.play.call_deferred("pre_%d" % level, func() -> void:
			hint.visible = true
			hint.modulate.a = 0.0
			hint.create_tween().tween_property(hint, "modulate:a", 1.0, 0.3))
	_play_level_music()
	if idx == 1:
		_banner(Loc.f("leg_n", [world_i]) + "\n" + Loc.t("leg_%d" % world_i), UIKit.GOLD)


func _exit_tree() -> void:
	Audio.stop_all_loops()
	Engine.time_scale = 1.0
	SquadThing.hero_mode = false
	Juice.unbind()


# ==================================================================== input ==

func _unhandled_input(event: InputEvent) -> void:
	var pressed := false
	var released := false
	var pos := Vector2.ZERO
	var idx_ev := 0
	if event is InputEventScreenTouch:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
		idx_ev = event.index
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	elif event is InputEventScreenDrag or (event is InputEventMouseMotion and _drag):
		if _drag and (not (event is InputEventScreenDrag) or event.index == _drag_idx):
			set_target(_target0 + (event.position - _drag0) * FlightCfg.DRAG_GAIN)
		return
	else:
		return
	if pressed and _drag:
		use_bomb()      # a second finger tapping = pop
		return
	if released and _drag and event is InputEventScreenTouch and idx_ev != _drag_idx:
		return
	if pressed:
		# double tap anywhere = popcorn bomb
		var now := Time.get_ticks_msec() / 1000.0
		if now - _last_tap < 0.32 and pos.distance_to(_last_tap_pos) < 160.0 and bombs > 0:
			_last_tap = -10.0
			use_bomb()
		else:
			_last_tap = now
			_last_tap_pos = pos
		_drag_idx = idx_ev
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
	if not bot:
		Analytics.level_start(level)
	if state != State.READY:
		return
	if (dlg != null and dlg.busy()) or _cs_on:
		return
	state = State.PLAY
	# every level starts with the gun the player equipped in the arsenal
	if not bot and GameState.gun_unlocked(GameState.main_gun):
		weapon = GameState.main_gun
	var tw := create_tween()
	tw.tween_property(hint, "modulate:a", 0.0, 0.4)
	if level == 1 and not bot:
		dlg.radio("r_drag")
	# Mom's radio check-in for this level (world 2+, once per save, never blocks play)
	if not bot and Story.has_beat("m_%d" % level) and not DialogueBox.seen("m_%d" % level):
		get_tree().create_timer(7.0).timeout.connect(func() -> void:
			if is_inside_tree() and state == State.PLAY:
				dlg.radio("m_%d" % level))
	Audio.play("whistle", 1.6, -6.0)


# =================================================================== update ==

func _process(delta: float) -> void:
	SquadThing.hero_mode = true
	SquadThing.world_skin = FlightCfg.world_of(level)
	_tick_slowmo(delta)
	field.tick(delta)
	fx.tick(delta)
	fx_top.tick(delta)
	if state == State.WIN and _gate != null and not _gate.used:
		_tick_finish(delta)
	if state == State.READY or state == State.WIN or state == State.LOSE:
		sky.scroll(scroll_speed * 0.25 * delta)
		_update_hud()
		return
	var kv := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if kv != Vector2.ZERO:
		set_target(target + kv * 700.0 * delta)

	var dy := scroll_speed * delta
	dist += dy
	_maybe_baron()
	sky.scroll(dy)
	field.scroll(dy)
	if not _st.is_empty() and _stfx != null:
		_stfx.queue_redraw()
	for th in things.get_children():
		var s := th as SquadThing
		if s == null:
			continue
		if not _st.is_empty():
			_tick_status(s, delta)
		var anchored := (s is SquadEnemy and (s as SquadEnemy).anchored) or s is FlightFlyer or (s is FlightFoe and (s as FlightFoe).anchored)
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

	_play_t += delta
	_tick_heal(delta)
	if plane.attached["engine"] and not plane.crashed:
		Audio.start_loop("sfx_engine_loop", -22.0)
		Audio.set_loop("sfx_engine_loop", -22.0 + clampf(plane.vel.length() / 900.0, 0.0, 1.0) * 5.0,
			(0.92 + clampf(plane.vel.length() / 900.0, 0.0, 1.0) * 0.18) * Engine.time_scale)
	else:
		Audio.stop_loop("sfx_engine_loop")
	_fire(delta)
	_move_bullets(delta)
	_contacts()
	if state == State.LOSE:
		return
	_tick_shots(delta)
	_tick_lanes()
	_collect(delta)
	_tick_loose()
	_tick_pickups(delta)
	if combo > 0:
		combo_t -= delta
		if combo_t <= 0.0:
			combo = 0
	_tick_drones(delta)
	_tick_pending(delta)
	if state == State.PLAY:
		while plan_i < plan.size() and dist >= float(plan[plan_i]["at"]):
			_spawn(plan[plan_i])
			plan_i += 1
		if plan_i >= plan.size() and dist >= plan_len and _pending.is_empty() and not _enemies_alive():
			if str(meta["boss"]) != "":
				_start_boss()
			else:
				_finish_run()
		_tick_pit(dy)
	elif state == State.BOSS and boss != null and is_instance_valid(boss):
		boss_bar.ratio = boss.hp / boss.max_hp
	_update_hud()


func _tick_slowmo(delta: float) -> void:
	var real := delta / maxf(Engine.time_scale, 0.01) * time_mult
	var active := _drag or bot or Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") != Vector2.ZERO
	var want := 1.0
	if (state == State.PLAY or state == State.BOSS) and not active:
		want = FlightCfg.SLOWMO_SCALE
		if _play_t > 8.0 and not bot:
			dlg.radio("r_slow")
	_slowmo = move_toward(_slowmo, want, real * 3.5)
	Engine.time_scale = _slowmo * time_mult


func _enemies_alive() -> bool:
	for th in things.get_children():
		if th is SquadEnemy and (th as SquadEnemy).alive and (th as SquadEnemy).anchored:
			return true
		if th is FlightFlyer and (th as FlightFlyer).alive and (th as FlightFlyer).path == "squad":
			return true
	return false


# ================================================================== weapons ==

func _fire(delta: float) -> void:
	var gm := FlightCfg.gun_mult(int(plane.levels["gun"]))
	var base := FlightCfg.BASE_DPS * gm
	var go := plane.position + plane.gun_origin()
	if plane.attached["gun"]:
		fire_t -= delta
		if fire_t <= 0.0:
			var wd: Dictionary = FlightCfg.WEAPONS[weapon]
			var iv := float(wd["interval"])
			fire_t = iv
			_volley += 1
			var dmg_total: float = base * float(FlightCfg.POWER_DPS[power - 1]) * iv * float(wd.get("dmg_k", 1.0)) * FlightCfg.gun_lv_dmg(weapon)
			_volley_of(weapon, go, dmg_total, float(wd["speed"]))
			plane.muzzle = 1.0
			plane.muzzle_col = wd["color"]
			if _volley % 2 == 0:
				var snd: String = {"nails": "sfx_nailgun_shot", "springs": "sfx_springs_shot", "rockets": "sfx_rocket_shot",
					"saws": "sfx_saw_shot", "foam": "sfx_foam_shot", "zapper": "sfx_zapper_shot", "hose": "sfx_foam_shot",
					"glue": "sfx_springs_shot", "pump": "sfx_rocket_shot", "pepper": "sfx_springs_shot", "balloon": "sfx_springs_shot",
					"tennis": "sfx_springs_shot", "yoyo": "sfx_saw_shot", "darts": "sfx_nailgun_shot", "extinguisher": "sfx_foam_shot"}.get(weapon, "sfx_nailgun_shot")
				if Audio.clips.has(snd):
					Audio.play(snd, randf_range(0.94, 1.08), -11.0)
				elif _volley % 4 == 0:
					Audio.play("pie", randf_range(1.3, 1.6) if weapon != "rockets" else 0.8, -22.0)
	else:
		spare_t -= delta
		if spare_t <= 0.0:
			spare_t = 0.3
			_bullet(go, 0.0, base * 0.3 * FlightCfg.SPARE_GUN_DMG * 2.0, 900.0, "spare")
	side_t -= delta
	if side_t <= 0.0:
		side_t = FlightCfg.FIRE_INTERVAL
		for st in plane.side_streams():
			_bullet(plane.position + (st["off"] as Vector2), float(st["ang"]), base * FlightCfg.FIRE_INTERVAL * float(st["dmg"]), 1150.0, "nails")


## One volley of the current weapon. dmg is split over the projectiles.
func _volley_of(w: String, at: Vector2, dmg: float, spd: float) -> void:
	match w:
		"nails":
			var n: int = [1, 2, 3, 3, 4][power - 1]
			for i in n:
				var off := (float(i) - 0.5 * float(n - 1)) * 12.0
				var ang := 0.0 if power < 4 else (float(i) - 0.5 * float(n - 1)) * 0.05
				_bullet(at + Vector2(off, 0), ang, dmg / float(n), spd, "nails")
		"springs":
			var n2: int = [3, 4, 5, 6, 7][power - 1]
			var fan := 0.30 + 0.06 * float(power)
			for i in n2:
				var a := (float(i) / float(n2 - 1) - 0.5) * 2.0 * fan
				_bullet(at, a, dmg / float(n2), spd, "springs")
		"rockets":
			var n3: int = [1, 2, 2, 3, 4][power - 1]
			for i in n3:
				var a2 := (float(i) - 0.5 * float(n3 - 1)) * 0.5
				_bullet(at + Vector2(a2 * 30.0, 0), a2, dmg * 1.15 / float(n3), spd, "rockets", 0, true)
		"foam":
			var n5: int = [5, 6, 7, 8, 9][power - 1]
			for i in n5:
				var a5 := randf_range(-0.45, 0.45)
				_bullet(at, a5, dmg * 1.25 / float(n5), spd * randf_range(0.85, 1.1), "foam", 0, false, 0.4)
		"zapper":
			var n6: int = [2, 3, 3, 4, 5][power - 1]
			var cands: Array = []
			for th in things.get_children():
				var sz := th as SquadThing
				if sz != null and sz.alive and sz.shootable and sz.position.y < at.y and sz.position.y > -20.0 and sz.position.distance_to(at) < 520.0:
					cands.append(sz)
			if boss != null and is_instance_valid(boss) and boss.alive and boss.position.y > 0.0:
				cands.append(boss)
			cands.sort_custom(func(x, y): return (x as Node2D).position.distance_squared_to(at) < (y as Node2D).position.distance_squared_to(at))
			var from := at
			var hit_n := mini(n6, cands.size())
			for i in hit_n:
				var tg: SquadThing = cands[i]
				field.zap(from, tg.position)
				tg.hit(dmg * 1.1 / float(maxi(hit_n, 1)))
				from = tg.position
			if hit_n == 0:
				field.zap(at, at + Vector2(randf_range(-60, 60), -220))
		"saws":
			var n4: int = [1, 1, 2, 2, 3][power - 1]
			for i in n4:
				var a3 := (float(i) - 0.5 * float(n4 - 1)) * 0.22
				_bullet(at, a3, dmg * 0.6 / float(n4), spd, "saws", 3)
		"hose":
			var nh: int = [1, 1, 2, 2, 3][power - 1]
			var wob := sin(_play_t * 9.0) * 0.06
			for i in nh:
				var oh := (float(i) - 0.5 * float(nh - 1)) * 16.0
				_bullet(at + Vector2(oh, 0), wob + oh * 0.004, dmg / float(nh), spd, "hose", 0, false, 0.95)
		"glue", "tennis", "balloon", "darts":
			var nn: int = {"glue": [1, 2, 2, 3, 3], "tennis": [1, 2, 2, 3, 3], "balloon": [1, 1, 2, 2, 3], "darts": [1, 2, 3, 3, 4]}[w][power - 1]
			for i in nn:
				var off2 := float(i) - 0.5 * float(nn - 1)
				var ang2 := off2 * (0.03 if w == "darts" else 0.12)
				_bullet(at + Vector2(off2 * 16.0, 0), ang2, dmg / float(nn), spd, w, 0)
		"pump":
			var np: int = [1, 1, 2, 2, 3][power - 1]
			for i in np:
				_bullet(at, (float(i) - 0.5 * float(np - 1)) * 0.2, dmg / float(np), spd, "pump", 4)
		"pepper":
			var nq: int = [3, 4, 5, 6, 7][power - 1]
			for i in nq:
				var aq := (float(i) / float(nq - 1) - 0.5) * 0.9
				_bullet(at, aq, dmg / float(nq), spd * randf_range(0.9, 1.05), "pepper", 0)
		"yoyo":
			var ny: int = [1, 1, 2, 2, 3][power - 1]
			for i in ny:
				var oy := (float(i) - 0.5 * float(ny - 1)) * 40.0
				_bullet(at + Vector2(oy, 0), oy * 0.002, dmg / float(ny), spd, "yoyo", 0, false, 2.5)
		"extinguisher":
			var ne: int = [3, 4, 5, 5, 6][power - 1]
			for i in ne:
				_bullet(at, randf_range(-0.38, 0.38), dmg / float(ne), spd * randf_range(0.8, 1.15), "extinguisher", 1)


func _bullet(at: Vector2, ang: float, dmg: float, spd: float, k: String, pierce: int = 0, homing: bool = false, life: float = 9.0) -> void:
	var fxd: Dictionary = FlightCfg.GUN_FX.get(k, {})
	var b := {"p": at, "dmg": dmg, "v": Vector2(sin(ang), -cos(ang)) * spd, "k": k,
		"pierce": maxi(pierce, int(fxd.get("pierce", 0))), "homing": homing, "hits": {}, "life": float(fxd.get("range", life)) * (2.6 if state == State.BOSS else 1.0), "age": 0.0}    # short-range guns still reach a boss at the top
	if fxd.has("bounce"):
		b["bounce"] = int(fxd["bounce"])
	field.pies.append(b)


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
		var v: Vector2 = b.get("v", Vector2(0, -FlightCfg.BULLET_SPEED))
		var p: Vector2 = b["p"]
		if bool(b.get("homing", false)):
			var best: Node2D = null
			var bd := 520.0
			for s in targets:
				if is_instance_valid(s) and s.position.y < p.y + 40.0:
					var dd: float = (s as Node2D).position.distance_to(p)
					if dd < bd:
						bd = dd
						best = s
			if best != null:
				var want := (best.position - p).normalized() * v.length()
				v = v.lerp(want, clampf(delta * 5.0, 0.0, 1.0)).normalized() * v.length()
				b["v"] = v
		if str(b["k"]) == "yoyo":
			b["age"] = float(b["age"]) + delta
			if float(b["age"]) > float(FlightCfg.GUN_FX["yoyo"]["return"]) * FlightCfg.gun_lv_fx("yoyo"):
				if not b.has("back"):
					b["back"] = true
					b["hits"] = {}
					b["pierce"] = 3
				v = (plane.position - p).normalized() * v.length() * 1.05
				b["v"] = v
				if p.distance_to(plane.position) < 50.0:
					continue
		p += v * delta
		b["p"] = p
		b["life"] = float(b.get("life", 9.0)) - delta
		if float(b["life"]) <= 0.0:
			continue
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
			if not is_instance_valid(s) or not s.alive:
				continue
			var hits: Dictionary = b.get("hits", {})
			if hits.has(s.get_instance_id()):
				continue
			if s.hit_test(p):
				var took: bool = _hit_with(s, b, p)
				if took:
					_hitfx_t += 1
					if _hitfx_t % 3 == 0:
						fx.anim("fx_hit", p + Vector2(randf_range(-8, 8), -6), 46.0, 0.16)
					field.splat(p, PickupLayer.color_of("weapon:" + str(b["k"])) if FlightCfg.WEAPONS.has(str(b["k"])) else Color(1.0, 0.85, 0.5))
					if int(b.get("bounce", 0)) > 0 and _bounce(b, s, targets):
						hits[s.get_instance_id()] = true
						b["hits"] = hits
					elif int(b.get("pierce", 0)) > 0:
						b["pierce"] = int(b["pierce"]) - 1
						hits[s.get_instance_id()] = true
						b["hits"] = hits
					else:
						consumed = true
				break
		var back: bool = b.has("back")
		if not consumed and (back or (p.y > -40.0 and p.x > -40.0 and p.x < view.x + 40.0 and p.y < view.y + 40.0)):
			keep.append(b)
	field.pies = keep


# ==================================================================== arsenal ==

func _tick_pickups(delta: float) -> void:
	for k in pickups.tick(delta, scroll_speed * 0.6, plane.position, plane.magnet(), view.y):
		_collect_pickup(str(k))


func _collect_pickup(k: String) -> void:
	Juice.haptic(20)
	if k.begins_with("weapon:"):
		var w := k.trim_prefix("weapon:")
		if w == weapon:
			_power_up()
		else:
			weapon = w
			power = maxi(1, power - 1) if power > 1 else 1
			field.pop(plane.position + Vector2(0, -110), Loc.t("w_" + w), PickupLayer.color_of(k), 46)
			Audio.play("sfx_new_weapon", 1.0, -2.0)
	elif k == "power":
		_power_up()
		if not bot:
			dlg.radio("r_cog")
	elif k == "drone":
		if drones.size() < FlightCfg.DRONE_MAX:
			var d := BuddyDrone.new()
			d.plane = plane
			d.side = -1.0 if drones.size() == 0 else 1.0
			d.position = plane.position
			d.z_index = 19
			world.add_child(d)
			drones.append(d)
			field.pop(plane.position + Vector2(0, -110), Loc.t("drone_get"), PickupLayer.color_of(k), 42)
		else:
			_power_up()
		Audio.play("sfx_repair_wrench", 1.1, -4.0)
	elif k == "bomb":
		bombs = mini(bombs + 1, FlightCfg.BOMB_MAX)
		if not bot:
			dlg.radio("r_bomb")
			if not GameState.seen.has("bomb_tip"):
				GameState.seen["bomb_tip"] = true
				_banner(Loc.t("bomb_tip"), UIKit.GOLD)
		Audio.play("ui_reward", 1.0, -4.0)
	_update_arsenal_ui()


func _power_up() -> void:
	if power < FlightCfg.MAX_POWER:
		power += 1
		field.pop(plane.position + Vector2(0, -110), Loc.f("power_n", [power]), Color(1.0, 0.85, 0.25), 46)
		Audio.play("sfx_power_up", 0.95 + 0.05 * power, -2.0)
	else:
		bolts += 5
		field.pop(plane.position + Vector2(0, -110), "+5", UIKit.GOLD, 40)


func _tick_drones(delta: float) -> void:
	var gm := FlightCfg.gun_mult(int(plane.levels["gun"]))
	for d: BuddyDrone in drones.filter(func(x): return is_instance_valid(x)):
		d.fire_t -= delta
		if d.fire_t <= 0.0 and plane.visible:
			d.fire_t = FlightCfg.DRONE_INTERVAL
			_bullet(d.position + Vector2(0, -16), 0.0, FlightCfg.BASE_DPS * gm * FlightCfg.DRONE_INTERVAL * FlightCfg.DRONE_DMG, 1000.0, "nails")


func use_bomb() -> void:
	if bombs <= 0 or not (state == State.PLAY or state == State.BOSS):
		return
	bombs -= 1
	_update_arsenal_ui()
	Audio.play("sfx_bomb_popcorn", 1.0, 2.0)
	Juice.shake(1.0)
	Juice.flash(Color(1.0, 0.95, 0.8), 0.25, 0.8)
	Juice.haptic(60)
	if aura != null:
		aura.blast(plane.position)
	# a beat of slow motion so the pop reads as a big moment
	_slowmo = 0.3          # eases back to normal through _tick_slowmo
	for k in 14:
		var p := Vector2(randf_range(60, view.x - 60), randf_range(100, view.y - 260))
		fx.anim("fx_popcorn", p, randf_range(150, 230), randf_range(0.5, 0.7))
		Juice.burst(p, Color(1, 0.98, 0.88), 4, 220.0)
	field.shots.clear()
	field.lanes.clear()
	_warns.clear()
	for th in things.get_children():
		var s := th as SquadThing
		if s == null or not s.alive or s.position.y < -40.0:
			continue
		if s is SquadHazard and (s as SquadHazard).kind == "cow":
			continue
		if s is FlightSupply:
			continue
		if s is PigeonFlock:
			(s as PigeonFlock).remove((s as PigeonFlock).count)
		else:
			s.hit(FlightCfg.BOMB_DMG_U * u)
	if boss != null and is_instance_valid(boss) and boss.alive:
		boss.hit(boss.max_hp * FlightCfg.BOMB_BOSS_FRAC)
	plane.invuln = maxf(plane.invuln, 0.8)
	field.pop(Vector2(view.x * 0.5, view.y * 0.45), Loc.t("bomb_pop"), Color(1, 0.95, 0.85), 72)


var _baron_done := false


## The Baron overtakes them once in a few levels of every world (story beat).
func _maybe_baron() -> void:
	if not _baron_radio and not bot and dist >= plan_len * 0.4 and BARON_RADIO.has(level):
		_baron_radio = true
		dlg.radio(str(BARON_RADIO[level]))
	if _baron_done or bot or not Art.has("baron_plane") or level < 20:
		return
	var idx := (level - 1) % FlightCfg.LEVELS_PER_WORLD + 1
	if not idx in [4, 10, 15, 20] or dist < plan_len * 0.42:
		return
	_baron_done = true
	var b := BaronFlyby.new()
	b.view = view
	b.lane_x = view.x - 170.0 if plane.position.x < view.x * 0.5 else 170.0
	b.shed.connect(func(at: Vector2) -> void:
		field.add_coin(at, 5)
		fx.sparks_at(at, 6, Color(1.0, 0.85, 0.3)))
	world.add_child(b)
	Audio.play("sfx_baron_flyby", 1.0, 0.0)
	Juice.shake(0.5)


func _drop(at: Vector2, kind: String) -> void:
	pickups.add(at, kind)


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
		elif s is FlightFlyer:
			if _hit("pigeon"):
				s.hit(9999.0)
		elif s is FlightFoe:
			var fo := s as FlightFoe
			match fo.ram():
				"steal": _on_foe_stole(fo)
				"hit":
					if _hit(fo.kind):
						fo.hit(9999.0)
		else:
			var hz := s as SquadHazard
			if hz == null or hz.kind == "cow":
				continue
			if _hit(hz.kind if hz.kind != "egg" else "boss"):
				hz.kill()
		if state == State.LOSE:
			return
	if boss != null and is_instance_valid(boss) and boss.swooping() and boss.global_position.distance_to(plane.position) < 110.0:
		_hit("boss")


## Returns true if the hit landed (not blinking).
func _hit(cause: String) -> bool:
	var r := plane.take_hit()
	if r == "":
		return false
	lose_cause = cause
	combo = 0
	Juice.shake(0.5)
	Juice.haptic(35)
	Audio.play("thwack", randf_range(0.9, 1.1), -2.0)
	fx_top.anim("fx_hit", plane.position + Vector2(randf_range(-20, 20), -10), 90.0, 0.2)
	fx_top.sparks_at(plane.position, 10)
	if r == "crash":
		_lose()
		return true
	parts_lost += 1
	if r != "plate":
		_lost_since_wrench += 1
		if _lost_since_wrench >= 3 and state == State.PLAY:
			_lost_since_wrench = 0
			_spawn_wrench(Vector2(clampf(plane.position.x + rng.randf_range(-160.0, 160.0), 120.0, view.x - 120.0), -60.0))
	if not bot:
		if plane.missing().size() == 4 and plane.plates == 0:
			dlg.radio("r_bare")
		elif r != "plate":
			dlg.radio("r_lost")
	Audio.play("sfx_part_fall_off" if r != "plate" else "sfx_plate_break", randf_range(0.95, 1.05), -2.0)
	if r != "plate":
		fx_top.boom(plane.position + HeroPlane.mount_for(r, plane.tier(HeroPlane.socket_of(r))) * plane.plane_scale, 80.0)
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


## Wrenches arrive faster the more parts are missing (none when intact).
func _tick_heal(delta: float) -> void:
	if state != State.PLAY and state != State.BOSS:
		return
	var miss := plane.missing().size()
	if miss == 0:
		_heal_t = 0.0
		return
	_heal_t += delta
	var every: float = [0.0, 26.0, 16.0, 11.0, 8.0][mini(miss, 4)]
	if _heal_t >= every:
		_heal_t = 0.0
		_spawn_wrench(Vector2(rng.randf_range(120.0, view.x - 120.0), -60.0))


func _spawn_wrench(at: Vector2) -> void:
	var wr := LoosePart.new()
	wr.launch("wrench", 1, at, view.y)
	world.add_child(wr)
	_loose.append(wr)


func _catch(lp: LoosePart) -> void:
	if lp.part == "wrench":
		_lost_since_wrench = 0
		_heal_t = 0.0
		var miss := plane.missing()
		if not miss.is_empty():
			plane.attach(str(miss[0]))
		else:
			plane.attach("plate")
		field.pop(plane.position + Vector2(0, -90), Loc.t("wrench_fixed"), UIKit.GREEN, 46)
		Audio.play("sfx_repair_wrench", 1.0, -2.0)
	else:
		plane.attach(lp.part)
		parts_caught += 1
		if not bot:
			dlg.radio("r_caught")
		field.pop(plane.position + Vector2(0, -90), Loc.t("part_caught"), UIKit.GOLD, 52)
		Audio.play("sfx_part_catch", 1.0, 0.0)
	Juice.haptic(20)


func _tick_shots(delta: float) -> void:
	var pp := plane.position
	var keep: Array = []
	for sh in field.shots:
		if sh.get("dead", false):
			continue
		var flying := EnemyShots.step(sh, delta, pp, scroll_speed * delta if state == State.PLAY else 0.0)
		var p: Vector2 = sh["p"]
		if not flying:
			# a lobbed shot lands: it only hurts inside its target ring
			field.splat(p, Color(0.95, 0.4, 0.35))
			field.splat(p + Vector2(18, 6), Color(0.6, 0.85, 1.0) if str(sh["kind"]) == "waterbomb" else Color(1, 0.95, 0.75))
			Audio.play_gap("splat", 0.08, randf_range(0.9, 1.1), -6.0)
			if p.distance_to(pp) < float(sh["blast"]) + plane.radius() * 0.5:
				if _hit("water" if str(sh["kind"]) == "waterbomb" else "seed"):
					if state == State.LOSE:
						return
			continue
		if not EnemyShots.airborne_hit(sh):
			keep.append(sh)
			continue
		if p.distance_to(pp) < plane.radius() + float(sh["r"]) * 0.7:
			var k := str(sh["kind"])
			field.splat(p, Color(0.5, 0.8, 1.0) if k == "water" else Color(0.9, 0.9, 1.0))
			if _hit({"seed": "seed", "water": "water", "hail": "bolt"}.get(k, "seed" if EnemyShots.KINDS.has(k) else "boss")):
				if state == State.LOSE:
					return
				continue
		var margin := 400.0 if str(sh.get("mode", "")) == "boomerang" else 40.0
		if p.y < view.y + 40.0 and p.y > -margin and p.x > -margin and p.x < view.x + margin:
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


func _collect(delta: float, vacuum := false) -> void:
	var pp := plane.position
	var mag := 99999.0 if vacuum else plane.magnet()
	var keep: Array = []
	var got := 0
	for c in field.coins:
		var p: Vector2 = c["p"]
		var d := p.distance_to(pp)
		if d < mag:
			p = p.move_toward(pp, (1600.0 if vacuum else 1000.0) * delta)
			c["p"] = p
			d = p.distance_to(pp)
		if d < 34.0:
			got += int(c["v"])
		elif p.y < view.y + 40.0:
			keep.append(c)
	field.coins = keep
	if got > 0:
		bolts += got * FlightCfg.BOLT_VALUE
		Audio.play_gap("sfx_coin", 0.06, randf_range(1.0, 1.2), -12.0)


func _coin(p: Vector2, v: int = 1) -> void:
	var n := int(floor(float(v) * FlightCfg.LEVEL_BOLT_MULT + randf()))
	if n <= 0:
		return
	bolts_spawned += n
	field.add_coin(p, n)


# ================================================================== spawning ==

func _spawn(ev: Dictionary) -> void:
	var c := str(ev["type"])
	if bool(ev.get("teach", false)) or c == meta.get("new", ""):
		_announce(str(ev.get("teach_key", c)))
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
			Audio.play("sfx_slipper_whoosh", 1.0, -4.0)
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
		"swoop":
			var n := int(ev["n"])
			var path := str(ev["path"])
			var lane := rng.randf_range(140.0, view.x - 140.0)
			if path.begins_with("ambush"):
				# they come from BEHIND: warn first with arrows at the bottom edge
				var ax := 90.0 if path == "ambush_l" else view.x - 90.0
				for i in 3:
					field.pop(Vector2(ax, view.y - 120.0 - float(i) * 70.0), "^", UIKit.CORAL, 64)
				Audio.play("sfx_boss_alarm", 1.5, -10.0)
			for k in n:
				var fl := FlightFlyer.new()
				fl.setup(path, float(ev["hp"]), float(k) * 0.32, view, plane)
				fl.lane_x = lane
				fl.gun_interval = float(ev.get("gun", 0.0))
				fl.speed = float(ev.get("speed", 1.0))
				fl.peck_chance = clampf(0.1 + 0.012 * float(level), 0.1, 0.4)
				fl.shoot.connect(_on_enemy_shoot)
				fl.died.connect(_on_flyer_died)
				things.add_child(fl)
		"shield", "splitter", "thief":
			for k in int(ev.get("n", 1)):
				var x := rng.randf_range(130.0, view.x - 130.0) if int(ev.get("n", 1)) == 1 else view.x * (float(k) + 0.5) / float(ev["n"])
				var fo := _add_foe(c, float(ev["hp"]), Vector2(x, -90.0 - float(k) * 40.0))
				fo.gun_interval = float(ev.get("gun", 0.0))
				if c == "shield":
					fo.lid = float(ev["lid"])
					fo.lid_max = fo.lid
					fo.hold_y = rng.randf_range(230.0, 330.0) + float(k % 2) * 70.0
				elif c == "splitter":
					fo.hold_y = rng.randf_range(220.0, 300.0)
					fo.set_meta("chick_hp", float(ev["chick"]))
				elif c == "thief":
					var sx := -1.0 if rng.randf() < 0.5 else 1.0
					fo.position = Vector2(view.x * 0.5 + sx * (view.x * 0.5 + 70.0), 120.0)
					fo.hold_y = rng.randf_range(200.0, 280.0)
				fo.start_at(fo.position)
				if c == "thief":
					fo._to = Vector2(view.x * 0.5 + rng.randf_range(-160.0, 160.0), fo.hold_y)
		"turret":
			# ground guns: placed in a loose row across the map, scroll with it
			var nt := int(ev["n"])
			for k in nt:
				var fo := _add_foe("turret", float(ev["hp"]), Vector2(view.x * (float(k) + 0.5 + rng.randf_range(-0.2, 0.2)) / float(nt), -80.0 - float(k % 2) * 150.0))
				fo.gun_interval = float(ev["gun"])
				fo.gun_t = 1.0 + float(k) * 0.6
		"mine":
			for k in int(ev["n"]):
				_add_foe("mine", float(ev["hp"]), Vector2(rng.randf_range(90.0, view.x - 90.0), -70.0 - float(k) * rng.randf_range(110.0, 190.0)))
		"squad":
			_spawn_squad(ev)
			Audio.play("sfx_pigeon_squad", 1.0, -6.0)
			if not bot and DialogueBox.seen("pre_2"):
				dlg.radio("r_squad")
		"supply":
			var sp := FlightSupply.new()
			sp.setup(str(ev["loot"]), float(ev["hp"]))
			sp.position = Vector2(rng.randf_range(140.0, view.x - 140.0), -90.0)
			sp.opened.connect(_on_supply_opened)
			things.add_child(sp)
			if not bot:
				dlg.radio("r_crate")
			if not GameState.seen.has("supply"):
				GameState.seen["supply"] = true
				_banner(Loc.t("new_supply"), UIKit.GOLD)
		"wrench":
			var wr := LoosePart.new()
			wr.launch("wrench", 1, Vector2(rng.randf_range(120.0, view.x - 120.0), -60.0), view.y)
			world.add_child(wr)
			_loose.append(wr)
			if not bot:
				dlg.radio("r_wrench")


## A formation squad: they fly in, hold a shape, shoot (with wind-up),
## take turns diving at the plane, then leave if you didn't finish them.
func _spawn_squad(ev: Dictionary) -> void:
	var n := int(ev["n"])
	var shape := str(ev["shape"])
	var side := -1.0 if rng.randf() < 0.5 else 1.0
	var order: Array = range(n)
	order.shuffle()
	for k in n:
		var fl := FlightFlyer.new()
		fl.setup("squad", float(ev["hp"]) * (2.2 if k == 0 else 1.0), 0.0, view, plane)
		var off := float(k) - float(n - 1) * 0.5
		match shape:
			"v": fl.slot = Vector2(off * 74.0, -absf(off) * 46.0)
			"arc": fl.slot = Vector2(off * 78.0, absf(off) * absf(off) * 10.0 - 20.0)
			"rows": fl.slot = Vector2((float(k % 4) - 1.5) * 92.0, float(k / 4) * -84.0)
			_: fl.slot = Vector2(off * 80.0, 0.0)
		fl.leader = k == 0
		fl.hold_y = float(ev["y"])
		fl.hold_secs = float(ev["hold"])
		fl.gun_interval = float(ev["gun"]) * (0.8 if k == 0 else 1.0)
		fl.gun_t = 1.2 + float(k) * 0.37
		fl.pattern = str(ev["lead_pattern"]) if k == 0 else "aim"
		fl.burst2 = level >= 9
		var o: int = order.find(k)
		fl.dive_at = FlightFlyer.ENTER_SECS + 2.5 + float(o) * float(ev["dive_gap"]) if k != 0 else -1.0
		fl._from = Vector2(view.x * 0.5 + side * (view.x * 0.5 + 80.0), -40.0 - float(k) * 30.0) if shape != "rows" else Vector2(view.x * 0.5 + off * 60.0, -80.0 - float(k) * 20.0)
		fl.position = fl._from
		fl.delay = float(k) * 0.12
		fl.shoot.connect(_on_enemy_shoot)
		fl.died.connect(_on_flyer_died)
		things.add_child(fl)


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


func _add_foe(kind: String, hp: float, at: Vector2) -> FlightFoe:
	var fo := FlightFoe.new()
	fo.setup(kind, hp, view, plane, FlightCfg.world_of(level))
	fo.start_at(at)
	fo.shoot.connect(_on_enemy_shoot)
	fo.died.connect(_on_foe_died)
	fo.lid_off.connect(_on_lid_off)
	things.add_child(fo)
	return fo


func _on_lid_off(fo: FlightFoe) -> void:
	field.pop(fo.position + Vector2(0, 40), Loc.t("pop_clang"), Color(0.85, 0.9, 1.0), 40)
	fx.anim("fx_hit", fo.position + Vector2(0, 34), 90.0, 0.2)
	Juice.burst(fo.position + Vector2(0, 34), Color(0.8, 0.82, 0.88), 10, 260.0)


func _on_foe_died(fo: FlightFoe) -> void:
	_score(fo.kind, fo.position)
	_count_kill(fo.position, 2 if fo.kind != "chick" else 1)
	fx.anim("fx_hit", fo.position, 90.0, 0.2)
	match fo.kind:
		"splitter":
			fx.anim("fx_feathers", fo.position, 150.0, 0.55, Vector2(0, 100))
			Audio.play("sfx_pigeon_pop", 0.75, -2.0)
			for i in 3:
				var ch := _add_foe("chick", float(fo.get_meta("chick_hp", 0.8 * u)), fo.position)
				ch._v = Vector2.from_angle(-PI * 0.5 + (float(i) - 1.0) * 1.1) * 420.0
			_coin(fo.position, 2)
		"chick":
			fx.anim("fx_feathers", fo.position, 70.0, 0.4, Vector2(0, 90))
			Audio.play("sfx_pigeon_pop", 1.5, -8.0)
		"thief":
			fx.anim("fx_feathers", fo.position, 120.0, 0.5, Vector2(0, 110))
			Audio.play("sfx_chest_open", 1.2, -2.0)
			var back := fo.loot * 2 + 4
			for i in back:
				_coin(fo.position + Vector2(randf_range(-60, 60), randf_range(-50, 50)))
			if fo.loot > 0:
				field.pop(fo.position + Vector2(0, -50), Loc.t("pop_got_back"), UIKit.GOLD, 44)
		"turret":
			fx_top.boom(fo.position, 110.0)
			Audio.play("sfx_explosion_small", 0.9, -2.0)
			Juice.shake(0.2)
			_coin(fo.position, 3)
		"mine":
			Audio.play("sfx_balloon_pop", 0.8, 0.0)
			fx_top.boom(fo.position, 130.0)
			for i in 8:
				_on_enemy_shoot(fo.position, Vector2.DOWN.rotated(TAU * float(i) / 8.0) * 260.0, "seed", 1)
			# chain: everything close takes a big hit (pop mines next to a crowd)
			for th in things.get_children():
				var o := th as SquadThing
				if o == null or o == fo or not o.alive or not o.shootable or o is FlightSupply:
					continue
				if o.position.distance_to(fo.position) < 170.0:
					if o is PigeonFlock:
						(o as PigeonFlock).remove(mini(4, (o as PigeonFlock).count))
					else:
						o.hit(6.0 * u)
		_:
			fx.anim("fx_feathers", fo.position, 110.0, 0.5, Vector2(0, 120))
			Audio.play("sfx_pigeon_pop", randf_range(0.9, 1.1), -4.0)
			_coin(fo.position, 2)


func _on_foe_stole(fo: FlightFoe) -> void:
	var n := mini(bolts, 4 + level / 4)
	bolts -= n
	fo.loot = n
	Audio.play("sfx_crow_caw", 1.0, 0.0)
	Juice.shake(0.2)
	field.pop(plane.position + Vector2(0, -90), Loc.t("pop_stolen") if n > 0 else Loc.t("pop_empty"), UIKit.CORAL, 44)
	if not bot:
		dlg.radio("r_thief")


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
	if not bot:
		dlg.radio("r_" + key)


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

func _on_flyer_died(f: FlightFlyer) -> void:
	pigeons_shot += 1
	_score("flyer", f.position)
	fx.anim("fx_feathers", f.position, 110.0, 0.5, Vector2(0, 120))
	fx.anim("fx_hit", f.position, 70.0, 0.18)
	Audio.play("sfx_pigeon_pop", randf_range(0.9, 1.15), -6.0)
	_coin(f.position)
	_count_kill(f.position, 1)


func _on_supply_opened(at: Vector2, loot: String) -> void:
	_crates += 1
	_score("supply", at)
	Audio.play("sfx_chest_open", 1.1, -4.0)
	Juice.burst(at, Color(0.95, 0.85, 0.6), 18, 260.0)
	# a damaged plane is more likely to find a repair kit in a crate
	if plane.missing().size() >= 2 and rng.randf() < 0.6:
		_spawn_wrench(at)
		return
	_drop(at, loot)


## Points with a combo multiplier: chain kills within COMBO_WINDOW seconds.
func _score(what: String, at: Vector2, n: int = 1) -> void:
	for i in n:
		combo += 1
	combo_t = FlightCfg.COMBO_WINDOW
	best_combo = maxi(best_combo, combo)
	var mult := minf(1.0 + FlightCfg.COMBO_STEP * float(combo - 1), FlightCfg.COMBO_MAX_MULT)
	var pts := int(round(float(int(FlightCfg.PTS.get(what, 10)) * n) * mult))
	score += pts
	if pts >= 100:
		field.pop(at + Vector2(0, -30), "+" + Loc.num(pts), Color(0.85, 0.95, 1.0), 30)


## Every N kills a power cog pops out (so firepower grows through a level).
func _count_kill(at: Vector2, n: int) -> void:
	_kills_for_cog += n
	if _kills_for_cog >= 38:
		_kills_for_cog = 0
		_drop(at, "power")


func _on_shooed(n: int, at: Vector2) -> void:
	fx.anim("fx_feathers", at, 90.0 + 12.0 * float(mini(n, 4)), 0.5, Vector2(0, 110))
	_count_kill(at, n)
	_score("pigeon", at, n)
	pigeons_shot += n
	_pigeon_acc += float(n) * 0.5
	while _pigeon_acc >= 1.0:
		_pigeon_acc -= 1.0
		_coin(at + Vector2(randf_range(-30, 30), randf_range(-20, 20)))
	Audio.play("sfx_pigeon_pop", randf_range(0.9, 1.15), -6.0)
	if randf() < 0.12:
		Audio.play("coo", randf_range(1.2, 1.6), -14.0)


func _on_enemy_shoot(from: Vector2, vel: Vector2, kind: String, cost: int) -> void:
	if kind == "sight":
		field.add_sight(from, vel, float(cost) / 100.0)     # cost carries the warning time (centiseconds)
		Audio.play_gap("sfx_enemy_charge", 0.2, 1.4, -10.0)
		return
	# a lob's landing spot is on the ground and scrolls down while it flies:
	# aim that much higher, so it lands where the enemy aimed
	var kd: Dictionary = EnemyShots.KINDS.get(kind, {})
	if str(kd.get("mode", "")) == "lob":
		if state == State.PLAY:
			vel.y -= scroll_speed * float(kd["t"])
		var land := from + vel
		vel = Vector2(clampf(land.x, 50.0, view.x - 50.0), clampf(land.y, 200.0, view.y - 90.0)) - from
	var lob := str((EnemyShots.KINDS.get(kind, {}) as Dictionary).get("mode", "")) == "lob"
	field.add_shot(from, vel * (FlightCfg.HARD_SHOT if hard and not lob else 1.0), kind, cost)
	Audio.play_gap("sfx_enemy_shot", 0.09, randf_range(0.9, 1.15), -12.0)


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
	_score(e.kind, e.position)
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
	match e.kind:
		"bomber": _drop(e.position, "bomb" if rng.randf() < 0.5 else "power")
		"kite", "crow":
			if rng.randf() < 0.3:
				_drop(e.position, "power")
		"chest": _drop(e.position + Vector2(40, 0), "drone")
	if e.kind == "chest":
		Audio.play("sfx_chest_open", 1.0, -2.0)
	elif e.kind == "bomber" or e.kind == "kite":
		Audio.play("sfx_balloon_pop", randf_range(0.9, 1.1), -2.0)
		Juice.flash(Color(1.0, 0.9, 0.5), 0.15, 0.4)
		if rng.randf() < 0.5:
			var wr := LoosePart.new()
			wr.launch("wrench", 1, e.position, view.y)
			world.add_child(wr)
			_loose.append(wr)
	else:
		Audio.play("pop", randf_range(0.7, 1.0), -2.0)
	match e.kind:
		"crow":
			fx.anim("fx_feathers", e.position, 130.0, 0.5, Vector2(0, 120))
		"chest":
			fx.anim("fx_hit", e.position, 140.0, 0.25)
		_:
			fx.boom(e.position, 150.0 if e.kind in ["bomber", "ufo", "storm"] else 110.0)


func _on_hazard_destroyed(h: SquadHazard) -> void:
	fx.anim("fx_hit", h.position, 90.0, 0.2)
	if h.kind != "cow":
		_score(h.kind, h.position)
	match h.kind:
		"wall":
			Audio.play("pop", randf_range(0.9, 1.2), -4.0)
			field.pop(h.position, "POP!", UIKit.GOLD, 40)
		"cow":
			_cows += 1
			Audio.play("sfx_cow_moo", 1.0, 0.0)
			for k in 8:
				_coin(h.position + Vector2(randf_range(-50, 50), randf_range(-30, 30)), 2)
		"slipper":
			Audio.play("sfx_slipper_hit", randf_range(0.95, 1.1), -4.0)
			field.pop(h.position, Loc.t("thwack"), UIKit.GOLD, 36)
		"egg":
			Audio.play("splat", 1.4, -8.0)
			field.pop(h.position, Loc.t("omelette"), Color(1.0, 0.9, 0.4), 32)


# ===================================================================== boss ==

func _start_boss() -> void:
	state = State.BOSS
	var bk := str(meta["boss"])
	Audio.play_music("boss_" + bk)
	boss = SquadBoss.new()
	# lieutenants whose attacks keep you dodging more get less health (sim: ~35 s fights)
	var hp_k: float = {"scarecrow": 1.3, "hotair": 0.95, "lid": 1.35, "gnome": 1.25}.get(bk, 1.0)
	boss.setup(bk, FlightLevels.boss_hp(level, str(meta["role"])) * hp_k * (FlightCfg.HARD_HP if hard else 1.0), 1 + world_i * 2 + idx / 12, view.x, plane, 1)
	boss.mega = false
	boss.scale = Vector2.ONE if str(meta["role"]) != "lt" or bk != "king" else Vector2(0.85, 0.85)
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
	boss_bar.face = bk
	boss_name_lbl.text = Loc.t("boss_" + bk)
	_banner(Loc.t("boss_" + bk + "_intro"), UIKit.CORAL)
	Audio.play("sfx_boss_alarm", 1.0, 0.0)
	if bk == "mama":
		Audio.start_loop("sfx_washer_loop", -14.0)
	elif bk == "king":
		Audio.play("sfx_king_coo", 0.95, -2.0)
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
		"drill":
			# Sergeant Coo's whistle: three small squads dive in formation
			for i in 3:
				_spawn({"type": "swoop", "path": "dive", "n": 3, "hp": 1.0 * u, "gun": 0.0})
		"thief":
			var uf := _add_enemy("ufo", 10.0 * u)
			uf.steal_rate = 1.0
			uf.life = 6.0
			uf.position = at


func _on_boss_phase(_p: int) -> void:
	_banner(Loc.t("boss_angry"), UIKit.CORAL)
	Audio.play("sfx_king_angry" if boss != null and is_instance_valid(boss) and boss.kind == "king" else "sfx_boss_alarm", 1.0, 0.0)
	Juice.shake(0.8)
	Juice.flash(Color(1.0, 0.3, 0.3), 0.15, 0.4)
	if boss != null and is_instance_valid(boss):
		fx.boom(boss.position + Vector2(-60, 20), 140.0)
		fx.boom(boss.position + Vector2(70, -10), 120.0)


func _on_boss_defeated() -> void:
	_score("boss", boss.position)
	boss_bar.visible = false
	_banner(Loc.t("boss_down"), UIKit.GOLD)
	Audio.stop_loop("sfx_washer_loop")
	Audio.play("sfx_boss_defeat", 1.0, 0.0)
	Juice.shake(0.9)
	Juice.flash(Color(1, 1, 1), 0.2, 0.5)
	Juice.burst(boss.position, UIKit.GOLD, 30, 400.0)
	_boss_blowup(boss.position)
	for k in 14:
		_coin(boss.position + Vector2(randf_range(-140, 140), randf_range(-60, 60)), 2 + FlightCfg.BOSS_BOLTS / 14)
	_clear_threats(false)
	await get_tree().create_timer(1.8).timeout
	if not is_inside_tree() or state != State.BOSS:
		return
	_win()


## A chain of explosions across the boss, then one big one.
func _boss_blowup(at: Vector2) -> void:
	for k in 7:
		if not is_inside_tree():
			return
		fx.boom(at + Vector2(randf_range(-150, 150), randf_range(-90, 90)), randf_range(110, 170))
		Audio.play("pop", randf_range(0.6, 0.9), -4.0)
		Juice.shake(0.4)
		await get_tree().create_timer(0.14).timeout
	if is_inside_tree():
		fx.boom(at, 320.0)
		Juice.shake(1.0)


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

## Normal levels end at a FINISH LINE painted into the world's ground
## (finish_w<N>, task 36; a drawn chequered line until it arrives). The
## ground sprints up until the line sits in the upper half, then the picture
## STOPS; the plane keeps flying, crosses the line and leaves through the top
## of the screen; confetti; then the results.
var _fin_stop := 0.0             # screen y where the line comes to rest
var _fin_leave := false
var _fin_vy := 0.0


func _finish_run() -> void:
	state = State.WIN
	_gate = FinishGate.new()
	_gate.world = world_i
	var painted := sky.plant_finish("finish_w%d" % world_i)
	_gate.painted = not is_nan(painted)
	_gate.position = Vector2(view.x * 0.5, painted if _gate.painted else -120.0)
	world.add_child(_gate)
	world.move_child(_gate, 0)
	_fin_stop = view.y * 0.42
	_fin_leave = false
	_fin_vy = 0.0
	Audio.play("whistle", 1.2, -6.0)


func _tick_finish(delta: float) -> void:
	var gap := _fin_stop - _gate.position.y
	if gap > 0.5:
		# sprint: fast while far, easing into a full stop on the mark
		var v := clampf(gap * 2.2, 60.0, scroll_speed * 3.0)
		var dy := minf(v * delta, gap)
		_gate.position.y += dy
		sky.scroll(dy)
		for th in things.get_children():
			(th as Node2D).position.y += dy
	plane.position.x = lerpf(plane.position.x, view.x * 0.5, clampf(delta * 3.0, 0.0, 1.0))
	_collect(delta, true)            # every bolt left on screen flies home
	if not _fin_leave:
		plane.position.y = lerpf(plane.position.y, view.y * 0.74, clampf(delta * 2.0, 0.0, 1.0))
		target = plane.position
		if gap <= 0.5:
			_fin_leave = true
			Audio.play("sfx_baron_flyby", 1.3, -6.0)
		return
	# the picture stands still; the plane flies on and out of the frame
	_fin_vy = minf(_fin_vy + 1500.0 * delta, 1300.0)
	plane.position.y -= _fin_vy * delta
	target = plane.position
	if plane.position.y < _gate.position.y and not _gate.crossed:
		_gate.crossed = true
		_banner(Loc.t("finish"), UIKit.GOLD)
		Audio.play("ui_win_sting", 1.2, -8.0)
		Juice.haptic(40)
		var cols := [Color(0.93, 0.24, 0.2), UIKit.GOLD, Color(0.3, 0.7, 0.95), UIKit.GREEN]
		for i in 8:
			Juice.burst(Vector2(view.x * (0.08 + 0.84 * float(i) / 7.0), _gate.position.y + 30.0), cols[i % 4], 16, 380.0)
	if plane.position.y < -260.0:
		_gate.used = true
		await get_tree().create_timer(0.7).timeout
		if is_inside_tree() and state == State.WIN:
			_win()


## Halfway through the level a pit-stop balloon drifts in. Touch it: one
## missing part is fixed and the bolts you carry are banked (kept in full
## even if you crash later). Easy to reach, never in the middle of a wave.
func _tick_pit(dy: float) -> void:
	if _pit_done:
		return
	if _pit == null:
		if dist < plan_len * 0.5:
			return
		_pit = FinishGate.new()
		_pit.mode = "pit"
		_pit.position = Vector2(rng.randf_range(200.0, view.x - 200.0), -170.0)
		_pit.z_index = 15
		world.add_child(_pit)
		Audio.play("whistle", 1.5, -8.0)
		return
	_pit.position.y += dy * 0.75
	if not _pit.used and _pit.position.distance_to(plane.position) < 130.0:
		_pit.used = true
		var miss := plane.missing()
		if not miss.is_empty():
			plane.attach(str(miss[0]))
		_banked = bolts
		field.pop(plane.position + Vector2(0, -110), Loc.t("pit_stop"), UIKit.GREEN, 40)
		Audio.play("sfx_repair_wrench", 1.0, -2.0)
		Juice.burst(_pit.position, UIKit.GOLD, 18, 300.0)
		Juice.haptic(25)
	if _pit.position.y > view.y + 220.0:
		_pit.queue_free()
		_pit = null
		_pit_done = true


func _checkpoint() -> void:
	_banner(Loc.t("checkpoint"), UIKit.GREEN)
	Audio.play("whistle", 0.8, -4.0)
	state = State.WIN
	await get_tree().create_timer(1.0).timeout
	if is_inside_tree():
		_win()


func _win() -> void:
	state = State.WIN
	if not bot:
		Analytics.level_win(level, score)
	field.pies.clear()
	var medals := 1
	if bolts_spawned > 0 and float(bolts) >= FlightCfg.BOLT_MEDAL * float(bolts_spawned):
		medals |= 2
	if plane.intact():
		medals |= 4
	var streak := GameState.streak_mult(GameState.win_streak + 1)
	var base := bolts + FlightCfg.WIN_BONUS + FlightCfg.WIN_BONUS_GROWTH * level
	var total := int(round(float(base) * streak * (FlightCfg.HARD_PAY if hard else 1.0)))
	total = int(round(float(total) * LiveOps.event_mult()))      # calendar event bonus
	var role := str(meta.get("role", ""))
	var bounty := FlightCfg.first_bounty(level, role) if level >= GameState.level else 0
	total += bounty
	var gears_won := FlightCfg.first_gears(level, role) if level >= GameState.level else 0
	if hard:
		# every NEW hard medal pays gears
		var had := GameState.medal_mask(level, true)
		gears_won += FlightCfg.HARD_GEARS * _bits(medals & ~had)
	if gears_won > 0 and not bot:
		GameState.add_gears(gears_won)
	var best := int(GameState.best_scores.get(str(level), 0))
	_res = {"win": true, "total": total, "medals": medals, "stars": _bits(medals), "bounty": bounty,
		"ad_mult": FlightCfg.BOSS_AD_MULT if role != "" else FlightCfg.DOUBLE_MULT,
		"score": score, "best": best, "record": score > best, "combo": best_combo,
		"streak": GameState.win_streak + 1, "streak_mult": streak, "gears": gears_won, "hard": hard}
	Audio.play("ui_win_sting", 1.0, 0.0)
	var post := "post_%d" % level
	if level >= FlightCfg.WORLDS * FlightCfg.LEVELS_PER_WORLD and not DialogueBox.seen("ending"):
		post = "ending"
	var cs_post: Array = CS_POST.get(level, [])
	if not bot and not cs_post.is_empty() and not CutscenePlayer.seen(str(cs_post[0])):
		DialogueBox.mark(post)
		await get_tree().create_timer(0.9).timeout
		if is_inside_tree():
			_play_chain(cs_post, _show_results)
		return
	if not bot and Story.has_beat(post) and not DialogueBox.seen(post):
		await get_tree().create_timer(0.9).timeout
		if is_inside_tree():
			dlg.play(post, _show_results)
		return
	_show_results()


func _play_level_music() -> void:
	# boss levels keep the calm track (index 1) so the boss music lands as a change
	var has_boss := str(meta.get("boss", "")) != "" and str(meta.get("role", "")) != ""
	Audio.play_music("game_w%d" % (world_i + 1), 1 if has_boss else level)


func _play_chain(ids: Array, done: Callable) -> void:
	if ids.is_empty():
		done.call()
		return
	var rest := ids.slice(1)
	CutscenePlayer.play_once(self, str(ids[0]), func() -> void: _play_chain(rest, done), world_i)


static func _bits(m: int) -> int:
	var n := 0
	for b in 3:
		if (m & (1 << b)) != 0:
			n += 1
	return n


func _lose() -> void:
	state = State.LOSE
	if not bot:
		Analytics.level_fail(level, score)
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
	fx_top.boom(plane.position, 220.0)
	Audio.play("sfx_crash", 1.0, 0.0)
	for k in 10:
		fx.smoke(plane.position + Vector2(randf_range(-30, 30), randf_range(-30, 30)), true)
	power = maxi(1, power - 2)
	var total := _banked + int(round(float(bolts - _banked) * FlightCfg.LOSE_KEEP))
	_res = {"win": false, "total": total, "medals": 0, "stars": 0, "streak": 0, "lost_streak": GameState.win_streak,
		"score": score, "best": int(GameState.best_scores.get(str(level), 0)), "record": false, "combo": best_combo}
	Audio.play("ui_lose_sting", 1.0, 0.0)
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
	GameState.report_stat("catches", parts_caught)
	GameState.report_stat("combo", best_combo)
	GameState.report_stat("cows", _cows)
	GameState.report_stat("crates", _crates)
	if bool(_res["win"]):
		GameState.report_stat("levels", 1)
		if str(meta["boss"]) != "":
			GameState.report_stat("bosses", 1)
		if level >= GameState.level:
			GameState.level = level + 1
			GameState.play_level = -1
		else:
			GameState.play_level = level + 1      # replaying: "next" goes to the following level
		GameState.best_level = maxi(GameState.best_level, GameState.level)
		GameState.win_streak += 1
		if int(_res.get("score", 0)) > int(GameState.best_scores.get(str(level), 0)):
			GameState.best_scores[str(level)] = int(_res["score"])
		var gained := GameState.add_medals(level, int(_res["medals"]) << (3 if hard else 0))
		if GameState.play_level >= GameState.level or GameState.play_level < 0:
			GameState.play_hard = false          # the frontier is always played on normal first
		GameState.report_stat("medals", gained)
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
	Audio.play("sfx_repair_wrench", 0.9, 0.0)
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
	level_lbl = UIKit.label(wname + "  ·  " + Loc.f("level_short", [idx]), 22)
	level_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_lbl.clip_text = true
	level_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UIKit.span_top(level_lbl, 24, 30, 205)
	hud.add_child(level_lbl)

	progress_bg = KitBar.new()
	UIKit.span_center(progress_bg, 54, KitBar.height_for("level", 290.0), 290)
	hud.add_child(progress_bg)
	_marks = Control.new()
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_bg.add_child(_marks)
	UIKit.fill_parent(_marks)
	_marks.draw.connect(_draw_progress_marks)

	boss_bar = KitBar.new()
	boss_bar.mode = "boss"
	boss_bar.ratio = 1.0
	UIKit.span_center(boss_bar, 118, KitBar.height_for("boss", 580.0), 580)
	boss_bar.visible = false
	hud.add_child(boss_bar)
	boss_name_lbl = UIKit.label("", 20)
	boss_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	boss_bar.add_child(boss_name_lbl)
	var bg: Rect2 = KitBar.ART["boss"]["groove"]
	boss_name_lbl.anchor_left = bg.position.x
	boss_name_lbl.anchor_right = bg.end.x
	boss_name_lbl.anchor_top = bg.position.y - 0.08
	boss_name_lbl.anchor_bottom = bg.end.y + 0.08

	score_lbl = UIKit.label("0", 24, Color(0.9, 0.95, 1.0))
	score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIKit.span_top(score_lbl, 92, 30, 250)
	hud.add_child(score_lbl)
	combo_lbl = UIKit.title("", 26, UIKit.ORANGE)
	combo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIKit.span_top(combo_lbl, 122, 36, 200)
	hud.add_child(combo_lbl)

	aura = BombAura.new()
	aura.plane = plane
	world.add_child(aura)

	parts_ui = PartsGauge.new()
	parts_ui.plane = plane
	UIKit.corner(parts_ui, "bl", 132, 132, 14, 20)
	hud.add_child(parts_ui)

	weapon_ui = WeaponChip.new()
	weapon_ui.game = self
	UIKit.corner(weapon_ui, "br", 250, 78, 14, 150)
	hud.add_child(weapon_ui)
	# the popcorn bomb: its own glossy badge as a round button, the count on a tag
	bomb_btn = Button.new()
	bomb_btn.focus_mode = Control.FOCUS_NONE
	for st: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var bs: StyleBox = UIKit.kit_box("pickup_bomb", 0.0, 0.0, Vector4.ZERO)
		if bs == null or st == "focus":
			bs = StyleBoxEmpty.new() if st == "focus" else UIKit.candy(UIKit.CORAL, st == "pressed")
		elif st == "pressed":
			(bs as StyleBoxTexture).modulate_color = Color(0.8, 0.8, 0.8)
		bomb_btn.add_theme_stylebox_override(st, bs)
	UIKit.corner(bomb_btn, "br", 108, 108, 18, 26)
	bomb_btn.pressed.connect(use_bomb)
	bomb_lbl = UIKit.label("", 30, Color.WHITE)
	bomb_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bomb_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bomb_lbl.layout_direction = Control.LAYOUT_DIRECTION_LTR
	bomb_btn.add_child(bomb_lbl)
	UIKit.pin(bomb_lbl, "br", 60, 40, -8, -8)
	hud.add_child(bomb_btn)
	_update_arsenal_ui()

	banner_lbl = UIKit.title("", 50)
	banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UIKit.span_top(banner_lbl, 300, 150, 30)
	banner_lbl.modulate.a = 0.0
	hud.add_child(banner_lbl)

	hint = VBoxContainer.new()
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.alignment = BoxContainer.ALIGNMENT_CENTER
	UIKit.span_bottom(hint, 240, 150)
	hud.add_child(hint)
	var hl := UIKit.label(Loc.t("drag_hint"), 30)
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_child(hl)
	var tip := UIKit.small(Loc.t("leg_%d_sub" % world_i) if idx == 1 else Loc.pick("loading_tips"), 22, Color(1, 1, 1, 0.8))
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_child(tip)

	_build_pause()


func _update_arsenal_ui() -> void:
	if bomb_btn == null:
		return
	bomb_lbl.text = "×" + Loc.digits(str(bombs))
	bomb_btn.disabled = bombs <= 0
	bomb_btn.modulate.a = 1.0 if bombs > 0 else 0.45
	if aura != null:
		aura.bombs = bombs
	weapon_ui.queue_redraw()


func _update_hud() -> void:
	coins_lbl.text = Loc.num(bolts)
	score_lbl.text = Loc.num(score)
	if combo >= 5:
		var m := minf(1.0 + FlightCfg.COMBO_STEP * float(combo - 1), FlightCfg.COMBO_MAX_MULT)
		combo_lbl.text = Loc.f("combo_x", [combo]) + "  ×" + Loc.digits("%.1f" % m)
		combo_lbl.modulate.a = clampf(combo_t / 0.6, 0.3, 1.0)
	else:
		combo_lbl.text = ""
	var p := clampf(dist / plan_len, 0.0, 1.0)
	if state == State.BOSS:
		p = 1.0
	progress_bg.ratio = p
	_marks.queue_redraw()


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


## Marks on the level bar: the pit stop at half way and a chequered flag at
## the end (a crown for boss levels).
func _draw_progress_marks() -> void:
	var w := _marks.size.x
	var h := _marks.size.y
	var ink := FinishGate.INK
	var gr := progress_bg.groove()
	var pit := Vector2(gr.get_center().x, h * 0.5)
	_marks.draw_circle(pit, 10.0, ink)
	_marks.draw_circle(pit, 7.0, UIKit.GREEN if (_pit_done or (_pit != null and _pit.used)) else Color(1.0, 0.8, 0.25))
	var fx0 := w - 16.0
	_marks.draw_line(Vector2(fx0, h * 0.5), Vector2(fx0, -16.0), ink, 3.0)
	if str(meta.get("boss", "")) != "":
		_marks.draw_colored_polygon(PackedVector2Array([Vector2(fx0 + 2, -16), Vector2(fx0 + 26, -16), Vector2(fx0 + 22, -2), Vector2(fx0 + 2, -2)]), UIKit.CORAL)
		return
	for i in 4:
		for j in 2:
			var c := Color(0.98, 0.95, 0.88) if (i + j) % 2 == 0 else Color(0.16, 0.17, 0.22)
			_marks.draw_rect(Rect2(fx0 + 1.5 + i * 6.0, -16.0 + j * 7.0, 6.0, 7.0), c)


# ============================================================ gun effects ==

## Damage with the gun's type against the enemy's family, then the gun's
## side effect (push, wet, glue, burn, splash, stun, crit).
func _hit_with(s: SquadThing, b: Dictionary, at: Vector2) -> bool:
	var k := str(b["k"])
	var wd: Dictionary = FlightCfg.WEAPONS.get(k, {})
	var dtype := str(wd.get("dtype", "kinetic"))
	var fxd: Dictionary = FlightCfg.GUN_FX.get(k, {})
	var fk := FlightCfg.gun_lv_fx(k) if wd.size() > 0 else 1.0
	var st: Dictionary = _st.get(s.get_instance_id(), {})
	var mult := FlightCfg.vs(dtype, s.kind)
	if dtype == "electric" and float(st.get("wet", 0.0)) > 0.0:
		mult *= FlightCfg.WET_SHOCK
	if fxd.has("crit") and randf() < float(fxd["crit"]) * fk:
		mult *= 2.0
		field.pop(at + Vector2(0, -30), "!", UIKit.GOLD, 34)
	var dmg := float(b["dmg"]) * mult
	var took: bool = s.hit(dmg)
	if not took or s == boss or not s.alive:
		return took
	var eff := {}
	if fxd.has("push"):
		eff["kb"] = float(st.get("kb", 0.0)) + float(fxd["push"]) * fk
	if fxd.has("wet"):
		eff["wet"] = float(fxd["wet"])
	if fxd.has("slow"):
		eff["slow"] = float(fxd["slow"])
		eff["slow_t"] = float(fxd["slow_t"]) * fk
	if fxd.has("burn"):
		eff["burn_t"] = float(fxd["burn_t"])
		eff["burn_dps"] = maxf(float(st.get("burn_dps", 0.0)) * 0.5, 0.0) + dmg * float(fxd["burn"]) * fk / float(fxd["burn_t"])
	if fxd.has("stun") and randf() < float(fxd["stun_p"]) * fk:
		eff["stun"] = float(fxd["stun"])
	if fxd.has("splash"):
		_splash(s, at, dmg * float(fxd["splash_k"]) * fk, float(fxd["splash"]), dtype, fxd)
	if not eff.is_empty():
		_add_status(s, eff)
	return took


func _add_status(s: SquadThing, eff: Dictionary) -> void:
	var id := s.get_instance_id()
	var st: Dictionary = _st.get(id, {"node": s, "acc": 0.0, "burn_tick": 0.0})
	for key in eff:
		if key == "kb" or key == "burn_dps":
			st[key] = eff[key]
		elif key == "slow":
			st["slow"] = minf(float(st.get("slow", 1.0)), float(eff["slow"]))
		else:
			st[key] = maxf(float(st.get(key, 0.0)), float(eff[key]))
	_st[id] = st
	if _stfx == null:
		_stfx = Node2D.new()
		_stfx.z_index = 18
		_stfx.draw.connect(_draw_status)
		world.add_child(_stfx)


## Runs for every enemy before it moves this frame. Stun freezes it, glue
## lets it move only on some frames, burn ticks damage, push shoves it up.
func _tick_status(s: SquadThing, delta: float) -> void:
	var id := s.get_instance_id()
	if not _st.has(id):
		return
	var st: Dictionary = _st[id]
	if not s.alive:
		_st.erase(id)
		return
	var run := true
	if float(st.get("stun", 0.0)) > 0.0:
		st["stun"] = float(st["stun"]) - delta
		run = false
	elif float(st.get("slow_t", 0.0)) > 0.0:
		st["slow_t"] = float(st["slow_t"]) - delta
		st["acc"] = float(st["acc"]) + float(st.get("slow", 1.0))
		run = float(st["acc"]) >= 1.0
		if run:
			st["acc"] = float(st["acc"]) - 1.0
		if float(st["slow_t"]) <= 0.0:
			st["slow"] = 1.0
	s.set_process(run)
	if float(st.get("burn_t", 0.0)) > 0.0:
		st["burn_t"] = float(st["burn_t"]) - delta
		st["burn_tick"] = float(st["burn_tick"]) + delta
		if float(st["burn_tick"]) >= 0.25:
			st["burn_tick"] = 0.0
			s.hit(float(st["burn_dps"]) * 0.25)
	if float(st.get("wet", 0.0)) > 0.0:
		st["wet"] = float(st["wet"]) - delta
	var kb := float(st.get("kb", 0.0))
	if kb > 0.5:
		var step := kb * minf(1.0, delta * 12.0)
		s.position.y -= step
		st["kb"] = kb - step
	if float(st.get("stun", 0.0)) <= 0.0 and float(st.get("slow_t", 0.0)) <= 0.0 and float(st.get("burn_t", 0.0)) <= 0.0 \
			and float(st.get("wet", 0.0)) <= 0.0 and float(st.get("kb", 0.0)) <= 0.5:
		s.set_process(true)
		_st.erase(id)
	if _stfx != null:
		_stfx.queue_redraw()


## Water balloon: the splash hurts and soaks everything around the hit.
func _splash(center: SquadThing, at: Vector2, dmg: float, r: float, dtype: String, fxd: Dictionary) -> void:
	field.splat(at, Color(1.0, 0.55, 0.8))
	for i in 6:
		field.splat(at + Vector2.from_angle(TAU * float(i) / 6.0) * r * 0.5, Color(0.6, 0.85, 1.0))
	for th in things.get_children():
		var o := th as SquadThing
		if o == null or o == center or not o.alive or not o.shootable:
			continue
		if o.position.distance_to(at) < r:
			if o.hit(dmg * FlightCfg.vs(dtype, o.kind)) and fxd.has("wet"):
				_add_status(o, {"wet": float(fxd["wet"])})


## Tennis ball: after a hit it hops to the nearest foe it has not hit yet.
func _bounce(b: Dictionary, from: SquadThing, targets: Array) -> bool:
	var hits: Dictionary = b.get("hits", {})
	var best: Node2D = null
	var bd := 420.0
	for o in targets:
		if not is_instance_valid(o) or o == from or not o.alive or hits.has(o.get_instance_id()):
			continue
		var d := (o as Node2D).position.distance_to(from.position)
		if d < bd:
			bd = d
			best = o
	if best == null:
		return false
	var v: Vector2 = b["v"]
	b["v"] = (best.position - from.position).normalized() * v.length()
	b["bounce"] = int(b["bounce"]) - 1
	b["life"] = 1.2
	return true


## Little marks on enemies with an effect on them.
func _draw_status() -> void:
	var tt := _play_t
	for id in _st.keys():
		var st: Dictionary = _st[id]
		var nv: Variant = st.get("node")
		if not is_instance_valid(nv):
			_st.erase(id)
			continue
		var p := (nv as Node2D).position
		# painted sticker marks (GPT pack 31), side by side above the enemy
		var marks: Array = []
		for pair in [["wet", "status_wet"], ["slow_t", "status_glue"], ["burn_t", "status_burn"], ["stun", "status_stun"]]:
			if float(st.get(pair[0], 0.0)) > 0.0 and Art.has(pair[1]):
				marks.append(pair[1])
		if not marks.is_empty():
			for mi in marks.size():
				var mp := p + Vector2((float(mi) - 0.5 * float(marks.size() - 1)) * 36.0, -58.0 + sin(tt * 4.0 + float(mi)) * 3.0)
				Art.draw_centered(_stfx, str(marks[mi]), mp, 34.0)
			continue
		if float(st.get("wet", 0.0)) > 0.0:
			for i in 3:
				var ph := fmod(tt * 1.6 + float(i) * 0.33, 1.0)
				var dp := p + Vector2((float(i) - 1.0) * 18.0, 10.0 + ph * 34.0)
				_stfx.draw_circle(dp, 5.0, Color(0.15, 0.3, 0.6, 0.8 * (1.0 - ph)))
				_stfx.draw_circle(dp, 3.5, Color(0.55, 0.85, 1.0, 1.0 - ph))
		if float(st.get("slow_t", 0.0)) > 0.0:
			for i in 2:
				var gx := (float(i) - 0.5) * 30.0
				var len := 12.0 + 6.0 * sin(tt * 3.0 + float(i))
				_stfx.draw_line(p + Vector2(gx, 14.0), p + Vector2(gx, 14.0 + len), Color(1.0, 0.85, 0.45, 0.95), 6.0)
				_stfx.draw_circle(p + Vector2(gx, 14.0 + len), 5.0, Color(1.0, 0.85, 0.45))
		if float(st.get("burn_t", 0.0)) > 0.0:
			for i in 3:
				var fl := 0.7 + 0.3 * sin(tt * 18.0 + float(i) * 2.0)
				var fp := p + Vector2((float(i) - 1.0) * 16.0, -16.0)
				_stfx.draw_colored_polygon(PackedVector2Array([fp + Vector2(-7, 0), fp + Vector2(7, 0), fp + Vector2(0, -22.0 * fl)]), Color(1.0, 0.45, 0.15, 0.9))
				_stfx.draw_colored_polygon(PackedVector2Array([fp + Vector2(-3.5, 0), fp + Vector2(3.5, 0), fp + Vector2(0, -12.0 * fl)]), Color(1.0, 0.9, 0.4))
		if float(st.get("stun", 0.0)) > 0.0:
			for i in 3:
				var a := tt * 5.0 + TAU * float(i) / 3.0
				var sp := p + Vector2(cos(a) * 26.0, -40.0 + sin(a) * 8.0)
				_stfx.draw_circle(sp, 5.5, Color(0.106, 0.149, 0.286))
				_stfx.draw_circle(sp, 4.0, Color(1.0, 0.92, 0.4))

