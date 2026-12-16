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
	draw_circle(Vector2(34, size.y * 0.5), 22.0, HeroPlane.OUT)
	draw_circle(Vector2(34, size.y * 0.5), 18.0, col)
	var f := UIKit.font()
	var name := Loc.t("w_" + w)
	draw_string_outline(f, Vector2(64, 30), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 5, HeroPlane.OUT)
	draw_string(f, Vector2(64, 30), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
	for i in FlightCfg.MAX_POWER:
		var c := Color(1.0, 0.85, 0.25) if i < int(game.power) else Color(1, 1, 1, 0.2)
		draw_rect(Rect2(64 + i * 24, 42, 18, 12), c)


func _box() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.07, 0.12, 0.6)
	sb.set_corner_radius_all(18)
	return sb


func _process(_d: float) -> void:
	queue_redraw()
