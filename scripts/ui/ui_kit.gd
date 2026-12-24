class_name UIKit
extends RefCounted
## Shared look & feel — "candy cartoon" style:
##   * chunky rounded buttons with a darker 3D lip that squashes when pressed
##   * white text with a thick navy outline (reads on any background)
##   * Lilita One for Latin + Vazirmatn Black for Persian (automatic fallback)
## Every screen is built from these helpers so the whole game looks like one product.

# ------------------------------------------------------------------ colors --
static var INK := Color(0.106, 0.149, 0.286)        # outlines, dark text
static var BG := Color(0.106, 0.149, 0.286)
static var PANEL := Color(0.157, 0.231, 0.451)       # card fill
static var PANEL_HI := Color(0.235, 0.329, 0.612)
static var PANEL_LO := Color(0.118, 0.173, 0.345)
static var SKY := Color(0.369, 0.741, 0.965)
static var ORANGE := Color(1.000, 0.569, 0.153)
static var GOLD := Color(1.000, 0.808, 0.243)
static var GREEN := Color(0.290, 0.831, 0.380)
static var CYAN := Color(0.243, 0.812, 0.969)
static var PINK := Color(1.000, 0.388, 0.553)
static var PURPLE := Color(0.553, 0.396, 1.000)
static var CORAL := Color(1.000, 0.388, 0.388)
static var TEXT := Color(1, 1, 1)
static var MUTED := Color(0.741, 0.804, 0.929)
static var CARD := PANEL     # legacy names
static var CARD_HI := PANEL_HI
static var CARD_LO := PANEL_LO

static var _font_display: Font
static var _font_body: Font
static var _theme: Theme


# ------------------------------------------------------------------- fonts --

static func font() -> Font:
	if _font_display == null:
		var fa: FontFile = load("res://assets/fonts/Vazirmatn-Black.ttf")
		var lat: FontFile = load("res://assets/fonts/LilitaOne-Regular.ttf")
		if Loc.is_rtl():
			# Persian first; Lilita only catches what Vazirmatn lacks
			var fv := FontVariation.new()
			fv.base_font = fa
			fv.fallbacks = [lat]
			_font_display = fv
		else:
			var fv2 := FontVariation.new()
			fv2.base_font = lat
			fv2.fallbacks = [fa]
			_font_display = fv2
	return _font_display


static func body_font() -> Font:
	if _font_body == null:
		_font_body = load("res://assets/fonts/Vazirmatn-Bold.ttf")
	return _font_body


## Call after the language changes so fonts/theme are rebuilt.
static func reset() -> void:
	_font_display = null
	_font_body = null
	_theme = null


# -------------------------------------------------------------- styleboxes --

