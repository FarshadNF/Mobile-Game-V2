class_name CutscenePlayer
extends CanvasLayer
## Plays a data-driven comic cutscene (Cutscenes.DATA[id]): one full-screen
## panel at a time with a slow Ken Burns move, its lines in the DialogueBox.
## Tap advances the lines; after the last line the next panel cross-fades in.
## Missing panel art falls back to the previous panel (or a world card), so
## the story already plays before every illustration exists.
##
##   CutscenePlayer.play_once(self, "MOM-PRE", func(): ...)

signal finished(id: String)

var view := Vector2(720, 1280)
var _id := ""
var _panels: Array = []
var _i := -1
var _done: Callable
var _sprite: Sprite2D
var _fade: ColorRect
var _dlg: DialogueBox
var _fallback := "card_world_1"
var _kb: Tween
var _frame: ColorRect
var _edge: ColorRect
const FRAME_H := 0.78          # panel frame height as a share of the screen (2:3 art)


static func seen(id: String) -> bool:
	return GameState.seen.has("cs_" + id)


static func exists(id: String) -> bool:
	return Cutscenes.DATA.has(id)


## Adds a player under `parent` and runs `id` unless already seen. Calls
## `done` either way. Returns true if something is shown.
static func play_once(parent: Node, id: String, done: Callable = Callable(), world := 1, force := false) -> bool:
	if not exists(id) or (seen(id) and not force):
		if done.is_valid():
			done.call()
		return false
	var p := CutscenePlayer.new()
	p._fallback = "card_world_%d" % clampi(world, 1, 6)
	parent.add_child(p)
	p.start(id, done)
	return true


func _ready() -> void:
	layer = 75
	process_mode = Node.PROCESS_MODE_ALWAYS
	view = get_viewport().get_visible_rect().size


func start(id: String, done: Callable) -> void:
	_id = id
	_done = done
	_panels = Cutscenes.DATA.get(id, [])
	GameState.seen["cs_" + id] = true
	GameState.save_game()
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08)
	bg.size = view
	bg.mouse_filter = Control.MOUSE_FILTER_STOP     # swallow taps meant for the game
	add_child(bg)
	# 2:3 comic panels sit in a clipped frame above the dialogue box; tall 9:16
	# pictures (the intro comic) still fill the whole screen.
	_frame = ColorRect.new()
	_frame.color = Color(0.06, 0.05, 0.08)
	_frame.size = view
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	add_child(_frame)
	_sprite = Sprite2D.new()
	_sprite.centered = true
	_sprite.position = view * 0.5
	_frame.add_child(_sprite)
	_edge = ColorRect.new()
	_edge.color = Color(0.169, 0.129, 0.208)
	_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge.visible = false
	add_child(_edge)
	var ui := Control.new()
	ui.theme = UIKit.theme()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)
	UIKit.fill_parent(ui)
	# skip sits above the dialogue box (its full-screen tap catcher is layer 76)
	var top := CanvasLayer.new()
	top.layer = 77
	add_child(top)
	var tui := Control.new()
	tui.theme = UIKit.theme()
	tui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(tui)
	UIKit.fill_parent(tui)
	var skip := UIKit.button(Loc.t("skip"), 70, 26)
	UIKit.corner(skip, "tr", 170, 70, 18, 24)
	skip.pressed.connect(_finish)
	tui.add_child(skip)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_fade)
	UIKit.fill_parent(_fade)
	_dlg = DialogueBox.new()
	add_child(_dlg)
	_dlg.layer = 76
	Audio.play_music("story")
	_next.call_deferred()


func _key_for(panel: Dictionary) -> String:
	var k := str(panel.get("img", ""))
	if Art.has(k):
		return k
	if _sprite.texture != null:
		return ""                                  # keep the previous picture
	return _fallback if Art.has(_fallback) else ""


func _next() -> void:
	if _id == "":
		return
	_i += 1
	if _i >= _panels.size():
		_finish()
		return
	var panel: Dictionary = _panels[_i]
	var key := _key_for(panel)
	var tw := create_tween()
	if _i > 0 and key != "":
		tw.tween_property(_fade, "color:a", 1.0, 0.25)
	tw.tween_callback(func() -> void:
		if key != "":
			_show_image(key)
		Audio.play("ui_click", 1.0 + 0.04 * _i, -12.0))
	tw.tween_property(_fade, "color:a", 0.0, 0.35)
	tw.tween_interval(0.25)
	tw.tween_callback(func() -> void:
		if _dlg == null:
			return
		var lines: Array = panel.get("lines", [])
		if lines.is_empty():
			get_tree().create_timer(2.2).timeout.connect(_next)
		else:
			_dlg.play_lines(lines, _next, 0.0))


func _show_image(key: String) -> void:
	var tx := Art.tex(key)
	if tx == null:
		return
	_sprite.texture = tx
	var tall := tx.get_size().y / tx.get_size().x >= 1.65
	var box := view if tall else Vector2(view.x, roundf(view.y * FRAME_H))
	_frame.size = box
	_edge.visible = not tall
	_edge.position = Vector2(0, box.y - 3)
	_edge.size = Vector2(view.x, 6)
	var s := maxf(box.x / tx.get_size().x, box.y / tx.get_size().y)
	# alternate push-in / pull-out and drift direction so panels feel shot, not slid
	var push := _i % 2 == 0
	var dir := Vector2(1 if _i % 3 == 0 else -1, 1 if _i % 2 == 0 else -1) * Vector2(14, 22)
	_sprite.scale = Vector2.ONE * s * (1.04 if push else 1.14)
	_sprite.position = box * 0.5 + dir
	if _kb != null and _kb.is_valid():
		_kb.kill()
	_kb = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_kb.tween_property(_sprite, "scale", Vector2.ONE * s * (1.14 if push else 1.04), 9.0)
	_kb.tween_property(_sprite, "position", box * 0.5 - dir, 9.0)


func _finish() -> void:
	if _id == "":
		return
	var id := _id
	_id = ""
	_dlg = null
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.25)
	tw.tween_callback(func() -> void:
		finished.emit(id)
		if _done.is_valid():
			_done.call()
		queue_free())
