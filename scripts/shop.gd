extends Control
## The shop. Fair by design (decided 2026-12-14, see Decisions log):
##   * free bolts for a rewarded ad, a few times a day;
##   * VIP = every "watch an ad for a bonus" given without the ad;
##   * starter pack and bolt packs for people who want to go faster.
## Nothing here is stronger than what playing gives: everything sold can also
## be earned. Real store prices come from the store adapter; until it is
## installed the buttons read "BUY" (mock purchases in test builds).

var coins_lbl: Label
var list: VBoxContainer
var toast: Label


func _ready() -> void:
	theme = UIKit.theme()
	var bg := TextureRect.new()
	if Art.has("bg_garage_top"):
		bg.texture = Art.tex("bg_garage_top")
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.modulate = Color(0.55, 0.55, 0.6)
	add_child(bg)
	UIKit.fill_parent(bg)
	var d := UIKit.dim(0.35)
	add_child(d)

	var back := UIKit.icon_button("", "back", UIKit.PANEL_HI, 84, 30)
	UIKit.corner(back, "tl", 84, 84, 18, 14)
	back.pressed.connect(func() -> void:
		Audio.play("ui_back")
		get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	add_child(back)
	var cp: Array = UIKit.coin_pill(34)
	UIKit.corner(cp[0], "tr", 230, 66, 18, 22)
	coins_lbl = cp[1]
	add_child(cp[0])

	var head := UIKit.title(Loc.t("shop"), 64, UIKit.GOLD)
	UIKit.span_top(head, 110, 80)
	add_child(head)

	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.anchor_left = 0.0
	sc.anchor_right = 1.0
	sc.anchor_top = 0.0
	sc.anchor_bottom = 1.0
	sc.offset_left = 30
	sc.offset_right = -30
	sc.offset_top = 200.0 + UIKit.safe_insets().x
	sc.offset_bottom = -30.0 - UIKit.safe_insets().y
	add_child(sc)
	list = UIKit.vbox(18)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(list)
	UIKit.touch_scroll(sc)

	toast = UIKit.title("", 40, UIKit.GOLD)
	UIKit.span_top(toast, 560, 60)
	toast.modulate.a = 0.0
	add_child(toast)
	_build()
	Monetization.purchase_finished.connect(func(_id: String, ok: bool) -> void:
		if ok:
			Audio.play("ui_reward", 1.0, -2.0)
			_toast(Loc.t("shop_thanks"))
		_build())


func _build() -> void:
	for c in list.get_children():
		c.queue_free()
	coins_lbl.text = Loc.num(GameState.coins)

	# free bolts (rewarded ad) --------------------------------------------
	var left := LiveOps.free_bolts_left()
	var fr := _row("coin", Loc.t("shop_free"), Loc.f("shop_free_sub", [LiveOps.free_bolts_amount(), left]))
	var fb := UIKit.gold_button(Loc.t("watch"), 84, 28)
	fb.custom_minimum_size = Vector2(170, 84)
	fb.disabled = left <= 0 or not Monetization.can_show_rewarded()
	if not fb.disabled:
		UIKit.ad_badge(fb)
	fb.pressed.connect(func() -> void:
		fb.disabled = true
		if await Monetization.rewarded("shop_free"):
			var n := LiveOps.claim_free_bolts()
			Audio.play("ui_reward", 1.0, -2.0)
			_toast(Loc.f("daily_got", [n]))
		_build())
	fr.add_child(fb)

	# VIP --------------------------------------------------------------------
	var vip := _row("vip", Loc.t("shop_vip"), Loc.t("shop_vip_sub"), UIKit.PURPLE)
	vip.add_child(_buy_button("no_ads", GameState.no_ads))

	# starter pack (once) -----------------------------------------------------
	var sp := _row("gift", Loc.t("shop_starter"), Loc.f("shop_starter_sub", [int(Monetization.PRODUCTS["starter_pack"]["coins"])]), UIKit.PINK)
	sp.add_child(_buy_button("starter_pack", GameState.starter_bought))

	# bolt packs --------------------------------------------------------------
	for id: String in ["coins_small", "coins_medium", "coins_large"]:
		var r := _row("chest", Loc.t("shop_" + id), Loc.f("shop_coins_sub", [int(Monetization.PRODUCTS[id]["coins"])]))
		r.add_child(_buy_button(id, false))

	var note := UIKit.small(Loc.t("shop_fair"), 20, Color(1, 1, 1, 0.8))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	list.add_child(note)


func _row(icon: String, title: String, sub: String, col: Color = UIKit.PANEL) -> HBoxContainer:
	var card := UIKit.card(26, Color(col, 0.92))
	var inset := UIKit.kit_box("kit_inset_s", 34.0, -1.0, Vector4(22, 16, 22, 16))
	if inset != null:
		card.add_theme_stylebox_override("panel", inset)      # rows: the slim inset frame, not the heavy modal one
	list.add_child(card)
	var hb := UIKit.hbox(14)
	card.add_child(hb)
	hb.add_child(UIIcon.make(icon, 72))
	var vb := UIKit.vbox(4)
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(vb)
	vb.add_child(UIKit.label(title, 30))
	var s := UIKit.small(sub, 20, Color(1, 1, 1, 0.85))
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(s)
	return hb


func _buy_button(id: String, owned: bool) -> Button:
	var b: Button
	if owned:
		b = UIKit.icon_button("", "check", UIKit.PANEL_HI, 84, 26)
		b.disabled = true
	else:
		b = UIKit.button(Monetization.price_of(id), 84, 26, UIKit.GREEN)
		b.disabled = not Monetization.iap_available()
		b.pressed.connect(func() -> void: Monetization.purchase(id))
	b.custom_minimum_size = Vector2(170, 84)
	return b


func _toast(text: String) -> void:
	toast.text = text
	toast.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.2)
	tw.tween_property(toast, "modulate:a", 0.0, 0.4)
