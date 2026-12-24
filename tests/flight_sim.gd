extends Node
## v4 balance sim: a bot flies levels back to back, spends bolts on the
## cheapest socket between levels, and logs each run.
##   godot --headless --fixed-fps 60 --path . res://tests/flight_sim.tscn -- [last_level] [skill] [first_level]
## skill 1.0 = dodges everything it can see; 0.7 = sometimes ignores danger.

var out: FileAccess
var last := 6
var skill := 0.85
var _decide := 0.0
var _goal_x := 360.0
var _careless := false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		last = int(args[0])
	if args.size() > 1:
		skill = float(args[1])
	if args.size() > 3:
		no_upgrades = args[3] == "noup"
	var fname := "res://tests/flight_sim.txt" if args.size() <= 4 else "res://tests/%s.txt" % args[4]
	if args.size() > 5 and args[5] == "hard":
		load("res://scripts/flight/flight.gd").set("_force_hard", true)
	out = FileAccess.open(fname, FileAccess.WRITE)
	GameState.reset_progress()
	GameState.total_runs = 10
	if args.size() > 2:
		var first := int(args[2])
		GameState.level = first
		GameState.best_level = first
		GameState.add_coins(int(120.0 * pow(1.22, float(first - 1))))
		_spend()
	var attempts := 0
	var t_total := 0.0
	while GameState.level <= last and attempts < last * 3:
		attempts += 1
		var r: Dictionary = await _play_one()
		t_total += float(r["time"])
		_line("L%3d %s %-5s %-7s p%d t %4.0fs  boss %4.1fs  lost %d caught %d  bolts %3d/%3d  medals %d  paid %5d | W%d E%d B%d G%d  coins %d" % [
			r["level"], "WIN " if r["win"] else "LOSE", r["boss"], r["weapon"], r["power"], r["time"], r["boss_t"], r["lost"], r["caught"],
			r["bolts"], r["spawned"], r["medals"], r["paid"],
			GameState.part_level("wings"), GameState.part_level("engine"), GameState.part_level("body"), GameState.part_level("gun"), GameState.coins])
		_spend()
	_line("attempts %d  total play %.1f min" % [attempts, t_total / 60.0])
	out.close()
	get_tree().quit()


func _line(s: String) -> void:
	print(s)
	out.store_line(s)
	out.flush()


var no_upgrades := false


func _spend() -> void:
	if no_upgrades:
		return
	var guard := 0
	while guard < 100:
		guard += 1
		var best := ""
		var best_cost := 1 << 30
		for sock in FlightCfg.SOCKETS:
			if not GameState.can_upgrade_part(str(sock)):
				continue
			var c := GameState.part_upgrade_cost(str(sock))
			# guns first when tied: the bot likes damage
			if c < best_cost or (c == best_cost and sock == "gun"):
				best_cost = c
				best = str(sock)
		if best != "" and GameState.coins >= best_cost:
			GameState.buy_part(best)
			continue
		break


func _play_one() -> Dictionary:
	var g = load("res://scenes/flight.tscn").instantiate()
	g.bot = true
	g.time_mult = 2.0
	add_child(g)
	await get_tree().process_frame
	var lv: int = g.level
	g.start()
	var frames := 0
	var boss_frames := 0
	while frames < 60 * 240:
		frames += 1
		_bot(g)
		await get_tree().process_frame
		if g.state == g.State.BOSS:
			boss_frames += 1
		if false and frames % 600 == 0:
			_line("  f%d state %d dist %.0f/%.0f plan %d/%d ts %.2f fps %d" % [frames, g.state, g.dist, g.plan_len, g.plan_i, g.plan.size(), Engine.time_scale, Engine.get_frames_per_second()])
		if g.state == g.State.WIN or g.state == g.State.LOSE:
			break
	# a win now ends with the finish-line fly-out before the results exist
	for i in 900:
		await get_tree().process_frame
		if i > 90 and (g.state == g.State.LOSE or g._res.has("total")):
			break
	var win: bool = g.state == g.State.WIN
	g.bank(1)
	var r := {"level": lv, "win": win, "boss": str(g.meta["boss"]), "time": frames * 2.0 / 60.0,
		"boss_t": boss_frames * 2.0 / 60.0, "lost": g.parts_lost, "caught": g.parts_caught,
		"bolts": g.bolts, "spawned": g.bolts_spawned, "weapon": g.weapon, "power": g.power, "medals": int(g._res.get("medals", 0)), "paid": int(g._res.get("paid", 0))}
	Engine.time_scale = 1.0
	g.queue_free()
	await get_tree().process_frame
	return r


