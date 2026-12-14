extends Node
## Headless integration test. Simulates real runs with an autopilot and reports
## camera framing, flight envelope, fuel budget and landing behaviour.
## Run:  godot --headless --path . res://tests/run_test.tscn

var out: FileAccess
var main: Node
var frame := 0
var log_lines: Array = []


func _ready() -> void:
	out = FileAccess.open("res://tests/result.txt", FileAccess.WRITE)
	get_window().size = Vector2i(720, 1280)
	await get_tree().process_frame
	await _scenario_framing()
	await _scenario_clear_flight()
	await _scenario_dive_crash()
	await _scenario_with_hazards()
	out.store_string("\n".join(log_lines))
	out.close()
	get_tree().quit()


## Simple rate controller: aim for a vertical speed that steers toward target_y.
func _autopilot(plane, target_y: float) -> void:
	var desired := clampf((target_y - plane.position.y) * 1.8, -420.0, 320.0)
	plane.input_held = plane.velocity.y > desired


func _log(s: String) -> void:
	log_lines.append(s)


func _new_run() -> Node:
	if main != null and is_instance_valid(main):
		main.queue_free()
		await get_tree().process_frame
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	return main


func _start() -> void:
	main.state = main.State.CHARGING
	main.charging = true
	main.charge = 0.7
	main._launch()


# ---------------------------------------------------------------- scenarios

func _scenario_framing() -> void:
	await _new_run()
	var plane = main.plane
	var cam = main.cam
	var sc = cam.get_screen_center_position()
	var screen_pos = plane.position - sc + main.view * 0.5
	_log("=== FRAMING ===")
	_log("view=%s ground_y=%.0f play=[%.0f..%.0f]" % [main.view, main.ground_y, main.play_top, main.play_bottom])
	_log("plane world=%s  camera center=%s" % [plane.position, sc])
	_log("plane SCREEN=%s   (target x=%.0f)" % [screen_pos, main.PLANE_SCREEN_X])
	_log("runway_x=%.0f  stage_len=%.0f  fuel=%.1f speed=%.0f lift=%.2f" % [
		main.runway_x, main.stage_len, plane.fuel, plane.speed, plane.lift])
	_log("")


func _scenario_clear_flight() -> void:
	await _new_run()
	_log("=== CLEAR FLIGHT (no hazards) ===")
	_start()
	var plane = main.plane
	var t := 0.0
	var min_y := 9999.0
	var max_y := -9999.0
	var min_sx := 9999.0
	var max_sx := -9999.0
	var landings := 0
	var touchdown_vy := 0.0
	var last_state = main.state
	var frames := 0
	while frames < 60 * 120:
		frames += 1
		# keep the sky empty for a pure flight test
		for ob in main.obstacles:
			if is_instance_valid(ob):
				ob.queue_free()
		main.obstacles.clear()

		var target := 620.0
		if plane.position.x > main.runway_x - 430.0:
			target = main.play_bottom + 40.0
		_autopilot(plane, target)

		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		min_y = minf(min_y, plane.position.y)
		max_y = maxf(max_y, plane.position.y)
		var sp = plane.position - main.cam.get_screen_center_position() + main.view * 0.5
		min_sx = minf(min_sx, sp.x)
		max_sx = maxf(max_sx, sp.x)

		if frames % 60 == 0:
			_log("   t=%5.1f y=%6.0f vy=%6.0f fuel=%5.2f held=%s x=%6.0f st=%d" % [
				t, plane.position.y, plane.velocity.y, plane.fuel, plane.input_held,
				plane.position.x, main.state])

		if main.state == main.State.LANDING and last_state != main.State.LANDING:
			landings += 1
			touchdown_vy = plane.velocity.y
			_log("  landing #%d at x=%.0f (runway %.0f..%.0f) vy=%.0f t=%.1fs fuel=%.1f" % [
				landings, plane.position.x, main.runway_x, main.runway_x + ConfigBalance.RUNWAY_LEN,
				touchdown_vy, t, plane.fuel])
		last_state = main.state
		if main.state == main.State.ENDED:
			break

	_log("  survived %.1fs  landings=%d  stage=%d  coins=$%d" % [t, landings, main.stage, main.coins_run])
	_log("  y range %.0f..%.0f   plane screen x range %.0f..%.0f" % [min_y, max_y, min_sx, max_sx])
	_log("  final state=%s" % main.state)
	_log("")


func _scenario_dive_crash() -> void:
	await _new_run()
	_log("=== DIVE TEST (never climb) ===")
	_start()
	var plane = main.plane
	var t := 0.0
	var frames := 0
	while frames < 60 * 20:
		frames += 1
		plane.input_held = false
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if main.state == main.State.ENDED:
			break
	_log("  ended=%s after %.2fs at y=%.0f x=%.0f  results_visible=%s" % [
		main.state == main.State.ENDED, t, plane.position.y, plane.position.x, main.results.visible])
	_log("")


func _scenario_with_hazards() -> void:
	await _new_run()
	_log("=== HAZARD RUN (autopilot, hazards on) ===")
	_start()
	var plane = main.plane
	var t := 0.0
	var frames := 0
	var near_misses := 0
	while frames < 60 * 60:
		frames += 1
		var target := 640.0
		if plane.position.x > main.runway_x - 430.0:
			target = main.play_bottom + 40.0
		_autopilot(plane, target)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		near_misses = main.near_misses
		if main.state == main.State.ENDED:
			break
	_log("  %.1fs  state=%s  stage=%d  coins=$%d  combo=%d  near=%d" % [
		t, main.state, main.stage, main.coins_run, main.max_combo, near_misses])
	_log("  obstacles alive=%d pickups alive=%d" % [main.obstacles.size(), main.pickups.size()])
	_log("  result title: %s" % main.res_title.text)
	_log("  result body: %s" % main.res_body.text.replace("\n", " | "))
	_log("  result coins: %s" % main.res_coins.text.replace("\n", " | "))
	_log("")
