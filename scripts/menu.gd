extends Node2D
## Main menu: the plane PARKED on its launch pad in the current world (engine
## idling, a windsock, a pigeon that drops by), big PLAY that makes it take
## off into the level, and chunky shortcuts (map, hangar, missions, daily
## gift). Settings top-right.

var ui: Control
var sky: SquadSky
var parade: HeroPlane
var pad: MenuPad
var _going := false
var coins_lbl: Label
var missions_badge: Label
var gift_btn: Button
var modal: Control
var toast_lbl: Label
var _reset_armed := false


func _ready() -> void:
	var view := get_viewport_rect().size
	sky = SquadSky.new()
	add_child(sky)
	var w := FlightCfg.world_of(GameState.level)
	sky.setup(ConfigBalance.THEMES[(w - 1) % ConfigBalance.THEMES.size()], view)

	sky.home_start = w == 1
	sky.chunk_seed = GameState.level
	var ins := UIKit.safe_insets()
	# the pad sits in the free band between the meta card and the PLAY block
	var free_top := 430.0 + ins.x
	var free_bot := view.y - ins.y - 56.0 - 300.0
	parade = HeroPlane.new()
	parade.position = Vector2(view.x * 0.5, (free_top + free_bot) * 0.5 + 10.0)
	parade.plane_scale = 1.9
	pad = MenuPad.new()
	add_child(pad)
	add_child(parade)
	parade.setup(GameState.parts)
	pad.setup(parade, sky, str(ConfigBalance.THEMES[(w - 1) % ConfigBalance.THEMES.size()].get("kind", "meadow")))
	var cam := Camera2D.new()
	cam.position = view * 0.5
	add_child(cam)
	cam.make_current()
	Juice.bind(self, cam)

	_build_ui()
	_refresh()
	Audio.play_music("menu")
	Loc.language_changed.connect(_on_lang)


func _exit_tree() -> void:
	Juice.unbind()


func _unhandled_input(e: InputEvent) -> void:
	if _going:
		return
	var at := Vector2(-1, -1)
	if e is InputEventScreenTouch and e.pressed:
		at = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		at = e.position
	if at.x >= 0.0 and modal == null:
		pad.poke(at)


