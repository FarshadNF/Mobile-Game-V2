extends Node2D
## SKY HARBOR — core run loop.
##
##   hold to charge -> release to launch -> hold to climb / release to dive
##   -> dodge hazards, grab coins -> land on the runway to refuel and advance
##
## One continuous run: every safe landing pushes you into a new stage (new
## biome, higher difficulty) without stopping. Crashing ends the run.

enum State { READY, CHARGING, FLYING, LANDING, ENDED }

const PLANE_SCREEN_X := 205.0
const PICKUP_RADIUS := 44.0

# ------------------------------------------------------------- layout ------
var view := Vector2(720, 1280)
var ground_y := 1130.0
var play_top := 96.0
var play_bottom := 1090.0

# --------------------------------------------------------------- nodes -----
var cam: Camera2D
var world: Node2D
var backdrop_layer: CanvasLayer
var backdrop: Backdrop
var plane: PlayerPlane
var runway: Runway
var launcher: Launcher

var hud_layer: CanvasLayer
var hud_root: Control
var coins_lbl: Label
var dist_lbl: Label
var stage_lbl: Label
var combo_lbl: Label
var fuel_fill: ColorRect
var fuel_bar_panel: Panel
var hint_lbl: Label
var charge_wrap: Control
var charge_fill: ColorRect
var banner_lbl: Label
var results: Control
var res_title: Label
var res_body: Label
var res_coins: Label
var revive_btn: Button
var pause_menu: Control

# --------------------------------------------------------------- state -----
var state: State = State.READY
var charge := 0.0
var charging := false

var obstacles: Array = []
var pickups: Array = []

var stage := 1
var tough := 1.0
var theme: Dictionary = {}
var stage_len := 5400.0
var stage_start_x := 0.0
var runway_x := 0.0
var spawn_x := 0.0

var run_start_x := 0.0
var coins_run := 0
var landings := 0
var combo := 0
var combo_t := 0.0
var max_combo := 0
var near_misses := 0
var magnet_t := 0.0
var x2_t := 0.0
var elapsed := 0.0
var revives := 0
var _last_dist_text := ""


func _ready() -> void:
	view = get_viewport_rect().size
	ground_y = view.y - ConfigBalance.GROUND_H
	play_top = ConfigBalance.SKY_TOP
	play_bottom = ground_y - 40.0

	theme = ConfigBalance.theme_for(1)
	_build_backdrop()
	_build_world()
	_build_plane()
	_build_hud()

	run_start_x = plane.position.x
	_begin_stage(1, true)

	Juice.bind(world, cam)
	Audio.play("click", 1.0, -6.0)


func _exit_tree() -> void:
	Juice.unbind()


# ================================================================ build =====

func _build_backdrop() -> void:
	backdrop_layer = CanvasLayer.new()
	backdrop_layer.layer = -10
	add_child(backdrop_layer)
	backdrop = Backdrop.new()
	backdrop_layer.add_child(backdrop)
	backdrop.setup(theme, ground_y, view)


func _build_world() -> void:
	world = Node2D.new()
	add_child(world)

	cam = Camera2D.new()
	cam.position = Vector2(PLANE_SCREEN_X + view.x * 0.5, view.y * 0.5)
	add_child(cam)
	cam.make_current()

	launcher = Launcher.new()
	world.add_child(launcher)
	launcher.setup(96.0, ground_y)

	runway = Runway.new()
	world.add_child(runway)


func _build_plane() -> void:
	plane = PlayerPlane.new()
	plane.configure(
		GameState.plane_speed(), GameState.plane_fuel(), GameState.plane_lift(),
		GameState.plane_color(), GameState.plane_accent(), GameState.plane_is_jet(),
		play_top, play_bottom
	)
	plane.position = Vector2(186.0, ground_y - 84.0)
	world.add_child(plane)
	plane.crashed.connect(_on_plane_crashed)


# ================================================================ stages ====

