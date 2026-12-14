extends Node2D
## Hangar: current aircraft preview, buying the next tier, and the three
## upgrade tracks (engine / wings / fuel tank).

var ui: Control
var coins_lbl: Label
var preview: PlayerPlane
var name_lbl: Label
var stats_lbl: Label
var content: VBoxContainer
var toast_lbl: Label
var _ad_busy := false


func _ready() -> void:
	_build_ui()
	_refresh()


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = UIKit.BG
	layer.add_child(bg)
	UIKit.fill_parent(bg)

	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	ui = Control.new()
	ui.theme = UIKit.theme()
	ui_layer.add_child(ui)
	UIKit.fill_parent(ui)

	# header -------------------------------------------------------------
	var back := UIKit.button("<", 68, 30)
	back.position = Vector2(18, 16)
	back.custom_minimum_size = Vector2(76, 68)
	back.pressed.connect(_go_menu)
	ui.add_child(back)

	var coin_panel := PanelContainer.new()
	coin_panel.add_theme_stylebox_override("panel", UIKit.box(Color(0, 0, 0, 0.38), 22))
	coin_panel.anchor_left = 1.0
	coin_panel.anchor_right = 1.0
	coin_panel.offset_left = -216
	coin_panel.offset_right = -18
	coin_panel.offset_top = 16
	coin_panel.offset_bottom = 84
	ui.add_child(coin_panel)
	coins_lbl = UIKit.label("$0", 36, UIKit.GOLD)
	coins_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coin_panel.add_child(coins_lbl)

	var title := UIKit.label("HANGAR", 40)
	UIKit.span_top(title, 110, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(title)

	# preview ------------------------------------------------------------
	preview = PlayerPlane.new()
	preview.position = Vector2(get_viewport_rect().size.x * 0.5, 268)
	preview.scale = Vector2(1.5, 1.5)
	preview.rotation = -0.05
	add_child(preview)

	name_lbl = UIKit.label("", 32, UIKit.TEXT)
	UIKit.span_top(name_lbl, 320, 40)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(name_lbl)

	stats_lbl = UIKit.label("", 22, Color(1, 1, 1, 0.7))
	UIKit.span_top(stats_lbl, 362, 30)
	stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(stats_lbl)

	# scrollable content -------------------------------------------------
	var scroll := ScrollContainer.new()
	scroll.anchor_right = 1.0
	scroll.anchor_bottom = 1.0
	scroll.offset_left = 20
	scroll.offset_right = -20
	scroll.offset_top = 410
	scroll.offset_bottom = -20
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui.add_child(scroll)

	content = UIKit.vbox(16)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)

	toast_lbl = UIKit.label("", 26, UIKit.GOLD)
	UIKit.span_bottom(toast_lbl, 56, 40)
	toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_lbl.modulate.a = 0.0
	ui.add_child(toast_lbl)


func _refresh() -> void:
	coins_lbl.text = "$%d" % GameState.coins
	name_lbl.text = "T%d  %s" % [GameState.tier, GameState.plane_name()]
	name_lbl.add_theme_color_override("font_color", GameState.plane_color().lightened(0.2))
	stats_lbl.text = "SPEED %.0f   FUEL %.0fs   LIFT x%.2f" % [
		GameState.plane_speed(), GameState.plane_fuel(), GameState.plane_lift()
	]

	preview.configure(
		GameState.plane_speed(), GameState.plane_fuel(), GameState.plane_lift(),
		GameState.plane_color(), GameState.plane_accent(), GameState.plane_is_jet(),
		0.0, 10000.0
	)
	preview.set_parts(GameState.upgrade_level("wings"), GameState.upgrade_level("engine"),
		GameState.upgrade_level("tank"))

	for c in content.get_children():
		c.queue_free()

	_build_next_plane_card()
	_build_upgrade_header()
	for tr in ConfigBalance.UPGRADE_TRACKS:
		_build_upgrade_row(tr)
	_build_shop_card()
	_build_career_card()


