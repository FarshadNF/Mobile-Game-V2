extends Node2D
## Main menu: identity, plane preview, play, hangar, missions, daily reward and
## settings.

var backdrop: Backdrop
var ui: Control
var plane_preview: PlayerPlane
var coins_lbl: Label
var best_lbl: Label
var plane_lbl: Label
var daily_btn: Button
var modal: Control


func _ready() -> void:
	_build_backdrop()
	_build_ui()
	_refresh()
	Audio.set_music_enabled(GameState.get_setting("music"))


func _build_backdrop() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	add_child(layer)
	backdrop = Backdrop.new()
	layer.add_child(backdrop)
	backdrop.setup(ConfigBalance.THEMES[0], get_viewport_rect().size.y - ConfigBalance.GROUND_H,
		get_viewport_rect().size)


func _build_ui() -> void:
	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	ui = Control.new()
	ui.theme = UIKit.theme()
	ui_layer.add_child(ui)
	UIKit.fill_parent(ui)

	var vw := get_viewport_rect().size.x
	var vh := get_viewport_rect().size.y
	# centre the aircraft in the gap between the header and the button stack so
	# the composition holds on both 16:9 and 20:9 phones
	var free_top := 250.0
	var free_bottom := vh - 140.0 - 430.0
	var preview_y := (free_top + free_bottom) * 0.5

	# ---- top bar -------------------------------------------------------
	var coin_panel := PanelContainer.new()
	coin_panel.add_theme_stylebox_override("panel", UIKit.box(Color(0, 0, 0, 0.38), 22))
	coin_panel.position = Vector2(18, 16)
	ui.add_child(coin_panel)
	coins_lbl = UIKit.label("$0", 36, UIKit.GOLD)
	coin_panel.add_child(coins_lbl)

	var gear := UIKit.button("SET", 68, 24)
	gear.anchor_left = 1.0
	gear.anchor_right = 1.0
	gear.offset_left = -104
	gear.offset_right = -18
	gear.offset_top = 16
	gear.offset_bottom = 84
	gear.pressed.connect(_open_settings)
	ui.add_child(gear)

	# ---- title ---------------------------------------------------------
	var title := UIKit.title("SKY HARBOR", 76)
	UIKit.span_top(title, 110, 90)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
	title.add_theme_constant_override("shadow_offset_y", 4)
	ui.add_child(title)

	var sub := UIKit.label("LAUNCH  ·  FLY  ·  LAND", 26, Color(1, 1, 1, 0.85))
	UIKit.span_top(sub, 200, 36)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(sub)

	# ---- plane preview -------------------------------------------------
	plane_preview = PlayerPlane.new()
	plane_preview.configure(
		GameState.plane_speed(), GameState.plane_fuel(), GameState.plane_lift(),
		GameState.plane_color(), GameState.plane_accent(), GameState.plane_is_jet(),
		0.0, 10000.0
	)
	plane_preview.position = Vector2(vw * 0.5, preview_y)
	var pscale := 2.05 * clampf(vh / 1280.0, 1.0, 1.4)
	plane_preview.scale = Vector2(pscale, pscale)
	plane_preview.rotation = -0.06
	add_child(plane_preview)

	var bob := create_tween().set_loops()
	bob.tween_property(plane_preview, "position:y", preview_y - 18.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(plane_preview, "position:y", preview_y, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	plane_lbl = UIKit.label("T1 PAPER PLANE", 30, Color(1, 1, 1, 0.9))
	UIKit.span_top(plane_lbl, preview_y + 78.0, 40)
	plane_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(plane_lbl)

	# ---- buttons -------------------------------------------------------
	# A bottom-anchored band + CenterContainer lets the VBox size itself from its
	# own content, so hiding the daily-reward button re-centres everything.
	var band := Control.new()
	UIKit.span_bottom(band, 140, 430)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(band)

	var band_center := CenterContainer.new()
	UIKit.fill_parent(band_center)
	band_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(band_center)

	var stack := VBoxContainer.new()
	stack.custom_minimum_size = Vector2(470, 0)
	stack.add_theme_constant_override("separation", 16)
	band_center.add_child(stack)

	var play := UIKit.primary_button("PLAY", 120, 44)
	play.pressed.connect(_play)
	stack.add_child(play)

	var row := UIKit.hbox(14)
	stack.add_child(row)

	var hangar := UIKit.button("HANGAR", 96, 28)
	hangar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hangar.pressed.connect(_go_hangar)
	row.add_child(hangar)

	var missions := UIKit.button("MISSIONS", 96, 28)
	missions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	missions.pressed.connect(_open_missions)
	row.add_child(missions)

	daily_btn = UIKit.gold_button("DAILY REWARD", 84, 26)
	daily_btn.pressed.connect(_claim_daily)
	stack.add_child(daily_btn)

	best_lbl = UIKit.label("", 24, Color(1, 1, 1, 0.7))
	UIKit.span_bottom(best_lbl, 96, 32)
	best_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(best_lbl)

	var ver := UIKit.label("v1.0.0", 20, Color(1, 1, 1, 0.4))
	UIKit.span_bottom(ver, 26, 26)
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(ver)

	var pulse := create_tween().set_loops()
	pulse.tween_property(play, "scale", Vector2(1.03, 1.03), 1.1).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(play, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_SINE)


func _refresh() -> void:
	coins_lbl.text = "$%d" % GameState.coins
	plane_lbl.text = "T%d  %s" % [GameState.tier, GameState.plane_name()]
	plane_lbl.add_theme_color_override("font_color", GameState.plane_color().lightened(0.25))
	best_lbl.text = "BEST  %d m   ·   STAGE %d" % [int(GameState.best_distance), GameState.stage]
	if GameState.daily_available():
		daily_btn.visible = true
		daily_btn.text = "DAILY REWARD  +$%d" % (120 + mini(GameState.stage, 20) * 15)
	else:
		daily_btn.visible = false


# ============================================================== navigation ==

func _play() -> void:
	Audio.play("click", 1.0, -4.0)
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _go_hangar() -> void:
	Audio.play("click", 1.0, -4.0)
	get_tree().change_scene_to_file("res://scenes/hangar.tscn")


func _claim_daily() -> void:
	var reward := GameState.claim_daily()
	if reward > 0:
		Audio.play("upgrade", 1.0, -3.0)
		_refresh()
		_toast("DAILY REWARD  +$%d" % reward)


# ================================================================== modals ==

func _open_modal(title_text: String) -> VBoxContainer:
	if modal != null and is_instance_valid(modal):
		modal.queue_free()
	modal = Control.new()
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(modal)
	UIKit.fill_parent(modal)

	var dim := UIKit.dim(0.75)
	dim.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			_close_modal()
	)
	modal.add_child(dim)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal.add_child(center)
	UIKit.fill_parent(center)

	var panel := UIKit.card(28)
	panel.custom_minimum_size = Vector2(620, 0)
	center.add_child(panel)

	var vb := UIKit.vbox(14)
	panel.add_child(vb)

	var t := UIKit.label(title_text, 44)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)

	return vb


