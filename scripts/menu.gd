extends Node2D
## Main menu: the plane PARKED on its launch pad in the current world (engine
## idling, a windsock, a pigeon that drops by), big PLAY that makes it take
## off into the level, and chunky shortcuts (map, hangar, missions, daily
## gift). Settings top-right.

var ui: Control
var sky: SquadSky
var parade: HeroPlane
var pad: Node2D          # MenuYard (painted yard + brothers) or MenuPad (fallback)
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
	var free_top := (380.0 if Art.has("logo_emblem") else 250.0) + ins.x
	var free_bot := view.y - ins.y - (NAV_H + 14.0 + BLOCK_W * (162.0 + 200.0) / 640.0 + 8.0) - 6.0
	parade = HeroPlane.new()
	var use_yard := MenuYard.available()
	var py := (free_top + free_bot) * 0.5 - 5.0
	if use_yard:
		MenuYard.bottom_cover = NAV_H - 8.0     # (the gesture-bar strip below the tab bar stays painted)
		py = MenuYard.spot_y(view, py)     # the plane sits IN the painted parking frame
	parade.position = Vector2(view.x * 0.5, py)
	# 2.15 fills the parking frame; shorter screens shrink it so it clears the level card
	var room := minf(py - free_top, free_bot - py)
	parade.plane_scale = clampf(room / 190.0 * 2.15, 1.5, 2.15) if use_yard else 1.9
	pad = MenuYard.new() if use_yard else MenuPad.new()
	add_child(pad)
	add_child(parade)
	parade.setup(GameState.parts)
	if use_yard:
		(pad as MenuYard).setup(parade)
		sky.visible = false
	else:
		(pad as MenuPad).setup(parade, sky, str(ConfigBalance.THEMES[(w - 1) % ConfigBalance.THEMES.size()].get("kind", "meadow")))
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
		pad.call("poke", at)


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

	var view := get_viewport_rect().size
	var ins := UIKit.safe_insets()
	var ink := Color(0.106, 0.149, 0.286)

	# top bar: the three currencies and settings ------------------------------
	var cp := _currency("coin", PILL_W, 14, true)
	coins_lbl = cp
	gears_lbl = _currency("gear_coin", PILL_W, 14 + PILL_W + 8, false)
	stars_lbl = _currency("star", PILL_W, 14 + (PILL_W + 8) * 2.0, false)
	var gear := UIKit.icon_button("", "gear", UIKit.PANEL_HI, 76, 30)
	UIKit.corner(gear, "tr", 76, 76, 18, 14)
	gear.pressed.connect(_open_settings)
	ui.add_child(gear)

	# logo + slogan ----------------------------------------------------------
	var logo_y := 116.0
	if Art.has("logo_emblem"):
		# the brand frame (task 28) with the name set in the game's own font
		var em := TextureRect.new()
		em.texture = Art.tex("logo_emblem")
		em.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		em.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		em.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ew := 470.0
		var eh := ew * Art.tex("logo_emblem").get_size().y / Art.tex("logo_emblem").get_size().x
		UIKit.span_top(em, logo_y - 18.0, eh, (view.x - ew) * 0.5)
		ui.add_child(em)
		var nm := UIKit.label(Loc.t("game_title"), 50, Color(0.33, 0.18, 0.08))
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.add_theme_color_override("font_outline_color", Color(1.0, 0.95, 0.82))
		nm.add_theme_constant_override("outline_size", 6)
		UIKit.span_top(nm, logo_y - 18.0 + eh * 0.52, eh * 0.3, (view.x - ew) * 0.5 + 40.0)
		UIKit.fit_text(nm, ew - 110.0, 50)
		ui.add_child(nm)
		logo_y += eh - 92.0
	elif Art.has("logo_en") and Loc.lang != "fa":
		var lt := TextureRect.new()
		lt.texture = Art.tex("logo_en")
		lt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UIKit.span_top(lt, logo_y - 6.0, 118, 150)
		ui.add_child(lt)
	else:
		var logo := UIKit.title(Loc.t("game_title"), 70, UIKit.GOLD)
		UIKit.span_top(logo, logo_y, 86)
		logo.add_theme_constant_override("outline_size", 26)
		ui.add_child(logo)
	var sub := UIKit.label(Loc.t("game_sub"), 24, Color.WHITE)
	sub.add_theme_color_override("font_outline_color", ink)
	sub.add_theme_constant_override("outline_size", 9)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIKit.span_top(sub, logo_y + 86.0, 34)
	ui.add_child(sub)

	# bottom: tab bar, PLAY, level card ----------------------------------------
	_build_nav(ins, ink)
	# level card + PLAY: both painted pieces are drawn WHOLE at their own
	# proportions (no stretching), every text placed inside the measured areas
	var bw := BLOCK_W
	var card_h := bw * 162.0 / 640.0
	var play_h := bw * 200.0 / 640.0
	var block := UIKit.vbox(8)
	block.alignment = BoxContainer.ALIGNMENT_END
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.span_bottom(block, NAV_H + 14.0, card_h + 8.0 + play_h, (view.x - bw) * 0.5)
	ui.add_child(block)
	_build_level_card(block, bw, card_h)
	var play := Button.new()
	play.focus_mode = Control.FOCUS_NONE
	play.custom_minimum_size = Vector2(bw, play_h)
	for st: String in ["normal", "hover", "pressed", "focus"]:
		var ps: StyleBox = UIKit.kit_box("btn_play_d" if st == "pressed" else "btn_play", 0.0, 0.0, Vector4.ZERO)
		if ps == null:
			ps = UIKit.candy(UIKit.GREEN, st == "pressed")
		play.add_theme_stylebox_override(st, ps if st != "focus" else StyleBoxEmpty.new())
	var pl := UIKit.title(Loc.t("play"), 52)
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	play.add_child(pl)
	# the green field of the art: x 28%..94%, y 15%..80% (left of it: the propeller badge)
	pl.anchor_left = 0.28
	pl.anchor_right = 0.94
	pl.anchor_top = 0.15
	pl.anchor_bottom = 0.80
	UIKit.fit_text(pl, bw * 0.62, 52)
	play.pressed.connect(_play)
	play.button_down.connect(func() -> void: pl.position.y += 3.0)
	play.button_up.connect(func() -> void: pl.position.y -= 3.0)
	block.add_child(play)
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
		UIKit.pin(chip, "tr", 118, 44, -6, -16)
		chip.rotation = 0.06
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		play.add_child(chip)
	var pulse := create_tween().set_loops()
	pulse.tween_callback(func() -> void: play.pivot_offset = play.size * 0.5)
	pulse.tween_property(play, "scale", Vector2(1.03, 1.03), 0.8).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(play, "scale", Vector2.ONE, 0.8).set_trans(Tween.TRANS_SINE)

	# side rails: rewards on the left, offers on the right, never over the plane
	# the rails stand beside the plane, centred on it
	var rail_top := clampf(parade.position.y - RAIL_STEP * 1.5 + 10.0, RAIL_TOP + ins.x, view.y)
	spin_btn = _side(Loc.t("spin"), "spin" if Art.has("icon_spin") else "star", UIKit.ORANGE, "l", 0, rail_top)
	spin_btn.pressed.connect(_open_spin)
	chest_btn = _side(Loc.t("online_chest"), "chest", UIKit.SKY, "l", 1, rail_top)
	chest_btn.pressed.connect(_open_chest)
	gift_btn = _side(Loc.t("daily"), "gift", UIKit.PINK, "l", 2, rail_top)
	gift_btn.pressed.connect(_open_daily)
	var vip := _side(Loc.t("shop_vip_short"), "vip", UIKit.PURPLE, "r", 0, rail_top)
	vip.pressed.connect(_go_shop)
	if LiveOps.event_title() != "":
		var ev_btn := _side(LiveOps.event_title(), "event" if Art.has("icon_event") else "gift", UIKit.PINK, "r", 1, rail_top)
		ev_btn.pressed.connect(_open_event)

	toast_lbl = UIKit.title("", 40, UIKit.GOLD)
	UIKit.span_top(toast_lbl, 560, 60)
	toast_lbl.modulate.a = 0.0
	ui.add_child(toast_lbl)



