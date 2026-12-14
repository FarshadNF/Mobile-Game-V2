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
	Loc.set_lang(lang)
	UIKit.reset()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/shots"))
	GameState.reset_progress()
	GameState.coins = 4321
	GameState.level = 3
	GameState.tier = 4
	GameState.total_runs = 6
	GameState.upgrades = {"squad": 3, "power": 2, "income": 1}
	if what == "all" or what == "menu":
		await _menu()
	if what == "all" or what == "hangar":
		await _scene("hangar", "hangar")
	if what == "all" or what == "game":
		await _game()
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
		if not shots["gates"] and frames > 60 * 2:
			for th in g.things.get_children():
				if th is SquadGate and th.position.y > 520.0 and th.position.y < 640.0:
					shots["gates"] = true
					await _snap(sv, "game_gates")
					break
		if not shots["flock"]:
			for th in g.things.get_children():
				if th is PigeonFlock and th.position.y > 420.0 and th.position.y < 520.0:
					shots["flock"] = true
					await _snap(sv, "game_flock")
					break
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
