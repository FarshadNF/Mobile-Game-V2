extends Node
## Hard tier bookkeeping: separate medals, gears once per new medal, frontier stays normal.
func _ready() -> void:
	GameState.reset_progress()
	GameState.level = 5
	GameState.best_level = 5
	GameState.gears = 0
	GameState.add_medals(3, 7)
	var ok := true
	for run in 2:
		GameState.play_level = 3
		GameState.play_hard = true
		var g: Node = load("res://scenes/flight.tscn").instantiate()
		add_child(g)
		await get_tree().process_frame
		ok = ok and g.hard
		g.state = g.State.PLAY
		g._win()
		await get_tree().process_frame
		g.bank(1)
		g.queue_free()
		await get_tree().process_frame
		print("run %d gears %d normal %d hard %d next %d hard_next %s" % [run, GameState.gears, GameState.medal_mask(3), GameState.medal_mask(3, true), GameState.play_level, GameState.play_hard])
	ok = ok and GameState.gears == 4 and GameState.medal_mask(3) == 7 and GameState.medal_mask(3, true) == 5
	GameState.play_level = -1
	var f: Node = load("res://scenes/flight.tscn").instantiate()
	GameState.play_hard = true
	add_child(f)
	await get_tree().process_frame
	ok = ok and not f.hard
	print("HARD TEST: ", "PASS" if ok else "FAIL")
	get_tree().quit()