func _begin_stage(p_stage: int, first: bool) -> void:
	stage = p_stage
	tough = 1.0 + minf(1.45, float(stage - 1) * 0.085)
	theme = ConfigBalance.theme_for(stage)
	stage_len = ConfigBalance.stage_length(stage)

	if first:
		stage_start_x = plane.position.x
	else:
		stage_start_x = runway.position.x + runway.length

	runway_x = stage_start_x + stage_len
	runway.setup(runway_x, ground_y, ConfigBalance.RUNWAY_LEN)
	spawn_x = maxf(spawn_x, stage_start_x + 640.0)

	backdrop.setup(theme, ground_y, view)
	stage_lbl.text = "STAGE %d  ·  %s" % [stage, str(theme["name"])]


func _next_stage() -> void:
	stage += 1
	landings += 1
	if stage > GameState.stage:
		GameState.stage = stage
		GameState.best_stage = stage
	GameState.total_landings += 1
	GameState.save_game()
	_begin_stage(stage, false)
	plane.position.y = play_bottom - 2.0
	plane.launch(0.45)
	plane.grant_invuln(1.2)
	state = State.FLYING
	_banner("STAGE %d" % stage, UIKit.CYAN)


# ================================================================= input ====

func _unhandled_input(event: InputEvent) -> void:
	if state == State.ENDED or state == State.LANDING:
		return
	var pressed := false
	var released := false
	if event is InputEventScreenTouch:
		pressed = event.pressed
		released = not event.pressed
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = event.pressed
		released = not event.pressed
	elif event is InputEventKey and event.keycode == KEY_SPACE and event.pressed and not event.echo:
		pressed = true
	elif event is InputEventKey and event.keycode == KEY_SPACE and not event.pressed:
		released = true
	else:
		return

	if pressed:
		if state == State.READY:
			state = State.CHARGING
			charging = true
			charge = 0.0
			charge_wrap.visible = true
			hint_lbl.text = "RELEASE TO LAUNCH"
		elif state == State.CHARGING:
			charging = true
		elif state == State.FLYING:
			plane.input_held = true
	elif released:
		if state == State.CHARGING and charging:
			charging = false
			_launch()
		elif state == State.FLYING:
			plane.input_held = false


func _launch() -> void:
	launcher.fire()
	plane.launch(charge)
	state = State.FLYING
	charge_wrap.visible = false
	hint_lbl.text = "HOLD TO CLIMB  ·  RELEASE TO DIVE"
	Audio.play("launch", 1.0 + charge * 0.15, -3.0)
	Juice.haptic(24)
	var tw := create_tween()
	tw.tween_property(hint_lbl, "modulate:a", 0.0, 0.6).set_delay(2.6)


# ================================================================= update ===

func _process(delta: float) -> void:
	if state == State.CHARGING:
		charge = minf(1.0, charge + delta / ConfigBalance.CHARGE_TIME)
		launcher.set_charge(charge)
		charge_fill.size.x = maxf(0.0, charge * (charge_wrap.size.x - 6.0))

	if state == State.FLYING:
		elapsed += delta
		_tick_powerups(delta)
		_tick_combo(delta)
		_spawn_until(plane.position.x + view.x + 520.0)
		_despawn_behind()

	_update_camera()
	backdrop.update_scroll(cam.position.x, delta)
	_update_hud()


func _update_camera() -> void:
	cam.position.x = plane.position.x + view.x * 0.5 - PLANE_SCREEN_X
	cam.position.y = view.y * 0.5


func _tick_powerups(delta: float) -> void:
	if magnet_t > 0.0:
		magnet_t = maxf(0.0, magnet_t - delta)
	if x2_t > 0.0:
		x2_t = maxf(0.0, x2_t - delta)


func _tick_combo(delta: float) -> void:
	if combo > 0:
		combo_t = maxf(0.0, combo_t - delta)
		if combo_t <= 0.0:
			combo = 0
			combo_lbl.visible = false


# ================================================================ spawner ===

func _spawn_until(limit_x: float) -> void:
	var guard := 0
	while spawn_x < limit_x and spawn_x < runway_x - 360.0 and guard < 12:
		guard += 1
		_spawn_wave(spawn_x)
		var gap := randf_range(290.0, 480.0) / maxf(tough, 0.6)
		spawn_x += gap


