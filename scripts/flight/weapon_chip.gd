class_name WeaponChip
extends Control
## HUD: current weapon (colour + name) and its power pips.

var game: Node


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if game == null:
		return
	var w: String = game.weapon
	var col: Color = FlightCfg.WEAPONS[w]["color"]
	var r := Rect2(Vector2(24, 4), size - Vector2(24, 8))
	draw_style_box(_box(), r)
	var key := "pickup_weapon_" + w
	var ic := Vector2(34, size.y * 0.5)
	if Art.has(key):
		var tx := Art.tex(key)
		draw_texture_rect(tx, Rect2(ic - Vector2(32, 32), Vector2(64, 64)), false)
	else:
		draw_circle(ic, 22.0, HeroPlane.OUT)
		draw_circle(ic, 18.0, col)
	var f := UIKit.font()
	var name := Loc.t("w_" + w)
	var x0 := 74.0
	var avail := size.x - x0 - 24.0
	var fs := 19
	while fs > 13 and f.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > avail:
		fs -= 1
	var tw := f.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var tx0 := x0 + (avail - tw) * 0.5
	draw_string_outline(f, Vector2(tx0, 36), name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, HeroPlane.OUT)
	draw_string(f, Vector2(tx0, 36), name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
	var pw := (avail - 4.0 * 5.0) / float(FlightCfg.MAX_POWER)
	for i in FlightCfg.MAX_POWER:
		var c := Color(1.0, 0.85, 0.25) if i < int(game.power) else Color(1, 1, 1, 0.22)
		draw_rect(Rect2(x0 + i * (pw + 5.0), 45, pw, 10), c)


func _box() -> StyleBox:
	# the kit's slim navy frame with its thin brass edge
	var k := UIKit.kit_box("kit_inset_s", 26.0, 22.0, Vector4.ZERO)
	if k != null:
		return k
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.07, 0.12, 0.6)
	sb.set_corner_radius_all(18)
	return sb


func _process(_d: float) -> void:
	queue_redraw()
