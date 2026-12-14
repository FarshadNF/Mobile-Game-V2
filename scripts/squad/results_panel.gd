class_name ResultsPanel
extends Control
## End-of-level card: title, quip, coins (counted up), the OPTIONAL rewarded
## multiplier needle, optional revive, and the way forward.

var game: Node
var res: Dictionary
var coins_lbl: Label
var mult_box: Control
var needle: Panel
var claim_btn: Button
var revive_btn: Button
var _needle_t := 0.0
var _needle_on := false
var _needle_mult := 2
var _shown := 0.0
var _target := 0


func build(p_game: Node, p_res: Dictionary, quip: String, can_revive: bool) -> void:
	game = p_game
	res = p_res
	mouse_filter = Control.MOUSE_FILTER_STOP
	UIKit.fill_parent(self)
	add_child(UIKit.dim(0.55))
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cc)
	UIKit.fill_parent(cc)

	var win: bool = res["win"]
	var card := UIKit.card(36)
	card.custom_minimum_size = Vector2(640, 0)
	cc.add_child(card)
	var vb := UIKit.vbox(14)
	card.add_child(vb)

	var title := UIKit.title(Loc.t("win_title") if win else Loc.t("lose_title"), 56,
		UIKit.GOLD if win else UIKit.CORAL)
	vb.add_child(title)
	if win:
		var star_row := HBoxContainer.new()
		star_row.alignment = BoxContainer.ALIGNMENT_CENTER
		star_row.add_theme_constant_override("separation", 6)
		vb.add_child(star_row)
		for i in 3:
			var st := UIIcon.make("star", 84.0 if i == 1 else 66.0)
			st.size_flags_vertical = Control.SIZE_SHRINK_END
			if i >= int(res.get("stars", 1)):
				st.modulate = Color(0.2, 0.25, 0.4, 0.9)
			star_row.add_child(st)
			st.pivot_offset = st.custom_minimum_size * 0.5
			st.scale = Vector2.ZERO
			var tw := st.create_tween()
			tw.tween_interval(0.25 + 0.22 * i)
			tw.tween_property(st, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if i < int(res.get("stars", 1)):
				tw.tween_callback(func() -> void: Audio.play("land", 1.0 + 0.15 * i, -4.0))
		var badge := UIKit.title(Loc.f("landed_x", [int(res["mult"])]), 34, UIKit.GREEN)
		vb.add_child(badge)
		if int(res.get("streak", 0)) >= 2:
			var pct := int(round((float(res.get("streak_mult", 1.0)) - 1.0) * 100.0))
			var sl := UIKit.label(Loc.f("streak", [int(res["streak"]), pct]), 26, UIKit.ORANGE)
			sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			vb.add_child(sl)
	else:
		if int(res.get("lost_streak", 0)) >= 2:
			var ll := UIKit.label(Loc.f("streak_lost", [int(res["lost_streak"])]), 28, UIKit.ORANGE)
			ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			vb.add_child(ll)
		var kl := UIKit.small(Loc.t("lose_keep"), 20, Color(1, 0.8, 0.8))
		kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(kl)
	var q := UIKit.small("«" + quip + "»" if Loc.is_rtl() else "\"" + quip + "\"", 24, Color(1, 1, 1, 0.8))
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(q)

	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	crow.add_theme_constant_override("separation", 12)
	vb.add_child(crow)
	crow.add_child(UIIcon.make("coin", 64))
	coins_lbl = UIKit.label(Loc.num(0), 72, UIKit.GOLD)
	crow.add_child(coins_lbl)
	_target = int(res["total"])

	# -- optional rewarded multiplier --------------------------------------
	var ads := Monetization.can_show_rewarded() and _target > 0
	mult_box = Control.new()
	mult_box.custom_minimum_size = Vector2(0, 58)
	mult_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mult_box.visible = ads
	vb.add_child(mult_box)
	var segs := UIKit.hbox(6)
	segs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mult_box.add_child(segs)
	UIKit.fill_parent(segs)
	for m in ConfigBalance.RESULT_MULTS:
		var seg := PanelContainer.new()
		var col := UIKit.GREEN if int(m) == 2 else (UIKit.ORANGE if int(m) == 3 else UIKit.PINK)
		var sb := UIKit.box(col, 14, Color(1, 1, 1, 0.5), 3)
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		seg.add_theme_stylebox_override("panel", sb)
		seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		segs.add_child(seg)
		var l := UIKit.label("x" + Loc.num(int(m)), 30)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		seg.add_child(l)
	needle = Panel.new()
	var nsb := UIKit.box(Color(1, 1, 1), 5, UIKit.INK, 3)
	needle.add_theme_stylebox_override("panel", nsb)
	needle.size = Vector2(14, 74)
	needle.position = Vector2(0, -8)
	needle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mult_box.add_child(needle)

	claim_btn = UIKit.gold_button("", 100, 36)
	claim_btn.visible = ads
	claim_btn.pressed.connect(_on_claim)
	vb.add_child(claim_btn)
	if ads:
		UIKit.ad_badge(claim_btn)
		_needle_on = true
		_update_claim()

	# -- optional revive --------------------------------------------------
	revive_btn = UIKit.pink_button(Loc.f("revive", [maxi(ConfigBalance.REVIVE_MIN_PLANES, int(game.peak_squad) / 2)]), 92, 28)
	revive_btn.visible = can_revive and Monetization.can_show_rewarded()
	revive_btn.pressed.connect(_on_revive)
	vb.add_child(revive_btn)
	if revive_btn.visible:
		UIKit.ad_badge(revive_btn)

	var go := UIKit.primary_button(Loc.t("next_level") if win else Loc.t("retry"), 108, 42)
	go.pressed.connect(func() -> void: game.leave(""))
	vb.add_child(go)

	var row := UIKit.hbox(14)
	vb.add_child(row)
	var hb := UIKit.icon_button(Loc.t("hangar"), "hangar", UIKit.PURPLE, 88, 28)
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.pressed.connect(func() -> void: game.leave("res://scenes/hangar.tscn"))
	row.add_child(hb)
	var mb := UIKit.button(Loc.t("quit"), 88, 28)
	mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mb.pressed.connect(func() -> void: game.leave("res://scenes/menu.tscn"))
	row.add_child(mb)

	UIKit.pop_in(card, 0.05)


func _process(delta: float) -> void:
	if _shown < float(_target):
		_shown = minf(float(_target), _shown + maxf(float(_target) * delta * 1.6, 60.0 * delta))
		coins_lbl.text = Loc.num(int(_shown))
	if _needle_on and mult_box.size.x > 0.0:
		_needle_t += delta * ConfigBalance.NEEDLE_SPEED
		var p := pingpong(_needle_t, 1.0)
		needle.position.x = p * (mult_box.size.x - needle.size.x)
		var segs: Array = ConfigBalance.RESULT_MULTS
		var m := int(segs[clampi(int(p * float(segs.size())), 0, segs.size() - 1)])
		if m != _needle_mult:
			_needle_mult = m
			_update_claim()


func _update_claim() -> void:
	claim_btn.text = Loc.f("claim_x", [_needle_mult]) + "   " + Loc.num(_target * _needle_mult)


func _on_claim() -> void:
	if bool(res.get("banked", false)):
		return
	_needle_on = false
	claim_btn.disabled = true
	var m := _needle_mult
	var ok: bool = await Monetization.rewarded("results_x")
	if not is_inside_tree():
		return
	if ok:
		game.bank(m)
		_target = int(res.get("paid", _target * m))
		claim_btn.visible = false
		mult_box.visible = false
		revive_btn.visible = false
		Audio.play("win", 1.3, -4.0)
		Juice.haptic(40)
		coins_lbl.pivot_offset = coins_lbl.size * 0.5
		coins_lbl.scale = Vector2(1.4, 1.4)
		var tw := create_tween()
		tw.tween_property(coins_lbl, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		claim_btn.disabled = false
		_needle_on = true


func _on_revive() -> void:
	revive_btn.disabled = true
	var ok: bool = await Monetization.rewarded("revive")
	if not is_inside_tree():
		return
	if ok:
		game.revive()
	else:
		revive_btn.disabled = false