func _spawn_wave(x: float) -> void:
	var roll := randf()
	if roll < 0.46:
		_spawn_coins(x)
	elif roll < 0.86:
		_spawn_obstacles(x)
		if randf() < 0.55:
			_spawn_coins(x + randf_range(170.0, 320.0))
	else:
		_spawn_powerup(x)


func _spawn_obstacles(x: float) -> void:
	var kinds: Array = theme["kinds"]
	# Gates are the bread and butter of the run: two hazards leaving a gap the
	# player has to thread. Everything else is garnish.
	if randf() < 0.55:
		_spawn_gate(x, kinds)
		return

	var count := 1
	if tough > 1.25 and randf() < 0.45:
		count = 2
	if tough > 1.95 and randf() < 0.28:
		count = 3
	for i in count:
		var kname: String = str(kinds[randi() % kinds.size()])
		var y := randf_range(play_top + 80.0, play_bottom - 70.0)
		var ox := x + float(i) * 165.0
		if kname == "meteor":
			y = play_top + randf_range(0.0, 140.0)
			ox += 260.0
		_add_obstacle(kname, Vector2(ox, y))


func _spawn_gate(x: float, kinds: Array) -> void:
	# meteors fall and balloons rise, so neither makes a stable gate
	var pool: Array = []
	for k in kinds:
		if str(k) != "meteor" and str(k) != "balloon":
			pool.append(k)
	if pool.is_empty():
		pool = ["bird"]

	var kname: String = str(pool[randi() % pool.size()])
	var r := float(ConfigBalance.OBSTACLES[kname]["r"])
	var gap_half := clampf(150.0 - float(stage) * 4.0, 112.0, 150.0)
	var gap_center := randf_range(play_top + 170.0, play_bottom - 170.0)

	var top_y: float = maxf(play_top - r - 20.0, gap_center - gap_half - r)
	var bot_y: float = minf(play_bottom + r + 20.0, gap_center + gap_half + r)
	_add_obstacle(kname, Vector2(x, top_y))
	_add_obstacle(kname, Vector2(x, bot_y))

	# reward line of coins threaded through the gap
	if randf() < 0.65:
		for i in 4:
			_add_coin(Vector2(x + float(i) * 52.0 - 26.0, gap_center))


func _add_obstacle(kname: String, pos: Vector2) -> void:
	var ob := Obstacle.new()
	ob.setup(kname, pos, tough)
	world.add_child(ob)
	obstacles.append(ob)


func _coin_y(lo: float, hi: float) -> float:
	## triangular distribution biased toward mid-height so coin trails sit where
	## the player naturally flies.
	var mid := (lo + hi) * 0.5
	var spread := (hi - lo) * 0.5
	return mid + (randf() - randf()) * spread


func _spawn_coins(x: float) -> void:
	var lo := play_top + 90.0
	var hi := play_bottom - 110.0
	match randi() % 4:
		0:  # straight line
			var y := _coin_y(lo, hi)
			for i in 6 + randi() % 3:
				_add_coin(Vector2(x + float(i) * 58.0, y))
		1:  # sine wave
			var y0 := _coin_y(lo + 60.0, hi - 60.0)
			for i in 7:
				_add_coin(Vector2(x + float(i) * 58.0, y0 - sin(float(i) * 0.85) * 95.0))
		2:  # arch
			var base := _coin_y(lo + 90.0, hi)
			for i in 6:
				var tt := float(i) / 5.0
				_add_coin(Vector2(x + float(i) * 54.0, base - sin(tt * PI) * 150.0))
		3:  # tight cluster
			var c := Vector2(x, _coin_y(lo + 40.0, hi - 40.0))
			for i in 3:
				for j in 3:
					_add_coin(c + Vector2(float(i) * 46.0, float(j) * 46.0))


func _add_coin(pos: Vector2) -> void:
	var c := Pickup.new()
	c.setup(Pickup.COIN, pos)
	world.add_child(c)
	pickups.append(c)