## Square wooden tile: the game's plank (same wood, same rim) but a rivet-free
## face (ui_tile.png), so the icon sits clean and centred on the wood.
func _tile(text: String, icon: String, col: Color) -> Button:
	var b := UIKit.button("", 118, 24, col)
	b.custom_minimum_size = Vector2(118, 118)
	b.tooltip_text = text
	if Art.has("rail_frame"):
		for st: String in ["normal", "hover", "pressed"]:
			var rs := UIKit.kit_box("rail_frame", 40.0, -1.0, Vector4.ZERO)
			rs.modulate_color = Color(0.85, 0.85, 0.85) if st == "pressed" else Color.WHITE
			b.add_theme_stylebox_override(st, rs)
	elif Art.has("ui_tile"):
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
	cc.offset_bottom = 0 if Art.has("rail_frame") else -9    # the plank's thicker base
	var ic := UIIcon.make(icon, 66 if Art.has("rail_frame") else 76)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(ic)
	return b


var _gift_tw: Tween
var gears_lbl: Label
var stars_lbl: Label
const NAV_H := 116.0
const BLOCK_W := 470.0            # level card + PLAY width (art drawn whole at its aspect)
const PILL_W := 184.0               # 360x106 capsule art at 54 px high
const PILL_H := 54.0
const RAIL_TOP := 268.0
const RAIL_STEP := 136.0
var spin_btn: Button
var chest_btn: Button
var _side_lbls := {}