func _on_lang(_l: String) -> void:
	UIKit.reset()
	get_tree().reload_current_scene()


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	ui = Control.new()
	ui.theme = UIKit.theme()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	UIKit.fill_parent(ui)

	# top bar ---------------------------------------------------------------
	var cp: Array = UIKit.coin_pill(34)
	UIKit.corner(cp[0], "tl", 230, 66, 18, 22)
	coins_lbl = cp[1]
	ui.add_child(cp[0])

	var gear := UIKit.icon_button("", "gear", UIKit.PANEL_HI, 84, 30)
	UIKit.corner(gear, "tr", 84, 84, 18, 14)
	gear.pressed.connect(_open_settings)
	ui.add_child(gear)

	# logo ------------------------------------------------------------------
	var logo := UIKit.title(Loc.t("game_title"), 84, UIKit.GOLD)
	UIKit.span_top(logo, 104, 120)
	logo.add_theme_constant_override("outline_size", 30)
	logo.pivot_offset = Vector2(360, 60)
	logo.rotation = -0.05
	ui.add_child(logo)
	var tw := create_tween().set_loops()
	tw.tween_property(logo, "scale", Vector2(1.04, 1.04), 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(logo, "scale", Vector2.ONE, 1.2).set_trans(Tween.TRANS_SINE)

	var sub_pill := UIKit.pill(Color(UIKit.PINK, 0.95))
	UIKit.span_center(sub_pill, 236, 50, 470)
	ui.add_child(sub_pill)
	var sub := UIKit.label(Loc.t("game_sub"), 26)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_pill.add_child(sub)

	# bottom block -------------------------------------------------------------
	var band := VBoxContainer.new()
	band.add_theme_constant_override("separation", 18)
	band.alignment = BoxContainer.ALIGNMENT_END
	UIKit.span_bottom(band, 40, 300, 56)
	ui.add_child(band)

	var play := UIKit.primary_button("", 146, 56)
	var pv := VBoxContainer.new()
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.add_theme_constant_override("separation", -2)
	pv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play.add_child(pv)
	UIKit.fill_parent(pv)
	var pl := UIKit.title(Loc.t("play"), 50)
	pv.add_child(pl)
	var plv := UIKit.label(Loc.t("world_%d" % FlightCfg.world_of(GameState.level)) + "  ·  " + Loc.f("level_short", [FlightCfg.index_in_world(GameState.level)]), 24, Color(1, 1, 0.8))
	plv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pv.add_child(plv)
	play.pressed.connect(_play)
	band.add_child(play)
	# what is waiting in the next level: a boss, or something new to meet
	var nxt := FlightLevels.make(GameState.level)
	var tag := ""
	if str(nxt.get("boss", "")) != "":
		tag = Loc.t("tag_boss")
	elif str(nxt.get("new", "")) != "":
		tag = Loc.t("tag_new")
	if tag != "":
		var chip := UIKit.pill(UIKit.CORAL)
		var cl := UIKit.label(tag, 24)
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip.add_child(cl)
		UIKit.corner(chip, "tr", 120, 46, -8, -18)
		chip.rotation = 0.08
		play.add_child(chip)
	var pulse := create_tween().set_loops()
	pulse.tween_callback(func() -> void: play.pivot_offset = play.size * 0.5)
	pulse.tween_property(play, "scale", Vector2(1.04, 1.04), 0.7).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(play, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)

	var row := UIKit.hbox(24)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	band.add_child(row)
	var mapb := _tile(Loc.t("map"), "map", UIKit.SKY)
	mapb.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/rally_map.tscn"))
	row.add_child(mapb)
	var hangar := _tile(Loc.t("workshop"), "hangar", UIKit.PURPLE)
	hangar.pressed.connect(_go_hangar)
	row.add_child(hangar)
	var missions := _tile(Loc.t("missions"), "trophy", UIKit.ORANGE)
	missions.pressed.connect(_open_missions)
	row.add_child(missions)
	missions_badge = UIKit.label("", 26)
	var badge_bg := UIKit.pill(UIKit.CORAL)
	badge_bg.add_child(missions_badge)
	UIKit.corner(badge_bg, "tr", 48, 44, -10, -12)
	missions.add_child(badge_bg)
	missions_badge.set_meta("bg", badge_bg)
	gift_btn = _tile(Loc.t("daily"), "gift", UIKit.PINK)
	gift_btn.pressed.connect(_open_daily)
	row.add_child(gift_btn)

	# star chest + streak (meta goals that make every win count) --------------
	var meta := UIKit.card(26, Color(UIKit.PANEL, 0.88))
	UIKit.span_center(meta, 312, 104, 560)
	ui.add_child(meta)
	var mh := UIKit.hbox(12)
	meta.add_child(mh)
	mh.add_child(UIIcon.make("star", 58))
	var mv := UIKit.vbox(4)
	mv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mh.add_child(mv)
	var top := UIKit.hbox(8)
	mv.add_child(top)
	top.add_child(UIKit.label(Loc.t("star_chest"), 24))
	var sc_lbl := UIKit.label("%s/%s" % [Loc.num(mini(GameState.star_chest, ConfigBalance.STAR_CHEST_SIZE)),
		Loc.num(ConfigBalance.STAR_CHEST_SIZE)], 22, UIKit.GOLD)
	top.add_child(sc_lbl)
	var sb: Array = UIKit.bar(300, 22, UIKit.GOLD)
	mv.add_child(sb[0])
	UIKit.set_bar_ratio(sb[1], maxf(0.05, float(GameState.star_chest) / float(ConfigBalance.STAR_CHEST_SIZE)))
	if GameState.win_streak >= 2:
		var stl := UIKit.small(Loc.f("streak", [GameState.win_streak,
			int(round((GameState.streak_mult(GameState.win_streak + 1) - 1.0) * 100.0))]), 18, UIKit.ORANGE)
		mv.add_child(stl)
	if GameState.star_chest_ready():
		var ob := UIKit.icon_button(Loc.t("open"), "gift", UIKit.PINK, 80, 26)
		ob.custom_minimum_size = Vector2(150, 80)
		ob.pressed.connect(func() -> void:
			var r := GameState.open_star_chest()
			Audio.play("ui_reward", 1.0, -2.0)
			_toast(Loc.f("daily_got", [r]))
			get_tree().create_timer(1.2).timeout.connect(func() -> void: get_tree().reload_current_scene()))
		mh.add_child(ob)
	else:
		mh.add_child(UIIcon.make("chest", 54))

	toast_lbl = UIKit.title("", 40, UIKit.GOLD)
	UIKit.span_top(toast_lbl, 560, 60)
	toast_lbl.modulate.a = 0.0
	ui.add_child(toast_lbl)

	var ver := UIKit.small(Loc.f("version", [ProjectSettings.get_setting("application/config/version", "1.0")]), 18, Color(1, 1, 1, 0.6))
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIKit.span_bottom(ver, 12, 28)
	ui.add_child(ver)


## Square wooden tile: the game's plank (same wood, same rim) but a rivet-free
## face (ui_tile.png), so the icon sits clean and centred on the wood.
func _tile(text: String, icon: String, col: Color) -> Button:
	var b := UIKit.button("", 118, 24, col)
	b.custom_minimum_size = Vector2(118, 118)
	b.tooltip_text = text
	if Art.has("ui_tile"):
		for st: String in ["normal", "hover", "pressed"]:
			var c := col.lightened(0.25)
			if st == "hover":
				c = col.lightened(0.31)
			elif st == "pressed":
				c = col.lightened(0.12)
			var sb := Art.stylebox("ui_tile", c, 44.0, false, 36.0)
			if sb != null:
				b.add_theme_stylebox_override(st, sb)
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(cc)
	UIKit.fill_parent(cc)
	cc.offset_bottom = -9                    # the plank's thicker base
	var ic := UIIcon.make(icon, 76)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(ic)
	return b


var _gift_tw: Tween

## The gift tile shakes now and then while today's gift is waiting.
func _set_gift_wiggle(on: bool) -> void:
	if _gift_tw != null and _gift_tw.is_valid():
		_gift_tw.kill()
	gift_btn.rotation = 0.0
	if not on:
		return
	gift_btn.pivot_offset = Vector2(59, 100)
	_gift_tw = create_tween().set_loops()
	_gift_tw.tween_interval(1.6)
	for a: float in [0.14, -0.12, 0.09, -0.06, 0.0]:
		_gift_tw.tween_property(gift_btn, "rotation", a, 0.08).set_trans(Tween.TRANS_SINE)


func _refresh() -> void:
	coins_lbl.text = Loc.num(GameState.coins)
	var n := GameState.claimable_count()
	var bg: Control = missions_badge.get_meta("bg")
	bg.visible = n > 0
	missions_badge.text = Loc.num(n)
	var avail := GameState.daily_available()
	gift_btn.modulate = Color(1, 1, 1) if avail else Color(0.75, 0.75, 0.8)
	_set_gift_wiggle(avail)
	if avail and not gift_btn.has_meta("wiggle"):
		gift_btn.set_meta("wiggle", true)
		var tw := create_tween().set_loops()
		tw.tween_callback(func() -> void: gift_btn.pivot_offset = gift_btn.size * 0.5)
		tw.tween_property(gift_btn, "rotation", 0.06, 0.12)
		tw.tween_property(gift_btn, "rotation", -0.06, 0.12)
		tw.tween_property(gift_btn, "rotation", 0.0, 0.12)
		tw.tween_interval(1.4)


func _play() -> void:
	if _going:
		return
	_going = true
	GameState.play_level = -1
	var tw := create_tween()
	tw.tween_property(ui, "modulate:a", 0.0, 0.3)
	pad.take_off(_launch)


func _launch() -> void:
	get_tree().change_scene_to_file("res://scenes/flight.tscn" if GameState.seen.has("intro") else "res://scenes/intro.tscn")


func _go_hangar() -> void:
	get_tree().change_scene_to_file("res://scenes/workshop.tscn")


func _toast(text: String) -> void:
	toast_lbl.text = text
	toast_lbl.modulate.a = 1.0
	toast_lbl.pivot_offset = Vector2(360, 30)
	toast_lbl.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.tween_property(toast_lbl, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.2)
	tw.tween_property(toast_lbl, "modulate:a", 0.0, 0.4)


# =================================================================== modals ==

func _open_modal(title_text: String, icon: String) -> VBoxContainer:
	_close_modal()
	modal = Control.new()
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(modal)
	UIKit.fill_parent(modal)
	var d := UIKit.dim(0.6)
	d.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed: _close_modal())
	modal.add_child(d)
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal.add_child(cc)
	UIKit.fill_parent(cc)
	var card := UIKit.card(36)
	card.custom_minimum_size = Vector2(640, 0)
	cc.add_child(card)
	var vb := UIKit.vbox(16)
	card.add_child(vb)
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 12)
	vb.add_child(head)
	head.add_child(UIIcon.make(icon, 58))
	head.add_child(UIKit.title(title_text, 48))
	UIKit.pop_in(card)
	return vb


