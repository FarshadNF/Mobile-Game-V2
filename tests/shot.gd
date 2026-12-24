extends Node
## Screenshot harness: renders scenes into an off-screen SubViewport at phone
## resolution and saves PNGs to res://tests/shots/.
##   godot --path . --rendering-driver opengl3 res://tests/shot.tscn -- <lang> [what]
## what: all | menu | hangar | game

var lang := "en"
var what := "all"
var size := Vector2i(720, 1280)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		lang = args[0]
	if args.size() > 1:
		what = args[1]
	if args.size() > 2:                      # e.g. 720x1600 to check tall / wide phones
		var wh := args[2].split("x")
		size = Vector2i(int(wh[0]), int(wh[1]))
		if size.y >= 1500:                    # tall phone: fake a camera hole + gesture bar
			UIKit.test_insets = Vector2(66, 30)
	Loc.set_lang(lang)
	UIKit.reset()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/shots"))
	GameState.reset_progress()
	GameState.coins = 4321
	GameState.level = 5
	GameState.tier = 7
	GameState.win_streak = 3
	GameState.star_chest = 11
	GameState.total_runs = 6
	GameState.upgrades = {"squad": 3, "power": 2, "income": 1}
	if what == "all" or what == "menu":
		await _menu()
	if what == "all" or what == "hangar":
		await _scene("hangar", "hangar")
	if what == "all" or what == "game":
		await _game()
	if what == "flight":
		await _flight()
	if what == "foes":
		await _foes()
	if what == "coo":
		await _coo()
	if what == "review":
		await _review()
	if what == "playthrough":
		await _playthrough()
	if what == "lt16":
		await _coo(16, "lid")
	if what == "lt20":
		await _coo(20, "gnome")
	if what == "sheet":
		await _sheet()
	if what == "arsenal":
		GameState.best_level = 30
		GameState.level = 30
		GameState.coins = 5000
		GameState.gears = 20
		GameState.gun_levels = {"nails": 4, "hose": 2}
		GameState.main_gun = "hose"
		await _scene("arsenal", "arsenal")
		await _scene("workshop", "workshop_ars")
	if what == "attacks":
		await _attacks()
	if what == "map2":
		await _map2()
	if what == "guns":
		await _guns()
	if what == "finish":
		await _finish()
	if what == "loot":
		await _loot()
	if what == "live":
		await _live()
	if what == "menubird":
		await _menubird()
	if what == "lt8":
		await _coo(8, "scare")
	if what == "lt12":
		await _coo(12, "hot")
	if what == "worlds":
		await _worlds()
	if what == "garage":
		GameState.parts = {"wings": 8, "engine": 5, "body": 3, "gun": 13}
		GameState.best_level = 20
		GameState.seen["beat_r_garage"] = true
		await _scene("workshop", "garage")
		GameState.parts = {"wings": 17, "engine": 18, "body": 19, "gun": 20}
		GameState.best_level = 100
		await _scene("workshop", "garage_t5")
	if what == "boss":
		GameState.parts = {"wings": 9, "engine": 9, "body": 9, "gun": 9}
		GameState.seen["intro"] = true
		for lv in [18, 24]:
			GameState.level = lv
			var sv := _vp()
			var g: Node = load("res://scenes/flight.tscn").instantiate()
			g.bot = true
			sv.add_child(g)
			await _wait(10)
			g.start()
			if lv == 24 or lv == 18:
				g._start_boss()
			else:
				g.bot = false
				g.dist = g.plan_len * 0.43
			var sim := preload("res://tests/flight_sim.gd").new()
			for f in 60 * 9:
				sim._bot(g)
				g.plane.invuln = 2.0
				await get_tree().process_frame
				if lv == 18 and f >= 100 and f % 25 == 0:
					await _snap(sv, "kseq_%03d" % f)
				if (lv == 24 or lv == 18) and f in [140, 200, 260, 330, 360, 420, 470, 520]:
					if g.boss != null and is_instance_valid(g.boss):
						g.boss.hp = maxf(g.boss.hp, g.boss.max_hp * 0.4)
					if f == 330 and g.boss != null and lv == 24:
						g.boss.hit(g.boss.max_hp * 0.6)
					await _snap(sv, "boss_%d_%d" % [lv, f])
				if lv == 6 and f == 100:
					g.plane.position.x = 200
				if lv == 20 and f in [40, 70, 100]:
					await _snap(sv, "baron_%d" % f)
			sim.free()
			sv.queue_free()
	if what == "story":
		await _story()
	if what == "cutscene":
		await _cutscene()
	if what == "motion":
		await _motion()
	if what == "ui":
		await _ui_pass()
	if what == "map":
		GameState.level = 30
		GameState.best_level = 30
		for lv in range(1, 30):
			GameState.medals[str(lv)] = [7, 3, 1, 5][lv % 4]
		await _scene("rally_map", "v4_map")
		await _scene("menu", "v4_menu2")
	if what == "all" or what == "themes":
		await _themes()
	if what == "all" or what == "cast":
		await _cast()
	get_tree().quit()