func _spawn_powerup(x: float) -> void:
	var roll := randf()
	var kind := Pickup.FUEL
	if roll < 0.60:
		kind = Pickup.FUEL
	elif roll < 0.79:
		kind = Pickup.SHIELD
	elif roll < 0.92:
		kind = Pickup.MAGNET
	else:
		kind = Pickup.X2
	var p := Pickup.new()
	p.setup(kind, Vector2(x, randf_range(play_top + 100.0, play_bottom - 100.0)))
	world.add_child(p)
	pickups.append(p)


func _despawn_behind() -> void:
	var cutoff := cam.position.x - view.x * 0.5 - ConfigBalance.DESPAWN_BEHIND
	for i in range(obstacles.size() - 1, -1, -1):
		var ob = obstacles[i]
		if not is_instance_valid(ob) or ob.position.x < cutoff:
			if is_instance_valid(ob):
				ob.queue_free()
			obstacles.remove_at(i)
	for i in range(pickups.size() - 1, -1, -1):
		var pk = pickups[i]
		if not is_instance_valid(pk) or pk.position.x < cutoff:
			if is_instance_valid(pk):
				pk.queue_free()
			pickups.remove_at(i)


# ============================================================== collision ===

func _physics_process(delta: float) -> void:
	if state != State.FLYING:
		return

	var px := plane.position

	# --- hazards -------------------------------------------------------
	for ob in obstacles:
		if not is_instance_valid(ob):
			continue
		var d := px.distance_to(ob.position)
		ob.min_dist = minf(ob.min_dist, d)
		if d < ob.hit_radius + ConfigBalance.PLANE_RADIUS:
			if _take_hit(ob):
				return
		elif not ob.counted and ob.position.x < px.x - 30.0:
			ob.counted = true
			if ob.min_dist < ob.hit_radius + ConfigBalance.PLANE_RADIUS + 36.0:
				_near_miss(ob)

	# --- pickups -------------------------------------------------------
	var magnet_on := magnet_t > 0.0
	for pk in pickups:
		if not is_instance_valid(pk):
			continue
		var d := px.distance_to(pk.position)
		if magnet_on and pk.kind == Pickup.COIN and d < ConfigBalance.MAGNET_RADIUS:
			pk.position = pk.position.move_toward(px, 780.0 * delta)
			d = px.distance_to(pk.position)
		if d < PICKUP_RADIUS:
			_collect(pk)

	# --- ground / runway ------------------------------------------------
	if px.y >= play_bottom - 1.0:
		if runway.contains_x(px.x) and plane.velocity.y <= ConfigBalance.LANDING_VY_MAX:
			_land()
		else:
			_crash("CRASHED")
		return

	# --- safety net: never fall through the world ----------------------
	if px.x > runway_x + runway.length + 400.0 and runway.active:
		runway.active = false
		_banner("RUNWAY MISSED", UIKit.CORAL)
		# put a fresh strip one stage-length further on
		stage_start_x = runway_x + runway.length
		runway_x = stage_start_x + stage_len
		runway.setup(runway_x, ground_y, ConfigBalance.RUNWAY_LEN)


func _take_hit(ob: Node2D) -> bool:
	## returns true if the run ended
	if plane.invuln_time > 0.0:
		return false
	if plane.absorb_hit():
		Audio.play("crash", 1.6, -6.0)
		Juice.shake(0.55)
		Juice.flash(Color(0.4, 0.9, 1.0), 0.2, 0.45)
		Juice.burst(plane.position, Color(0.5, 0.95, 1.0), 22, 320.0)
		Juice.float_text(plane.position, "SHIELD!", UIKit.CYAN, 34)
		ob.queue_free()
		obstacles.erase(ob)
		return false
	_crash("HIT " + _obstacle_label(ob))
	return true


func _obstacle_label(ob: Node2D) -> String:
	var k: int = ob.get("kind")
	var names := ["BIRD", "BALLOON", "DRONE", "UFO", "STORM", "METEOR"]
	if k >= 0 and k < names.size():
		return names[k]
	return "HAZARD"