static func box(bg: Color, radius: int = 20, border: Color = Color(0, 0, 0, 0), bw: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.anti_aliasing = true
	if bw > 0:
		s.set_border_width_all(bw)
		s.border_color = border
	s.content_margin_left = 20.0
	s.content_margin_right = 20.0
	s.content_margin_top = 10.0
	s.content_margin_bottom = 10.0
	return s


static func shadowed(bg: Color, radius: int = 20) -> StyleBoxFlat:
	var s := box(bg, radius)
	s.shadow_color = Color(0, 0, 0, 0.30)
	s.shadow_size = 12
	s.shadow_offset = Vector2(0, 6)
	return s


## Panel: deep blue, light rim, soft drop shadow.
## framed = the painted wooden frame (top-level cards/modals only). Nested rows
## use a flat, quiet box so frames never sit inside frames.
static func panel_box(radius: int = 30, fill: Color = PANEL, framed: bool = true) -> StyleBox:
	# the kit's riveted navy frame, at a size where its brass corners stay small
	var art := Art.stylebox("kit_modal_s" if Art.has("kit_modal_s") else "ui_panel", Color.WHITE, 46.0 if Art.has("kit_modal_s") else 42.0) if framed else null
	if art != null:
		# keep content clear of the painted frame band and the corner brass
		art.content_margin_left = 34.0
		art.content_margin_right = 34.0
		art.content_margin_top = 32.0
		art.content_margin_bottom = 30.0
		return art
	if not framed and Art.has("ui_panel"):
		var f := box(Color(0.07, 0.06, 0.12, 0.72), mini(radius, 20), Color(1.0, 0.85, 0.55, 0.28), 2)
		f.content_margin_left = 16.0
		f.content_margin_right = 16.0
		f.content_margin_top = 12.0
		f.content_margin_bottom = 12.0
		return f
	var s := box(fill, radius, Color(1, 1, 1, 0.22), 4)
	s.shadow_color = Color(0.02, 0.04, 0.12, 0.45)
	s.shadow_size = 18
	s.shadow_offset = Vector2(0, 8)
	s.content_margin_left = 26.0
	s.content_margin_right = 26.0
	s.content_margin_top = 22.0
	s.content_margin_bottom = 24.0
	return s


## Candy button face. `lip` = height of the darker 3D edge.
static func candy(col: Color, pressed: bool = false, radius: int = 28, lip: int = 10) -> StyleBox:
	# the Sky Junkers kit (GPT pack 29): riveted painted-metal plates by colour
	var kk := kit_colour(col)
	if kk != "" and Art.has("kit_btn_" + kk):
		# plates pre-scaled to 84 px high (kit_btn_*_s) so the 9-slice corners stay small and true
		var bk := "kit_btn_%s%s_s" % [kk, "_d" if pressed else ""]
		var ks := Art.stylebox(bk if Art.has(bk) else bk.trim_suffix("_s"), Color.WHITE if col.v < 0.95 else Color(1.06, 1.06, 1.06), 20.0, false, 20.0)
		if ks != null and kk == "purple":
			ks.texture_margin_left = 76.0      # keep the round TV socket whole (never stretched)
		if ks != null:
			ks.content_margin_left = 78.0 if kk == "purple" else 26.0     # the purple ad plate has a TV socket at its left end
			ks.content_margin_right = 26.0
			ks.content_margin_top = 12.0 if pressed else 8.0
			ks.content_margin_bottom = 10.0 if pressed else 14.0
			return ks
	var art := Art.stylebox("ui_button_pressed" if pressed and Art.has("ui_button_pressed") else "ui_button",
		col.lightened(0.25), 44.0, false, 36.0)
	if art != null:
		art.content_margin_left = 26.0
		art.content_margin_right = 26.0
		art.content_margin_top = 10.0 if not pressed else 14.0
		art.content_margin_bottom = 14.0 if not pressed else 10.0
		return art
	var s := StyleBoxFlat.new()
	s.anti_aliasing = true
	s.bg_color = col
	s.set_corner_radius_all(radius)
	s.border_color = col.darkened(0.32)
	s.border_width_bottom = 4 if pressed else lip
	s.border_width_left = 0
	s.border_width_right = 0
	s.border_width_top = 0
	s.shadow_color = Color(0.02, 0.04, 0.12, 0.35)
	s.shadow_size = 4 if pressed else 8
	s.shadow_offset = Vector2(0, 3 if pressed else 6)
	s.content_margin_left = 22.0
	s.content_margin_right = 22.0
	# pressed: the face sinks by (lip - 4) px
	s.content_margin_top = 8.0 + float(lip - 4 if pressed else 0)
	s.content_margin_bottom = 8.0
	return s


# ------------------------------------------------------------------- theme --

static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = font()
	t.default_font_size = 28

	t.set_stylebox("normal", "Button", candy(PANEL_HI))
	t.set_stylebox("hover", "Button", candy(PANEL_HI.lightened(0.06)))
	t.set_stylebox("pressed", "Button", candy(PANEL_HI, true))
	t.set_stylebox("disabled", "Button", candy(Color(0.32, 0.36, 0.48)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", TEXT)
	t.set_color("font_disabled_color", "Button", Color(1, 1, 1, 0.55))
	t.set_color("font_outline_color", "Button", INK)
	t.set_constant("outline_size", "Button", 10)
	t.set_font_size("font_size", "Button", 32)

	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_outline_color", "Label", INK)
	t.set_constant("outline_size", "Label", 9)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0))

	t.set_stylebox("panel", "PanelContainer", panel_box())

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.25)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 6
	t.set_stylebox("grabber", "VScrollBar", sb)
	t.set_stylebox("grabber_highlight", "VScrollBar", sb)
	t.set_stylebox("grabber_pressed", "VScrollBar", sb)
	var sb2 := StyleBoxFlat.new()
	sb2.bg_color = Color(0, 0, 0, 0.12)
	sb2.set_corner_radius_all(6)
	sb2.content_margin_left = 6
	t.set_stylebox("scroll", "VScrollBar", sb2)
	_theme = t
	return t