func _vp() -> SubViewport:
	var sv := SubViewport.new()
	sv.size = size
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_2d = Viewport.MSAA_4X
	add_child(sv)
	return sv


func _snap(sv: SubViewport, name: String) -> void:
	await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png("res://tests/shots/%s_%s.png" % [name, lang])


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _scene(scene: String, name: String) -> Node:
	var sv := _vp()
	var node: Node = load("res://scenes/%s.tscn" % scene).instantiate()
	sv.add_child(node)
	await _wait(20)
	await _snap(sv, name)
	sv.queue_free()
	return null


func _menu() -> void:
	var sv := _vp()
	var node: Node = load("res://scenes/menu.tscn").instantiate()
	sv.add_child(node)
	await _wait(30)
	await _snap(sv, "menu")
	node._open_missions()
	await _wait(25)
	await _snap(sv, "missions")
	node._open_daily()
	await _wait(25)
	await _snap(sv, "daily")
	node._open_settings()
	await _wait(25)
	await _snap(sv, "settings")
	sv.queue_free()


func _game() -> void:
	var sim := preload("res://tests/sim_test.gd").new()
	var sv := _vp()
	var g: Node = load("res://scenes/game.tscn").instantiate()
	sv.add_child(g)
	await _wait(15)
	await _snap(sv, "game_ready")
	g._start()
	var shots := {"gates": false, "flock": false, "boss": false, "runway": false, "win": false}
	var frames := 0
	while frames < 60 * 120:
		frames += 1
		sim._bot(g)
		await get_tree().process_frame
		if frames == 60 * 12:
			await _snap(sv, "game_gates")
		if frames == 60 * 24:
			await _snap(sv, "game_flock")
		if frames == 60 * 36:
			await _snap(sv, "game_mid")
		if not shots["boss"] and g.state == g.State.BOSS and g.boss != null and g.boss._enter >= 1.0:
			await _wait(60)
			shots["boss"] = true
			await _snap(sv, "game_boss")
		if not shots["runway"] and g.state == g.State.RUNWAY and g._runway_i >= 3:
			shots["runway"] = true
			await _snap(sv, "game_runway")
		if g.state == g.State.WIN or g.state == g.State.LOSE:
			break
	await _wait(150)
	await _snap(sv, "game_results")
	sv.queue_free()
	# lose card
	var sv2 := _vp()
	var g2: Node = load("res://scenes/game.tscn").instantiate()
	sv2.add_child(g2)
	await _wait(10)
	g2._start()
	await _wait(90)
	g2.lose_cause = "slipper"
	g2._lose_planes(g2.squad.count, "slipper")
	await _wait(120)
	await _snap(sv2, "game_lose")
	sv2.queue_free()
	sim.free()