func _collect(pk: Node2D) -> void:
	var k: int = pk.get("kind")
	match k:
		Pickup.COIN:
			combo += 1
			combo_t = ConfigBalance.COMBO_WINDOW
			max_combo = maxi(max_combo, combo)
			var mult := _coin_mult()
			var gain := ConfigBalance.COIN_SCORE * mult
			coins_run += gain
			Audio.play_coin(combo)
			Juice.burst(pk.position, Color(1.0, 0.88, 0.3), 5, 120.0)
			if combo % ConfigBalance.COMBO_STEP == 0:
				Juice.float_text(pk.position, "x%d" % mult, UIKit.GOLD, 34)
				Audio.play("combo", 1.0 + 0.05 * float(mult), -8.0)
				Juice.haptic(12)
			GameState.report_stat("coins", gain)
		Pickup.FUEL:
			plane.add_fuel(ConfigBalance.FUEL_PICKUP)
			Audio.play("powerup", 1.15, -4.0)
			Juice.float_text(pk.position, "+FUEL", UIKit.GREEN, 30)
		Pickup.SHIELD:
			plane.grant_shield(ConfigBalance.SHIELD_TIME)
			Audio.play("powerup", 1.0, -3.0)
			Juice.float_text(pk.position, "SHIELD", UIKit.CYAN, 32)
			Juice.burst(pk.position, UIKit.CYAN, 14, 220.0)
			GameState.report_stat("shield", 1)
		Pickup.MAGNET:
			magnet_t = ConfigBalance.MAGNET_TIME
			Audio.play("powerup", 0.9, -3.0)
			Juice.float_text(pk.position, "MAGNET", Color(1.0, 0.5, 0.55), 32)
		Pickup.X2:
			x2_t = ConfigBalance.X2_TIME
			Audio.play("powerup", 1.25, -3.0)
			Juice.float_text(pk.position, "2x COINS", UIKit.GOLD, 32)
	pk.queue_free()
	pickups.erase(pk)


func _coin_mult() -> int:
	var m := 1 + int(combo / ConfigBalance.COMBO_STEP)
	m = mini(m, ConfigBalance.COMBO_MAX)
	if x2_t > 0.0:
		m *= 2
	return m


func _near_miss(ob: Node2D) -> void:
	near_misses += 1
	var gain := ConfigBalance.NEAR_MISS_BONUS
	coins_run += gain
	GameState.report_stat("near", 1)
	Audio.play("nearmiss", 1.0, -8.0)
	Juice.float_text(ob.position + Vector2(0, -50), "NICE +%d" % gain, UIKit.CYAN, 26)


# ================================================================= flow =====

func _land() -> void:
	state = State.LANDING
	plane.land(true)
	runway.active = false
	plane.input_held = false

	var soft := plane.velocity.y < 260.0
	var bonus := ConfigBalance.LANDING_BONUS + stage * ConfigBalance.LANDING_BONUS_PER_STAGE
	if soft:
		bonus = int(float(bonus) * 1.5)
	coins_run += bonus
	GameState.report_stat("landing", 1)

	Audio.play("land", 1.0, -2.0)
	Juice.shake(0.35)
	Juice.burst(plane.position, Color(0.85, 0.9, 0.95), 18, 260.0)
	Juice.float_text(plane.position + Vector2(0, -40),
		"PERFECT +$%d" % bonus if soft else "LANDED +$%d" % bonus,
		UIKit.GREEN, 34)
	Juice.haptic(35)
	plane.fuel = plane.fuel_cap
	_banner("LANDED  +$%d" % bonus, UIKit.GREEN)

	await get_tree().create_timer(1.05).timeout
	if not is_inside_tree() or state != State.LANDING:
		return
	_next_stage()


func _crash(reason: String) -> void:
	if state == State.ENDED:
		return
	state = State.ENDED
	plane.input_held = false
	plane.crash(reason)

	Audio.play("crash", 1.0, 0.0)
	Juice.shake(1.0)
	Juice.flash(Color(1.0, 0.45, 0.35), 0.35, 0.7)
	Juice.burst(plane.position, Color(1.0, 0.55, 0.2), 34, 420.0)
	Juice.haptic(70)

	_show_results(reason)