func _build_career_card() -> void:
	var card := UIKit.card(22)
	content.add_child(card)
	var vb := UIKit.vbox(10)
	card.add_child(vb)

	vb.add_child(UIKit.label("CAREER", 22, UIKit.MUTED))

	var grid := UIKit.hbox(0)
	grid.add_theme_constant_override("separation", 0)
	vb.add_child(grid)

	var stats := [
		["RUNS", str(GameState.total_runs)],
		["LANDINGS", str(GameState.total_landings)],
		["BEST", "%d m" % int(GameState.best_distance)],
		["STAGE", str(GameState.best_stage)],
	]
	for i in stats.size():
		var cell := UIKit.vbox(2)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(cell)
		var v := UIKit.label(str(stats[i][1]), 30, UIKit.TEXT)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(v)
		var k := UIKit.label(str(stats[i][0]), 18, UIKit.MUTED)
		k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(k)

	vb.add_child(UIKit.hsep(2))
	var earned := UIKit.label("COINS EARNED  $%d      BEST COMBO  x%d" % [
		GameState.total_coins, GameState.best_combo
	], 20, Color(1, 1, 1, 0.55))
	earned.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(earned)


func _build_next_plane_card() -> void:
	var card := UIKit.card(22)
	content.add_child(card)
	var vb := UIKit.vbox(8)
	card.add_child(vb)

	var next_tier := GameState.tier + 1
	var head := UIKit.label("NEXT AIRCRAFT", 22, UIKit.MUTED)
	vb.add_child(head)

	if next_tier > ConfigBalance.TIERS.size():
		var done := UIKit.label("FLEET COMPLETE — MAX TIER REACHED", 26, UIKit.GOLD)
		vb.add_child(done)
		return

	var data := ConfigBalance.tier_data(next_tier)
	var name_row := UIKit.hbox(10)
	vb.add_child(name_row)
	var nm := UIKit.label("T%d  %s" % [next_tier, str(data["name"])], 30, UIKit.TEXT)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(nm)

	var price := GameState.plane_price(next_tier)
	var buy := UIKit.gold_button("BUY  $%d" % price, 84, 26)
	buy.custom_minimum_size = Vector2(220, 84)
	buy.disabled = GameState.coins < price
	buy.pressed.connect(_on_buy_plane.bind(next_tier))
	name_row.add_child(buy)

	var delta := UIKit.label(
		"SPEED %+d   FUEL %+ds   LIFT %+.2f" % [
			int(float(data["speed"]) - GameState.tier_speed(GameState.tier)),
			int(float(data["fuel"]) - GameState.tier_fuel(GameState.tier)),
			float(data["lift"]) - float(ConfigBalance.tier_data(GameState.tier)["lift"]),
		], 22, UIKit.GREEN)
	vb.add_child(delta)


func _build_upgrade_header() -> void:
	var l := UIKit.label("UPGRADES", 22, UIKit.MUTED)
	content.add_child(l)


func _build_upgrade_row(tr: Dictionary) -> void:
	var key := str(tr["key"])
	var lvl := GameState.upgrade_level(key)
	var maxed := lvl >= ConfigBalance.UPGRADE_MAX

	var card := UIKit.card(20)
	content.add_child(card)

	var row := UIKit.hbox(14)
	card.add_child(row)

	var info := UIKit.vbox(6)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)

	var head := UIKit.hbox(8)
	info.add_child(head)
	var nm := UIKit.label("%s" % str(tr["name"]), 26, UIKit.TEXT)
	head.add_child(nm)
	var lv := UIKit.label("Lv %d/%d" % [lvl, ConfigBalance.UPGRADE_MAX], 22,
		UIKit.GOLD if lvl > 0 else UIKit.MUTED)
	head.add_child(lv)

	var pips := UIKit.hbox(3)
	info.add_child(pips)
	for i in ConfigBalance.UPGRADE_MAX:
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(0, 10)
		pip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pip.color = UIKit.CYAN if i < lvl else Color(1, 1, 1, 0.12)
		pips.add_child(pip)

	var desc_text := str(tr["desc"])
	var look := _next_look(key, lvl)
	if look != "":
		desc_text += "   ·   NEW LOOK " + look
	var desc := UIKit.label(desc_text, 20, UIKit.MUTED)
	info.add_child(desc)

	var btn: Button
	if maxed:
		btn = UIKit.button("MAX", 80, 22)
		btn.custom_minimum_size = Vector2(190, 80)
		btn.disabled = true
	else:
		var cost := GameState.upgrade_cost(key)
		if GameState.coins < cost and Monetization.free_upgrade_ready():
			# can't afford it: offer it for an ad instead of a dead button
			btn = UIKit.gold_button("FREE (AD)", 80, 22)
			btn.custom_minimum_size = Vector2(190, 80)
			btn.pressed.connect(_on_free_upgrade.bind(key))
		else:
			btn = UIKit.button("$%d" % cost, 80, 24)
			btn.custom_minimum_size = Vector2(190, 80)
			btn.disabled = GameState.coins < cost
			btn.pressed.connect(_on_upgrade.bind(key))
	row.add_child(btn)


