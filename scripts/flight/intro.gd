extends Node2D
## Wordless intro comic (6 panels). Tap = next panel, SKIP = straight to play.
## Shown once, before the first level. Panels: assets/art/comic_01..06.

var panels: Array = []
var i := -1
var sprite: Sprite2D
var fade: ColorRect
var view := Vector2(720, 1280)
var _busy := false
var next_scene := "res://scenes/flight.tscn"


func _ready() -> void:
	view = get_viewport_rect().size
	for n in range(1, 10):
		var key := "comic_%02d" % n
		if Art.has(key):
			panels.append(key)
	if panels.is_empty():
		_finish()
		return
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08)
	bg.size = view
	add_child(bg)
	sprite = Sprite2D.new()
	sprite.centered = true
	sprite.position = view * 0.5
	add_child(sprite)
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui := Control.new()
	ui.theme = UIKit.theme()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	UIKit.fill_parent(ui)
	var skip := UIKit.button(Loc.t("skip"), 70, 26)
	UIKit.corner(skip, "tr", 170, 70, 18, 24)
	skip.pressed.connect(_finish)
	ui.add_child(skip)
	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 1)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fade)
	UIKit.fill_parent(fade)
	Audio.play_music("menu")
	_next()


func _unhandled_input(event: InputEvent) -> void:
	var tap: bool = (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if tap:
		_next()


func _next() -> void:
	if _busy:
		return
	_busy = true
	i += 1
	if i >= panels.size():
		_finish()
		return
	var tw := create_tween()
	if i > 0:
		tw.tween_property(fade, "color:a", 1.0, 0.25)
	tw.tween_callback(func() -> void:
		var tx := Art.tex(panels[i])
		sprite.texture = tx
		var s := maxf(view.x / tx.get_size().x, view.y / tx.get_size().y)
		sprite.scale = Vector2(s, s) * 1.04
		sprite.position = view * 0.5 + Vector2(10, 14)
		var kb := create_tween().set_parallel(true)
		kb.tween_property(sprite, "scale", Vector2(s, s) * 1.12, 6.0)
		kb.tween_property(sprite, "position", view * 0.5 - Vector2(10, 14), 6.0)
		Audio.play("whistle" if i == panels.size() - 1 else "click", 1.0 + 0.05 * i, -8.0))
	tw.tween_property(fade, "color:a", 0.0, 0.3)
	tw.tween_callback(func() -> void: _busy = false)


func _finish() -> void:
	GameState.seen["intro"] = true
	GameState.save_game()
	get_tree().change_scene_to_file(next_scene)