func _show_results(reason: String) -> void:
	var distance_m := (plane.position.x - run_start_x) / ConfigBalance.PX_PER_METER
	var dist_coins := int(distance_m * ConfigBalance.DIST_COIN_RATE)
	var total := coins_run + dist_coins

	GameState.total_runs += 1
	GameState.add_coins(total)
	if distance_m > GameState.best_distance:
		GameState.best_distance = distance_m
	GameState.best_combo = maxi(GameState.best_combo, max_combo)
	GameState.report_stat("distance", int(distance_m))
	GameState.report_stat("combo", max_combo)
	GameState.report_stat("run", 1)
	GameState.report_stat("coins", 0)
	GameState.save_game()
	Monetization.note_run_finished()

	res_title.text = reason
	res_title.add_theme_color_override("font_color", UIKit.CORAL)
	res_body.text = "%d m  ·  STAGE %d  ·  BEST %d m" % [
		int(distance_m), stage, int(maxf(GameState.best_distance, distance_m))
	]
	res_coins.text = "COINS  +$%d\ncollected $%d  +  distance $%d" % [total, coins_run, dist_coins]

	var cost := _revive_cost()
	if revives >= 2:
		revive_btn.visible = false
	else:
		revive_btn.visible = true
		if Monetization.can_show_rewarded():
			revive_btn.text = "REVIVE  (WATCH AD)"
			revive_btn.disabled = false
		else:
			revive_btn.text = "REVIVE  $%d" % cost
			revive_btn.disabled = GameState.coins < cost

	results.visible = true
	results.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(results, "modulate:a", 1.0, 0.22)


func _revive_cost() -> int:
	return 50 * (revives + 1)


func _on_revive_pressed() -> void:
	if state != State.ENDED:
		return
	if Monetization.can_show_rewarded():
		Monetization.show_rewarded("revive")
		await Monetization.rewarded_finished
		# fall through: the no-op implementation emits false, so charge coins
	if GameState.coins >= _revive_cost() and not Monetization.can_show_rewarded():
		GameState.spend(_revive_cost())
	_do_revive()


func _do_revive() -> void:
	revives += 1
	results.visible = false
	state = State.FLYING
	plane.position.y = play_bottom - 280.0
	plane.launch(0.35)
	plane.grant_invuln(2.0)
	plane.add_fuel(plane.fuel_cap)
	# clear the road ahead so the revive is not instantly wasted
	for ob in obstacles:
		if is_instance_valid(ob) and ob.position.x > plane.position.x - 200.0 and ob.position.x < plane.position.x + 1100.0:
			ob.queue_free()
	obstacles = obstacles.filter(func(o): return is_instance_valid(o))
	Audio.play("powerup", 1.0, -2.0)
	Juice.flash(Color(0.4, 1.0, 0.6), 0.25, 0.4)
	_banner("BACK IN THE SKY", UIKit.GREEN)
	plane.grant_shield(2.5)


func _on_plane_crashed(_reason: String) -> void:
	pass


# ================================================================== HUD =====

