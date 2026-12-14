class_name UIKit
extends RefCounted
## Shared look & feel: colour tokens plus factory helpers so every screen is
## built from the same components instead of ad-hoc Control soup.

# ------------------------------------------------------------------ colors --
static var BG := Color(0.039, 0.063, 0.125)
static var CARD := Color(0.086, 0.137, 0.227)
static var CARD_HI := Color(0.122, 0.200, 0.333)
static var CARD_LO := Color(0.055, 0.090, 0.153)
static var CYAN := Color(0.216, 0.843, 0.941)
static var GOLD := Color(1.000, 0.788, 0.235)
static var CORAL := Color(1.000, 0.373, 0.373)
static var GREEN := Color(0.239, 0.863, 0.518)
static var TEXT := Color(0.918, 0.949, 1.000)
static var MUTED := Color(0.576, 0.651, 0.769)

# -------------------------------------------------------------- styleboxes --

static func box(bg: Color, radius: int = 20, border: Color = Color(0, 0, 0, 0), bw: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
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
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 10
	s.shadow_offset = Vector2(0, 5)
	return s


# ------------------------------------------------------------------- theme --

static func theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 26

	# Buttons ------------------------------------------------------------
	t.set_stylebox("normal", "Button", shadowed(CARD_HI, 22))
	t.set_stylebox("hover", "Button", shadowed(CARD_HI.lightened(0.10), 22))
	t.set_stylebox("pressed", "Button", box(CARD_HI.darkened(0.18), 22))
	t.set_stylebox("disabled", "Button", box(CARD_LO, 22))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", TEXT)
	t.set_color("font_pressed_color", "Button", MUTED)
	t.set_color("font_disabled_color", "Button", Color(MUTED.r, MUTED.g, MUTED.b, 0.45))
	t.set_font_size("font_size", "Button", 30)

	# Labels -------------------------------------------------------------
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.45))
	t.set_constant("shadow_offset_x", "Label", 0)
	t.set_constant("shadow_offset_y", "Label", 2)

	# Panels -------------------------------------------------------------
	t.set_stylebox("panel", "PanelContainer", shadowed(CARD, 26))
	t.set_stylebox("panel", "Panel", shadowed(CARD, 26))

	# Scroll -------------------------------------------------------------
	t.set_stylebox("scroll", "VScrollBar", box(Color(1, 1, 1, 0.06), 8))
	t.set_stylebox("grabber", "VScrollBar", box(Color(1, 1, 1, 0.22), 8))
	t.set_stylebox("grabber_highlight", "VScrollBar", box(Color(1, 1, 1, 0.35), 8))
	t.set_stylebox("grabber_pressed", "VScrollBar", box(CYAN, 8))
	return t


# ---------------------------------------------------------------- factories --

static func label(text: String, size: int = 28, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func title(text: String, size: int = 62, color: Color = TEXT) -> Label:
	var l := label(text, size, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 0)
	return l


static func button(text: String, height: int = 96, font_size: int = 32) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, height)
	b.add_theme_font_size_override("font_size", font_size)
	b.focus_mode = Control.FOCUS_NONE
	return b


static func primary_button(text: String, height: int = 104, font_size: int = 36) -> Button:
	var b := button(text, height, font_size)
	b.add_theme_stylebox_override("normal", shadowed(CYAN, 24))
	b.add_theme_stylebox_override("hover", shadowed(CYAN.lightened(0.12), 24))
	b.add_theme_stylebox_override("pressed", box(CYAN.darkened(0.18), 24))
	b.add_theme_stylebox_override("disabled", box(CARD_LO, 24))
	b.add_theme_color_override("font_color", Color(0.024, 0.071, 0.122))
	b.add_theme_color_override("font_hover_color", Color(0.024, 0.071, 0.122))
	b.add_theme_color_override("font_pressed_color", Color(0.024, 0.071, 0.122))
	b.add_theme_color_override("font_disabled_color", Color(MUTED.r, MUTED.g, MUTED.b, 0.5))
	return b