func _flight() -> void:
	GameState.parts = {"wings": 9, "engine": 6, "body": 5, "gun": 13}
	GameState.level = 3
	GameState.best_level = 20
	await _scene("menu", "v4_menu")
	await _scene("workshop", "v4_workshop")
	GameState.seen.erase("intro")
	await _scene("intro", "v4_intro")
	var sim := preload("res://tests/flight_sim.gd").new()
	for lv in [9, 12]:
		GameState.level = lv
		var sv := _vp()
		var g: Node = load("res://scenes/flight.tscn").instantiate()
		g.bot = true
		sv.add_child(g)
		await _wait(15)
		if lv == 9:
			await _snap(sv, "v4_ready")
		g.start()
		var frames := 0
		var took := {}
		while frames < 60 * 150:
			frames += 1
			sim._bot(g)
			await get_tree().process_frame
			for sec in [9, 20, 33]:
				if lv == 9 and frames == 60 * sec:
					await _snap(sv, "v4_play_%d" % sec)
			if lv == 9 and not took.has("lost") and g.parts_lost > 0 and not g.plane.intact():
				took["lost"] = true
				await _wait(12)
				await _snap(sv, "v4_part_lost")
			if lv == 12 and not took.has("boss") and g.state == g.State.BOSS and g.boss != null and g.boss._enter >= 1.0:
				took["boss"] = true
				await _wait(90)
				await _snap(sv, "v4_boss_mom")
			if g.state == g.State.WIN or g.state == g.State.LOSE:
				break
		await _wait(150)
		await _snap(sv, "v4_results_%d" % lv)
		sv.queue_free()
	sim.free()


func _story() -> void:
	GameState.parts = {"wings": 1, "engine": 1, "body": 1, "gun": 1}
	GameState.seen["intro"] = true
	for lv in [1, 20]:
		GameState.level = lv
		var sv := _vp()
		var g: Node = load("res://scenes/flight.tscn").instantiate()
		sv.add_child(g)
		await _wait(50)
		await _snap(sv, "story_%d_a" % lv)
		g.dlg._i = 2
		g.dlg._show_line()
		await _wait(110)
		await _snap(sv, "story_%d_b" % lv)
		g.dlg._finish()
		await _wait(30)
		g.dlg.radio("r_lost", true)
		await _wait(30)
		await _snap(sv, "story_%d_radio" % lv)
		sv.queue_free()


func _cutscene() -> void:
	var sv := _vp()
	var host := Node2D.new()
	sv.add_child(host)
	await _wait(5)
	var i := 0
	for id in ["INTRO", "MOM-PRE", "LOOK4"]:
		CutscenePlayer.play_once(host, id, Callable(), 1, true)
		await _wait(80)
		var p: CutscenePlayer = host.get_child(host.get_child_count() - 1)
		await _snap(sv, "cs_%d_%s" % [i, id])
		p._dlg._finish()
		await _wait(90)
		await _snap(sv, "cs_%d_%s_b" % [i, id])
		p._finish()
		await _wait(30)
		i += 1
	sv.queue_free()


func _motion() -> void:
	GameState.parts = {"wings": 5, "engine": 5, "body": 9, "gun": 5}
	GameState.best_level = 140
	GameState.seen["intro"] = true
	var sim := preload("res://tests/flight_sim.gd").new()
	for lv in [2, 10, 125]:
		GameState.level = lv
		var sv := _vp()
		var g: Node = load("res://scenes/flight.tscn").instantiate()
		g.bot = true
		sv.add_child(g)
		await _wait(10)
		g.start()
		for f in 60 * 12:
			sim._bot(g)
			g.plane.invuln = 0.0 if f > 60 * 8 else g.plane.invuln
			if f == 60 * 7 and lv != 2:
				g.plane.attached["wing_l"] = false
				g.plane.attached["engine"] = false
				g.plane.plates = 0
			if f == 60 * 9 and lv == 10:
				g.bombs = 1
				g.use_bomb()
			await get_tree().process_frame
			if f in [60 * 5, 60 * 5 + 3, 60 * 5 + 6, 60 * 9 + 6, 60 * 11]:
				await _snap(sv, "motion_%d_%d" % [lv, f])
		sv.queue_free()
	sim.free()


func _worlds() -> void:
	GameState.parts = {"wings": 10, "engine": 8, "body": 8, "gun": 12}
	GameState.best_level = 100
	GameState.seen["intro"] = true
	var sim := preload("res://tests/flight_sim.gd").new()
	for lv in [3, 27, 51, 75, 99]:
		GameState.level = lv
		var sv := _vp()
		var g: Node = load("res://scenes/flight.tscn").instantiate()
		g.bot = true
		sv.add_child(g)
		await _wait(10)
		g.start()
		for f in 60 * 16:
			sim._bot(g)
			if f == 60 * 6 and g.pickups != null:
				g.pickups.add(g.plane.position + Vector2(-120, -300), "weapon:rockets")
				g.pickups.add(g.plane.position + Vector2(120, -300), "power")
			await get_tree().process_frame
		await _snap(sv, "world_%d" % lv)
		sv.queue_free()
	sim.free()