func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 10
	hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(hud_layer)

	hud_root = Control.new()
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.theme = UIKit.theme()
	hud_layer.add_child(hud_root)
	UIKit.fill_parent(hud_root)

	# coin pill ---------------------------------------------------------
	var coin_panel := PanelContainer.new()
	coin_panel.add_theme_stylebox_override("panel", UIKit.box(Color(0, 0, 0, 0.38), 22))
	coin_panel.position = Vector2(18, 16)
	coin_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(coin_panel)
	coins_lbl = UIKit.label("$0", 36, UIKit.GOLD)
	coin_panel.add_child(coins_lbl)

	# stage -------------------------------------------------------------
	stage_lbl = UIKit.label("STAGE 1", 24, Color(1, 1, 1, 0.88))
	stage_lbl.position = Vector2(22, 74)
	stage_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(stage_lbl)

	# distance ----------------------------------------------------------
	dist_lbl = UIKit.label("0 m", 34, UIKit.TEXT)
	dist_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dist_lbl.anchor_left = 0.5
	dist_lbl.anchor_right = 0.5
	dist_lbl.offset_left = -110
	dist_lbl.offset_right = 110
	dist_lbl.offset_top = 20
	dist_lbl.offset_bottom = 62
	dist_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(dist_lbl)

	# pause -------------------------------------------------------------
	var pause_btn := UIKit.button("II", 68, 26)
	pause_btn.anchor_left = 1.0
	pause_btn.anchor_right = 1.0
	pause_btn.offset_left = -92
	pause_btn.offset_right = -18
	pause_btn.offset_top = 16
	pause_btn.offset_bottom = 84
	pause_btn.pressed.connect(_toggle_pause)
	hud_root.add_child(pause_btn)

	# fuel --------------------------------------------------------------
	var fuel_row := Control.new()
	fuel_row.position = Vector2(18, 106)
	fuel_row.size = Vector2(320, 40)
	fuel_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(fuel_row)

	var fuel_tag := UIKit.label("FUEL", 20, Color(1, 1, 1, 0.65))
	fuel_tag.position = Vector2(0, 2)
	fuel_row.add_child(fuel_tag)

	var bars := UIKit.bar(250, 22, UIKit.GREEN)
	fuel_bar_panel = bars[0]
	fuel_fill = bars[1]
	fuel_bar_panel.position = Vector2(58, 4)
	fuel_row.add_child(fuel_bar_panel)

	# combo -------------------------------------------------------------
	combo_lbl = UIKit.label("x2", 46, UIKit.GOLD)
	combo_lbl.anchor_left = 0.5
	combo_lbl.anchor_right = 0.5
	combo_lbl.offset_left = -90
	combo_lbl.offset_right = 90
	combo_lbl.offset_top = 150
	combo_lbl.offset_bottom = 210
	combo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_lbl.visible = false
	combo_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(combo_lbl)

	# banner ------------------------------------------------------------
	banner_lbl = UIKit.label("", 52, UIKit.CYAN)
	UIKit.span_top(banner_lbl, 300, 80)
	banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_lbl.modulate.a = 0.0
	banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(banner_lbl)

	# hint --------------------------------------------------------------
	hint_lbl = UIKit.label("HOLD TO CHARGE", 30, Color(1, 1, 1, 0.9))
	UIKit.span_bottom(hint_lbl, 108, 42)
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(hint_lbl)

	# charge bar ---------------------------------------------------------
	charge_wrap = Control.new()
	charge_wrap.anchor_left = 0.0
	charge_wrap.anchor_right = 1.0
	charge_wrap.anchor_top = 1.0
	charge_wrap.anchor_bottom = 1.0
	charge_wrap.offset_top = -96
	charge_wrap.offset_bottom = -56
	charge_wrap.offset_left = 120
	charge_wrap.offset_right = -120
	charge_wrap.visible = false
	charge_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(charge_wrap)

	var cbg := Panel.new()
	cbg.add_theme_stylebox_override("panel", UIKit.box(Color(0, 0, 0, 0.45), 20))
	cbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	charge_wrap.add_child(cbg)
	UIKit.fill_parent(cbg)

	charge_fill = ColorRect.new()
	charge_fill.color = UIKit.GOLD
	charge_fill.position = Vector2(3, 3)
	charge_fill.size = Vector2(0, 34)
	charge_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cbg.add_child(charge_fill)

	_build_results()
	_build_pause_menu()