## Small wooden tile on the left or right edge of the yard, with a caption
## under it (the online chest's caption is its countdown).
func _side(text: String, icon: String, col: Color, side: String, slot: int, top: float) -> Button:
	var b := _tile(text, icon, col)
	b.custom_minimum_size = Vector2(92, 92)
	var y := top + float(slot) * RAIL_STEP
	UIKit.corner(b, "t" + side, 92, 92, 20, y)
	ui.add_child(b)
	var cap := UIKit.small(text, 18, Color.WHITE)
	cap.add_theme_color_override("font_outline_color", Color(0.106, 0.149, 0.286))
	cap.add_theme_constant_override("outline_size", 8)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.corner(cap, "t" + side, 120, 30, 6, y + 94.0)
	UIKit.fit_text(cap, 104.0, 18)
	ui.add_child(cap)
	_side_lbls[b] = cap
	return b


## One currency counter in the top bar (the bolt one opens the shop).
func _currency(icon: String, w: float, x: float, shop: bool) -> Label:
	var p := UIKit.pill()
	# the painted capsule is drawn whole (no 9-slice): the pill keeps its aspect
	var painted := UIKit.kit_box("top_pill" if shop else "kit_pill", 0.0, 0.0, Vector4(2, 2, 44 if shop else 16, 2))
	if painted != null:
		p.add_theme_stylebox_override("panel", painted)
		p.layout_direction = Control.LAYOUT_DIRECTION_LTR    # the icon sits in the capsule's left socket
	var hb := UIKit.hbox(6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(hb)
	hb.add_child(UIIcon.make(icon, 52 if painted != null else 46))
	var l := UIKit.label("0", 28, UIKit.GOLD)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hb.add_child(l)
	if shop and painted == null:
		var plus := UIKit.label("+", 34, UIKit.GREEN)
		plus.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hb.add_child(plus)
	UIKit.corner(p, "tl", w, PILL_H, x, 24)
	ui.add_child(p)
	if shop:
		var hit := Button.new()
		hit.flat = true
		hit.focus_mode = Control.FOCUS_NONE
		UIKit.corner(hit, "tl", w, PILL_H, x, 24)
		hit.pressed.connect(_go_shop)
		ui.add_child(hit)
	return l


## Bottom tab bar: Garage, Map, Home (here), Missions, Shop.
func _build_nav(ins: Vector2, ink: Color) -> void:
	var bar := Panel.new()
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb: StyleBox = UIKit.kit_box("nav_bar", 60.0, 40.0, Vector4.ZERO)
	if sb == null:
		sb = UIKit.box(Color(0.36, 0.24, 0.15), 0, ink, 0)
		(sb as StyleBoxFlat).border_width_top = 6
		(sb as StyleBoxFlat).border_color = Color(0.86, 0.66, 0.3)
	bar.add_theme_stylebox_override("panel", sb)
	UIKit.span_bottom(bar, 0, NAV_H + ins.y, 0)
	ui.add_child(bar)
	var tabs := [["workshop", "hangar", _go_hangar], ["map", "map", _go_map], ["home", "home", Callable()],
		["missions", "missions", _open_missions], ["shop", "shop", _go_shop]]
	var w := get_viewport_rect().size.x / float(tabs.size())
	for i in tabs.size():
		var t: Array = tabs[i]
		var here := str(t[0]) == "home"
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.anchor_left = float(i) / float(tabs.size())
		b.anchor_right = float(i + 1) / float(tabs.size())
		b.offset_top = -18.0 if here else 8.0
		b.offset_bottom = NAV_H - 4.0
		bar.add_child(b)
		if here:
			var plate := Panel.new()
			plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var psb: StyleBox = UIKit.kit_box("nav_sel", 40.0, 40.0, Vector4.ZERO)
			plate.add_theme_stylebox_override("panel", psb if psb != null else UIKit.box(Color(0.25, 0.5, 0.8), 22, ink, 4))
			b.add_child(plate)
			UIKit.fill_parent(plate)
			plate.offset_left = 8
			plate.offset_right = -8
		var v := UIKit.vbox(0)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(v)
		UIKit.fill_parent(v)
		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(cc)
		var nk := "icon_nav_%s%s" % [{"workshop": "garage"}.get(str(t[0]), str(t[0])), "" if here else "_off"]
		var ic: Control
		if Art.has(nk):
			var tr := TextureRect.new()
			tr.texture = Art.tex(nk)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(66, 66) if here else Vector2(56, 56)
			ic = tr
		else:
			ic = UIIcon.make(str(t[1]), 62.0 if here else 54.0)
			if not here:
				ic.modulate = Color(0.85, 0.85, 0.85)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(ic)
		var lb := UIKit.label(Loc.t("tab_" + str(t[0])), 18, Color.WHITE if here else Color(0.95, 0.88, 0.75))
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.add_theme_color_override("font_outline_color", ink)
		lb.add_theme_constant_override("outline_size", 7)
		UIKit.fit_text(lb, w - 10.0, 18)
		v.add_child(lb)
		if not here:
			b.pressed.connect(t[2])
		if str(t[0]) == "missions":
			missions_badge = UIKit.label("", 22)
			var badge_bg := UIKit.pill(UIKit.CORAL)
			badge_bg.add_child(missions_badge)
			badge_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			UIKit.pin(badge_bg, "tr", 40, 36, 18, 0)
			b.add_child(badge_bg)
			missions_badge.set_meta("bg", badge_bg)


func _go_map() -> void:
	Audio.play("ui_click")
	get_tree().change_scene_to_file("res://scenes/rally_map.tscn")


## The card above PLAY: where you are, and the star chest you are filling.
func _build_level_card(into: Control, w: float, h: float) -> void:
	var ink := Color(0.106, 0.149, 0.286)
	var card := Control.new()
	card.custom_minimum_size = Vector2(w, h)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.layout_direction = Control.LAYOUT_DIRECTION_LTR
	into.add_child(card)
	var bg := TextureRect.new()
	bg.texture = Art.tex("card_level")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(bg)
	UIKit.fill_parent(bg)
	# areas of the art (fractions): paper x 5%..74%, y 22%..84%; chest socket x 78%..95%
	var name_l := UIKit.label(Loc.t("world_%d" % FlightCfg.world_of(GameState.level)), 18, Color(0.45, 0.3, 0.18), 0)
	_place(card, name_l, Rect2(0.06, 0.20, 0.36, 0.28))
	UIKit.fit_text(name_l, w * 0.36, 18)
	var lv_l := UIKit.label(Loc.f("level_short", [FlightCfg.index_in_world(GameState.level)]), 30, ink, 0)
	_place(card, lv_l, Rect2(0.06, 0.46, 0.36, 0.38))
	var star := UIIcon.make("star", 24)
	_place(card, star, Rect2(0.45, 0.24, 0.05, 0.24))
	var cnt := UIKit.label("%s/%s" % [Loc.num(mini(GameState.star_chest, ConfigBalance.STAR_CHEST_SIZE)),
		Loc.num(ConfigBalance.STAR_CHEST_SIZE)], 20, ink, 0)
	_place(card, cnt, Rect2(0.51, 0.22, 0.2, 0.28))
	var sb: Array = UIKit.bar(int(w * 0.27), 16, UIKit.GOLD)
	_place(card, sb[0], Rect2(0.45, 0.56, 0.27, 0.16))
	UIKit.set_bar_ratio(sb[1], maxf(0.05, float(GameState.star_chest) / float(ConfigBalance.STAR_CHEST_SIZE)))
	var sock := Rect2(0.785, 0.22, 0.165, 0.62)
	if GameState.star_chest_ready():
		var ob := Button.new()
		ob.flat = true
		ob.focus_mode = Control.FOCUS_NONE
		_place(card, ob, Rect2(0.0, 0.0, 1.0, 1.0))
		ob.mouse_filter = Control.MOUSE_FILTER_STOP
		ob.pressed.connect(func() -> void:
			var r := GameState.open_star_chest()
			Audio.play("ui_reward", 1.0, -2.0)
			_toast(Loc.f("daily_got", [r]))
			get_tree().create_timer(1.2).timeout.connect(func() -> void: get_tree().reload_current_scene()))
		var open_l := UIKit.label(Loc.t("open"), 18, UIKit.GOLD)
		open_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_place(card, open_l, Rect2(sock.position.x - 0.02, 0.86, sock.size.x + 0.04, 0.2))
		var tw := create_tween().set_loops()
		var ch := UIIcon.make("chest_open" if Art.has("icon_chest_open") else "chest", h * 0.5)
		_place(card, ch, sock)
		tw.tween_property(ch, "rotation", 0.08, 0.25)
		tw.tween_property(ch, "rotation", -0.08, 0.25)
	else:
		_place(card, UIIcon.make("chest", h * 0.5), sock)


## Put `c` in `parent` at a rectangle given in fractions of the parent's size,
## centred inside it (labels: vertically centred).
func _place(parent: Control, c: Control, r: Rect2) -> void:
	c.anchor_left = r.position.x
	c.anchor_top = r.position.y
	c.anchor_right = r.position.x + r.size.x
	c.anchor_bottom = r.position.y + r.size.y
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0
	if c is Label:
		(c as Label).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		(c as Label).clip_text = true
	elif not (c is Button) and not (c is PanelContainer):
		# icons keep their own size, centred in the box
		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.anchor_left = c.anchor_left
		cc.anchor_top = c.anchor_top
		cc.anchor_right = c.anchor_right
		cc.anchor_bottom = c.anchor_bottom
		c.anchor_left = 0
		c.anchor_top = 0
		c.anchor_right = 0
		c.anchor_bottom = 0
		parent.add_child(cc)
		cc.add_child(c)
		return
	parent.add_child(c)


func _go_shop() -> void:
	Audio.play("ui_click")
	get_tree().change_scene_to_file("res://scenes/shop.tscn")


func _tick_side() -> void:
	if chest_btn == null:
		return
	var cap: Label = _side_lbls[chest_btn]
	if LiveOps.chest_ready():
		cap.text = Loc.t("ready")
		cap.add_theme_color_override("font_color", UIKit.GOLD)
	else:
		var s := LiveOps.chest_seconds_left()
		cap.text = Loc.digits("%d:%02d:%02d" % [s / 3600, (s / 60) % 60, s % 60])
		cap.add_theme_color_override("font_color", Color.WHITE)
	UIKit.fit_text(cap, 112.0, 18)
	var spin_cap: Label = _side_lbls[spin_btn]
	var st := Loc.t("spin_free_now") if LiveOps.free_spins_left() > 0 else Loc.t("spin")
	if spin_cap.text != st:
		spin_cap.text = st
		UIKit.fit_text(spin_cap, 112.0, 18)


func _process(_d: float) -> void:
	_tick_side()


func _open_spin() -> void:
	var vb := _open_modal(Loc.t("spin"), "star")
	var wheel := SpinWheel.new()
	wheel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(wheel)
	var odds := GridContainer.new()
	odds.columns = 4
	odds.add_theme_constant_override("h_separation", 18)
	odds.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(odds)
	for i in LiveOps.spin_segments().size():
		var sg: Dictionary = LiveOps.spin_segments()[i]
		var t := ("★" if str(sg["kind"]) == "stars" else "") + Loc.num(int(sg["amount"])) + "  " + Loc.digits(str(int(round(LiveOps.spin_odds(i) * 100.0)))) + "٪"
		odds.add_child(UIKit.small(t, 18, Color(1, 1, 1, 0.8)))
	var free := LiveOps.free_spins_left() > 0
	var btn: Button
	if free:
		btn = UIKit.gold_button(Loc.t("spin_free"), 92, 32)
	else:
		btn = UIKit.gold_button(Loc.f("spin_ad", [LiveOps.ad_spins_left()]), 92, 30)
		btn.disabled = LiveOps.ad_spins_left() <= 0 or not Monetization.can_show_rewarded()
		if not btn.disabled:
			UIKit.ad_badge(btn)
	btn.pressed.connect(func() -> void:
		if wheel.spinning():
			return
		btn.disabled = true
		if not free and not await Monetization.rewarded("spin"):
			btn.disabled = false
			return
		var idx := LiveOps.roll_spin(not free)
		wheel.spin_to(idx)
		await wheel.landed
		var msg := LiveOps.grant_segment(idx)
		Audio.play("ui_reward", 1.0, -2.0)
		Juice.haptic(40)
		_refresh()
		_toast(msg)
		if is_instance_valid(wheel):
			await get_tree().create_timer(1.0).timeout
			_open_spin())
	vb.add_child(btn)
	var note := UIKit.small(Loc.t("spin_note"), 18)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(note)
	var close := UIKit.button(Loc.t("close"), 84, 30)
	close.pressed.connect(_close_modal)
	vb.add_child(close)


func _open_chest() -> void:
	var vb := _open_modal(Loc.t("online_chest"), "chest")
	var amt := LiveOps.chest_amount()
	var l := UIKit.label(Loc.f("chest_sub", [amt]), 28)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(l)
	if LiveOps.chest_ready():
		var b := UIKit.icon_button(Loc.t("claim") + "  " + Loc.num(amt), "coin", UIKit.GREEN, 100, 36)
		b.pressed.connect(func() -> void:
			var n := LiveOps.claim_chest()
			Audio.play("ui_reward", 1.0, -2.0)
			_close_modal()
			_refresh()
			_toast(Loc.f("daily_got", [n])))
		vb.add_child(b)
	else:
		var s := LiveOps.chest_seconds_left()
		var w := UIKit.label(Loc.f("chest_wait", [Loc.digits("%d:%02d" % [s / 3600, (s / 60) % 60])]), 26, UIKit.GOLD)
		w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(w)
		if LiveOps.can_skip_chest_with_ad():
			var ab := UIKit.gold_button(Loc.t("chest_skip"), 92, 30)
			ab.disabled = not Monetization.can_show_rewarded()
			if not ab.disabled:
				UIKit.ad_badge(ab)
			ab.pressed.connect(func() -> void:
				ab.disabled = true
				if await Monetization.rewarded("chest_skip"):
					var n := LiveOps.claim_chest(true)
					Audio.play("ui_reward", 1.0, -2.0)
					_close_modal()
					_refresh()
					_toast(Loc.f("daily_got", [n])))
			vb.add_child(ab)
	var close := UIKit.button(Loc.t("close"), 84, 30)
	close.pressed.connect(_close_modal)
	vb.add_child(close)


func _open_event() -> void:
	var vb := _open_modal(LiveOps.event_title(), "gift")
	var l := UIKit.label(Loc.f("event_sub", [Loc.digits(str(LiveOps.event_mult()))]), 28)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(l)
	var close := UIKit.button(Loc.t("close"), 84, 30)
	close.pressed.connect(_close_modal)
	vb.add_child(close)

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
	gears_lbl.text = Loc.num(GameState.gears)
	stars_lbl.text = Loc.num(GameState.stars_total)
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
	GameState.play_hard = false
	var tw := create_tween()
	tw.tween_property(ui, "modulate:a", 0.0, 0.3)
	pad.call("take_off", _launch)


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