static func gold_button(text: String, height: int = 96, font_size: int = 32) -> Button:
	var b := button(text, height, font_size)
	b.add_theme_stylebox_override("normal", shadowed(GOLD, 24))
	b.add_theme_stylebox_override("hover", shadowed(GOLD.lightened(0.12), 24))
	b.add_theme_stylebox_override("pressed", box(GOLD.darkened(0.18), 24))
	b.add_theme_stylebox_override("disabled", box(CARD_LO, 24))
	b.add_theme_color_override("font_color", Color(0.122, 0.078, 0.012))
	b.add_theme_color_override("font_hover_color", Color(0.122, 0.078, 0.012))
	b.add_theme_color_override("font_pressed_color", Color(0.122, 0.078, 0.012))
	b.add_theme_color_override("font_disabled_color", Color(MUTED.r, MUTED.g, MUTED.b, 0.5))
	return b


static func card(radius: int = 24) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", shadowed(CARD, radius))
	return p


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


## Thin progress bar built from two ColorRects inside a rounded Panel.
static func bar(width: float, height: float, fill_color: Color) -> Array:
	var bg := Panel.new()
	bg.custom_minimum_size = Vector2(width, height)
	bg.add_theme_stylebox_override("panel", box(Color(0, 0, 0, 0.35), int(height * 0.5)))
	bg.clip_contents = true
	var fill := ColorRect.new()
	fill.color = fill_color
	fill.position = Vector2(3, 3)
	fill.size = Vector2(0, height - 6)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(fill)
	return [bg, fill]


## Full-screen dim layer used behind popups.
static func dim(alpha: float = 0.72) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0.02, 0.03, 0.06, alpha)
	fill_parent(r)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	return r


# ------------------------------------------------------------------- layout --
# NOTE: assigning anchor_* alone keeps the *existing* offsets, which collapses a
# freshly created (zero sized) Control to a zero rect. Worse, Godot's setters
# early-out when a value is unchanged, so a control that was already laid out at
# size (0,0) never recomputes. These helpers therefore write anchors first, then
# every offset, and finally force the layout cache to rebuild.

## Force the control to rebuild its rect from its current anchors + offsets.
## Godot's setters early-out when a value is unchanged, so a control that was
## already "laid out" at size (0,0) would otherwise never recompute. Nudging one
## offset by a hair makes the layout pass actually run; the value is restored
## immediately afterwards.
static func _commit(c: Control) -> void:
	if not c.is_inside_tree():
		return
	var r := c.offset_right
	c.offset_right = r + 0.01
	c.offset_right = r


## Run the layout lambda now, and again the moment the control enters the tree
## (a control built before parenting has no parent rect to measure against).
static func _arm(c: Control, fn: Callable) -> void:
	fn.call()
	if not c.is_inside_tree():
		c.tree_entered.connect(fn, CONNECT_ONE_SHOT)


## Stretch across the whole parent rect.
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


## Full width, vertical band measured from the top edge.
static func span_top(c: Control, top: float, height: float) -> Control:
	_arm(c, func() -> void:
		c.anchor_left = 0.0
		c.anchor_top = 0.0
		c.anchor_right = 1.0
		c.anchor_bottom = 0.0
		c.offset_left = 0.0
		c.offset_right = 0.0
		c.offset_top = top
		c.offset_bottom = top + height
		_commit(c))
	return c


## Full width, vertical band measured upward from the bottom edge.
static func span_bottom(c: Control, bottom_gap: float, height: float) -> Control:
	_arm(c, func() -> void:
		c.anchor_left = 0.0
		c.anchor_top = 1.0
		c.anchor_right = 1.0
		c.anchor_bottom = 1.0
		c.offset_left = 0.0
		c.offset_right = 0.0
		c.offset_top = -bottom_gap - height
		c.offset_bottom = -bottom_gap
		_commit(c))
	return c


## Horizontal band centred on the parent, measured from the top edge.
static func span_center(c: Control, top: float, height: float, width: float) -> Control:
	_arm(c, func() -> void:
		c.anchor_left = 0.5
		c.anchor_top = 0.0
		c.anchor_right = 0.5
		c.anchor_bottom = 0.0
		c.offset_left = -width * 0.5
		c.offset_right = width * 0.5
		c.offset_top = top
		c.offset_bottom = top + height
		_commit(c))
	return c
