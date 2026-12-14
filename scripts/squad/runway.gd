class_name SquadRunway
extends Node2D
## Finale: a long runway split into multiplier strips x1..x10.
## Each strip costs planes to land on; the last strip you can pay is your x.

const INK := Color(0.106, 0.149, 0.286)

var width := 560.0
var tier := 1
var reached := -1                  # index of the last strip paid for
var costs: Array = []
var parked := {}                   # strip index -> planes parked (visual, capped)
var _t := 0.0


func setup(view_w: float, p_tier: int, p_costs: Array) -> void:
	width = view_w - 120.0
	tier = p_tier
	costs = p_costs
	z_index = -10


func strip_count() -> int:
	return ConfigBalance.RUNWAY_MULTS.size()


## Local y of the CENTRE of strip i (strips stack upward, i=0 nearest).
func strip_local_y(i: int) -> float:
	return -float(i) * ConfigBalance.RUNWAY_STRIP_H - ConfigBalance.RUNWAY_STRIP_H * 0.5


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var h := ConfigBalance.RUNWAY_STRIP_H
	var n := strip_count()
	var total := h * float(n)
	var rect := Rect2(-width * 0.5, -total - 40.0, width, total + 80.0)
	draw_rect(rect.grow(10), Color(0, 0, 0, 0.18))
	draw_rect(rect, Color(0.30, 0.32, 0.38))
	for i in n:
		var cy := strip_local_y(i)
		var m: int = ConfigBalance.RUNWAY_MULTS[i]
		var hue := float(i) / float(n)
		var col := Color.from_hsv(0.33 - hue * 0.33, 0.65, 0.95)
		var r := Rect2(-width * 0.5 + 8, cy - h * 0.5 + 6, width - 16, h - 12)
		var lit := i <= reached
		draw_rect(r, Color(col, 0.95 if lit else 0.55))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 6)), Color(1, 1, 1, 0.5))
		# centre dashes
		draw_line(Vector2(0, cy - h * 0.5 + 10), Vector2(0, cy + h * 0.5 - 10), Color(1, 1, 1, 0.5), 6.0)
		_text("x" + Loc.num(m), Vector2(-width * 0.5 + 90, cy), 58, Color(1, 1, 1))
		_text(Loc.num(int(costs[i]) if i < costs.size() else 0), Vector2(width * 0.5 - 70, cy), 30, Color(1, 1, 1, 0.85))
		_plane_icon(Vector2(width * 0.5 - 120, cy), 0.5)
		var np: int = parked.get(i, 0)
		for j in mini(np, 8):
			var px := -60.0 + float(j % 4) * 40.0
			var py := cy - 18.0 + float(j / 4) * 36.0
			Craft.draw(self, tier, Vector2(px, py), 0.38, _t + j, false)
	# piano keys at the threshold
	for k in 8:
		draw_rect(Rect2(-width * 0.5 + 20 + k * (width - 40) / 8.0, 6, (width - 40) / 16.0, 28), Color(1, 1, 1, 0.85))


func _plane_icon(p: Vector2, s: float) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -26) * s, p + Vector2(26, 14) * s,
		p + Vector2(0, 6) * s, p + Vector2(-26, 14) * s]), Color(1, 1, 1, 0.85))


func _text(s: String, at: Vector2, size: int, col: Color) -> void:
	var f := UIKit.font()
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := at + Vector2(-w * 0.5, size * 0.36)
	draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(size * 0.3), INK)
	draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
