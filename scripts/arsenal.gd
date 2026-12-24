extends Control
## The arsenal: every gun, its damage type and effect, its own level 1..10,
## and which one every level starts with. Bolts pay for levels 1-4; from
## level 5 on gears (earned only: lieutenants, bosses, star chests) are
## needed too. Nothing here is for sale.

const DT_COL := {"kinetic": Color(0.95, 0.55, 0.2), "blast": Color(0.9, 0.25, 0.2), "water": Color(0.35, 0.65, 0.95),
	"electric": Color(0.95, 0.8, 0.2), "sticky": Color(0.95, 0.7, 0.3), "air": Color(0.75, 0.78, 0.85),
	"heat": Color(0.95, 0.35, 0.15), "cold": Color(0.45, 0.85, 0.95)}

var list: VBoxContainer
var coins_lbl: Label
var gears_lbl: Label
var toast: Label


func _ready() -> void:
	theme = UIKit.theme()
	var bg := TextureRect.new()
	if Art.has("bg_garage_top"):
		bg.texture = Art.tex("bg_garage_top")
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.modulate = Color(0.5, 0.5, 0.56)
	add_child(bg)
	UIKit.fill_parent(bg)
	add_child(UIKit.dim(0.3))
	var ins := UIKit.safe_insets()

	var back := UIKit.icon_button("", "back", UIKit.PANEL_HI, 80, 30)
	UIKit.corner(back, "tl", 80, 80, 18, 16)
	back.pressed.connect(_back)
	add_child(back)
	coins_lbl = _pill("coin", 200, 116)
	gears_lbl = _pill("gear_coin", 150, 330)
	var head := UIKit.title(Loc.t("arsenal"), 58, UIKit.GOLD)
	UIKit.span_top(head, 104, 72)
	add_child(head)

	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.anchor_right = 1.0
	sc.anchor_bottom = 1.0
	sc.offset_left = 24
	sc.offset_right = -24
	sc.offset_top = 188.0 + ins.x
	sc.offset_bottom = -24.0 - ins.y
	add_child(sc)
	list = UIKit.vbox(14)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(list)
	UIKit.touch_scroll(sc)

	toast = UIKit.title("", 34, UIKit.GOLD)
	UIKit.span_top(toast, 600, 60)
	toast.modulate.a = 0.0
	add_child(toast)
	_build()