func _ui_pass() -> void:
	GameState.coins = 12345
	GameState.level = 30
	GameState.best_level = 30
	GameState.win_streak = 3
	GameState.seen["intro"] = true
	GameState.parts = {"wings": 9, "engine": 6, "body": 5, "gun": 13}
	for lv in range(1, 30):
		GameState.medals[str(lv)] = [7, 3, 1, 5][lv % 4]
	await _scene("menu", "ui_menu")
	if not GameState.missions.is_empty():          # one finished mission, today's gift taken
		GameState.missions[0]["progress"] = int(GameState.missions[0]["target"]) + 3
	if GameState.daily_available():
		GameState.claim_daily()
	for m in ["_open_missions", "_open_daily", "_open_settings"]:
		var sv := _vp()
		var node: Node = load("res://scenes/menu.tscn").instantiate()
		sv.add_child(node)
		await _wait(10)
		node.call(m)
		await _wait(30)
		await _snap(sv, "ui" + m)
		sv.queue_free()
	await _scene("workshop", "ui_workshop")
	await _scene("rally_map", "ui_map")
	# flight HUD + pause + results (win & lose)
	for mode in ["hud", "pause", "win", "lose"]:
		GameState.play_level = 26
		var sv2 := _vp()
		var g: Node = load("res://scenes/flight.tscn").instantiate()
		g.bot = true
		sv2.add_child(g)
		await _wait(10)
		g.start()
		await _wait(60 * 4)
		g.combo = 23
		g.combo_t = 2.0
		g.score = 12345
		if mode == "hud":                       # show the bomb aura and a damaged plane
			g.bombs = 2
			g._update_arsenal_ui()
			g.plane.attached["wing_l"] = false
			g.plane.attached["engine"] = false
			await _wait(20)
		match mode:
			"pause":
				g._toggle_pause()
				await _wait(20)
			"win":
				g.bolts = 345
				g.bolts_spawned = 400
				g._win()
				await _wait(150)
			"lose":
				g._lose()
				await _wait(220)
			_:
				await _wait(2)
		await _snap(sv2, "ui_flight_" + mode)
		get_tree().paused = false
		sv2.queue_free()
		await _wait(5)
	GameState.play_level = -1


func _themes() -> void:
	for i in ConfigBalance.THEMES.size():
		var sv := _vp()
		var sky := SquadSky.new()
		sv.add_child(sky)
		sky.setup(ConfigBalance.THEMES[i], Vector2(size))
		sky.offset = 4.0 * SquadSky.ROW - 300.0       # a landmark row on screen
		await _wait(12)
		await _snap(sv, "theme%d" % i)
		sv.queue_free()


## Every enemy and boss on one screen each, for art review.
func _cast() -> void:
	var sv := _vp()
	var sky := SquadSky.new()
	sv.add_child(sky)
	sky.setup(ConfigBalance.THEMES[0], Vector2(size))
	var sq := Squad.new()
	sq.position = Vector2(360, 1060)
	sv.add_child(sq)
	sq.setup(24, 6)
	var kinds := [["crow", Vector2(130, 260)], ["kite", Vector2(360, 470)], ["bomber", Vector2(560, 200)],
		["ufo", Vector2(170, 760)], ["storm", Vector2(520, 720)], ["chest", Vector2(580, 470)]]
	for kd in kinds:
		var e := SquadEnemy.new()
		e.setup(str(kd[0]), 100.0, 5, Vector2(size), sq)
		e.position = kd[1]
		e.anchored = true
		e.span = 300.0
		sv.add_child(e)
		e.set_process(false)
		e.position = kd[1]
		e._st = 1.0
		e._state = 1
		e.t = 1.0
		e.queue_redraw()
	var f := PigeonFlock.new()
	f.setup(9, 10.0)
	f.gun_interval = 1.0
	f.position = Vector2(150, 520)
	sv.add_child(f)
	await _wait(8)
	await _snap(sv, "cast_enemies")
	sv.queue_free()
	var sv2 := _vp()
	var sky2 := SquadSky.new()
	sv2.add_child(sky2)
	sky2.setup(ConfigBalance.THEMES[4], Vector2(size))
	var pos := [Vector2(190, 250), Vector2(540, 300), Vector2(190, 860), Vector2(540, 900)]
	for i in 4:
		var b := SquadBoss.new()
		b.setup(SquadBoss.KINDS[i], 1000.0, 3, 720.0, null, 3)
		b.position = pos[i]
		b.scale = Vector2(0.75, 0.75)
		b._enter = 1.0
		if i % 2 == 1:
			b._enter_phase2()
		b.t = 1.0
		sv2.add_child(b)
		b.set_process(false)
		b.position = pos[i]
		b.queue_redraw()
	await _wait(8)
	await _snap(sv2, "cast_bosses")
	sv2.queue_free()