func _close_modal() -> void:
	if modal != null and is_instance_valid(modal):
		modal.queue_free()
	modal = null
	_reset_armed = false


func _open_missions() -> void:
	var vb := _open_modal(Loc.t("missions"), "trophy")
	for i in GameState.missions.size():
		var m: Dictionary = GameState.missions[i]
		var prog := int(m["progress"])
		var target := int(m["target"])
		var done := prog >= target
		var claimed := bool(m["claimed"])
		var row := UIKit.card(24, UIKit.PANEL_LO, false)
		vb.add_child(row)
		var hb := UIKit.hbox(12)
		row.add_child(hb)
		var info := UIKit.vbox(6)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(info)
		var l := UIKit.label(GameState.mission_text(m), 26)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(l)
		var bars: Array = UIKit.bar(300, 22, UIKit.GREEN if done else UIKit.CYAN)
		info.add_child(bars[0])
		UIKit.set_bar_ratio(bars[1], 1.0 if done else maxf(0.05, float(prog) / float(target)))
		var pl := UIKit.small("%s / %s" % [Loc.num(mini(prog, target)), Loc.num(target)], 18, Color(1, 1, 1, 0.75))
		info.add_child(pl)
		var btn: Button
		if claimed:
			btn = UIKit.icon_button("", "check", UIKit.PANEL_HI, 84, 26)
			btn.disabled = true
		elif done:
			btn = UIKit.icon_button("+" + Loc.num(int(m["reward"])), "coin", UIKit.GREEN, 84, 26)
			btn.pressed.connect(_claim_mission.bind(i))
		else:
			btn = UIKit.icon_button(Loc.num(int(m["reward"])), "coin", UIKit.PANEL_HI, 84, 26)
			btn.disabled = true
		btn.custom_minimum_size = Vector2(170, 84)
		hb.add_child(btn)
	var note := UIKit.small(Loc.t("missions_reset"), 20)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(note)
	var close := UIKit.button(Loc.t("close"), 84, 30)
	close.pressed.connect(_close_modal)
	vb.add_child(close)