# ---------------------------------------------------------------- widgets --

static func label(text: String, size: int = 28, color: Color = TEXT, outline: int = -1) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", outline if outline >= 0 else maxi(4, int(size * 0.28)))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Small body text (no heavy outline) for descriptions.
static func small(text: String, size: int = 20, color: Color = MUTED) -> Label:
	var l := label(text, size, color, 0)
	l.add_theme_font_override("font", body_font())
	return l


static func title(text: String, size: int = 64, color: Color = TEXT) -> Label:
	var l := label(text, size, color, int(size * 0.32))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


static func button(text: String, height: int = 92, font_size: int = 30, col: Color = PANEL_HI) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, height)
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_constant_override("outline_size", maxi(6, int(font_size * 0.3)))
	b.add_theme_color_override("font_outline_color", INK)
	b.add_theme_stylebox_override("normal", candy(col))
	b.add_theme_stylebox_override("hover", candy(col.lightened(0.06)))
	b.add_theme_stylebox_override("pressed", candy(col, true))
	b.add_theme_stylebox_override("disabled", candy(Color(0.34, 0.38, 0.50)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	juicy(b)
	return b


static func primary_button(text: String, height: int = 112, font_size: int = 42) -> Button:
	return button(text, height, font_size, GREEN)


static func gold_button(text: String, height: int = 92, font_size: int = 30) -> Button:
	return button(text, height, font_size, ORANGE)


static func pink_button(text: String, height: int = 92, font_size: int = 30) -> Button:
	return button(text, height, font_size, PINK)


## Button with a drawn icon left of the text (icon kinds: see UIIcon).
static func icon_button(text: String, icon_kind: String, col: Color, height: int = 92,
		font_size: int = 30) -> Button:
	if text == "" and Art.has(str(UIIcon.ART_ICONS.get(icon_kind, ""))):
		return round_icon_button(icon_kind, height)
	var b := button("", height, font_size, col)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 10)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(hb)
	fill_parent(hb)
	var ic := UIIcon.make(icon_kind, float(font_size) * 1.25)
	hb.add_child(ic)
	if text != "":
		var l := label(text, font_size)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hb.add_child(l)
		b.set_meta("label", l)
	b.set_meta("icon", ic)
	return b


## A round icon-only button: the painted icon sits on a soft dark disc with a
## thin gold rim (the wooden plank button looked squashed at this size).
static func round_icon_button(icon_kind: String, size: int = 84) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	b.focus_mode = Control.FOCUS_NONE
	var rk: String = KIT_ROUND.get(icon_kind, "")
	if rk != "" and Art.has(rk):
		# a complete painted round button: no extra ring, no icon on top
		for st: String in ["normal", "hover", "pressed", "disabled"]:
			var ts := Art.stylebox(rk, Color(0.85, 0.85, 0.85) if st == "pressed" else Color.WHITE, float(size) * 0.2)
			ts.content_margin_left = 0
			ts.content_margin_right = 0
			ts.content_margin_top = 0
			ts.content_margin_bottom = 0
			b.add_theme_stylebox_override(st, ts)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.button_down.connect(func() -> void: b.scale = Vector2(0.92, 0.92))
		b.button_up.connect(func() -> void: b.scale = Vector2.ONE)
		b.resized.connect(func() -> void: b.pivot_offset = b.size * 0.5)
		return b
	for st: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.06, 0.12, 0.62 if st != "pressed" else 0.8)
		sb.set_corner_radius_all(size / 2)
		sb.border_color = Color(1.0, 0.82, 0.45, 0.75 if st != "pressed" else 1.0)
		sb.set_border_width_all(3)
		sb.shadow_color = Color(0, 0, 0, 0.35)
		sb.shadow_size = 4
		sb.shadow_offset = Vector2(0, 3)
		if st == "focus":
			sb.draw_center = false
			sb.set_border_width_all(0)
			sb.shadow_size = 0
		b.add_theme_stylebox_override(st, sb)
	var ic := UIIcon.make(icon_kind, float(size) * 0.72)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.set_anchors_preset(Control.PRESET_CENTER)
	ic.position = -Vector2(ic.custom_minimum_size) * 0.5
	b.add_child(ic)
	b.set_meta("icon", ic)
	b.button_down.connect(func() -> void: b.scale = Vector2(0.92, 0.92))
	b.button_up.connect(func() -> void: b.scale = Vector2.ONE)
	b.resized.connect(func() -> void: b.pivot_offset = b.size * 0.5)
	return b


