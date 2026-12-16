extends Node2D
## Workshop (v4): the brothers' barn. The plane in the middle, four sockets
## below. Every upgrade is +1 level; every 4th level is a NEW LOOK that is
## celebrated. Looks unlock with progress (one more every 12 levels).

var ui: Control
var coins_lbl: Label
var cards: Container
var preview: HeroPlane
var bros: Sprite2D
var toast_lbl: Label
var view := Vector2(720, 1280)
const PLANE_AT := Vector2(455, 470)
const PLANE_SC := 2.25


func _ready() -> void:
	view = get_viewport_rect().size
	var sky := SquadSky.new()
	add_child(sky)
	var w := FlightCfg.world_of(GameState.level)
	sky.setup(ConfigBalance.THEMES[(w - 1) % ConfigBalance.THEMES.size()], view)
	sky.modulate = Color(0.55, 0.5, 0.5)
	if Art.has("bg_workshop"):
		var bg := Sprite2D.new()
		bg.texture = Art.tex("bg_workshop")
		bg.centered = false
		bg.scale = Vector2(view.x / bg.texture.get_size().x, view.y / bg.texture.get_size().y)
		add_child(bg)
	# floor shadow under the parked plane
	var shadow := Polygon2D.new()
	shadow.polygon = HeroPlane._ellipse(Vector2.ZERO, 170, 40, 24)
	shadow.color = Color(0, 0, 0, 0.28)
	shadow.position = PLANE_AT + Vector2(10, 190)
	add_child(shadow)
	preview = HeroPlane.new()
	preview.position = PLANE_AT
	add_child(preview)
	preview.setup(GameState.parts)
	preview.plane_scale = PLANE_SC
	if Art.has("char_brothers_stand"):
		bros = Sprite2D.new()
		bros.texture = Art.tex("char_brothers_stand")
		bros.position = Vector2(130, 600)
		bros.scale = Vector2(0.66, 0.66)
		bros.z_index = 21
		add_child(bros)
		var bob := create_tween().set_loops()
		bob.tween_property(bros, "position:y", 594.0, 1.1).set_trans(Tween.TRANS_SINE)
		bob.tween_property(bros, "position:y", 600.0, 1.1).set_trans(Tween.TRANS_SINE)
	_build()
	_refresh()
	var cam := Camera2D.new()
	cam.position = view * 0.5
	add_child(cam)
	cam.make_current()
	Juice.bind(self, cam)
	Audio.play_music("menu")


func _exit_tree() -> void:
	Juice.unbind()


func _build() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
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

	var title := UIKit.title(Loc.t("workshop"), 40)
	UIKit.span_top(title, 26, 60, 150)
	ui.add_child(title)

	var cp: Array = UIKit.coin_pill(32)
	UIKit.corner(cp[0], "tr", 200, 62, 18, 22)
	coins_lbl = cp[1]
	ui.add_child(cp[0])

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	cards = grid
	ui.add_child(grid)
	UIKit.fill_parent(grid)
	grid.offset_top = 790
	grid.offset_left = 18
	grid.offset_right = -18
	grid.offset_bottom = -124

	var play := UIKit.primary_button(Loc.t("play"), 104, 42)
	UIKit.span_bottom(play, 22, 96, 60)
	play.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/flight.tscn"))
	ui.add_child(play)

	toast_lbl = UIKit.title("", 46, UIKit.GOLD)
	UIKit.span_top(toast_lbl, 470, 70)
	toast_lbl.modulate.a = 0.0
	ui.add_child(toast_lbl)


func _refresh() -> void:
	coins_lbl.text = Loc.num(GameState.coins)
	for c in cards.get_children():
		c.queue_free()
	for sock in FlightCfg.SOCKETS:
		cards.add_child(_card(str(sock)))