func _bot(g) -> void:
	var dt := get_process_delta_time()
	_decide -= dt
	var pl: HeroPlane = g.plane
	var py: float = pl.position.y
	var home_y: float = g.view.y - 260.0
	if _decide <= 0.0:
		_decide = 0.12
		_careless = randf() > skill
		var best_x := pl.position.x
		var best_score := -1e9
		for i in 13:
			var x: float = 60.0 + (g.view.x - 120.0) * float(i) / 12.0
			var sc := -absf(x - pl.position.x) * 0.02
			sc -= _danger(g, x, py) * (0.15 if _careless else 1.0)
			sc += _want(g, x, py)
			if sc > best_score:
				best_score = sc
				best_x = x
		_goal_x = best_x
		if g.bombs > 0 and _danger(g, pl.position.x, py) > 160.0 and _danger(g, best_x, py) > 120.0:
			g.use_bomb()
	g.set_target(Vector2(_goal_x, home_y))


func _danger(g, x: float, py: float) -> float:
	var d := 0.0
	for th in g.things.get_children():
		var s := th as SquadThing
		if s == null or not s.alive:
			continue
		var ahead: float = py - s.position.y
		if ahead < -60.0 or ahead > 520.0:
			continue
		var e: Vector2 = s.extent()
		if s is SquadEnemy:
			var en := s as SquadEnemy
			if en.kind == "kite":
				var pts: Array = en.kite_points()
				var lx := minf((pts[0] as Vector2).x, (pts[1] as Vector2).x) - 30.0
				var rx := maxf((pts[0] as Vector2).x, (pts[1] as Vector2).x) + 30.0
				if x > lx and x < rx and ahead < 380.0:
					d += 60.0
			elif en.kind == "crow" and en._state >= 1:
				if absf(x - en.position.x) < 70.0:
					d += 80.0
			elif absf(x - s.position.x) < e.x + 50.0:
				d += 25.0
			continue
		if s is SquadHazard and (s as SquadHazard).kind == "cow":
			continue
		if absf(x - s.position.x) < e.x + 45.0:
			d += 70.0 if s is SquadHazard else (30.0 + 4.0 * float((s as PigeonFlock).count) if s is PigeonFlock else 30.0)
	for sh in g.field.shots:
		var sp: Vector2 = sh["p"]
		var dy: float = py - sp.y
		if dy > -20.0 and dy < 320.0 and absf(sp.x + (sh["v"] as Vector2).x * dy / maxf(absf((sh["v"] as Vector2).y), 50.0) - x) < 55.0:
			d += 50.0
	for l in g.field.lanes:
		if not bool(l["struck"]) and absf(x - float(l["x"])) < float(l["w"]) * 0.5 + 50.0:
			d += 90.0
	for w in g._warns:
		if absf(x - float(w["x"])) < 80.0:
			d += 70.0
	for p in g._pending:
		if str(p["kind"]) == "slipper" and float(p["x"]) > 0.0 and absf(x - float(p["x"])) < 80.0:
			d += 70.0
	return d


func _want(g, x: float, py: float) -> float:
	var w := 0.0
	# shoot something: line up under the nearest target ahead
	var best_y := -1e9
	var tx := -1.0
	for th in g.things.get_children():
		var s := th as SquadThing
		if s == null or not s.alive or not s.shootable:
			continue
		if s is SquadHazard and (s as SquadHazard).kind != "cow" and (s as SquadHazard).kind != "wall":
			continue
		if s.position.y > best_y and s.position.y < py - 200.0:
			best_y = s.position.y
			tx = s.position.x
	if g.boss != null and is_instance_valid(g.boss) and g.boss.alive:
		tx = g.boss.position.x
	if tx >= 0.0:
		w += maxf(0.0, 14.0 - absf(x - tx) * 0.12)
	for lp in g._loose:
		if is_instance_valid(lp) and absf(lp.position.x - x) < 60.0 and lp.position.y < py + 40.0:
			w += 22.0
	for it in g.pickups.items:
		if absf((it["p"] as Vector2).x - x) < 70.0:
			w += 30.0
	for c in g.field.coins:
		if absf((c["p"] as Vector2).x - x) < 50.0 and (c["p"] as Vector2).y < py:
			w += 1.5
	return w
