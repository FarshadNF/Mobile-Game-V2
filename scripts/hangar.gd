extends Node2D
## Hangar: show off the squad plane, EVOLVE into the next model, and buy the
## three upgrades. Optional "free upgrade" (rewarded ad) when you're short.

var ui: Control
var coins_lbl: Label
var content: VBoxContainer
var showcase: PlaneView
var toast_lbl: Label
var _ad_busy := false


func _ready() -> void:
	var view := get_viewport_rect().size
	var sky := SquadSky.new()
	add_child(sky)
	sky.setup(ConfigBalance.theme_for(GameState.level), view)
	sky.modulate = Color(0.55, 0.6, 0.8)
	_build()
	_refresh()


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
	back.pressed.connect(_go_menu)
	ui.add_child(back)

	var title := UIKit.title(Loc.t("hangar"), 52)
	UIKit.span_top(title, 22, 70, 120)
	ui.add_child(title)

	var cp: Array = UIKit.coin_pill(32)
	UIKit.corner(cp[0], "tr", 200, 62, 18, 22)
	coins_lbl = cp[1]
	ui.add_child(cp[0])

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui.add_child(scroll)
	UIKit.fill_parent(scroll)
	scroll.offset_top = 112
	scroll.offset_left = 22
	scroll.offset_right = -22
	scroll.offset_bottom = -16
	content = UIKit.vbox(18)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)

	toast_lbl = UIKit.title("", 40, UIKit.GOLD)
	UIKit.span_top(toast_lbl, 420, 60)
	toast_lbl.modulate.a = 0.0
	ui.add_child(toast_lbl)


func _refresh() -> void:
	coins_lbl.text = Loc.num(GameState.coins)
	for c in content.get_children():
		c.queue_free()
	_showcase_card()
	_evolve_card()
	content.add_child(_section(Loc.t("upgrades")))
	for tr in ConfigBalance.UPGRADE_TRACKS:
		_upgrade_card(tr)
	_shop_card()
	content.add_child(UIKit.hsep(20))


func _section(text: String) -> Label:
	var l := UIKit.label(text, 30, UIKit.GOLD)
	return l


func _showcase_card() -> void:
	var card := UIKit.card(34)
	content.add_child(card)
	var vb := UIKit.vbox(6)
	card.add_child(vb)
	var tag := UIKit.small(Loc.t("your_plane") + "  ·  %s/%s" % [Loc.num(GameState.tier), Loc.num(ConfigBalance.TIERS.size())], 20)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(tag)
	showcase = PlaneView.make(GameState.tier, 3.4, Vector2(0, 250))
	showcase.podium = true
	vb.add_child(showcase)
	var nm := UIKit.title(GameState.plane_name(), 44)
	vb.add_child(nm)
	var chips := UIKit.hbox(10)
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(chips)
	chips.add_child(_chip("plane", Loc.f("stat_start", [GameState.start_squad()])))
	chips.add_child(_chip("star", Loc.f("stat_power", ["%.1f" % GameState.power_mult()])))
	chips.add_child(_chip("coin", Loc.f("stat_income", ["%.1f" % GameState.income_mult()])))


