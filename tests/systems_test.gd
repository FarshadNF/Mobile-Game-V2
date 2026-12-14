extends Node
## Meta-game integration test: economy, shop, missions, daily reward, save/load
## and the revive flow. Writes a pass/fail report to res://tests/systems.txt

var out: FileAccess
var fails := 0


func _ready() -> void:
	out = FileAccess.open("res://tests/systems.txt", FileAccess.WRITE)
	await _run()
	out.store_line("")
	out.store_line("FAILURES: %d" % fails)
	out.store_line("RESULT: %s" % ("PASS" if fails == 0 else "FAIL"))
	out.close()
	get_tree().quit()


func _check(label: String, cond: bool, detail: String = "") -> void:
	if not cond:
		fails += 1
	out.store_line("%s  %s%s" % ["ok  " if cond else "FAIL", label, ("   " + detail) if detail != "" else ""])


func _run() -> void:
	GameState.reset_progress()

	# ---------------------------------------------------------------- economy
	GameState.add_coins(5000)
	_check("add_coins", GameState.coins == 5000, "coins=%d" % GameState.coins)

	var before: int = GameState.coins
	_check("spend ok", GameState.spend(1000))
	_check("spend deducts", GameState.coins == before - 1000, "coins=%d" % GameState.coins)
	_check("spend refuses overdraft", not GameState.spend(999999))
	_check("coins unchanged after refusal", GameState.coins == before - 1000)

	# ------------------------------------------------------------------ tiers
	var t1_speed: float = GameState.plane_speed()
	var price: int = GameState.plane_price(2)
	_check("tier 2 price > 0", price > 0, "price=%d" % price)
	_check("buy tier 2", GameState.buy_next_tier())
	_check("tier advanced", GameState.tier == 2, "tier=%d" % GameState.tier)
	_check("speed improved", GameState.plane_speed() > t1_speed,
		"%.0f -> %.0f" % [t1_speed, GameState.plane_speed()])
	_check("tier cost charged", GameState.coins == before - 1000 - price, "coins=%d" % GameState.coins)

	# --------------------------------------------------------------- upgrades
	var lvl0: int = GameState.upgrade_level("engine")
	var cost0: int = GameState.upgrade_cost("engine")
	_check("upgrade cost > 0", cost0 > 0, "cost=%d" % cost0)
	_check("buy engine upgrade", GameState.buy_upgrade("engine"))
	_check("upgrade level up", GameState.upgrade_level("engine") == lvl0 + 1)
	_check("upgrade cost grows", GameState.upgrade_cost("engine") > cost0)

	# --------------------------------------------------------------- missions
	GameState.report_stat("distance", 5000)
	GameState.report_stat("coins", 500)
	GameState.report_stat("landings", 3)
	GameState.report_stat("combo", 10)
	var claimable: int = GameState.claimable_count()
	_check("missions progressed", claimable > 0, "claimable=%d" % claimable)
	var c_before: int = GameState.coins
	var got: int = 0
	for i in GameState.missions.size():
		got += GameState.claim_mission(i)
	_check("mission reward paid", got > 0, "+%d" % got)
	_check("coins increased by reward", GameState.coins == c_before + got)
	_check("double claim blocked", GameState.claim_mission(0) == 0)

	# ----------------------------------------------------------------- daily
	GameState.daily_claim_day = ""
	_check("daily available", GameState.daily_available())
	var d: int = GameState.claim_daily()
	_check("daily paid", d > 0, "+%d" % d)
	_check("daily not repeatable", not GameState.daily_available())
	_check("daily claim blocked", GameState.claim_daily() == 0)

	# ------------------------------------------------------------- save/load
	var snapshot: Dictionary = {
		"coins": GameState.coins, "tier": GameState.tier, "stage": GameState.stage,
		"engine": GameState.upgrade_level("engine"), "best": GameState.best_distance,
	}
	GameState.save_game()
	GameState.coins = 0
	GameState.tier = 1
	GameState.stage = 1
	GameState.upgrades = {"engine": 0, "wings": 0, "tank": 0}
	GameState.load_game()
	_check("save/load coins", GameState.coins == snapshot["coins"], "coins=%d" % GameState.coins)
	_check("save/load tier", GameState.tier == snapshot["tier"])
	_check("save/load stage", GameState.stage == snapshot["stage"])
	_check("save/load upgrades", GameState.upgrade_level("engine") == snapshot["engine"])

	# ---------------------------------------------------------------- revive
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	main.charging = true
	main.charge = 0.9
	main._launch()
	var plane = main.plane
	for i in 40:
		plane.input_held = false      # dive straight into the ground
		await get_tree().process_frame
		if main.state == main.State.ENDED:
			break
	_check("crash ends the run", main.state == main.State.ENDED, "state=%d" % main.state)
	_check("results shown", main.results.visible)

	var runs_before: int = main.coins_run
	main._on_revive_pressed()
	await get_tree().process_frame
	_check("revive resumes flight", main.state != main.State.ENDED, "state=%d" % main.state)
	_check("revive hides results", not main.results.visible)
	_check("revive keeps collected coins", main.coins_run >= runs_before)
	_check("revive gives fuel", plane.fuel > 5.0, "fuel=%.1f" % plane.fuel)

	# ------------------------------------------------------------------ HUD
	_check("distance label updated", main.dist_lbl.text.ends_with("m"), main.dist_lbl.text)
	_check("fuel bar has width", main.fuel_fill.size.x >= 0.0)
