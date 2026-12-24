extends Node
## "Game feel" helpers: camera shake, screen flash, particle bursts, floating
## score text and haptics. Call Juice.bind() once from the gameplay scene.

var _cam: Camera2D
var _world: Node2D
var _trauma := 0.0
var _max_offset := 26.0
var _dot: Texture2D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func bind(world: Node2D, cam: Camera2D) -> void:
	_world = world
	_cam = cam


func unbind() -> void:
	_cam = null
	_world = null
	_trauma = 0.0


func _process(delta: float) -> void:
	if _cam == null or not is_instance_valid(_cam):
		return
	if _trauma > 0.0:
		_trauma = maxf(0.0, _trauma - delta * 2.2)
		var s := _trauma * _trauma
		if GameState.get_setting("shake"):
			_cam.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _max_offset * s
			_cam.zoom = Vector2.ONE * (1.0 + _max_offset * s * 2.2 / 720.0)     # so the shake never shows the picture's edge
		else:
			_cam.offset = Vector2.ZERO
			_cam.zoom = Vector2.ONE
	elif _cam.offset != Vector2.ZERO or _cam.zoom != Vector2.ONE:
		_cam.offset = Vector2.ZERO
		_cam.zoom = Vector2.ONE


func shake(strength: float = 0.6) -> void:
	_trauma = clampf(maxf(_trauma, strength), 0.0, 1.0)


func haptic(ms: int = 30) -> void:
	if not GameState.get_setting("haptics"):
		return
	Input.vibrate_handheld(ms)


# --------------------------------------------------------------- textures ---

func dot_texture() -> Texture2D:
	if _dot != null:
		return _dot
	var size := 24
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size * 0.5, size * 0.5)
	for y in size:
		for x in size:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c) / (size * 0.5)
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	_dot = ImageTexture.create_from_image(img)
	return _dot


# -------------------------------------------------------------- particles ---

func burst(pos: Vector2, color: Color, count: int = 14, speed: float = 240.0) -> void:
	if _world == null or not is_instance_valid(_world):
		return
	var em := CPUParticles2D.new()
	em.texture = dot_texture()
	em.position = pos
	em.amount = maxi(count, 1)
	em.lifetime = 0.55
	em.one_shot = true
	em.explosiveness = 1.0
	em.direction = Vector2(0, -1)
	em.spread = 180.0
	em.gravity = Vector2(0, 520)
	em.initial_velocity_min = speed * 0.35
	em.initial_velocity_max = speed
	em.scale_amount_min = 0.35
	em.scale_amount_max = 0.85
	em.color = color
	em.emitting = true
	_world.add_child(em)
	em.finished.connect(func() -> void:
		if is_instance_valid(em):
			em.queue_free()
	)


func trail_puff(pos: Vector2, color: Color) -> void:
	if _world == null or not is_instance_valid(_world):
		return
	var em := CPUParticles2D.new()
	em.texture = dot_texture()
	em.position = pos
	em.amount = 6
	em.lifetime = 0.4
	em.one_shot = true
	em.explosiveness = 1.0
	em.direction = Vector2(-1, 0)
	em.spread = 40.0
	em.gravity = Vector2(0, 0)
	em.initial_velocity_min = 20.0
	em.initial_velocity_max = 70.0
	em.scale_amount_min = 0.3
	em.scale_amount_max = 0.7
	em.color = color
	em.emitting = true
	_world.add_child(em)
	em.finished.connect(func() -> void:
		if is_instance_valid(em):
			em.queue_free()
	)


# ------------------------------------------------------------ float text ----

func float_text(pos: Vector2, text: String, color: Color = Color(1, 1, 1), size: int = 30) -> void:
	if _world == null or not is_instance_valid(_world):
		return
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = pos + Vector2(-120, -18)
	l.size = Vector2(240, 40)
	l.z_index = 60
	_world.add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 70.0, 0.85).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "modulate:a", 0.0, 0.85).set_delay(0.3)
	tw.chain().tween_callback(l.queue_free)


# ------------------------------------------------------------------ flash ---

func flash(color: Color = Color(1, 1, 1), dur: float = 0.22, strength: float = 0.8) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	get_tree().root.add_child(layer)
	var rect := ColorRect.new()
	rect.color = Color(color.r, color.g, color.b, strength)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	var tw := rect.create_tween()
	tw.tween_property(rect, "color:a", 0.0, dur)
	tw.tween_callback(func() -> void:
		if is_instance_valid(layer):
			layer.queue_free()
	)