func _pill(icon: String, w: float, x: float) -> Label:
	var p := UIKit.pill()
	var hb := UIKit.hbox(6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(hb)
	hb.add_child(UIIcon.make(icon, 40))
	var l := UIKit.label("0", 28, UIKit.GOLD)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(l)
	UIKit.corner(p, "tl", w, 60, x, 26)
	add_child(p)
	return l


func _build() -> void:
	for c in list.get_children():
		c.queue_free()
	coins_lbl.text = Loc.num(GameState.coins)
	gears_lbl.text = Loc.num(GameState.gears)
	for w in FlightCfg.WEAPON_ORDER:
		list.add_child(_card(str(w)))


func _card(w: String) -> Control:
	var ink := Color(0.106, 0.149, 0.286)
	var open := GameState.gun_unlocked(w)
	var here := GameState.main_gun == w
	var card := PanelContainer.new()
	var sb := UIKit.box(Color(0.98, 0.94, 0.84) if open else Color(0.62, 0.6, 0.58), 20,
		UIKit.GOLD if here else Color(0.45, 0.3, 0.18), 6 if here else 4)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	card.add_theme_stylebox_override("panel", sb)
	var hb := UIKit.hbox(14)
	card.add_child(hb)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(104, 104)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = Art.tex("pickup_weapon_" + w)
	if not open:
		icon.modulate = Color(0.2, 0.2, 0.25, 0.8)
	hb.add_child(icon)

	var mid := UIKit.vbox(2)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(mid)
	var top := UIKit.hbox(8)
	mid.add_child(top)
	top.add_child(UIKit.label(Loc.t("w_" + w), 26, ink, 0))
	var dtype := str((FlightCfg.WEAPONS[w] as Dictionary).get("dtype", "kinetic"))
	var chip := PanelContainer.new()
	var csb := UIKit.box(DT_COL.get(dtype, Color.GRAY), 12, ink, 2)
	csb.content_margin_left = 8
	csb.content_margin_right = 8
	chip.add_theme_stylebox_override("panel", csb)
	chip.add_child(UIKit.label(Loc.t("dt_" + dtype), 16, Color.WHITE, 5))
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(chip)
	var fx := UIKit.label(Loc.t("gfx_" + w), 19, Color(0.32, 0.24, 0.16), 0)
	fx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mid.add_child(fx)
	if not open:
		mid.add_child(UIKit.label(Loc.f("gun_locked", [FlightCfg.GUN_UNLOCK[w]]), 20, Color(0.5, 0.1, 0.1), 0))
		return card
	var lv := FlightCfg.gun_level(w)
	var lrow := UIKit.hbox(10)
	mid.add_child(lrow)
	lrow.add_child(UIKit.label(Loc.f("gun_lv", [lv]), 20, ink, 0))
	lrow.add_child(UIKit.label(Loc.f("gun_dmg", [int(round((FlightCfg.gun_lv_dmg(w) - 1.0) * 100.0))]), 20, Color(0.2, 0.5, 0.2), 0))
	var pips := HBoxContainer.new()
	pips.add_theme_constant_override("separation", 3)
	mid.add_child(pips)
	for i in FlightCfg.GUN_LV_MAX:
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(20, 10)
		pip.color = UIKit.GOLD if i < lv else Color(0, 0, 0, 0.2)
		pips.add_child(pip)

	var right := UIKit.vbox(8)
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_child(right)
	if lv < FlightCfg.GUN_LV_MAX:
		var c := FlightCfg.gun_cost(w)
		var can := GameState.coins >= int(c[0]) and GameState.gears >= int(c[1])
		var txt := Loc.num(int(c[0]))
		if int(c[1]) > 0:
			txt += " + " + Loc.num(int(c[1])) + " " + Loc.t("gear_short")
		var ub := UIKit.primary_button(txt, 64, 20) if can else UIKit.button(txt, 64, 20, Color(0.5, 0.5, 0.55))
		ub.custom_minimum_size = Vector2(196, 64)
		ub.pressed.connect(func() -> void: _upgrade(w))
		right.add_child(ub)
	else:
		right.add_child(UIKit.label(Loc.t("gun_max"), 26, UIKit.GOLD))
	if here:
		right.add_child(UIKit.label(Loc.t("equipped"), 20, Color(0.2, 0.5, 0.2), 0))
	else:
		var eb := UIKit.button(Loc.t("equip"), 54, 20, UIKit.SKY)
		eb.custom_minimum_size = Vector2(196, 54)
		eb.pressed.connect(func() -> void:
			GameState.main_gun = w
			GameState.save_game()
			Audio.play("ui_click")
			_build())
		right.add_child(eb)
	return card


func _upgrade(w: String) -> void:
	var c := FlightCfg.gun_cost(w)
	if GameState.upgrade_gun(w):
		Audio.play("ui_upgrade", 1.0, -2.0)
		Juice.haptic(25)
		_toast(Loc.t("w_" + w) + "  " + Loc.f("gun_lv", [FlightCfg.gun_level(w)]))
	else:
		Audio.play("ui_click", 0.7, -6.0)
		_toast(Loc.t("need_gears") if GameState.gears < int(c[1]) else Loc.t("not_enough"))
	_build()


func _toast(t: String) -> void:
	toast.text = t
	toast.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.1)
	tw.tween_property(toast, "modulate:a", 0.0, 0.4)


func _back() -> void:
	Audio.play("ui_back")
	get_tree().change_scene_to_file("res://scenes/workshop.tscn")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()