func _card(sock: String) -> Control:
	var card := UIKit.card(18, UIKit.PANEL, false)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var vb := UIKit.vbox(4)
	card.add_child(vb)
	var row := UIKit.hbox(8)
	vb.add_child(row)
	var icon := PartIcon.new()
	icon.part = "wing_l" if sock == "wings" else sock
	icon.tier = GameState.part_tier(sock)
	icon.custom_minimum_size = Vector2(78, 70)
	row.add_child(icon)
	var info := UIKit.vbox(0)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	var lv := GameState.part_level(sock)
	info.add_child(UIKit.label(Loc.t("sock_" + sock), 26))
	info.add_child(UIKit.small(Loc.t("tier_%d" % GameState.part_tier(sock)) + "  ·  " + Loc.num(lv) + "/" + Loc.num(FlightCfg.MAX_PART_LEVEL), 18, Color(1, 0.9, 0.6)))
	var pips := PipBar.new()
	pips.value = lv
	pips.cap = GameState.part_level_cap()
	pips.custom_minimum_size = Vector2(0, 14)
	vb.add_child(pips)
	var btn: Button
	if lv >= FlightCfg.MAX_PART_LEVEL:
		btn = UIKit.button(Loc.t("maxed"), 62, 22)
		btn.disabled = true
	elif not GameState.can_upgrade_part(sock):
		btn = UIKit.button(Loc.f("locked_until_level", [GameState.next_look_level()]), 62, 18)
		btn.disabled = true
	else:
		var cost := GameState.part_upgrade_cost(sock)
		var next_look := (lv % FlightCfg.LEVELS_PER_TIER) == 0
		var txt := ("★ " if next_look else "") + Loc.num(cost)
		btn = UIKit.gold_button(txt, 62, 26) if GameState.coins >= cost else UIKit.button(txt, 62, 26)
		btn.disabled = GameState.coins < cost
		btn.pressed.connect(_buy.bind(sock))
	vb.add_child(btn)
	return card


func _buy(sock: String) -> void:
	var old_tier := GameState.part_tier(sock)
	if not GameState.buy_part(sock):
		return
	Audio.play("click", 1.0, 0.0)
	Audio.play("thwack", 1.6, -6.0)
	Juice.haptic(25)
	preview.setup(GameState.parts)
	preview.plane_scale = PLANE_SC
	preview.attach("gun")        # tiny "clank" pop
	var part := "wing_l" if sock == "wings" else sock
	var at := PLANE_AT + HeroPlane.mount_for(part, GameState.part_tier(sock)) * PLANE_SC
	Juice.burst(at, Color(1.0, 0.85, 0.4), 22, 320.0)
	if bros != null:
		var hop := create_tween()
		hop.tween_property(bros, "scale", Vector2(0.7, 0.62), 0.08)
		hop.tween_property(bros, "scale", Vector2(0.66, 0.66), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if GameState.part_tier(sock) > old_tier:
		Audio.play("win", 1.2, 0.0)
		_toast(Loc.t("new_look_unlocked"))
		var tw := create_tween()
		tw.tween_property(preview, "scale", Vector2(1.25, 1.25), 0.15)
		tw.tween_property(preview, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		Audio.play("land", 1.3, -4.0)
	_refresh()


func _toast(text: String) -> void:
	toast_lbl.text = text
	toast_lbl.pivot_offset = Vector2(360, 35)
	toast_lbl.modulate.a = 1.0
	toast_lbl.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.tween_property(toast_lbl, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.2)
	tw.tween_property(toast_lbl, "modulate:a", 0.0, 0.4)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().change_scene_to_file("res://scenes/menu.tscn")


## Small control that draws one plane part (uses the PNG if it exists).
class PartIcon extends Control:
	var part := "gun"
	var tier := 1
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		draw_circle(c, 44.0, Color(0, 0, 0, 0.18))
		var sc: float = {"body": 0.4, "engine": 0.75, "gun": 0.95, "wing_l": 1.0}.get(part, 1.0)
		if not Art.has("hero_%s_t%d" % [part, tier]):
			sc = 1.15
		HeroPlane.draw_part(self, part, tier, Transform2D(0.0, Vector2(sc, sc), 0.0, c), Vector2.ZERO, t)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## 20 pips: bought (gold), available (dim), locked (dark). Every 4th is a look.
class PipBar extends Control:
	var value := 1
	var cap := 4

	func _draw() -> void:
		var n := FlightCfg.MAX_PART_LEVEL
		var w := size.x / float(n)
		for i in n:
			var lvl := i + 1
			var col := Color(1.0, 0.8, 0.25) if lvl <= value else (Color(1, 1, 1, 0.25) if lvl <= cap else Color(0, 0, 0, 0.35))
			var r := Rect2(i * w + 1.0, 2.0, w - 2.0, size.y - 4.0)
			if lvl % FlightCfg.LEVELS_PER_TIER == 0:
				r = r.grow(1.5)
			draw_rect(r, col)
