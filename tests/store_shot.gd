extends Node
## Renders store art from the real game renderer so the marketing material always
## matches what the game actually looks like.
##   godot --path . res://tests/store_shot.tscn -- <kind> <out> [w] [h]
## kind: icon | feature

var kind := "icon"
var out_path := "res://assets/icon/store.png"
var w := 512
var h := 512


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		kind = args[0]
	if args.size() > 1:
		out_path = args[1]
	if args.size() > 2:
		w = int(args[2])
	if args.size() > 3:
		h = int(args[3])
	await _run()


func _run() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(w, h)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_2d = Viewport.MSAA_4X
	sv.transparent_bg = kind == "adaptive_fg"
	add_child(sv)

	if kind != "adaptive_fg":
		var sky := StoreSky.new()
		sky.view = Vector2(w, h)
		sky.with_hills = kind != "icon" and kind != "adaptive_bg"
		sv.add_child(sky)

	var plane := PlayerPlane.new()
	plane.configure(250.0, 26.0, 1.0,
		ConfigBalance.tier_data(1)["color"], ConfigBalance.tier_data(1)["accent"],
		false, 0.0, 10000.0)
	sv.add_child(plane)

	if kind == "icon":
		plane.position = Vector2(w * 0.50, h * 0.49)
		plane.scale = Vector2(w / 192.0, w / 192.0)
		plane.rotation = -0.16
	elif kind == "adaptive_fg":
		# keep the aircraft inside the 66% safe zone Android may crop to
		plane.position = Vector2(w * 0.50, h * 0.52)
		plane.scale = Vector2(w / 235.0, w / 235.0)
		plane.rotation = -0.16
	elif kind == "adaptive_bg":
		plane.visible = false
	else:
		plane.position = Vector2(w * 0.215, h * 0.47)
		plane.scale = Vector2(h / 205.0, h / 205.0)
		plane.rotation = -0.10
		plane._prop = 0.85
		_add_banner(sv)

	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := sv.get_texture().get_image()
	img.save_png(out_path)
	print("saved ", out_path, " ", img.get_width(), "x", img.get_height())
	get_tree().quit()


func _add_banner(sv: SubViewport) -> void:
	var layer := CanvasLayer.new()
	sv.add_child(layer)
	var root := Control.new()
	root.theme = UIKit.theme()
	layer.add_child(root)
	UIKit.fill_parent(root)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UIKit.box(Color(0.039, 0.063, 0.125, 0.90), 28))
	root.add_child(panel)
	panel.anchor_left = 0.0
	panel.anchor_top = 0.5
	panel.anchor_right = 0.0
	panel.anchor_bottom = 0.5
	panel.offset_left = w * 0.455
	panel.offset_right = w * 0.96
	panel.offset_top = -132
	panel.offset_bottom = 132

	var vb := UIKit.vbox(6)
	panel.add_child(vb)

	var t := UIKit.label("SKY HARBOR", 76, Color.WHITE)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_constant_override("shadow_offset_y", 5)
	vb.add_child(t)

	var s := UIKit.label("LAUNCH  ·  FLY  ·  LAND", 30, UIKit.CYAN)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(s)

	var s2 := UIKit.label("Dodge the sky. Upgrade your fleet.", 26, Color(1, 1, 1, 0.72))
	s2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(s2)


func _add_coins(sv: SubViewport) -> void:
	for i in 4:
		var c := Pickup.new()
		c.setup(Pickup.COIN, Vector2(w * 0.075 + float(i) * 44.0, h * 0.64 - sin(float(i) * 0.8) * 30.0))
		sv.add_child(c)


## Painted sky used behind the marketing art: gradient, sun, clouds and hills.
class StoreSky extends Node2D:
	var view := Vector2(1024, 500)
	var with_hills := true
	var _grad: Texture2D

	func _ready() -> void:
		var img := Image.create(4, 256, false, Image.FORMAT_RGBA8)
		var top := Color(0.22, 0.55, 0.90)
		var bot := Color(0.82, 0.95, 1.00)
		for y in 256:
			var t := float(y) / 255.0
			var c := top.lerp(bot, pow(t, 0.85))
			for x in 4:
				img.set_pixel(x, y, c)
		_grad = ImageTexture.create_from_image(img)
		queue_redraw()

	func _draw() -> void:
		if _grad != null:
			draw_texture_rect(_grad, Rect2(Vector2.ZERO, view), false)

		var sp := Vector2(view.x * 0.78, view.y * 0.26)
		draw_circle(sp, view.y * 0.34, Color(1, 0.95, 0.70, 0.09))
		draw_circle(sp, view.y * 0.20, Color(1, 0.96, 0.74, 0.15))
		draw_circle(sp, view.y * 0.12, Color(1, 0.98, 0.88, 0.80))

		_cloud(Vector2(view.x * 0.16, view.y * 0.24), 0.95)
		_cloud(Vector2(view.x * 0.56, view.y * 0.16), 0.72)
		_cloud(Vector2(view.x * 0.72, view.y * 0.62), 1.25)
		_cloud(Vector2(view.x * 0.30, view.y * 0.72), 0.85)

		if with_hills:
			_hill(view.y * 0.80, 0.16, Color(0.55, 0.78, 0.62))
			_hill(view.y * 0.90, 0.22, Color(0.33, 0.62, 0.40))

	func _cloud(p: Vector2, s: float) -> void:
		var r := 42.0 * s
		var tint := Color(1, 1, 1, 0.60)
		draw_circle(p + Vector2(-r * 0.85, 0), r * 0.70, tint)
		draw_circle(p + Vector2(r * 0.15, -r * 0.25), r * 0.95, tint)
		draw_circle(p + Vector2(r * 1.05, r * 0.10), r * 0.66, tint)

	func _hill(base_y: float, amp: float, col: Color) -> void:
		var pts := PackedVector2Array()
		pts.append(Vector2(0, view.y))
		var steps := 24
		for i in steps + 1:
			var x := float(i) * view.x / float(steps)
			var y := base_y - sin(x * 0.006) * view.y * amp - sin(x * 0.017 + 1.3) * view.y * amp * 0.3
			pts.append(Vector2(x, y))
		pts.append(Vector2(view.x, view.y))
		draw_colored_polygon(pts, col)
