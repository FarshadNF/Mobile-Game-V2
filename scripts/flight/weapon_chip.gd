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
	var r := Rect2(Vector2.ZERO, size)
	draw_style_box(_box(), r)
	if not Art.has("pickup_weapon_" + w):
		draw_circle(Vector2(34, size.y * 0.5), 22.0, HeroPlane.OUT)
		draw_circle(Vector2(34, size.y * 0.5), 18.0, col)
	var f := UIKit.font()
	var name := Loc.t("w_" + w)
	var key := "pickup_weapon_" + w
	if Art.has(key):
		var tx := Art.tex(key)
		draw_texture_rect(tx, Rect2(Vector2(10, size.y * 0.5 - 24), Vector2(48, 48)), false)
	var fs := 20
	var avail := size.x - 74.0
	while fs > 13 and f.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > avail:
		fs -= 1
	draw_string_outline(f, Vector2(66, 28), name, HORIZONTAL_ALIGNMENT_LEFT, avail, fs, 5, HeroPlane.OUT)
	draw_string(f, Vector2(66, 28), name, HORIZONTAL_ALIGNMENT_LEFT, avail, fs, Color.WHITE)
	var pw := (avail - 4.0 * 5.0) / float(FlightCfg.MAX_POWER)
	for i in FlightCfg.MAX_POWER:
		var c := Color(1.0, 0.85, 0.25) if i < int(game.power) else Color(1, 1, 1, 0.2)
		draw_rect(Rect2(66 + i * (pw + 5.0), 40, pw, 11), c)


func _box() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.07, 0.12, 0.6)
	sb.set_corner_radius_all(18)
	return sb


func _process(_d: float) -> void:
	queue_redraw()
