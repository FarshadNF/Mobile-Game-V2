extends Node
## Balance simulation: a bot plays levels back to back, spends coins greedily
## between levels (like a real player), and logs how it went.
##   godot --headless --fixed-fps 60 --path . res://tests/sim_test.tscn -- [levels] [skill]
## skill: 1.0 = perfect gate choices; 0.6 = picks the best gate 60% of the time.

var out: FileAccess
var levels := 12
var skill := 1.0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		levels = int(args[0])
	if args.size() > 1:
		skill = float(args[1])
	out = FileAccess.open("res://tests/sim.txt", FileAccess.WRITE)
	Engine.time_scale = 2.0    # 2x sim speed (pies still can't tunnel through targets)
	GameState.reset_progress()
	GameState.total_runs = 10
	if args.size() > 2:      # start later with a matching (greedy) build
		var start_lv := int(args[2])
		GameState.level = start_lv
		GameState.add_coins(int(900.0 * pow(1.55, float(start_lv - 1))))
		_spend()
	var attempts := 0
	var t_total := 0.0
	while GameState.level <= levels and attempts < 12:
		attempts += 1
		var r: Dictionary = await _play_one()
		t_total += float(r["time"])
		_line("L%2d %s  squad start %3d peak %4d  boss %5.1fs  mult x%-2d  coins +%6d  time %4.0fs  | power %.2f tier %d" % [
			r["level"], "WIN " if r["win"] else "LOSE", r["start"], r["peak"], r["boss_t"], r["mult"], r["paid"],
			r["time"], GameState.power_mult(), GameState.tier])
		_spend()
	_line("attempts %d  total play %.1f min" % [attempts, t_total / 60.0])
	out.close()
	get_tree().quit()


func _line(s: String) -> void:
	print(s)
	out.store_line(s)
	out.flush()


func _spend() -> void:
	var guard := 0
	while guard < 100:
		guard += 1
		var best := ""
		var best_cost := 1 << 30
		for tr in ConfigBalance.UPGRADE_TRACKS:
			var c := GameState.upgrade_cost(str(tr["key"]))
			if c > 0 and c < best_cost:
				best_cost = c
				best = str(tr["key"])
		var tp := GameState.plane_price(GameState.tier + 1)
		if tp > 0 and tp <= GameState.coins and tp < best_cost * 3:
			GameState.buy_next_tier()
			continue
		if best != "" and GameState.coins >= best_cost:
			GameState.buy_upgrade(best)
			continue
		break


func _play_one() -> Dictionary:
	var g = load("res://scenes/game.tscn").instantiate()
	add_child(g)
	await get_tree().process_frame
	var lv: int = g.level
	var start: int = g.squad.count
	g._start()
	var frames := 0
	var boss_frames := 0
	while frames < 60 * 150:
		frames += 1
		_bot(g)
		await get_tree().process_frame
		if g.state == g.State.BOSS:
			boss_frames += 1
		if g.state == g.State.WIN or g.state == g.State.LOSE:
			break
	for i in 60:
		await get_tree().process_frame
	var win: bool = g.state == g.State.WIN
	g.bank(1)
	print("   e_end %.0f  at_boss %d  boss_hp %.0f  runway %s" % [g.e_end, g.squad_at_boss, g.boss_hp, str(g.runway_costs)])
	var r := {"level": lv, "win": win, "start": start, "peak": g.peak_squad, "mult": g.mult if win else 0,
		"paid": int(g._res.get("paid", 0)), "time": frames / 30.0, "boss_t": boss_frames / 30.0}
	g.queue_free()
	await get_tree().process_frame
	return r


func _bot(g) -> void:
	var sy: float = g.squad_y
	var sx: float = g.squad.position.x
	var best_gate: SquadGate = null
	var threat: SquadThing = null
	var prey: Node2D = null
	for th in g.things.get_children():
		var s := th as SquadThing
		if s == null or not s.alive:
			continue
		var ahead: float = sy - s.position.y
		if ahead < -20.0 or ahead > 900.0:
			continue
		if s is SquadGate and not (s as SquadGate).used:
			var gg := s as SquadGate
			var val: int = gg.apply(g.squad.count) if not gg.mystery() else g.squad.count + 8
			if best_gate == null or gg.position.y > best_gate.position.y + 5.0 or \
				(absf(gg.position.y - best_gate.position.y) < 5.0 and val > best_gate.apply(g.squad.count)):
				best_gate = gg
		elif s is SquadHazard and (s as SquadHazard).kind != "cow" and ahead < 420.0:
			if threat == null or s.position.y > threat.position.y:
				threat = s
		elif s is SquadEnemy and (s as SquadEnemy).kind == "kite" and ahead < 450.0 and ahead > 0.0:
			threat = s
		elif s is SquadEnemy and (s as SquadEnemy).kind == "crow" and (s as SquadEnemy)._state >= 1:
			threat = s
		elif prey == null or s.position.y > prey.position.y:
			prey = s
	if prey == null and g.boss != null and is_instance_valid(g.boss) and g.boss.alive:
		prey = g.boss
	var x: float = sx
	if best_gate != null and sy - best_gate.position.y < 600.0:
		x = best_gate.position.x
		if randf() > skill:
			x = g.view.x - x
	elif threat != null:
		if threat is SquadHazard and (threat as SquadHazard).kind == "wall":
			var lane_w: float = g.view.x / 3.0
			var blocked := {}
			for th2 in g.things.get_children():
				if th2 is SquadHazard and (th2 as SquadHazard).kind == "wall" and absf(th2.position.y - threat.position.y) < 30.0:
					blocked[int(th2.position.x / lane_w)] = true
			for k in 3:
				if not blocked.has(k):
					x = lane_w * (k + 0.5)
		elif threat is SquadEnemy and (threat as SquadEnemy).kind == "kite":
			var pts: Array = (threat as SquadEnemy).kite_points()
			var l: float = (pts[0] as Vector2).x
			var r: float = (pts[1] as Vector2).x
			x = l - 80.0 if l - 80.0 > 60.0 else r + 80.0
			if x > g.view.x - 60.0:
				x = l   # can't get around: shoot the left kite
		else:
			x = threat.position.x + (180.0 if sx > threat.position.x else -180.0)
	elif prey != null:
		x = prey.position.x
	# dodge lightning lanes and incoming shots
	for l2 in g.field.lanes:
		if float(l2["t"]) < float(l2["warn"]) and absf(x - float(l2["x"])) < float(l2["w"]) * 0.5 + 60.0:
			x = float(l2["x"]) + (float(l2["w"]) + 90.0) * (1.0 if x >= float(l2["x"]) else -1.0)
			if x < 60.0 or x > g.view.x - 60.0:
				x = float(l2["x"]) + (float(l2["w"]) + 90.0) * (-1.0 if x >= float(l2["x"]) else 1.0)
	for sh in g.field.shots:
		var sp: Vector2 = sh["p"]
		if sy - sp.y < 260.0 and sy - sp.y > 0.0 and absf(sp.x - sx) < 70.0:
			x = sx + (110.0 if sp.x < sx else -110.0)
			break
	g.target_x = clampf(x, 70.0, g.view.x - 70.0)