func _build_results() -> void:
	results = Control.new()
	results.visible = false
	results.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_root.add_child(results)
	UIKit.fill_parent(results)

	results.add_child(UIKit.dim(0.7))

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	results.add_child(center)
	UIKit.fill_parent(center)

	var panel := UIKit.card(28)
	panel.custom_minimum_size = Vector2(600, 0)
	center.add_child(panel)

	var vb := UIKit.vbox(14)
	panel.add_child(vb)

	res_title = UIKit.label("CRASHED", 54, UIKit.CORAL)
	res_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(res_title)

	res_body = UIKit.label("", 28, Color(1, 1, 1, 0.8))
	res_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(res_body)

	res_coins = UIKit.label("", 28, UIKit.GOLD)
	res_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(res_coins)

	vb.add_child(UIKit.hsep(8))

	revive_btn = UIKit.gold_button("REVIVE", 100, 32)
	revive_btn.pressed.connect(_on_revive_pressed)
	vb.add_child(revive_btn)

	var again := UIKit.primary_button("FLY AGAIN", 104, 34)
	again.pressed.connect(_retry)
	vb.add_child(again)

	var hangar := UIKit.button("HANGAR", 88, 28)
	hangar.pressed.connect(_go_hangar)
	vb.add_child(hangar)

	var menu := UIKit.button("MENU", 80, 26)
	menu.pressed.connect(_go_menu)
	vb.add_child(menu)


func _build_pause_menu() -> void:
	pause_menu = Control.new()
	pause_menu.visible = false
	pause_menu.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_root.add_child(pause_menu)
	UIKit.fill_parent(pause_menu)

	pause_menu.add_child(UIKit.dim(0.78))

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_menu.add_child(center)
	UIKit.fill_parent(center)

	var panel := UIKit.card(28)
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)

	var vb := UIKit.vbox(16)
	panel.add_child(vb)

	var t := UIKit.label("PAUSED", 52)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)

	var resume := UIKit.primary_button("RESUME", 100, 34)
	resume.pressed.connect(_toggle_pause)
	vb.add_child(resume)

	var restart := UIKit.button("RESTART", 84, 28)
	restart.pressed.connect(_retry)
	vb.add_child(restart)

	var menu := UIKit.button("QUIT TO MENU", 84, 28)
	menu.pressed.connect(_go_menu)
	vb.add_child(menu)


func _update_hud() -> void:
	coins_lbl.text = "$%d" % coins_run

	var distance_m := int(maxf(0.0, (plane.position.x - run_start_x) / ConfigBalance.PX_PER_METER))
	var dt := "%d m" % distance_m
	if dt != _last_dist_text:
		_last_dist_text = dt
		dist_lbl.text = dt

	var ratio := plane.fuel / maxf(plane.fuel_cap, 0.1)
	var w := 244.0 * clampf(ratio, 0.0, 1.0)
	if absf(fuel_fill.size.x - w) > 0.5:
		fuel_fill.size.x = w
		if ratio < ConfigBalance.FUEL_WARN:
			fuel_fill.color = UIKit.CORAL
		elif ratio < 0.45:
			fuel_fill.color = UIKit.GOLD
		else:
			fuel_fill.color = UIKit.GREEN

	if combo >= ConfigBalance.COMBO_STEP:
		var m := _coin_mult()
		combo_lbl.text = "x%d" % m
		combo_lbl.visible = true
		combo_lbl.add_theme_color_override("font_color", UIKit.GOLD if x2_t <= 0.0 else UIKit.CYAN)
	else:
		combo_lbl.visible = false


func _banner(text: String, color: Color) -> void:
	banner_lbl.text = text
	banner_lbl.add_theme_color_override("font_color", color)
	banner_lbl.modulate.a = 0.0
	banner_lbl.scale = Vector2(0.85, 0.85)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(banner_lbl, "modulate:a", 1.0, 0.16)
	tw.tween_property(banner_lbl, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(0.55)
	tw.chain().tween_property(banner_lbl, "modulate:a", 0.0, 0.35)


# =============================================================== navigation =

func _toggle_pause() -> void:
	# the run is over: the results card owns the screen, pausing is meaningless
	if state == State.ENDED:
		return
	var paused := not get_tree().paused
	get_tree().paused = paused
	pause_menu.visible = paused
	Audio.play("click", 1.0, -8.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if state == State.ENDED:
			_go_menu()
		else:
			_toggle_pause()


func _retry() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _go_hangar() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/hangar.tscn")


func _go_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