func _claim_mission(i: int) -> void:
	var r := GameState.claim_mission(i)
	if r > 0:
		Audio.play("ui_reward", 1.0, -2.0)
		_toast(Loc.f("daily_got", [r]))
	_refresh()
	_open_missions()


func _open_daily() -> void:
	var vb := _open_modal(Loc.t("daily"), "gift")
	var strip := UIKit.hbox(6)
	strip.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(strip)
	# days 0..claimed-1 are collected (green + tick); "today" is gold until taken
	var avail := GameState.daily_available()
	var today := (GameState.daily_streak % 7) if avail else ((GameState.daily_streak - 1) % 7)
	var claimed := today if avail else today + 1
	for d in 7:
		var got := d < claimed
		var col := UIKit.GREEN.darkened(0.3) if got else (UIKit.GOLD.darkened(0.2) if d == today else UIKit.PANEL_LO)
		var cell := UIKit.card(16, col, false)
		cell.custom_minimum_size = Vector2(74, 96)
		strip.add_child(cell)
		var cv := UIKit.vbox(0)
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cell.add_child(cv)
		var dl := UIKit.label(Loc.num(d + 1), 30)
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(dl)
		var ic := UIIcon.make("check" if got else ("gift" if d == 6 else "coin"), 30)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cv.add_child(ic)
		if got and not avail and d == today:
			# the day just taken pops in
			cell.pivot_offset = cell.custom_minimum_size * 0.5
			cell.scale = Vector2(1.25, 1.25)
			cell.create_tween().tween_property(cell, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if GameState.daily_available():
		var amt := GameState.daily_reward_amount()
		var b := UIKit.icon_button(Loc.t("claim") + "  " + Loc.num(amt), "coin", UIKit.GREEN, 104, 38)
		b.pressed.connect(func() -> void:
			var r := GameState.claim_daily()
			Audio.play("ui_reward", 1.0, -2.0)
			_close_modal()
			_refresh()
			_toast(Loc.f("daily_got", [r]))
			_open_daily())                     # reopen so the new tick is seen
		vb.add_child(b)
	else:
		var l := UIKit.label(Loc.t("done"), 34, UIKit.GREEN)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(l)
	var close := UIKit.button(Loc.t("close"), 84, 30)
	close.pressed.connect(_close_modal)
	vb.add_child(close)


func _open_settings() -> void:
	var vb := _open_modal(Loc.t("settings"), "gear")
	for key: String in ["music", "sfx", "shake", "haptics"]:
		vb.add_child(_toggle_row(key))
	var lang_row := UIKit.hbox(12)
	vb.add_child(lang_row)
	var ll := UIKit.label(Loc.t("language"), 30)
	ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lang_row.add_child(ll)
	for l: String in ["fa", "en"]:
		var b := UIKit.button("فارسی" if l == "fa" else "English", 76, 26,
			UIKit.GREEN if Loc.lang == l else UIKit.PANEL_HI)
		b.custom_minimum_size = Vector2(150, 76)
		b.pressed.connect(func() -> void:
			GameState.set_lang(l))
		lang_row.add_child(b)
	var reset := UIKit.button(Loc.t("reset"), 76, 24, UIKit.CORAL.darkened(0.2))
	reset.pressed.connect(func() -> void:
		if not _reset_armed:
			_reset_armed = true
			reset.text = Loc.t("reset_sure")
			return
		GameState.reset_progress()
		_close_modal()
		get_tree().reload_current_scene())
	vb.add_child(reset)
	var close := UIKit.button(Loc.t("close"), 84, 30)
	close.pressed.connect(_close_modal)
	vb.add_child(close)


func _toggle_row(key: String) -> Control:
	var row := UIKit.hbox(12)
	var l := UIKit.label(Loc.t(key), 30)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var on := GameState.get_setting(key)
	var b := UIKit.button(Loc.t("on") if on else Loc.t("off"), 76, 26, UIKit.GREEN if on else UIKit.PANEL_HI)
	b.custom_minimum_size = Vector2(150, 76)
	b.pressed.connect(func() -> void:
		GameState.set_setting(key, not GameState.get_setting(key))
		_open_settings())
	row.add_child(b)
	return row


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if modal != null:
			_close_modal()
		else:
			get_tree().quit()

