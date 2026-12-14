extends Node
## Visual check for the "evolution + personality" pass. Renders:
##   gallery_planes.png  - same plane at part levels 0/4/8/12 and 4 moods
##   gallery_hazards.png - slipper + cow next to a bird
## godot --path . res://tests/gallery.tscn

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/shots"))
	await _planes()
	await _hazards()
	get_tree().quit()


func _sv(size: Vector2i, bg: Color) -> SubViewport:
	var sv := SubViewport.new()
	sv.size = size
	sv.transparent_bg = false
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_2d = Viewport.MSAA_4X
	add_child(sv)
	var r := ColorRect.new()
	r.color = bg
	r.size = Vector2(size)
	sv.add_child(r)
	return sv


func _save(sv: SubViewport, name: String) -> void:
	for i in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png("res://tests/shots/" + name)
	sv.queue_free()


func _plane(sv: SubViewport, pos: Vector2, tier: int, lv: int, mood: String, sc: float = 2.2) -> PlayerPlane:
	var d := ConfigBalance.tier_data(tier)
	var p := PlayerPlane.new()
	p.configure(250, 30, 1, d["color"], d["accent"], d["jet"], 0, 9999)
	p.set_parts(lv, lv, lv)
	p.position = pos
	p.scale = Vector2(sc, sc)
	sv.add_child(p)
	if mood != "normal":
		p.react(mood, 99)
	var l := Label.new()
	l.text = "T%d  Lv%d  %s" % [tier, lv, mood]
	l.position = pos + Vector2(-90, 70)
	l.add_theme_font_size_override("font_size", 22)
	sv.add_child(l)
	return p


func _planes() -> void:
	var sv := _sv(Vector2i(900, 1100), Color(0.36, 0.64, 0.92))
	_plane(sv, Vector2(220, 130), 1, 0, "normal")
	_plane(sv, Vector2(660, 130), 3, 4, "normal")
	_plane(sv, Vector2(220, 380), 5, 8, "normal")
	_plane(sv, Vector2(660, 380), 10, 12, "normal")
	_plane(sv, Vector2(220, 640), 2, 6, "scared")
	_plane(sv, Vector2(660, 640), 4, 6, "happy")
	_plane(sv, Vector2(220, 900), 6, 6, "dizzy")
	_plane(sv, Vector2(660, 900), 7, 10, "wow").boost(99)
	await _save(sv, "gallery_planes.png")


func _hazards() -> void:
	var sv := _sv(Vector2i(900, 360), Color(0.36, 0.64, 0.92))
	var kinds := ["bird", "slipper", "cow"]
	for i in kinds.size():
		var ob := Obstacle.new()
		ob.setup(kinds[i], Vector2(170 + i * 280, 200), 1.0)
		ob.scale = Vector2(2.2, 2.2)
		ob.set_physics_process(false)
		sv.add_child(ob)
	await _save(sv, "gallery_hazards.png")
