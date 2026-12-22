extends Node2D
## The rally map: 6 legs x 24 checkpoints. Shows medals per level, boss stops,
## and lets the player replay any reached level (better medals / new record).

var view := Vector2(720, 1280)
var ui: Control


var scroll: ScrollContainer
var _press_scroll := -1


func _ready() -> void:
	view = get_viewport_rect().size
	var sky := SquadSky.new()
	add_child(sky)
	sky.setup(ConfigBalance.THEMES[0], view)
	sky.modulate = Color(0.45, 0.42, 0.45)
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	ui.theme = UIKit.theme()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	UIKit.fill_parent(ui)

	var back := UIKit.icon_button("", "back", UIKit.PANEL_HI, 84, 30)
	UIKit.corner(back, "tl", 84, 84, 18, 14)
	back.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	ui.add_child(back)
	var title := UIKit.title(Loc.t("rally_map"), 50)
	UIKit.span_top(title, 22, 70, 120)
	ui.add_child(title)

	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui.add_child(scroll)
	UIKit.fill_parent(scroll)
	scroll.offset_top = 120 + UIKit.safe_insets().x
	scroll.offset_left = 16
	scroll.offset_right = -16
	scroll.offset_bottom = -16 - UIKit.safe_insets().y
	var list := UIKit.vbox(18)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)

	var frontier := GameState.level
	var focus: Control = null
	for w in range(1, FlightCfg.WORLDS + 1):
		var first := (w - 1) * FlightCfg.LEVELS_PER_WORLD + 1
		var card := UIKit.card(22)
		list.add_child(card)
		var vb := UIKit.vbox(10)
		card.add_child(vb)
		if Art.has("card_world_%d" % w):
			# painted card of this leg of the rally (dim + lock badge until reached)
			var pic := TextureRect.new()
			pic.texture = Art.tex("card_world_%d" % w)
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			pic.custom_minimum_size = Vector2(0, 230)
			pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var reached := frontier >= first
			pic.modulate = Color.WHITE if reached else Color(0.35, 0.33, 0.4)
			vb.add_child(pic)
			if not reached:
				var lock := UIIcon.new()
				lock.kind = "lock"
				lock.custom_minimum_size = Vector2(70, 70)
				lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
				lock.set_anchors_preset(Control.PRESET_CENTER)
				lock.position = Vector2(-35, -35)
				pic.add_child(lock)
		var head := UIKit.hbox(10)
		vb.add_child(head)
		var tl := UIKit.label(Loc.f("leg_n", [w]) + "  ·  " + Loc.t("leg_%d" % w), 28, UIKit.GOLD if frontier >= first else Color(1, 1, 1, 0.45))
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(tl)
		var sub := UIKit.small(Loc.t("leg_%d_sub" % w), 20, Color(1, 1, 1, 0.65))
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(sub)
		var grid := GridContainer.new()
		grid.columns = 6
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		vb.add_child(grid)
		for i in FlightCfg.LEVELS_PER_WORLD:
			var lv := first + i
			var node := LevelNode.new()
			node.level = lv
			node.idx = i + 1
			node.locked = lv > frontier
			node.current = lv == frontier
			node.mask = GameState.medal_mask(lv)
			node.custom_minimum_size = Vector2(100, 100)
			node.pressed.connect(_play.bind(lv))
			node.button_down.connect(func() -> void: _press_scroll = scroll.scroll_vertical)
			grid.add_child(node)
			if lv == frontier:
				focus = node
	UIKit.touch_scroll(scroll)
	if focus != null:
		await get_tree().process_frame
		await get_tree().process_frame
		scroll.scroll_vertical = maxi(0, int(focus.global_position.y - scroll.global_position.y) - 300)
	Audio.play_music("menu")


func _play(lv: int) -> void:
	if lv > GameState.level:
		return
	if _press_scroll >= 0 and absi(scroll.scroll_vertical - _press_scroll) > 14:
		return                                   # that was a scroll drag, not a tap
	Audio.play("click", 1.0, 0.0)
	GameState.play_level = lv if lv < GameState.level else -1
	get_tree().change_scene_to_file("res://scenes/flight.tscn" if GameState.seen.has("intro") else "res://scenes/intro.tscn")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().change_scene_to_file("res://scenes/menu.tscn")


## One checkpoint button: number, boss marker, three medal pips.
class LevelNode extends Button:
	var level := 1
	var idx := 1
	var locked := false
	var current := false
	var mask := 0
	var t := 0.0

	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		disabled = locked

	func _process(delta: float) -> void:
		if current:
			t += delta
			queue_redraw()

	func _draw() -> void:
		var c := size * 0.5 - Vector2(0, 8)
		var boss := FlightLevels.BOSS_SLOTS.has(idx)
		var r := 38.0 + (2.0 * sin(t * 5.0) if current else 0.0)
		var fill := Color(0.25, 0.25, 0.3) if locked else (UIKit.CORAL if boss else UIKit.SKY)
		if current:
			draw_circle(c, r + 8.0, Color(1.0, 0.85, 0.3, 0.45))
		draw_circle(c, r, HeroPlane.OUT)
		draw_circle(c, r - 4.0, fill)
		var f := UIKit.font()
		var txt := Loc.digits(str(idx))
		var fs := 30
		var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string_outline(f, c + Vector2(-w * 0.5, 11), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, HeroPlane.OUT)
		draw_string(f, c + Vector2(-w * 0.5, 11), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE if not locked else Color(1, 1, 1, 0.4))
		if boss and not locked:
			draw_circle(c + Vector2(26, -26), 11.0, HeroPlane.OUT)
			draw_circle(c + Vector2(26, -26), 8.0, UIKit.GOLD)
			# recommended gun level: green when the plane is ready, orange if not
			var rec := FlightCfg.recommended_gun(level)
			var ok := GameState.part_level("gun") >= rec
			var rt := Loc.t("rec_power") % Loc.digits(str(rec))
			var rw := f.get_string_size(rt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 18.0
			var rr := Rect2(c + Vector2(-rw * 0.5, -r - 34.0), Vector2(rw, 28))
			draw_rect(rr, HeroPlane.OUT)
			draw_rect(rr.grow(-3.0), Color(0.35, 0.75, 0.35) if ok else Color(0.95, 0.55, 0.2))
			draw_string(f, rr.position + Vector2(9, 21), rt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		for k in 3:
			var p := c + Vector2(-20 + k * 20, r + 12)
			draw_circle(p, 7.0, HeroPlane.OUT)
			draw_circle(p, 5.0, UIKit.GOLD if (mask & (1 << k)) != 0 else Color(1, 1, 1, 0.18))