func _close_modal() -> void:
	if modal != null and is_instance_valid(modal):
		modal.queue_free()
		modal = null


func _open_missions() -> void:
	Audio.play("click", 1.0, -6.0)
	var vb := _open_modal("MISSIONS")

	for i in GameState.missions.size():
		var m: Dictionary = GameState.missions[i]
		var progress := int(m["progress"])
		var target := int(m["target"])
		var done := progress >= target
		var claimed := bool(m["claimed"])

		var row := UIKit.hbox(12)
		vb.add_child(row)

		var info := UIKit.vbox(4)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var line := UIKit.label(str(m["text"]), 24, UIKit.TEXT if not claimed else UIKit.MUTED)
		info.add_child(line)

		var bars := UIKit.bar(360, 14, UIKit.GREEN if done else UIKit.CYAN)
		info.add_child(bars[0])
		var fill: ColorRect = bars[1]
		fill.size.x = 354.0 * clampf(float(progress) / float(maxi(target, 1)), 0.0, 1.0)

		var counter := UIKit.label("%d / %d" % [progress, target], 20, UIKit.MUTED)
		info.add_child(counter)

		var btn := UIKit.button("CLAIM" if done and not claimed else ("DONE" if claimed else "$%d" % int(m["reward"])), 76, 22)
		btn.custom_minimum_size = Vector2(140, 76)
		if done and not claimed:
			btn = UIKit.gold_button("CLAIM", 76, 22)
			btn.custom_minimum_size = Vector2(140, 76)
			btn.pressed.connect(_on_claim_mission.bind(i))
		else:
			btn.disabled = true
		row.add_child(btn)

	var close := UIKit.button("CLOSE", 88, 28)
	close.pressed.connect(_close_modal)
	vb.add_child(close)


func _on_claim_mission(index: int) -> void:
	var reward := GameState.claim_mission(index)
	if reward > 0:
		Audio.play("upgrade", 1.0, -3.0)
		_refresh()
		_open_missions()


func _open_settings() -> void:
	Audio.play("click", 1.0, -6.0)
	var vb := _open_modal("SETTINGS")

	vb.add_child(_toggle_row("MUSIC", "music"))
	vb.add_child(_toggle_row("SOUND FX", "sfx"))
	vb.add_child(_toggle_row("SCREEN SHAKE", "shake"))
	vb.add_child(_toggle_row("VIBRATION", "haptics"))

	vb.add_child(UIKit.hsep(10))

	var reset := UIKit.button("RESET PROGRESS", 84, 24)
	reset.add_theme_color_override("font_color", UIKit.CORAL)
	reset.pressed.connect(_on_reset)
	vb.add_child(reset)

	var close := UIKit.button("CLOSE", 88, 28)
	close.pressed.connect(_close_modal)
	vb.add_child(close)


func _toggle_row(label_text: String, key: String) -> Button:
	var b := UIKit.button("", 84, 26)
	var on := GameState.get_setting(key)
	b.text = "%s      %s" % [label_text, "ON" if on else "OFF"]
	b.add_theme_color_override("font_color", UIKit.TEXT if on else UIKit.MUTED)
	b.pressed.connect(func() -> void:
		GameState.set_setting(key, not GameState.get_setting(key))
		Audio.play("click", 1.0, -6.0)
		var now := GameState.get_setting(key)
		b.text = "%s      %s" % [label_text, "ON" if now else "OFF"]
		b.add_theme_color_override("font_color", UIKit.TEXT if now else UIKit.MUTED)
		Audio.set_music_enabled(GameState.get_setting("music"))
	)
	return b


var _reset_armed := false

func _on_reset() -> void:
	if not _reset_armed:
		_reset_armed = true
		_toast("TAP RESET AGAIN TO CONFIRM")
		return
	_reset_armed = false
	GameState.reset_progress()
	_close_modal()
	_refresh()
	_toast("PROGRESS RESET")


func _toast(text: String) -> void:
	var l := UIKit.label(text, 26, UIKit.GOLD)
	UIKit.span_bottom(l, 190, 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(1.4)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if modal != null and is_instance_valid(modal):
			_close_modal()
		else:
			get_tree().quit()
