class_name DialogueBox
extends CanvasLayer
## Character dialogue, two ways:
##  - play(id): a blocking conversation (portrait, name tag, typewriter text,
##    tap to continue, SKIP). Used before/after levels and in the garage.
##  - radio(id): a small line at the top of the screen that hides itself and
##    never pauses play. Used for tutorial hints and in-flight reactions.
## Each beat plays once per save (GameState.seen["beat_<id>"]) unless forced.

signal finished(id: String)

const CREAM := Color(0.98, 0.93, 0.82)
const INK := Color(0.169, 0.129, 0.208)

var view := Vector2(720, 1280)
var _lines: Array = []
var _i := 0
var _id := ""
var _done: Callable
var _root: Control
var _panel: PanelContainer
var _text: Label
var _name: Label
var _name_pill: PanelContainer
var _badge: Panel
var _por: TextureRect
var _hint: Label
var _typing: Tween
var _last_who := ""
# radio
var _radio_q: Array = []
var _radio: PanelContainer
var _radio_busy := false


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	view = get_viewport().get_visible_rect().size


static func seen(id: String) -> bool:
	return GameState.seen.has("beat_" + id)


static func mark(id: String) -> void:
	GameState.seen["beat_" + id] = true


func busy() -> bool:
	return _root != null


## Blocking conversation. Calls `done` when finished (or right away if the
## beat doesn't exist / was already seen and force is false).
func play(id: String, done: Callable = Callable(), force: bool = false) -> bool:
	if not Story.has_beat(id) or (seen(id) and not force) or _root != null:
		if done.is_valid():
			done.call()
		return false
	mark(id)
	_id = id
	_lines = Story.lines(id)
	_i = 0
	_done = done
	_build()
	_show_line()
	return true


## Plays raw lines ([who, expr, en, fa] ...) with no "seen" bookkeeping.
## Used by the cutscene player (light dim so the comic panel stays readable).
func play_lines(lines: Array, done: Callable = Callable(), dim_to: float = 0.12) -> bool:
	if lines.is_empty() or _root != null:
		if done.is_valid():
			done.call()
		return false
	_id = ""
	_lines = lines
	_i = 0
	_done = done
	_dim_to = dim_to
	_build()
	_show_line()
	return true


var _dim_to := 0.5


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_root.gui_input.connect(_on_input)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.06, 0.0)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	dim.create_tween().tween_property(dim, "color:a", _dim_to, 0.25)
	_dim_to = 0.5

	_panel = PanelContainer.new()
	var slim := UIKit.kit_box("kit_inset_s", 34.0, -1.0, Vector4(26, 22, 26, 22))
	_panel.add_theme_stylebox_override("panel", slim if slim != null else UIKit.panel_box(26))
	_panel.position = Vector2(20, view.y - 330)
	_panel.size = Vector2(view.x - 40, 250)
	_panel.custom_minimum_size = _panel.size
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_panel)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_top", 26)
	m.add_theme_constant_override("margin_bottom", 18)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(m)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.add_theme_font_override("font", UIKit.body_font())
	_text.add_theme_font_size_override("font_size", 32)
	_text.add_theme_color_override("font_color", Color(1, 0.97, 0.9))
	_text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
	_text.add_theme_constant_override("outline_size", 4)
	_text.custom_minimum_size = Vector2(view.x - 140, 170)
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(_text)

	# portrait badge (cream circle, portrait clipped inside it)
	_badge = Panel.new()
	var bs := StyleBoxFlat.new()
	bs.bg_color = CREAM
	bs.set_corner_radius_all(110)
	bs.border_color = INK
	bs.set_border_width_all(6)
	_badge.add_theme_stylebox_override("panel", bs)
	_badge.size = Vector2(200, 200)
	_badge.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_badge)
	_por = TextureRect.new()
	_por.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_por.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_por.position = Vector2(6, 10)
	_por.size = Vector2(188, 196)
	_por.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.add_child(_por)

	_name_pill = PanelContainer.new()
	_name_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_name_pill)
	_name = Label.new()
	_name.add_theme_font_override("font", UIKit.font())
	_name.add_theme_font_size_override("font_size", 26)
	_name.add_theme_color_override("font_color", Color.WHITE)
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_pill.add_child(_name)

	_hint = Label.new()
	_hint.text = "▼"
	_hint.add_theme_font_size_override("font_size", 26)
	_hint.add_theme_color_override("font_color", UIKit.GOLD)
	_hint.position = Vector2(view.x - 76, view.y - 118)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hint)
	var bl := _hint.create_tween().set_loops()
	bl.tween_property(_hint, "position:y", view.y - 110, 0.35)
	bl.tween_property(_hint, "position:y", view.y - 118, 0.35)

	var skip := UIKit.button(Loc.t("skip"), 64, 24)
	skip.custom_minimum_size = Vector2(150, 64)
	skip.position = Vector2(view.x - 172, 120)
	skip.pressed.connect(_finish)
	skip.visible = _id != ""      # cutscene lines (play_lines) use the player's skip
	_root.add_child(skip)