## Little "optional ad" badge drawn on a button's corner.
static func ad_badge(b: Control) -> void:
	# every "watch a video" button wears the same purple ad plate (kit)
	if b is Button and Art.has("kit_btn_purple"):
		for st: String in ["normal", "hover", "pressed"]:
			(b as Button).add_theme_stylebox_override(st, candy(PURPLE, st == "pressed"))
		# the TV icon sits in the plate's round socket at its left end
		var tv := TextureRect.new()
		tv.texture = Art.tex("icon_ad")
		tv.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tv.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.anchor_top = 0.5
		tv.anchor_bottom = 0.5
		tv.offset_left = 30
		tv.offset_right = 64
		tv.offset_top = -19
		tv.offset_bottom = 15
		b.add_child(tv)
		return
	var badge := UIIcon.make("ad", 34.0)
	badge.anchor_left = 1.0
	badge.anchor_right = 1.0
	badge.offset_left = -30
	badge.offset_right = 6
	badge.offset_top = -12
	badge.offset_bottom = 24
	b.add_child(badge)


## Squash-and-stretch on press + click sound.
static func juicy(b: Button) -> void:
	b.button_down.connect(func() -> void:
		b.pivot_offset = b.size * 0.5
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2(0.94, 0.94), 0.06))
	b.button_up.connect(func() -> void:
		b.pivot_offset = b.size * 0.5
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	b.pressed.connect(func() -> void: Audio.play("ui_click", randf_range(0.95, 1.08), -6.0))


static func card(radius: int = 30, fill: Color = PANEL, framed: bool = true) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_box(radius, fill, framed))
	return p


## Rounded pill (coins counter, level tag...).
static func pill(fill: Color = Color(0, 0, 0, 0.35)) -> PanelContainer:
	var p := PanelContainer.new()
	var s := box(fill, 40, Color(1, 1, 1, 0.25), 3)
	s.content_margin_left = 14
	s.content_margin_right = 20
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


## Coin counter pill: [coin icon] 12.5K
static func coin_pill(size: int = 34, icon: String = "coin") -> Array:
	var p := pill()
	var painted := kit_box("kit_pill", 0.0, 0.0, Vector4(2, 2, 16, 2))
	if painted != null:
		# the kit's capsule (drawn whole): the icon sits in its left socket
		p.add_theme_stylebox_override("panel", painted)
		p.layout_direction = Control.LAYOUT_DIRECTION_LTR
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(hb)
	hb.add_child(UIIcon.make(icon, float(size) * (1.6 if painted != null else 1.15)))
	var l := label(Loc.num(0), size, GOLD)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(l)
	return [p, l]


static func hsep(h: int = 12) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func vbox(separation: int = 14) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separation)
	return v


static func hbox(separation: int = 14) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", separation)
	return h


## Rounded progress bar. Returns [bg Panel, fill Panel]. Set fill.size.x.
static func bar(width: float, height: float, fill_color: Color) -> Array:
	var bg := Panel.new()
	bg.custom_minimum_size = Vector2(width, height)
	bg.add_theme_stylebox_override("panel", box(Color(0, 0, 0, 0.35), int(height * 0.5), Color(1, 1, 1, 0.25), 3))
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := Panel.new()
	fill.add_theme_stylebox_override("panel", box(fill_color, int(height * 0.5) - 3))
	fill.position = Vector2(4, 4)
	fill.size = Vector2(0, height - 8)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(fill)
	return [bg, fill]


## Fill a bar() as a share of its (possibly stretched) width: anchors, not a
## fixed size, so a full bar is really full whatever width the layout gives it.
static func set_bar_ratio(fill: Control, ratio: float) -> void:
	var r := clampf(ratio, 0.0, 1.0)
	fill.anchor_left = 0.0
	fill.anchor_top = 0.0
	fill.anchor_bottom = 1.0
	fill.anchor_right = r
	fill.offset_left = 4.0
	fill.offset_top = 4.0
	fill.offset_bottom = -4.0
	fill.offset_right = 4.0 - 8.0 * r
	fill.visible = r > 0.0