## The variety archetypes, all spawned at once on a world-2 level.
func _foes() -> void:
	GameState.parts = {"wings": 9, "engine": 9, "body": 9, "gun": 9}
	GameState.seen["intro"] = true
	GameState.level = 30
	var sv := _vp()
	var g: Node = load("res://scenes/flight.tscn").instantiate()
	g.bot = true
	sv.add_child(g)
	await _wait(15)
	g.start()
	g.plan = []
	var u: float = g.u
	for ev: Dictionary in [{"type": "shield", "n": 2, "hp": 2.2 * u, "lid": 5.0 * u, "gun": 2.0},
			{"type": "turret", "n": 2, "hp": 3.0 * u, "gun": 2.0},
			{"type": "mine", "n": 3, "hp": 1.0 * u},
			{"type": "splitter", "n": 1, "hp": 6.0 * u, "chick": 0.7 * u, "gun": 2.5},
			{"type": "thief", "n": 1, "hp": 2.0 * u}]:
		g._spawn(ev)
	for i in 100:
		g.dist += 0.0
		await get_tree().process_frame
	await _snap(sv, "foes_a")
	for i in 60:
		await get_tree().process_frame
	await _snap(sv, "foes_b")
	sv.queue_free()


## Lieutenant Sergeant Coo (World 1, level 4): phase 1, then phase 2.
func _coo(lv: int = 4, tag: String = "coo") -> void:
	GameState.parts = {"wings": 3, "engine": 3, "body": 3, "gun": 3}
	GameState.seen["intro"] = true
	GameState.level = lv
	var sv := _vp()
	var g: Node = load("res://scenes/flight.tscn").instantiate()
	g.bot = true
	sv.add_child(g)
	await _wait(10)
	g.start()
	g._start_boss()
	var sim := preload("res://tests/flight_sim.gd").new()
	for f in 60 * 9:
		sim._bot(g)
		g.plane.invuln = 2.0
		await get_tree().process_frame
		if f in [150, 230]:
			await _snap(sv, "%s_p1_%d" % [tag, f])
		if f == 260 and g.boss != null and is_instance_valid(g.boss):
			g.boss.hit(g.boss.hp - g.boss.max_hp * 0.45)
		if f in [330, 420, 500]:
			await _snap(sv, "%s_p2_%d" % [tag, f])
	sv.queue_free()


## Main menu with a pigeon perched on the wing and the engine running.
func _menubird() -> void:
	GameState.seen["intro"] = true
	var sv := _vp()
	var m: Node = load("res://scenes/menu.tscn").instantiate()
	sv.add_child(m)
	await _wait(20)
	m.pad._land_bird()
	await _wait(150)
	await _snap(sv, "menu_bird")
	m.pad.poke(m.parade.position)
	await _wait(12)
	await _snap(sv, "menu_engine")
	sv.queue_free()


## Menu side buttons, the spin wheel mid-spin, the online chest and the shop.
func _live() -> void:
	GameState.seen["intro"] = true
	var sv := _vp()
	var m: Node = load("res://scenes/menu.tscn").instantiate()
	sv.add_child(m)
	await _wait(30)
	await _snap(sv, "live_menu")
	m._open_spin()
	await _wait(20)
	await _snap(sv, "live_spin")
	m._close_modal()
	m._open_chest()
	await _wait(20)
	await _snap(sv, "live_chest")
	sv.queue_free()
	await _wait(5)
	var sv2 := _vp()
	sv2.add_child(load("res://scenes/shop.tscn").instantiate())
	await _wait(30)
	await _snap(sv2, "live_shop")
	sv2.queue_free()