func _show_line() -> void:
	var line: Array = _lines[_i]
	var who := str(line[0])
	var cast: Dictionary = Story.CAST.get(who, {})
	var right := str(cast.get("side", "left")) == "right"
	var tex := Story.portrait(who, str(line[1]))
	_por.texture = tex
	_badge.visible = tex != null
	var bx := view.x - 250.0 if right else 50.0
	_badge.position = Vector2(bx, view.y - 500)
	_badge.pivot_offset = _badge.size * 0.5
	if who != _last_who:
		_badge.scale = Vector2(0.6, 0.6)
		_badge.create_tween().tween_property(_badge, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_last_who = who
	# name pill sits on the panel's top edge, on the speaker's side
	var col: Color = cast.get("col", UIKit.GOLD)
	var ps := StyleBoxFlat.new()
	ps.bg_color = col.darkened(0.15)
	ps.set_corner_radius_all(18)
	ps.border_color = INK
	ps.set_border_width_all(4)
	ps.content_margin_left = 20
	ps.content_margin_right = 20
	ps.content_margin_top = 4
	ps.content_margin_bottom = 6
	_name_pill.add_theme_stylebox_override("panel", ps)
	_name.text = Story.speaker(who)
	_name_pill.reset_size()
	await get_tree().process_frame
	if _name_pill == null:
		return
	var pw := _name_pill.size.x
	_name_pill.position = Vector2(view.x - 40.0 - pw if right else 40.0 if tex == null else 260.0, view.y - 352)
	if right and tex != null:
		_name_pill.position.x = view.x - 270.0 - pw
	# text
	_text.text = Story.text_of(line)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if Loc.is_rtl() else HORIZONTAL_ALIGNMENT_LEFT
	_text.visible_ratio = 0.0
	if _typing != null and _typing.is_valid():
		_typing.kill()
	_typing = _text.create_tween()
	_typing.tween_property(_text, "visible_ratio", 1.0, clampf(float(_text.text.length()) * 0.026, 0.25, 1.6))
	_hint.visible = false
	_typing.tween_callback(func() -> void:
		if _hint != null:
			_hint.visible = true
	)
	Audio.play("ui_dialog_blip", randf_range(0.9, 1.1) * (0.85 if who == "bolt" or who == "baron" else 1.1), -16.0)


func _on_input(ev: InputEvent) -> void:
	var tap: bool = (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed)
	if not tap:
		return
	_root.accept_event()
	if _typing != null and _typing.is_valid() and _text.visible_ratio < 1.0:
		_typing.kill()
		_text.visible_ratio = 1.0
		_hint.visible = true
		return
	_i += 1
	if _i >= _lines.size():
		_finish()
	else:
		_show_line()


func _finish() -> void:
	if _root == null:
		return
	var r := _root
	_root = null
	_name_pill = null
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := r.create_tween()
	tw.tween_property(r, "modulate:a", 0.0, 0.18)
	tw.tween_callback(r.queue_free)
	_last_who = ""
	finished.emit(_id)
	if _done.is_valid():
		var d := _done
		_done = Callable()
		d.call()


# ======================================================================= radio ==

## A short in-flight line at the top of the screen. Once per save unless forced.
func radio(id: String, force: bool = false) -> void:
	if not Story.has_beat(id) or (seen(id) and not force):
		return
	mark(id)
	for line in Story.lines(id):
		_radio_q.append(line)
	if not _radio_busy:
		_next_radio()


func _next_radio() -> void:
	if _radio_q.is_empty():
		_radio_busy = false
		return
	_radio_busy = true
	var line: Array = _radio_q.pop_front()
	var who := str(line[0])
	var p := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.06, 0.13, 0.88)
	st.set_corner_radius_all(22)
	st.border_color = (Story.CAST.get(who, {}) as Dictionary).get("col", UIKit.GOLD)
	st.set_border_width_all(4)
	st.content_margin_left = 12
	st.content_margin_right = 18
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	p.add_theme_stylebox_override("panel", st)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.position = Vector2(24, 168)
	p.custom_minimum_size = Vector2(view.x - 48, 104)
	p.size = p.custom_minimum_size
	add_child(p)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Loc.is_rtl():
		row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	p.add_child(row)
	var tex := Story.portrait(who, str(line[1]))
	if tex != null:
		var b := Panel.new()
		var bs := StyleBoxFlat.new()
		bs.bg_color = CREAM
		bs.set_corner_radius_all(44)
		bs.border_color = INK
		bs.set_border_width_all(3)
		b.add_theme_stylebox_override("panel", bs)
		b.custom_minimum_size = Vector2(88, 88)
		b.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.position = Vector2(3, 5)
		tr.size = Vector2(82, 86)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(tr)
		row.add_child(b)
	var l := Label.new()
	l.text = Story.text_of(line)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if Loc.is_rtl() else HORIZONTAL_ALIGNMENT_LEFT
	l.add_theme_font_override("font", UIKit.body_font())
	l.add_theme_font_size_override("font_size", 26)
	l.add_theme_color_override("font_color", Color(1, 0.97, 0.9))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(l)
	p.modulate.a = 0.0
	p.position.y = 140
	var secs := clampf(float(l.text.length()) * 0.055, 2.4, 4.5)
	var tw := p.create_tween()
	tw.set_parallel(true)
	tw.tween_property(p, "modulate:a", 1.0, 0.2)
	tw.tween_property(p, "position:y", 168.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(secs)
	tw.chain().tween_property(p, "modulate:a", 0.0, 0.25)
	tw.chain().tween_callback(func() -> void:
		p.queue_free()
		_next_radio()
	)
	Audio.play("pop", 1.7, -18.0)