func _chip(icon: String, text: String) -> Control:
	var p := UIKit.pill(Color(0, 0, 0, 0.3))
	var hb := UIKit.hbox(6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(hb)
	hb.add_child(UIIcon.make(icon, 30))
	var l := UIKit.label(text, 22)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(l)
	return p


func _evolve_card() -> void:
	var card := UIKit.card(30, UIKit.PANEL_LO)
	content.add_child(card)
	var hb := UIKit.hbox(14)
	card.add_child(hb)
	var next := GameState.tier + 1
	if next > ConfigBalance.TIERS.size():
		var done := UIKit.title(Loc.t("fleet_done"), 32, UIKit.GOLD)
		done.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(done)
		return
	var price := GameState.plane_price(next)
	var afford := GameState.coins >= price
	var pv := PlaneView.make(next, 1.6, Vector2(140, 140))
	pv.silhouette = not afford
	hb.add_child(pv)
	var info := UIKit.vbox(4)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_child(info)
	info.add_child(UIKit.small(Loc.t("next_plane"), 20))
	var nl := UIKit.label(Loc.plane_name(next) if afford else "? ? ?", 30)
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(nl)
	var b := UIKit.icon_button(Loc.num(price), "coin", UIKit.ORANGE if afford else UIKit.PANEL_HI, 96, 30)
	b.custom_minimum_size = Vector2(210, 96)
	b.disabled = not afford
	b.pressed.connect(_on_evolve)
	hb.add_child(b)
	if afford:
		var tw := b.create_tween().set_loops()
		tw.tween_callback(func() -> void: b.pivot_offset = b.size * 0.5)
		tw.tween_property(b, "scale", Vector2(1.06, 1.06), 0.5).set_trans(Tween.TRANS_SINE)
		tw.tween_property(b, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)


func _upgrade_card(tr: Dictionary) -> void:
	var key := str(tr["key"])
	var lvl := GameState.upgrade_level(key)
	var maxed := lvl >= ConfigBalance.UPGRADE_MAX
	var card := UIKit.card(28)
	content.add_child(card)
	var hb := UIKit.hbox(14)
	card.add_child(hb)
	var icon_bg := UIKit.card(22, UIKit.PANEL_HI)
	icon_bg.custom_minimum_size = Vector2(96, 96)
	hb.add_child(icon_bg)
	var ic := UIIcon.make(str(tr["icon"]), 60)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_bg.add_child(ic)
	var info := UIKit.vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_child(info)
	var nl := UIKit.label(Loc.t(str(tr["name"])), 30)
	info.add_child(nl)
	info.add_child(UIKit.label(Loc.f("lv", [lvl]), 22, UIKit.GOLD))
	info.add_child(UIKit.small(Loc.t(str(tr["desc"])), 20))
	var b: Button
	if maxed:
		b = UIKit.button(Loc.t("max"), 96, 28)
		b.disabled = true
	else:
		var cost := GameState.upgrade_cost(key)
		if GameState.coins < cost and Monetization.free_upgrade_ready():
			b = UIKit.icon_button(Loc.t("free_ad"), "ad", UIKit.PINK, 96, 28)
			b.pressed.connect(_on_free_upgrade.bind(key))
		else:
			b = UIKit.icon_button(Loc.num(cost), "coin", UIKit.GREEN if GameState.coins >= cost else UIKit.PANEL_HI, 96, 28)
			b.disabled = GameState.coins < cost
			b.pressed.connect(_on_upgrade.bind(key))
	b.custom_minimum_size = Vector2(190, 96)
	hb.add_child(b)


func _shop_card() -> void:
	if not Monetization.iap_available():
		return
	content.add_child(_section(Loc.t("shop")))
	var ids := ["coins_small", "coins_medium", "coins_large"]
	if not GameState.no_ads:
		ids = ["no_ads", "starter_pack"] + ids
	for id in ids:
		var p: Dictionary = Monetization.PRODUCTS[id]
		var card := UIKit.card(26, UIKit.PANEL_LO)
		content.add_child(card)
		var hb := UIKit.hbox(12)
		card.add_child(hb)
		hb.add_child(UIIcon.make("star" if bool(p["no_ads"]) else "coin", 56))
		var key: String = "vip_pack" if id == "no_ads" else str(id)
		var info := UIKit.vbox(0)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(info)
		var l := UIKit.label(Loc.t(key), 26)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(l)
		if int(p["coins"]) > 0:
			info.add_child(UIKit.label("+" + Loc.num(int(p["coins"])), 24, UIKit.GOLD))
		var b := UIKit.button(Loc.t("buy"), 80, 26, UIKit.ORANGE)
		b.custom_minimum_size = Vector2(140, 80)
		b.pressed.connect(_on_purchase.bind(id))
		hb.add_child(b)


# ================================================================= actions ==

func _celebrate(big: bool) -> void:
	if showcase == null:
		return
	showcase.mood = "happy"
	showcase.pivot_offset = showcase.size * 0.5
	showcase.scale = Vector2.ONE * (1.3 if big else 1.12)
	var tw := create_tween()
	tw.tween_property(showcase, "scale", Vector2.ONE, 0.5 if big else 0.3) \
		.set_trans(Tween.TRANS_ELASTIC if big else Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if big:
		Juice.flash(Color(1, 1, 1), 0.2, 0.6)
		Juice.haptic(40)


func _on_evolve() -> void:
	if GameState.buy_next_tier():
		Audio.play("win", 1.0, -2.0)
		_refresh()
		_celebrate(true)
		_toast(Loc.t("evolved"))
	else:
		_toast(Loc.t("not_enough"))


func _on_upgrade(key: String) -> void:
	if GameState.buy_upgrade(key):
		Audio.play("upgrade", 1.0 + randf() * 0.1, -3.0)
		_refresh()
		_celebrate(false)
	else:
		_toast(Loc.t("not_enough"))


func _on_free_upgrade(key: String) -> void:
	if _ad_busy:
		return
	_ad_busy = true
	var ok: bool = await Monetization.rewarded("free_upgrade")
	_ad_busy = false
	if not is_inside_tree():
		return
	if ok and GameState.grant_upgrade(key):
		Monetization.mark_free_upgrade()
		Audio.play("upgrade", 1.1, -3.0)
		_refresh()
		_celebrate(false)
	else:
		_toast(Loc.t("ad_unavailable"))


func _on_purchase(id: String) -> void:
	Monetization.purchase(id)
	var res: Array = await Monetization.purchase_finished
	if not is_inside_tree():
		return
	if bool(res[1]):
		Audio.play("win", 1.1, -3.0)
		_toast(Loc.t("thanks"))
		_refresh()


func _toast(text: String) -> void:
	toast_lbl.text = text
	toast_lbl.modulate.a = 1.0
	toast_lbl.pivot_offset = Vector2(360, 30)
	toast_lbl.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.tween_property(toast_lbl, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.0)
	tw.tween_property(toast_lbl, "modulate:a", 0.0, 0.4)


func _go_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_menu()
