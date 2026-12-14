class_name Squad
extends Node2D
## The player's squadron: N identical planes in a sunflower formation.
## Only MAX_VISUAL planes are drawn; the big number shows the real count.

const INK := Color(0.106, 0.149, 0.286)

var count := 5
var tier := 1
var mood := "normal"
var _mood_t := 0.0
var _t := 0.0
var _slots: Array = []        # current visual offsets
var _targets: Array = []
var _fallers: Array = []      # planes knocked out: {p, v, rot, life}
var _pop := 0.0
var _bob := 0.0
var landing := false
var parked: Array = []        # planes left on runway strips (global positions)
var display_scale := 1.0      # menu uses a bigger parade


func setup(p_count: int, p_tier: int) -> void:
	count = p_count
	tier = p_tier
	z_index = 20
	_relayout(true)


func visible_count() -> int:
	return mini(count, ConfigBalance.MAX_VISUAL)


func plane_scale() -> float:
	return lerpf(0.95, 0.56, clampf(float(visible_count() - 1) / 40.0, 0.0, 1.0)) * display_scale


func spacing() -> float:
	return ConfigBalance.PLANE_SPACING * plane_scale() / 0.5


func radius() -> float:
	return 26.0 + spacing() * 0.62 * sqrt(float(visible_count()))


func react(m: String, secs: float = 0.8) -> void:
	mood = m
	_mood_t = secs


func set_count(n: int, from: Vector2 = Vector2.INF) -> void:
	var old_vis := visible_count()
	var before := count
	count = maxi(0, n)
	_pop = 1.0
	if count < before:
		# knocked-out planes tumble away
		var lost := mini(old_vis - visible_count(), 12)
		if lost <= 0 and before - count > 0:
			lost = mini(before - count, 3)
		for i in lost:
			var idx := randi() % maxi(_slots.size(), 1)
			var p: Vector2 = (_slots[idx] if idx < _slots.size() else Vector2.ZERO)
			_fallers.append({"p": p, "v": Vector2(randf_range(-160, 160), randf_range(-60, 80)),
				"rot": 0.0, "spin": randf_range(-9, 9), "life": 1.0})
		react("scared", 0.6)
	elif count > before:
		react("happy", 0.6)
	_relayout(false, from)


func _relayout(snap: bool, from: Vector2 = Vector2.INF) -> void:
	var n := visible_count()
	_targets.clear()
	var sp := spacing()
	for i in n:
		var r := sp * 0.62 * sqrt(float(i))
		var a := float(i) * 2.39996
		_targets.append(Vector2(cos(a) * r, sin(a) * r * 0.85))
	while _slots.size() < n:
		var spawn := Vector2.ZERO
		if from != Vector2.INF:
			spawn = from - global_position
		_slots.append(spawn if not snap else _targets[_slots.size()])
	while _slots.size() > n:
		_slots.pop_back()
	if snap:
		for i in n:
			_slots[i] = _targets[i]


func _process(delta: float) -> void:
	_t += delta
	_pop = maxf(0.0, _pop - delta * 4.0)
	if _mood_t > 0.0:
		_mood_t -= delta
		if _mood_t <= 0.0:
			mood = "normal"
	var k := clampf(delta * 8.0, 0.0, 1.0)
	for i in _slots.size():
		_slots[i] = (_slots[i] as Vector2).lerp(_targets[i], k)
	for f in _fallers:
		f["v"] = (f["v"] as Vector2) + Vector2(0, 600.0) * delta
		f["p"] = (f["p"] as Vector2) + (f["v"] as Vector2) * delta
		f["rot"] = float(f["rot"]) + float(f["spin"]) * delta
		f["life"] = float(f["life"]) - delta * 1.1
	_fallers = _fallers.filter(func(f): return float(f["life"]) > 0.0)
	queue_redraw()


func _draw() -> void:
	var sc := plane_scale()
	# draw back-to-front (higher y = nearer the bottom = in front)
	var order := range(_slots.size())
	order.sort_custom(func(a, b): return (_slots[a] as Vector2).y < (_slots[b] as Vector2).y)
	for i in order:
		var p: Vector2 = _slots[i] + Vector2(sin(_t * 2.0 + i) * 2.0, cos(_t * 1.7 + i * 1.3) * 2.5)
		Craft.draw(self, tier, p, sc, _t + float(i) * 0.37, true, mood)
	for f in _fallers:
		var a := clampf(float(f["life"]), 0.0, 1.0)
		draw_set_transform(f["p"], float(f["rot"]), Vector2(sc, sc) * (0.6 + 0.4 * a))
		draw_colored_polygon(PackedVector2Array([Vector2(0, -24), Vector2(22, 14), Vector2(0, 8), Vector2(-22, 14)]),
			Color(1, 1, 1, a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if count > 0 and not landing:
		_draw_count()


func _draw_count() -> void:
	var f := UIKit.font()
	var s := Loc.num(count)
	var size := 54
	var sc := 1.0 + 0.3 * _pop
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var y := -radius() - 34.0
	draw_set_transform(Vector2(0, y), 0.0, Vector2(sc, sc))
	var bubble := Rect2(-w * 0.5 - 52, -38, w + 80, 62)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.106, 0.149, 0.286, 0.82)
	sb.set_corner_radius_all(31)
	sb.anti_aliasing = true
	draw_style_box(sb, bubble)
	# little plane icon
	var ip := Vector2(-w * 0.5 - 24, -7)
	draw_colored_polygon(PackedVector2Array([ip + Vector2(0, -14), ip + Vector2(14, 8), ip + Vector2(0, 4), ip + Vector2(-14, 8)]),
		Color(1, 1, 1))
	draw_string_outline(f, Vector2(-w * 0.5 + 6, 12), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 12, INK)
	draw_string(f, Vector2(-w * 0.5 + 6, 12), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1, 1, 1))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