func _loot() -> void:
	GameState.level = 3
	var sv := _vp()
	var g: Node = load("res://scenes/flight.tscn").instantiate()
	g.bot = true
	sv.add_child(g)
	await _wait(15)
	g.start()
	await _wait(120)
	var kinds := ["weapon:nails", "weapon:saws", "weapon:rockets", "power", "drone", "bomb", "weapon:foam", "weapon:zapper"]
	for i in kinds.size():
		g.pickups.add(Vector2(110 + (i % 4) * 166, 380 + (i / 4) * 170), kinds[i])
	for it in g.pickups.items:
		it["vy"] = -9999.0
	g.set_process(false)
	g.pickups.set_process(false)
	for f in 20:
		g.pickups.tick(0.0, 0.0, Vector2(-999, -999), 0.0, 9999.0)
		await get_tree().process_frame
	await _snap(sv, "loot_a")
	await _wait(40)
	g.pickups.tick(0.6, 0.0, Vector2(-999, -999), 0.0, 9999.0)
	await _snap(sv, "loot_b")
	sv.queue_free()


func _finish() -> void:
	GameState.parts = {"wings": 9, "engine": 6, "body": 5, "gun": 13}
	GameState.level = 2
	var sim := preload("res://tests/flight_sim.gd").new()
	var sv := _vp()
	var g: Node = load("res://scenes/flight.tscn").instantiate()
	g.bot = true
	sv.add_child(g)
	await _wait(15)
	g.start()
	var took := {}
	for f in 60 * 200:
		sim._bot(g)
		await get_tree().process_frame
		if not took.has("pit") and g._pit != null and g._pit.position.y > 260.0:
			took["pit"] = true
			await _snap(sv, "fin_pit")
		if not took.has("gate") and g._gate != null and g._fin_leave:
			took["gate"] = true
			await _snap(sv, "fin_gate")
		if not took.has("pass") and g._gate != null and g._gate.crossed:
			took["pass"] = true
			await _wait(8)
			await _snap(sv, "fin_pass")
		if g.results != null:
			break
	print("FINISH TOOK ", took.keys(), " state=", g.state, " dist=", g.dist, "/", g.plan_len, " res=", g._res)
	sv.queue_free()


func _guns() -> void:
	GameState.parts = {"wings": 9, "engine": 6, "body": 5, "gun": 13}
	var sim := preload("res://tests/flight_sim.gd").new()
	for w in ["hose", "glue", "pump", "pepper", "balloon", "tennis", "yoyo", "darts", "extinguisher"]:
		GameState.level = 21
		var sv := _vp()
		var g: Node = load("res://scenes/flight.tscn").instantiate()
		g.bot = true
		sv.add_child(g)
		await _wait(15)
		g.start()
		g.weapon = w
		g.power = 3
		var best := 0
		for f in 60 * 14:
			sim._bot(g)
			g.weapon = w
			await get_tree().process_frame
			if f > 60 * 5 and g._st.size() > best and f % 20 == 0:
				best = g._st.size()
				await _snap(sv, "gun_" + w)
		if best == 0:
			await _snap(sv, "gun_" + w)
		print("GUN ", w, " status_max=", best, " state=", g.state)
		sv.queue_free()


func _map2() -> void:
	for lv in range(1, 40):
		GameState.medals[str(lv)] = [7, 3, 1, 5][lv % 4]
	for pair in [[7, 6, "map_l7"], [30, -1, "map_l30"], [24, 23, "map_l24"]]:
		GameState.level = int(pair[0])
		GameState.best_level = int(pair[0])
		var c := ConfigFile.new()
		c.set_value("map", "shown", int(pair[1]))
		c.save("user://map.cfg")
		var sv := _vp()
		var node: Node = load("res://scenes/rally_map.tscn").instantiate()
		sv.add_child(node)
		await _wait(30)
		await _snap(sv, str(pair[2]) + "_a")
		await _wait(130)
		await _snap(sv, str(pair[2]) + "_b")
		sv.queue_free()


