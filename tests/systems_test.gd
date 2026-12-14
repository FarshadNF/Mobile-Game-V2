extends Node
## SKY SQUAD integration test: economy, upgrades, tiers, missions, daily streak,
## save/load, localization, monetization policy, and the core level flow
## (gates, pigeon battle, hazards, boss, runway, results, revive, banking).
## Writes res://tests/systems.txt
##   godot --headless --fixed-fps 60 --path . res://tests/systems_test.tscn

var out: FileAccess
var fails := 0


func _ready() -> void:
	out = FileAccess.open("res://tests/systems.txt", FileAccess.WRITE)
	await _run()
	out.store_line("")
	out.store_line("FAILURES: %d" % fails)
	out.store_line("RESULT: %s" % ("PASS" if fails == 0 else "FAIL"))
	out.close()
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit()


func _check(label: String, cond: bool, detail: String = "") -> void:
	if not cond:
		fails += 1
	var line := "%s  %s%s" % ["ok  " if cond else "FAIL", label, ("   " + detail) if detail != "" else ""]
	out.store_line(line)
	print(line)


func _run() -> void:
	Loc.set_lang("en")
	GameState.reset_progress()

	# ------------------------------------------------------------- economy
	GameState.add_coins(5000)
	_check("add_coins", GameState.coins == 5000)
	_check("spend refuses overdraft", not GameState.spend(999999) and GameState.coins == 5000)
	var s0 := GameState.start_squad()
	var cost := GameState.upgrade_cost("squad")
	_check("upgrade squad", GameState.buy_upgrade("squad") and GameState.start_squad() == s0 + ConfigBalance.START_PER_LEVEL)
	_check("upgrade charged", GameState.coins == 5000 - cost)
	_check("upgrade cost grows", GameState.upgrade_cost("squad") > cost)
	var p0 := GameState.power_mult()
	_check("evolve to tier 2", GameState.buy_next_tier() and GameState.tier == 2)
	_check("tier raises power", GameState.power_mult() > p0)
	_check("20 plane tiers", ConfigBalance.TIERS.size() == 20 and Loc.PLANE_NAMES.size() == 20)

	# ------------------------------------------------------------ missions
	GameState.missions = [
		{"id": "pigeons_150", "target": 150, "reward": 250, "progress": 0, "claimed": false},
		{"id": "squad_40", "target": 40, "reward": 300, "progress": 0, "claimed": false},
		{"id": "levels_3", "target": 3, "reward": 300, "progress": 0, "claimed": false},
	]
	GameState.report_stat("pigeons", 100)
	GameState.report_stat("pigeons", 60)
	GameState.report_stat("squad", 25)
	GameState.report_stat("squad", 12)
	_check("sum missions add up", int(GameState.missions[0]["progress"]) == 150)
	_check("max missions keep best", int(GameState.missions[1]["progress"]) == 25)
	var c0 := GameState.coins
	_check("claim pays", GameState.claim_mission(0) == 250 and GameState.coins == c0 + 250)
	_check("double claim blocked", GameState.claim_mission(0) == 0)
	_check("mission text localized", GameState.mission_text(GameState.missions[1]).contains("40"))

	# --------------------------------------------------------------- daily
	GameState.daily_claim_day = ""
	GameState.daily_streak = 0
	var d1 := GameState.claim_daily()
	_check("daily paid", d1 > 0 and GameState.daily_streak == 1)
	_check("daily once per day", GameState.claim_daily() == 0)

	# ----------------------------------------------------------- save/load
	GameState.level = 7
	GameState.save_game()
	var snap := GameState.to_dict()
	GameState.coins = 0
	GameState.level = 1
	GameState.tier = 1
	GameState.load_game()
	_check("save/load", GameState.coins == int(snap["coins"]) and GameState.level == 7 and GameState.tier == 2)

	# -------------------------------------------------------- localization
	Loc.set_lang("fa")
	_check("fa digits", Loc.num(123) == "۱۲۳", Loc.num(123))
	_check("fa big numbers", Loc.num(12500) == "۱۲.۵K", Loc.num(12500))
	_check("fa strings", Loc.t("play") != "PLAY")
	Loc.set_lang("en")
	_check("en short numbers", Loc.num(3400000) == "3.4M" and Loc.num(950) == "950")
	var missing := 0
	for k in Loc.S:
		var e: Dictionary = Loc.S[k]
		if not e.has("fa") or not e.has("en"):
			missing += 1
	_check("every string has fa + en", missing == 0, "missing=%d" % missing)

	# --------------------------------------------------------- monetization
	_check("interstitials disabled", not Monetization.can_show_interstitial())
	GameState.total_runs = 0
	_check("no ad offers for new players", not Monetization.free_upgrade_ready())
	GameState.total_runs = 5
	_check("offers after a few runs", Monetization.free_upgrade_ready())

	# ------------------------------------------------------------ gameplay
	GameState.level = 1
	var g = load("res://scenes/game.tscn").instantiate()
	add_child(g)
	await get_tree().process_frame
	_check("level plan built", g.plan.size() >= 9)
	_check("runway costs ascend", g.runway_costs.size() == 10 and int(g.runway_costs[9]) > int(g.runway_costs[0]))
	_check("ready until touch", g.state == g.State.READY)
	g._start()
	_check("touch starts", g.state == g.State.PLAY)

	var gate := SquadGate.new()
	gate.setup("x", 2, 300, 99)
	_check("gate x2", gate.apply(10) == 20)
	gate.setup("-", 4, 300, 99)
	_check("gate minus floors at 0", gate.apply(3) == 0)
	gate.setup("-", 2, 300, 99, 1.0)
	for i in 5:
		gate.hit(1.0)
	_check("shooting a minus gate flips it", gate.op == "+")
	gate.free()

	# gate pass through the controller
	var before: int = g.squad.count
	var gg := SquadGate.new()
	gg.setup("+", 7, g.view.x, 500)
	gg.position = Vector2(g.view.x * 0.5, g.squad_y - 5.0)
	g.things.add_child(gg)
	g.squad.position.x = g.view.x * 0.5
	for i in 6:
		await get_tree().process_frame
	_check("flying through +7 adds 7", g.squad.count == before + 7, "%d -> %d" % [before, g.squad.count])

	# pigeon battle: 1 pigeon costs 1 plane
	var n0: int = g.squad.count
	var f := PigeonFlock.new()
	f.setup(3, 9999.0)
	f.position = g.squad.position + Vector2(0, -10)
	g.things.add_child(f)
	for i in 30:
		await get_tree().process_frame
	_check("pigeon battle trades 1:1", g.squad.count == n0 - 3, "%d -> %d" % [n0, g.squad.count])

	# slipper hit
	var n1: int = g.squad.count
	var sl := SquadHazard.new()
	sl.setup("slipper", 9999.0)
	sl.cost = 2
	sl.position = g.squad.position
	g.things.add_child(sl)
	for i in 4:
		await get_tree().process_frame
	_check("slipper costs planes", g.squad.count == n1 - 2, "%d -> %d" % [n1, g.squad.count])

	# boss + runway
	g.plan_i = g.plan.size()
	g.dist = g.plan_len + 1.0
	for i in 3:
		await get_tree().process_frame
	_check("boss spawns at the end", g.state == g.State.BOSS and g.boss != null)
	var need := 0
	for c in g.runway_costs:
		need += int(c)
	g.squad.set_count(need + 10)
	g.boss.hit(g.boss.max_hp * 0.6)
	_check("boss enters phase 2 at half HP", g.boss.phase == 2)
	g.boss.hit(g.boss.max_hp + 1.0)
	for i in 150:
		await get_tree().process_frame
		if g.state == g.State.RUNWAY:
			break
	_check("boss down -> runway", g.state == g.State.RUNWAY)
	for i in 600:
		await get_tree().process_frame
		if g.state == g.State.WIN and g.results != null:
			break
	_check("runway -> win", g.state == g.State.WIN, "state=%d" % g.state)
	_check("big squad lands on x10", g.mult == 10, "x%d" % g.mult)
	for i in 5:
		await get_tree().process_frame
	_check("results shown", g.results != null and g.results.visible)
	var coins_before := GameState.coins
	var lvl_before := GameState.level
	g.bank(3)
	_check("bank pays total x3", GameState.coins == coins_before + int(g._res["total"]) * 3)
	_check("win advances level", GameState.level == lvl_before + 1)
	g.bank(1)
	_check("bank is idempotent", GameState.coins == coins_before + int(g._res["total"]) * 3)
	_check("x10 earns 3 stars", int(g._res["stars"]) == 3)
	_check("win starts a streak", GameState.win_streak == 1)
	_check("stars go to the star chest", GameState.star_chest >= 3)
	g.queue_free()
	await get_tree().process_frame

	# lose + revive
	var g2 = load("res://scenes/game.tscn").instantiate()
	add_child(g2)
	await get_tree().process_frame
	g2._start()
	g2.peak_squad = 40
	g2._lose_planes(g2.squad.count, "pigeon")
	_check("losing all planes ends the run", g2.state == g2.State.LOSE)
	for i in 60:
		await get_tree().process_frame
	_check("lose card shown", g2.results != null)
	_check("revive offered (optional ad)", g2.results.revive_btn.visible)
	_check("losing keeps only 30%", int(g2._res["total"]) == int(round(float(g2.level_coins) * GameState.income_mult() * ConfigBalance.LOSE_KEEP)))
	g2.revive()
	_check("revive resumes with planes", g2.state == g2.State.PLAY and g2.squad.count >= ConfigBalance.REVIVE_MIN_PLANES)
	g2.revive()
	_check("only one revive", g2.squad.count == maxi(ConfigBalance.REVIVE_MIN_PLANES, 20))
	g2.queue_free()

	# --------------------------------------------------------- v3 enemies
	GameState.level = 6
	var g3 = load("res://scenes/game.tscn").instantiate()
	add_child(g3)
	await get_tree().process_frame
	g3._start()
	g3.squad.set_count(50)
	var plan_types := {}
	for ev in g3.plan:
		plan_types[str(ev["type"])] = true
	_check("level 6 plan has fighting enemies", plan_types.has("crow") or plan_types.has("gunner") or plan_types.has("kite"), str(plan_types.keys()))
	_check("level 6 is long (22+ events)", g3.plan.size() >= 22, "events=%d" % g3.plan.size())
	# UFO steals, and gives back when shot down
	var u = g3._add_enemy("ufo", 50.0, 0)
	u.position = Vector2(g3.squad.position.x, 300)
	u._st = 2.0
	u.steal_rate = 30.0
	for i in 20:
		await get_tree().process_frame
	var after_steal: int = g3.squad.count
	_check("UFO steals planes", after_steal < 50 and u.stolen > 0, "count=%d stolen=%d" % [after_steal, u.stolen])
	var stolen: int = u.stolen
	u.hit(999.0)
	await get_tree().process_frame
	_check("killing the UFO returns them", g3.squad.count == after_steal + stolen, "%d" % g3.squad.count)
	# lightning lane strikes only inside the lane
	var k0: int = g3.squad.count
	g3.field.add_lane(g3.squad.position.x, 150.0, 0.05, "bolt", 4)
	for i in 10:
		await get_tree().process_frame
	_check("lightning in your lane costs planes", g3.squad.count == k0 - 4, "%d -> %d" % [k0, g3.squad.count])
	var k1: int = g3.squad.count
	g3.field.add_lane(fposmod(g3.squad.position.x + 330.0, g3.view.x), 120.0, 0.05, "bolt", 4)
	for i in 10:
		await get_tree().process_frame
	_check("lightning elsewhere is harmless", g3.squad.count == k1)
	# enemy seed shot
	var k2: int = g3.squad.count
	g3.field.add_shot(g3.squad.position + Vector2(0, -30), Vector2(0, 300), "seed", 1)
	for i in 6:
		await get_tree().process_frame
	_check("seed shot costs 1 plane", g3.squad.count == k2 - 1)
	# mystery gate reveals into a real operation
	var mg := SquadGate.new()
	mg.setup("?", 10, 300, 77)
	mg.reveal()
	_check("mystery gate reveals", mg.op in ["x", "+", "-", "/"] and not mg.mystery())
	mg.free()
	# mothership shield
	var mb := SquadBoss.new()
	mb.setup("mother", 1000.0, 3, 720.0, null, 3)
	mb.hit(600.0)
	_check("mothership raises a shield in phase 2", mb.shield and mb.pods.size() == 3)
	var hp_before := mb.hp
	mb._last_pod = -1
	mb.hit(100.0)
	_check("shield blocks damage", mb.hp == hp_before)
	mb.free()
	_check("sawtooth: level 5 harder than 6", g3.difficulty(5) > g3.difficulty(6))
	g3.queue_free()
	await get_tree().process_frame

	# ------------------------------------------------------------- VIP
	Monetization.purchase("no_ads")
	await Monetization.purchase_finished
	_check("VIP granted", GameState.no_ads)
	var ok: bool = await Monetization.rewarded("results_x")
	_check("VIP gets rewards without an ad", ok and Monetization._mock_layer == null)
	GameState.reset_progress()
	_check("VIP survives reset", GameState.no_ads)
	GameState.no_ads = false
	GameState.save_game()