## Phones: let a drag that starts on a button still scroll the list (children
## pass their touches up instead of swallowing them).
static func touch_scroll(sc: ScrollContainer) -> void:
	sc.scroll_deadzone = 14
	var stack: Array[Node] = [sc]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
			if ch is Control and (ch as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
				(ch as Control).mouse_filter = Control.MOUSE_FILTER_PASS


## Full-screen dim layer used behind popups.
static func dim(alpha: float = 0.6) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0.03, 0.05, 0.14, alpha)
	fill_parent(r)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	return r


## Pop-in animation for cards/popups.
static func pop_in(c: Control, delay: float = 0.0) -> void:
	c.pivot_offset = c.size * 0.5
	c.scale = Vector2(0.6, 0.6)
	c.modulate.a = 0.0
	var tw := c.create_tween()
	tw.tween_interval(delay)
	tw.tween_callback(func() -> void: c.pivot_offset = c.size * 0.5)
	tw.set_parallel(true)
	tw.tween_property(c, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "modulate:a", 1.0, 0.18)


# ------------------------------------------------------------------- layout --
# NOTE: assigning anchor_* alone keeps the *existing* offsets, which collapses a
# freshly created (zero sized) Control to a zero rect. Worse, Godot's setters
# early-out when a value is unchanged, so a control that was already laid out at
# size (0,0) never recomputes. These helpers therefore write anchors first, then
# every offset, and finally force the layout cache to rebuild.

static func _commit(c: Control) -> void:
	if not c.is_inside_tree():
		return
	var r := c.offset_right
	c.offset_right = r + 0.01
	c.offset_right = r


static func _arm(c: Control, fn: Callable) -> void:
	fn.call()
	if not c.is_inside_tree():
		c.tree_entered.connect(fn, CONNECT_ONE_SHOT)


static func fill_parent(c: Control) -> Control:
	_arm(c, func() -> void:
		c.anchor_left = 0.0
		c.anchor_top = 0.0
		c.anchor_right = 1.0
		c.anchor_bottom = 1.0
		c.offset_left = 0.0
		c.offset_top = 0.0
		c.offset_right = 0.0
		c.offset_bottom = 0.0
		_commit(c))
	return c


static func span_top(c: Control, top: float, height: float, margin: float = 0.0) -> Control:
	_arm(c, func() -> void:
		c.anchor_left = 0.0
		c.anchor_top = 0.0
		c.anchor_right = 1.0
		c.anchor_bottom = 0.0
		c.offset_left = margin
		c.offset_right = -margin
		c.offset_top = top + safe_insets().x
		c.offset_bottom = top + height + safe_insets().x
		_commit(c))
	return c


static func span_bottom(c: Control, bottom_gap: float, height: float, margin: float = 0.0) -> Control:
	_arm(c, func() -> void:
		c.anchor_left = 0.0
		c.anchor_top = 1.0
		c.anchor_right = 1.0
		c.anchor_bottom = 1.0
		c.offset_left = margin
		c.offset_right = -margin
		c.offset_top = -bottom_gap - height - safe_insets().y
		c.offset_bottom = -bottom_gap - safe_insets().y
		_commit(c))
	return c


static func span_center(c: Control, top: float, height: float, width: float) -> Control:
	_arm(c, func() -> void:
		c.anchor_left = 0.5
		c.anchor_top = 0.0
		c.anchor_right = 0.5
		c.anchor_bottom = 0.0
		c.offset_left = -width * 0.5
		c.offset_right = width * 0.5
		c.offset_top = top + safe_insets().x
		c.offset_bottom = top + height + safe_insets().x
		_commit(c))
	return c


## Fixed-size box pinned to a corner. corner: "tl" | "tr" | "bl" | "br".
## Phone notch / camera hole (top) and gesture bar (bottom), in game units.
## Zero on desktop and on phones without cutouts.
static var test_insets := Vector2.ZERO     # screenshot tests fake a notch with this


