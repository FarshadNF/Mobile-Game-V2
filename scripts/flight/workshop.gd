extends Node2D
## The garage, seen from ABOVE (same camera as the flight, so the plane art
## fits the room). The plane is parked on its painted bay; each of its four
## parts has a hotspot. Tap a part (or its tab) to see it below and upgrade it.
## Every 4th level is a NEW LOOK. Looks unlock with progress (one per boss).
##
## Art: bg_garage_top.(png|jpg) replaces the code-drawn floor.

const PLANE_SC := 2.35
## The parking bay in bg_garage_top (image pixels) and the image scale that
## fits the plane; the picture is placed so the bay sits under the plane.
const BAY_IMG := Vector2(514, 616)
const BG_SC := 0.85
## Bottom block (anchored to the screen bottom): play button, card, tabs.
const PLAY_H := 100.0
const CARD_H := 250.0
const TABS_H := 104.0
## Level badges sit OUTSIDE the plane with a short leader line (screen units
## from the part's centre), so they never cover another part.
const BADGE_OFF := {"wings": Vector2(-78, -40), "engine": Vector2(86, -46),
	"gun": Vector2(-56, -60), "body": Vector2(-96, 92)}
const HOT := {"wings": "wing_l", "engine": "engine", "body": "body", "gun": "gun"}

var ui: Control
var coins_lbl: Label
var preview: HeroPlane
var glow: PartGlow
var toast_lbl: Label
var view := Vector2(720, 1280)
var selected := "wings"
var dlg: DialogueBox
var _hot_btns := {}
var _tabs := {}
var _detail: VBoxContainer
var PLANE_AT := Vector2(360, 520)          # set in _ready from the screen height


func _ready() -> void:
	view = get_viewport_rect().size
	var ins := UIKit.safe_insets()
	# plane in the middle of the free band between the header and the tabs
	var tabs_top := view.y - ins.y - 20.0 - PLAY_H - 12.0 - CARD_H - 12.0 - TABS_H
	PLANE_AT = Vector2(view.x * 0.5, (134.0 + ins.x + tabs_top) * 0.5 + 56.0)
	if Art.has("bg_garage_top"):
		_add_floor(Art.tex("bg_garage_top"))
	else:
		var fl := GarageFloor.new()
		fl.view = view
		fl.bay = PLANE_AT
		add_child(fl)
	glow = PartGlow.new()
	add_child(glow)
	preview = HeroPlane.new()
	preview.position = PLANE_AT
	add_child(preview)
	preview.setup(GameState.parts)
	preview.plane_scale = PLANE_SC
	preview.prop_rate = 0.0          # parked, engine off
	_build()
	_select(_best_socket())
	var cam := Camera2D.new()
	cam.position = view * 0.5
	add_child(cam)
	cam.make_current()
	Juice.bind(self, cam)
	Audio.play_music("garage")
	dlg = DialogueBox.new()
	add_child(dlg)
	dlg.radio.call_deferred("r_garage")


## The painted floor, its bay under the plane. Taller screens get mirrored
## copies above / below so the concrete simply continues.
func _add_floor(tx: Texture2D) -> void:
	var sz := tx.get_size() * BG_SC
	var pos := PLANE_AT - BAY_IMG * BG_SC
	pos.x = minf(pos.x, 0.0)
	var copies := [[pos, false]]
	var y := pos.y
	while y > 0.0:
		y -= sz.y
		copies.append([Vector2(pos.x, y), true])
	y = pos.y + sz.y
	while y < view.y:
		copies.append([Vector2(pos.x, y), true])
		y += sz.y
	for c: Array in copies:
		var sp := Sprite2D.new()
		sp.texture = tx
		sp.centered = false
		sp.flip_v = bool(c[1])
		sp.position = c[0]
		sp.scale = Vector2(BG_SC, BG_SC)
		add_child(sp)


func _exit_tree() -> void:
	Juice.unbind()


func _process(_delta: float) -> void:
	# keep the hotspots glued to the parts (the plane bobs a little)
	for sock: String in _hot_btns:
		var b: Control = _hot_btns[sock]
		b.position = _part_screen(sock) - b.size * 0.5


func _part_screen(sock: String) -> Vector2:
	var part: String = HOT[sock]
	var m := HeroPlane.mount_for(part, GameState.part_tier(sock))
	if sock == "wings":
		m.x *= 1.25
	elif sock == "body":
		m.y += 10.0
	return PLANE_AT + m * PLANE_SC