func _next_look(key: String, lvl: int) -> String:
	var looks: Dictionary = ConfigBalance.LOOKS.get(key, {})
	var best := 999
	for at in looks:
		if int(at) > lvl and int(at) < best:
			best = int(at)
	return "" if best == 999 else "Lv%d %s" % [best, str(looks[best])]


func _celebrate(big: bool) -> void:
	preview.react("wow" if big else "happy", 1.6)
	preview.scale = Vector2(1.5, 1.5) * (1.35 if big else 1.15)
	var tw := create_tween()
	tw.tween_property(preview, "scale", Vector2(1.5, 1.5), 0.45 if big else 0.3) \
		.set_trans(Tween.TRANS_ELASTIC if big else Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if big:
		Juice.flash(Color(1, 1, 1), 0.2, 0.5)
		Juice.burst(preview.position, UIKit.GOLD, 40, 420.0)
		Juice.burst(preview.position, UIKit.CYAN, 24, 300.0)
		Juice.haptic(40)


func _on_buy_plane(next_tier: int) -> void:
	if GameState.buy_next_tier():
		Audio.play("upgrade", 1.0, -2.0)
		_refresh()
		_celebrate(true)
		_toast("EVOLVED!  %s" % GameState.plane_name())
	else:
		Audio.play("click", 0.7, -6.0)
		_toast("NOT ENOUGH COINS")


func _on_upgrade(key: String) -> void:
	if GameState.buy_upgrade(key):
		Audio.play("upgrade", 1.15, -4.0)
		_toast("UPGRADED")
		_refresh()
		_celebrate(_just_hit_look(key))
	else:
		Audio.play("click", 0.7, -6.0)
		_toast("NOT ENOUGH COINS")


func _just_hit_look(key: String) -> bool:
	var looks: Dictionary = ConfigBalance.LOOKS.get(key, {})
	return looks.has(GameState.upgrade_level(key))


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
		Audio.play("upgrade", 1.15, -4.0)
		_toast("FREE UPGRADE!")
		_refresh()
		_celebrate(_just_hit_look(key))
	else:
		_toast("AD NOT AVAILABLE")


func _build_shop_card() -> void:
	if not Monetization.iap_available():
		return
	var card := UIKit.card(22)
	content.add_child(card)
	var vb := UIKit.vbox(10)
	card.add_child(vb)
	vb.add_child(UIKit.label("SHOP", 22, UIKit.MUTED))
	var ids := ["starter_pack", "coins_small", "coins_medium", "coins_large"]
	if not GameState.no_ads:
		ids.push_front("no_ads")
	else:
		ids.erase("starter_pack")
	for id in ids:
		var p: Dictionary = Monetization.PRODUCTS[id]
		var row := UIKit.hbox(10)
		vb.add_child(row)
		var txt := str(p["label"])
		if int(p["coins"]) > 0:
			txt += "   $%d" % int(p["coins"])
		if bool(p["no_ads"]) and id != "no_ads":
			txt += " + NO ADS"
		var l := UIKit.label(txt, 24, UIKit.TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var b := UIKit.gold_button("BUY", 72, 24)
		b.custom_minimum_size = Vector2(150, 72)
		b.pressed.connect(_on_purchase.bind(id))
		row.add_child(b)


func _on_purchase(id: String) -> void:
	Monetization.purchase(id)
	var res: Array = await Monetization.purchase_finished
	if not is_inside_tree():
		return
	if bool(res[1]):
		Audio.play("upgrade", 1.0, -2.0)
		_toast("THANK YOU!")
		_refresh()
		_celebrate(false)


func _toast(text: String) -> void:
	toast_lbl.text = text
	toast_lbl.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.2)
	tw.tween_property(toast_lbl, "modulate:a", 0.0, 0.4)


func _go_menu() -> void:
	Audio.play("click", 1.0, -6.0)
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_menu()
