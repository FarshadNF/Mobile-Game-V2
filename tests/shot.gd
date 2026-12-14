extends Node
## Screenshot harness. Renders a scene into an off-screen SubViewport at exact
## device resolution so captures match what a phone shows.
##   godot --path . res://tests/shot.tscn -- <scene> <outfile> [action] [w,h]
## action: "" | "play" | "landing" | "results" | "pause" | "missions" | "settings" | "buy"

var _scene := "menu"
var _out := "res://tests/shots/menu.png"
var _action := ""
var _size := Vector2i(720, 1280)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_scene = args[0]
	if args.size() > 1:
		_out = args[1]
	if args.size() > 2:
		_action = args[2]
	if args.size() > 3:
		_size = Vector2i(int(args[3]), int(args[4]))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/shots"))
	await _run()


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = _size
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.handle_input_locally = false
	sv.msaa_2d = Viewport.MSAA_4X
	add_child(sv)

	var node: Node
	match _scene:
		"main":
			node = load("res://scenes/main.tscn").instantiate()
		"hangar":
			node = load("res://scenes/hangar.tscn").instantiate()
		_:
			node = load("res://scenes/menu.tscn").instantiate()
	sv.add_child(node)
	await get_tree().process_frame
	await get_tree().process_frame

	match _action:
		"play":
			node.charging = true
			node.charge = 0.85
			node._launch()
			var plane = node.plane
			plane.grant_invuln(999.0)   # screenshot pass: do not end the run early
			for i in 420:
				plane.input_held = plane.position.y > 700.0
				await get_tree().process_frame
		"landing":
			node.charging = true
			node.charge = 0.85
			node._launch()
			var p2 = node.plane
			var guard := 0
			while guard < 3000:
				guard += 1
				var target := 620.0
				if p2.position.x > node.runway_x - 430.0:
					target = node.play_bottom + 40.0
				p2.input_held = p2.position.y > target
				await get_tree().process_frame
				if node.state == node.State.LANDING:
					break
			for i in 6:
				await get_tree().process_frame
		"results":
			node.charging = true
			node.charge = 0.7
			node._launch()
			var p3 = node.plane
			var g2 := 0
			while g2 < 900:
				g2 += 1
				p3.input_held = p3.position.y > 620.0
				await get_tree().process_frame
				if node.state == node.State.ENDED:
					break
			for i in 45:
				await get_tree().process_frame
		"pause":
			node.charging = true
			node.charge = 0.85
			node._launch()
			for i in 60:
				await get_tree().process_frame
			node._toggle_pause()
			for i in 6:
				await get_tree().process_frame
		"missions":
			node._open_missions()
			for i in 6:
				await get_tree().process_frame
		"settings":
			node._open_settings()
			for i in 6:
				await get_tree().process_frame
		"showcase":
			node.charging = true
			node.charge = 0.85
			node._launch()
			var pl = node.plane
			pl.grant_invuln(999.0)
			for i in 30:
				pl.input_held = pl.position.y > 700.0
				await get_tree().process_frame
			# clear the sky ahead, then place a curated set of things to look at
			for ob in node.obstacles:
				if is_instance_valid(ob):
					ob.queue_free()
			node.obstacles = []
			for pk in node.pickups:
				if is_instance_valid(pk):
					pk.queue_free()
			node.pickups = []
			var cx = pl.position.x
			var top: float = node.play_top
			var span: float = node.play_bottom - top
			var vw: float = node.view.x
			# world x for a given fraction across the screen (plane sits at 205px)
			var wx := func(fx: float) -> float: return cx + fx * vw - 205.0
			# coin arc the player is about to sweep through
			for i in 7:
				var t := float(i) / 6.0
				node._add_coin(Vector2(wx.call(0.42 + t * 0.34), top + span * (0.44 - sin(t * PI) * 0.13)))
			var kinds := ["bird", "balloon", "drone", "ufo", "storm", "meteor"]
			var spots := [
				Vector2(0.56, 0.26), Vector2(0.86, 0.19), Vector2(0.70, 0.52),
				Vector2(0.93, 0.60), Vector2(0.34, 0.72), Vector2(0.78, 0.84),
			]
			for i in kinds.size():
				var ob2 := Obstacle.new()
				var sp: Vector2 = spots[i]
				ob2.setup(str(kinds[i]), Vector2(wx.call(sp.x), top + span * sp.y), 1.0)
				node.world.add_child(ob2)
				node.obstacles.append(ob2)
			var pkinds := [Pickup.FUEL, Pickup.SHIELD, Pickup.MAGNET, Pickup.X2]
			for i in pkinds.size():
				var pk2 := Pickup.new()
				pk2.setup(int(pkinds[i]), Vector2(wx.call(0.44 + float(i) * 0.10), top + span * 0.68))
				node.world.add_child(pk2)
				node.pickups.append(pk2)
			for i in 20:
				pl.input_held = pl.position.y > 700.0
				await get_tree().process_frame
		"buy":
			for i in 6:
				await get_tree().process_frame

	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := sv.get_texture().get_image()
	img.save_png(_out)
	print("canvas=", node.get_viewport_rect().size, " subviewport=", sv.size)
	print("saved ", _out, " ", img.get_width(), "x", img.get_height())
	get_tree().quit()