## Open on the part the player can afford to improve (else wings).
func _best_socket() -> String:
	for sock: String in FlightCfg.SOCKETS:
		if GameState.can_upgrade_part(sock) and GameState.coins >= GameState.part_upgrade_cost(sock):
			return sock
	return "wings"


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


	# hotspots on the plane
	for sock: String in FlightCfg.SOCKETS:
		var h := Hotspot.new()
		h.sock = sock
		h.size = Vector2(76, 76)
		h.badge = BADGE_OFF[sock]
		h.pressed.connect(_select.bind(sock))
		ui.add_child(h)
		_hot_btns[sock] = h

	# tabs: one icon per part
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 10)
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	UIKit.span_bottom(tabs, 20.0 + PLAY_H + 12.0 + CARD_H + 12.0, TABS_H, 18)
	ui.add_child(tabs)
	for sock: String in FlightCfg.SOCKETS:
		var tb := Button.new()
		tb.custom_minimum_size = Vector2(104, 104)
		tb.focus_mode = Control.FOCUS_NONE
		tb.pressed.connect(_select.bind(sock))
		var ic := PartIcon.new()
		ic.part = HOT[sock] if sock != "wings" else "wing_l"
		ic.tier = GameState.part_tier(sock)
		ic.icon_scale = {"wings": 1.0, "engine": 1.15, "body": 1.45, "gun": 1.8}.get(sock, 1.0)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.set_anchors_preset(Control.PRESET_FULL_RECT)
		tb.add_child(ic)
		tabs.add_child(tb)
		_tabs[sock] = tb
	# the 5th tab: the arsenal (gun levels, damage types, the gun you start with)
	var at := Button.new()
	at.custom_minimum_size = Vector2(104, 104)
	at.focus_mode = Control.FOCUS_NONE
	for st: String in ["normal", "hover", "pressed"]:
		at.add_theme_stylebox_override(st, _tab_box(false))
	var av := UIKit.vbox(0)
	av.alignment = BoxContainer.ALIGNMENT_CENTER
	av.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at.add_child(av)
	UIKit.fill_parent(av)
	var acc := CenterContainer.new()
	acc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	av.add_child(acc)
	var ai := TextureRect.new()
	ai.texture = Art.tex("pickup_weapon_darts")
	ai.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ai.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ai.custom_minimum_size = Vector2(52, 52)
	ai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	acc.add_child(ai)
	var al := UIKit.label(Loc.t("arsenal"), 16, Color.WHITE)
	al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIKit.fit_text(al, 92.0, 16)
	al.mouse_filter = Control.MOUSE_FILTER_IGNORE
	av.add_child(al)
	at.pressed.connect(func() -> void:
		Audio.play("ui_click")
		get_tree().change_scene_to_file("res://scenes/arsenal.tscn"))
	tabs.add_child(at)

	var card := UIKit.card(22, UIKit.PANEL, false)
	ui.add_child(card)
	UIKit.span_bottom(card, 20.0 + PLAY_H + 12.0, CARD_H, 18)
	_detail = UIKit.vbox(6)
	card.add_child(_detail)

	var play := UIKit.primary_button(Loc.t("play"), 104, 42)
	UIKit.span_bottom(play, 20, 100, 60)
	play.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/flight.tscn"))
	ui.add_child(play)

	toast_lbl = UIKit.title("", 46, UIKit.GOLD)
	UIKit.span_top(toast_lbl, 150, 70)
	toast_lbl.modulate.a = 0.0
	ui.add_child(toast_lbl)


func _select(sock: String) -> void:
	selected = sock
	glow.at = _part_screen(sock)
	glow.radius = 74.0 if sock != "body" else 92.0
	glow.t = 0.0
	if sock == "wings":
		glow.twin = Vector2(2.0 * PLANE_AT.x - glow.at.x, glow.at.y)
	else:
		glow.twin = Vector2(-999, -999)
	Audio.play("click", 1.2, -8.0)
	_refresh()


