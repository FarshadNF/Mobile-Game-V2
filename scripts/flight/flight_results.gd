class_name FlightResults
extends Control
## End-of-level card (v4): 3 medals, bolts counted up, an OPTIONAL rewarded
## "double bolts", an optional tow-back revive after a crash, and the way on.

const MEDALS := [["medal_finish", "medal_finish"], ["medal_bolts", "medal_bolts"], ["medal_intact", "medal_intact"]]

var game: Node
var res: Dictionary
var coins_lbl: Label
var double_btn: Button
var revive_btn: Button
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

	vb.add_child(UIKit.title(Loc.t("win_title") if win else Loc.t("lose_title"), 56, UIKit.GOLD if win else UIKit.CORAL))
	if win:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 26)
		vb.add_child(row)
		var m := int(res.get("medals", 1))
		for i in 3:
			var col := VBoxContainer.new()
			col.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_child(col)
			var got := (m & (1 << i)) != 0
			var st := UIIcon.make(MEDALS[i][1] if Art.has("icon_" + str(MEDALS[i][1])) else "star", 84.0)
			if not got:
				st.modulate = Color(0.2, 0.25, 0.4, 0.9)
			col.add_child(st)
			var l := UIKit.small(Loc.t(str(MEDALS[i][0]) + ("_hard" if bool(res.get("hard", false)) else "")), 20, Color(1, 1, 1, 1.0 if got else 0.45))
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			col.add_child(l)
			st.pivot_offset = st.custom_minimum_size * 0.5
			st.scale = Vector2.ZERO
			var tw := st.create_tween()
			tw.tween_interval(0.25 + 0.22 * i)
			tw.tween_property(st, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if got:
				tw.tween_callback(func() -> void: Audio.play("ui_medal", 1.0 + 0.1 * i, -4.0))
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
	# score & record
	var sc_row := UIKit.hbox(14)
	sc_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(sc_row)
	sc_row.add_child(UIKit.label(Loc.t("score") + "  " + Loc.num(int(res.get("score", 0))), 34, Color(0.85, 0.95, 1.0)))
	if bool(res.get("record", false)) and int(res.get("score", 0)) > 0:
		var rec := UIKit.label(Loc.t("new_record"), 30, UIKit.GOLD)
		sc_row.add_child(rec)
		rec.pivot_offset = Vector2(80, 20)
		var tw2 := rec.create_tween().set_loops()
		tw2.tween_property(rec, "scale", Vector2(1.12, 1.12), 0.4)
		tw2.tween_property(rec, "scale", Vector2.ONE, 0.4)
	elif int(res.get("best", 0)) > 0:
		sc_row.add_child(UIKit.small(Loc.f("best_score", [int(res["best"])]), 22, Color(1, 1, 1, 0.6)))
	if int(res.get("combo", 0)) >= 5:
		var cl := UIKit.small(Loc.f("best_combo", [int(res["combo"])]), 22, UIKit.ORANGE)
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(cl)
	var q := UIKit.small(quip, 24, Color(1, 1, 1, 0.8))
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

	if int(res.get("gears", 0)) > 0:
		var gl := UIKit.label(Loc.t("gears_line") % Loc.num(int(res["gears"])), 30, Color(0.55, 0.78, 1.0))
		gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(gl)
	if int(res.get("bounty", 0)) > 0:
		var bl := UIKit.label(Loc.t("bounty_line") % Loc.num(int(res["bounty"])), 30, UIKit.GOLD)
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(bl)
	var am := int(res.get("ad_mult", FlightCfg.DOUBLE_MULT))
	double_btn = UIKit.gold_button(Loc.t("triple_bolts" if am == 3 else "double_bolts") + "   " + Loc.num(_target * am), 100, 32)
	double_btn.visible = Monetization.can_show_rewarded() and _target > 0
	double_btn.pressed.connect(_on_double)
	vb.add_child(double_btn)
	if double_btn.visible:
		UIKit.ad_badge(double_btn)

	revive_btn = UIKit.pink_button(Loc.t("revive_tow"), 92, 28)
	revive_btn.visible = can_revive and Monetization.can_show_rewarded()
	revive_btn.pressed.connect(_on_revive)
	vb.add_child(revive_btn)
	if revive_btn.visible:
		UIKit.ad_badge(revive_btn)

	var go := UIKit.primary_button(Loc.t("next_level") if win else Loc.t("retry"), 108, 42)
	go.pressed.connect(func() -> void: game.leave(""))
	vb.add_child(go)

	var row2 := UIKit.hbox(14)
	vb.add_child(row2)
	var hb := UIKit.icon_button(Loc.t("workshop"), "hangar", UIKit.PANEL_HI, 88, 28)   # purple is kept for ads only
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.pressed.connect(func() -> void: game.leave("res://scenes/workshop.tscn"))
	row2.add_child(hb)
	var mb := UIKit.button(Loc.t("quit"), 88, 28)
	mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mb.pressed.connect(func() -> void: game.leave("res://scenes/menu.tscn"))
	row2.add_child(mb)

	UIKit.pop_in(card, 0.05)


func _process(delta: float) -> void:
	if _shown < float(_target):
		_shown = minf(float(_target), _shown + maxf(float(_target) * delta * 1.6, 60.0 * delta))
		coins_lbl.text = Loc.num(int(_shown))


func _on_double() -> void:
	if bool(res.get("banked", false)):
		return
	double_btn.disabled = true
	var ok: bool = await Monetization.rewarded("results_x2")
	if not is_inside_tree():
		return
	if ok:
		var am2 := int(res.get("ad_mult", FlightCfg.DOUBLE_MULT))
		game.bank(am2)
		_target = int(res.get("paid", _target * am2))
		double_btn.visible = false
		revive_btn.visible = false
		Audio.play("ui_reward", 1.0, -4.0)
		Juice.haptic(40)
		coins_lbl.pivot_offset = coins_lbl.size * 0.5
		coins_lbl.scale = Vector2(1.4, 1.4)
		var tw := create_tween()
		tw.tween_property(coins_lbl, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		double_btn.disabled = false


func _on_revive() -> void:
	revive_btn.disabled = true
	var ok: bool = await Monetization.rewarded("revive")
	if not is_inside_tree():
		return
	if ok:
		game.revive()
	else:
		revive_btn.disabled = false