static func safe_insets() -> Vector2:
	if test_insets != Vector2.ZERO:
		return test_insets
	if not OS.has_feature("mobile"):
		return Vector2.ZERO
	var scr := DisplayServer.screen_get_size()
	if scr.x <= 0:
		return Vector2.ZERO
	var sa := DisplayServer.get_display_safe_area()
	var k := 720.0 / float(scr.x)            # base width is 720, stretch "expand"
	return Vector2(clampf(float(sa.position.y) * k, 0.0, 120.0),
		clampf(float(scr.y - sa.end.y) * k, 0.0, 80.0))


## Left / right unsafe margins (curved edges, side cut-outs) in base pixels.
static func safe_sides() -> Vector2:
	if not OS.has_feature("mobile"):
		return Vector2.ZERO
	var scr := DisplayServer.screen_get_size()
	if scr.x <= 0:
		return Vector2.ZERO
	var sa := DisplayServer.get_display_safe_area()
	var k := 720.0 / float(scr.x)
	return Vector2(clampf(float(sa.position.x) * k, 0.0, 60.0), clampf(float(scr.x - sa.end.x) * k, 0.0, 60.0))


static func corner(c: Control, which: String, w: float, h: float, mx: float = 18.0, my: float = 18.0) -> Control:
	_arm(c, func() -> void:
		var right := which.ends_with("r")
		var bottom := which.begins_with("b")
		c.anchor_left = 1.0 if right else 0.0
		c.anchor_right = c.anchor_left
		c.anchor_top = 1.0 if bottom else 0.0
		c.anchor_bottom = c.anchor_top
		var sx := safe_sides().y if right else safe_sides().x
		c.offset_left = (-mx - w - sx) if right else mx + sx
		c.offset_right = (-mx - sx) if right else (mx + w + sx)
		var sy := safe_insets().y if bottom else safe_insets().x
		c.offset_top = (-my - h - sy) if bottom else my + sy
		c.offset_bottom = (-my - sy) if bottom else (my + h + sy)
		# if the content ever needs more room, grow INTO the screen, never off it
		c.grow_horizontal = Control.GROW_DIRECTION_BEGIN if right else Control.GROW_DIRECTION_END
		c.grow_vertical = Control.GROW_DIRECTION_BEGIN if bottom else Control.GROW_DIRECTION_END
		_commit(c))
	return c


## Like corner(), but inside another control: no screen safe-area offsets.
static func pin(c: Control, which: String, w: float, h: float, mx: float = 0.0, my: float = 0.0) -> Control:
	var right := which.ends_with("r")
	var bottom := which.begins_with("b")
	c.anchor_left = 1.0 if right else 0.0
	c.anchor_right = c.anchor_left
	c.anchor_top = 1.0 if bottom else 0.0
	c.anchor_bottom = c.anchor_top
	c.offset_left = (-mx - w) if right else mx
	c.offset_right = -mx if right else (mx + w)
	c.offset_top = (-my - h) if bottom else my
	c.offset_bottom = -my if bottom else (my + h)
	return c


## Shrink a one-line label's font until its text fits `max_w` (down to min_size).
static func fit_text(l: Label, max_w: float, size: int, min_size: int = 12) -> void:
	var f := font()
	var fs := size
	while fs > min_size and f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > max_w:
		fs -= 1
	l.add_theme_font_size_override("font_size", fs)
	l.clip_text = true


const KIT_ROUND := {"back": "kit_back", "gear": "top_settings", "pause": "kit_pause", "close": "kit_close"}


## Which kit plate fits a button colour ("" = keep the wooden plank).
static func kit_colour(col: Color) -> String:
	if col.s < 0.22:
		return ""
	var h := col.h * 360.0
	if h >= 75.0 and h < 170.0:
		return "green"
	if h >= 170.0 and h < 255.0:
		return "blue"
	if h >= 255.0 and h < 330.0:
		return "purple"
	if h >= 330.0 or h < 18.0:
		return "red"
	return ""


## A 9-slice painted piece as a StyleBox, or null.
static func kit_box(key: String, margin: float, mv: float = -1.0, cm: Vector4 = Vector4(24, 12, 24, 12)) -> StyleBox:
	if not Art.has(key):
		return null
	var s := Art.stylebox(key, Color.WHITE, margin, false, mv)
	s.content_margin_left = cm.x
	s.content_margin_top = cm.y
	s.content_margin_right = cm.z
	s.content_margin_bottom = cm.w
	return s