func _refresh() -> void:
	coins_lbl.text = Loc.num(GameState.coins)
	for sock: String in _hot_btns:
		var h: Hotspot = _hot_btns[sock]
		h.level = GameState.part_level(sock)
		h.ready_up = GameState.can_upgrade_part(sock) and GameState.coins >= GameState.part_upgrade_cost(sock)
		h.chosen = sock == selected
		h.queue_redraw()
		var tb: Button = _tabs[sock]
		tb.add_theme_stylebox_override("normal", _tab_box(sock == selected))
		tb.add_theme_stylebox_override("hover", tb.get_theme_stylebox("normal"))
		tb.add_theme_stylebox_override("pressed", tb.get_theme_stylebox("normal"))
	for c in _detail.get_children():
		c.queue_free()
	var sock := selected
	var lv := GameState.part_level(sock)
	var head := UIKit.hbox(14)
	_detail.add_child(head)
	var info := UIKit.vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(info)
	info.add_child(UIKit.label(Loc.t("sock_" + sock) + "  ·  " + Loc.t("tier_%d" % GameState.part_tier(sock)), 30))
	info.add_child(UIKit.small(Loc.t("sock_%s_d" % sock), 22, Color(1, 0.9, 0.6)))
	var lvl := UIKit.label(Loc.num(lv) + "/" + Loc.num(FlightCfg.MAX_PART_LEVEL), 30, UIKit.GOLD)
	head.add_child(lvl)
	var pips := PipBar.new()
	pips.value = lv
	pips.cap = GameState.part_level_cap()
	pips.custom_minimum_size = Vector2(0, 18)
	_detail.add_child(pips)
	var to_look := FlightCfg.LEVELS_PER_TIER - (lv % FlightCfg.LEVELS_PER_TIER)
	if lv < FlightCfg.MAX_PART_LEVEL:
		var nl := UIKit.small(Loc.t("next_look_now") if to_look == FlightCfg.LEVELS_PER_TIER else Loc.f("next_look_in", [to_look]), 22,
			UIKit.GOLD if to_look == FlightCfg.LEVELS_PER_TIER else Color(1, 1, 1, 0.7))
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_detail.add_child(nl)
	var btn: Button
	if lv >= FlightCfg.MAX_PART_LEVEL:
		btn = UIKit.button(Loc.t("maxed"), 78, 28)
		btn.disabled = true
	elif not GameState.can_upgrade_part(sock):
		btn = UIKit.button(Loc.f("locked_until_level", [GameState.next_look_level()]), 78, 24)
		btn.disabled = true
	else:
		var cost := GameState.part_upgrade_cost(sock)
		var txt := Loc.t("upgrade") + "   " + Loc.num(cost)
		btn = UIKit.gold_button(txt, 78, 30) if GameState.coins >= cost else UIKit.button(txt, 78, 30)
		btn.disabled = GameState.coins < cost
		btn.pressed.connect(_buy.bind(sock))
	_detail.add_child(btn)