func _attacks() -> void:
	GameState.parts = {"wings": 9, "engine": 6, "body": 5, "gun": 13}
	GameState.level = 3
	var sv := _vp()
	var g: Node = load("res://scenes/flight.tscn").instantiate()
	g.bot = true
	sv.add_child(g)
	await _wait(15)
	g.start()
	await _wait(60)
	var f: Node = g.field
	var x := 70.0
	for k in ["seed", "cherry", "feather", "ribbon", "nut", "spike", "sock", "boomerang"]:
		f.add_shot(Vector2(x, 330), Vector2(0, 1), k, 1)
		x += 82.0
	f.add_shot(Vector2(200, 150), Vector2(150, 380), "egg", 1)
	f.add_shot(Vector2(520, 150), Vector2(-60, 420), "waterbomb", 1)
	f.add_sight(Vector2(360, 200), Vector2(0.3, 1), 0.8)
	for sh in f.shots:
		if str(sh.get("mode", "")) == "lob":
			sh["age"] = float(sh["T"]) * 0.45
	await _wait(3)
	await _snap(sv, "attacks")
	sv.queue_free()


## Every screen, for the tidiness review.
func _review() -> void:
	GameState.best_level = 30
	GameState.gears = 12
	var sv := _vp()
	var m: Node = load("res://scenes/menu.tscn").instantiate()
	sv.add_child(m)
	await _wait(40)
	await _snap(sv, "r_menu")
	for f in ["_open_settings", "_open_missions", "_open_daily", "_open_event"]:
		m.call(f)
		await _wait(25)
		await _snap(sv, "r" + f)
		m.call("_close_modal")
		await _wait(10)
	sv.queue_free()
	for sc in ["workshop", "arsenal", "shop", "rally_map"]:
		var v := _vp()
		var n: Node = load("res://scenes/%s.tscn" % sc).instantiate()
		v.add_child(n)
		await _wait(40)
		await _snap(v, "r_" + sc)
		v.queue_free()
	GameState.level = 3
	var fv := _vp()
	var g: Node = load("res://scenes/flight.tscn").instantiate()
	fv.add_child(g)
	await _wait(30)
	await _snap(fv, "r_ready")
	g.bot = true
	g.start()
	await _wait(240)
	await _snap(fv, "r_play")
	g._toggle_pause()
	await _wait(20)
	await _snap(fv, "r_pause")
	g._toggle_pause()
	await _wait(10)
	g._win()
	await _wait(90)
	await _snap(fv, "r_win")
	fv.queue_free()
	var lv := _vp()
	var g2: Node = load("res://scenes/flight.tscn").instantiate()
	lv.add_child(g2)
	await _wait(30)
	g2.bot = true
	g2.start()
	await _wait(60)
	g2._lose()
	await _wait(90)
	await _snap(lv, "r_lose")
	lv.queue_free()


## Real gameplay frames: the bot plays several levels, one picture every few seconds.
func _playthrough() -> void:
	var sim := preload("res://tests/flight_sim.gd").new()
	for spec in [[2, 3], [9, 6], [22, 9], [27, 10]]:
		GameState.level = int(spec[0])
		GameState.best_level = int(spec[0])
		var pl := int(spec[1])
		GameState.parts = {"wings": pl, "engine": pl, "body": pl, "gun": pl}
		var sv := _vp()
		var g: Node = load("res://scenes/flight.tscn").instantiate()
		g.bot = true
		sv.add_child(g)
		await _wait(15)
		g.start()
		for f in 60 * 45:
			sim._bot(g)
			await get_tree().process_frame
			if f in [420, 1000, 1700, 2500]:
				await _snap(sv, "pt_%d_%d" % [int(spec[0]), f])
			if g.state == g.State.LOSE:
				break
		print("PT ", spec[0], " fps=", Engine.get_frames_per_second())
		sv.queue_free()
	sim.free()


func _sheet() -> void:
	GameState.medals["3"] = 7 | (1 << 3)
	GameState.level = 9
	GameState.best_level = 9
	var c := ConfigFile.new()
	c.set_value("map", "shown", 9)
	c.save("user://map.cfg")
	var sv := _vp()
	var m: Node = load("res://scenes/rally_map.tscn").instantiate()
	sv.add_child(m)
	await _wait(30)
	await _snap(sv, "sheet_map")
	m._open_sheet(9)
	await _wait(12)
	await _snap(sv, "sheet_now")
	m._sheet_hard = true
	m._open_sheet(3)
	await _wait(12)
	await _snap(sv, "sheet_hard")
	sv.queue_free()