func _buy(sock: String) -> void:
	var old_tier := GameState.part_tier(sock)
	if not GameState.buy_part(sock):
		return
	Audio.play("ui_upgrade", 1.0, 0.0)
	Juice.haptic(25)
	preview.setup(GameState.parts)
	preview.plane_scale = PLANE_SC
	preview.attach("gun")        # tiny "clank" pop
	if sock == "engine":
		# test run: the engine coughs to life, then winds down again
		preview.prop_rate = 34.0
		preview.create_tween().tween_property(preview, "prop_rate", 0.0, 1.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var at := _part_screen(sock)
	Juice.burst(at, Color(1.0, 0.85, 0.4), 22, 320.0)
	var h: Hotspot = _hot_btns[sock]
	h.pivot_offset = h.size * 0.5
	var bt := h.create_tween()
	bt.tween_property(h, "scale", Vector2(1.35, 1.35), 0.08)
	bt.tween_property(h, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if GameState.part_tier(sock) > old_tier:
		Audio.play("ui_new_look", 1.0, 0.0)
		_toast(Loc.t("new_look_unlocked"))
		Juice.flash(Color(1, 0.95, 0.8), 0.25, 0.5)
		var tw := create_tween()
		tw.tween_property(preview, "scale", Vector2(1.2, 1.2), 0.15)
		tw.tween_property(preview, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		for c in _tabs[sock].get_children():
			if c is PartIcon:
				(c as PartIcon).tier = GameState.part_tier(sock)
	else:
		pass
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


## Placeholder top-down garage floor until bg_garage_top arrives:
## concrete slabs, a painted parking bay, workbench and tool wall at the top.
class GarageFloor extends Node2D:
	var view := Vector2(720, 1280)
	var bay := Vector2(360, 520)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, view), Color(0.46, 0.44, 0.42))
		var slab := 180.0
		for y in int(view.y / slab) + 1:
			for x in int(view.x / slab) + 1:
				var shade := 0.02 * float((x * 7 + y * 3) % 3)
				draw_rect(Rect2(x * slab + 2, y * slab + 2, slab - 4, slab - 4), Color(0.52 + shade, 0.50 + shade, 0.48 + shade))
		# parking bay: yellow corners + hazard line
		var r := Rect2(bay - Vector2(250, 260), Vector2(500, 500))
		var y1 := Color(0.95, 0.76, 0.2, 0.85)
		for c: Vector2 in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
			var dx := 50.0 if c.x < bay.x else -50.0
			var dy := 50.0 if c.y < bay.y else -50.0
			draw_line(c, c + Vector2(dx, 0), y1, 8.0)
			draw_line(c, c + Vector2(0, dy), y1, 8.0)
		for i in 10:
			var x0 := r.position.x + 40.0 + float(i) * 44.0
			draw_line(Vector2(x0, r.end.y + 26), Vector2(x0 + 22, r.end.y + 26), y1, 10.0)
		# workbench & tool wall along the top
		draw_rect(Rect2(0, 0, view.x, 150), Color(0.30, 0.22, 0.16))
		draw_rect(Rect2(0, 150, view.x, 14), Color(0.22, 0.16, 0.12))
		for i in 9:
			var tx := 40.0 + float(i) * 80.0
			draw_line(Vector2(tx, 40), Vector2(tx, 110), Color(0.6, 0.62, 0.66), 6.0)
			draw_circle(Vector2(tx, 40), 9, Color(0.6, 0.62, 0.66))
		# soft vignette
		for k in 6:
			draw_rect(Rect2(Vector2.ZERO, view).grow(-float(k) * 10.0), Color(0, 0, 0, 0.05), false, 22.0)


## Pulsing highlight under the selected part.
class PartGlow extends Node2D:
	var at := Vector2(-999, -999)
	var twin := Vector2(-999, -999)
	var radius := 74.0
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var pulse := 1.0 + 0.08 * sin(t * 5.0)
		var grow := clampf(t * 5.0, 0.0, 1.0)
		for p: Vector2 in [at, twin]:
			if p.x < -500.0:
				continue
			draw_circle(p, radius * pulse * grow, Color(1.0, 0.85, 0.35, 0.22))
			draw_arc(p, radius * pulse * grow, 0.0, TAU, 40, Color(1.0, 0.85, 0.35, 0.8), 4.0, true)


## A round, tappable marker on a part: level number, gold when upgradable.
class Hotspot extends Button:
	var sock := "wings"
	var badge := Vector2(22, -22)
	var level := 1
	var ready_up := false
	var chosen := false
	var t := 0.0

	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		var empty := StyleBoxEmpty.new()
		for st in ["normal", "hover", "pressed", "focus"]:
			add_theme_stylebox_override(st, empty)

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5 + badge
		var r := 20.0 + (2.0 * sin(t * 6.0) if ready_up else 0.0)
		# leader line from the part to its badge
		var from := size * 0.5 + badge.normalized() * 18.0
		draw_line(from, c - badge.normalized() * (r + 3.0), Color(0.17, 0.13, 0.21, 0.85), 5.0, true)
		draw_line(from, c - badge.normalized() * (r + 3.0), Color(1.0, 0.85, 0.4, 0.9), 2.5, true)
		draw_circle(from, 5.0, Color(1.0, 0.85, 0.4, 0.95))
		draw_circle(c, r + 3.0, Color(0.17, 0.13, 0.21))
		draw_circle(c, r, Color(1.0, 0.78, 0.25) if ready_up else (Color(0.95, 0.95, 0.95) if chosen else Color(0.55, 0.55, 0.6)))
		var f := UIKit.font()
		var s := Loc.num(level)
		var fs := 22
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(f, c + Vector2(-w * 0.5, 8), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.17, 0.13, 0.21))
		if ready_up:
			# little up-arrow
			draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -r - 6), c + Vector2(8, -r - 6), c + Vector2(0, -r - 18)]), Color(0.4, 0.9, 0.4))


## Small control that draws one plane part (uses the PNG if it exists).
class PartIcon extends Control:
	var part := "gun"
	var tier := 1
	var t := 0.0
	var icon_scale := 1.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var sc: float = {"body": 0.4, "engine": 0.75, "gun": 0.95, "wing_l": 1.0}.get(part, 1.0) * icon_scale
		if not Art.has("hero_%s_t%d" % [part, tier]):
			sc = 1.15 * icon_scale
		HeroPlane.draw_part(self, part, tier, Transform2D(0.0, Vector2(sc, sc), 0.0, c), Vector2.ZERO, t, Color.WHITE, 3.0)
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


## A part tab: the kit's cream tab when chosen, the darker one otherwise.
func _tab_box(on: bool) -> StyleBox:
	# chosen = the light wooden tile; the others = the navy rail frame (same family as the menu)
	var k := UIKit.kit_box("kit_tile" if on else "rail_frame", 40.0, 40.0, Vector4(8, 8, 8, 8))
	if k != null:
		return k
	return UIKit.box(Color(1.0, 0.8, 0.3, 0.9) if on else Color(0.07, 0.06, 0.12, 0.75), 18, Color(1, 0.85, 0.55, 0.6), 3)

