class_name PickupLayer
extends Node2D
## Loot floating in the level: weapons, power cogs, helper drones, popcorn
## bombs. They drift down with the world and get pulled in by the magnet.
## kinds: "weapon:<name>", "power", "drone", "bomb"

var items: Array = []      # {p, kind, t}
var t := 0.0


static func color_of(kind: String) -> Color:
	if kind.begins_with("weapon:"):
		return FlightCfg.WEAPONS[kind.trim_prefix("weapon:")]["color"]
	match kind:
		"power": return Color(1.0, 0.85, 0.25)
		"drone": return Color(0.75, 0.6, 1.0)
		"bomb": return Color(1.0, 0.95, 0.85)
	return Color.WHITE


func add(at: Vector2, kind: String) -> void:
	items.append({"p": at, "kind": kind, "t": randf() * TAU, "vy": -160.0})
	z_index = 17


func tick(delta: float, scroll: float, magnet_at: Vector2, magnet_r: float, view_h: float) -> Array:
	t += delta
	var got: Array = []
	var keep: Array = []
	for it in items:
		var p: Vector2 = it["p"]
		it["vy"] = minf(float(it["vy"]) + 300.0 * delta, 40.0)
		p.y += (scroll + float(it["vy"])) * delta
		var d := p.distance_to(magnet_at)
		if d < magnet_r + 40.0:
			p = p.move_toward(magnet_at, 900.0 * delta)
			d = p.distance_to(magnet_at)
		it["p"] = p
		if d < 40.0:
			got.append(str(it["kind"]))
		elif p.y < view_h + 60.0:
			keep.append(it)
	items = keep
	queue_redraw()
	if _gloss:
		_gloss.queue_redraw()
	return got


const GLOSS := preload("res://assets/shaders/gloss.gdshader")
var _gloss: Node2D


func _ready() -> void:
	# Sprites live on a child with the lacquer shader; this node draws their
	# shadows underneath (the item floats above the battlefield).
	_gloss = Node2D.new()
	var m := ShaderMaterial.new()
	m.shader = GLOSS
	_gloss.material = m
	add_child(_gloss)
	_gloss.draw.connect(_draw_items)


func _bob(it: Dictionary) -> float:
	return 4.0 * sin(t * 3.2 + float(it["t"]))


func _draw() -> void:
	var ol := HeroPlane.OUT
	for it in items:
		var p: Vector2 = it["p"]
		var k := str(it["kind"])
		var key := "pickup_" + k.replace(":", "_")
		if Art.has(key):
			var lift := 14.0 - _bob(it)
			Art.draw_centered(self, key, p + Vector2(lift * 0.6, lift), 50.0, 0.0, Color(0.06, 0.05, 0.12, 0.32))
			continue
		var col := color_of(k)
		draw_circle(p, 22.0, ol)
		draw_circle(p, 19.0, col)
		if k.begins_with("weapon:"):
			_weapon_icon(p, k.trim_prefix("weapon:"))
		elif k == "power":
			for i in 8:
				var a := TAU * float(i) / 8.0 + t
				draw_line(p, p + Vector2(cos(a), sin(a)) * 16.0, ol, 5.0)
			draw_circle(p, 10.0, Color(1.0, 0.85, 0.25))
			draw_circle(p, 4.0, ol)
		elif k == "drone":
			draw_rect(Rect2(p + Vector2(-10, -4), Vector2(20, 9)), Color(0.95, 0.95, 1.0))
			draw_line(p + Vector2(-14, -8), p + Vector2(14, -8), ol, 3.0)
		elif k == "bomb":
			for i in 5:
				draw_circle(p + Vector2(cos(i * 1.3) * 7.0, sin(i * 1.3) * 7.0), 5.0, Color(1, 0.98, 0.9))
			draw_circle(p, 4.0, Color(1.0, 0.8, 0.3))


func _draw_items() -> void:
	for it in items:
		var key := "pickup_" + str(it["kind"]).replace(":", "_")
		if Art.has(key):
			var tilt := 0.10 * sin(t * 2.1 + float(it["t"]))
			var sz := Art.tex(key).get_size()
			var w := 52.0 * 1.24      # 12% extra each side: room for the sticker rim (see gloss.gdshader pad)
			_gloss.draw_set_transform(it["p"] + Vector2(0, _bob(it)), tilt, Vector2.ONE)
			_gloss.draw_texture_rect(Art.tex(key), Rect2(-w * 0.5, -w * sz.y / sz.x * 0.5, w, w * sz.y / sz.x), false)
			_gloss.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _weapon_icon(p: Vector2, w: String) -> void:
	var ol := HeroPlane.OUT
	match w:
		"nails":
			for i in 3:
				var x := (float(i) - 1.0) * 7.0
				draw_line(p + Vector2(x, 9), p + Vector2(x, -9), ol, 3.0)
				draw_circle(p + Vector2(x, 9), 3.0, ol)
		"springs":
			for i in 4:
				draw_arc(p + Vector2(0, -9 + i * 6), 8.0, 0.0, PI, 8, ol, 2.5)
		"rockets":
			draw_line(p + Vector2(0, 10), p + Vector2(0, -8), ol, 6.0)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -6), p + Vector2(5, -6), p + Vector2(0, -14)]), ol)
		"foam":
			for i in 5:
				draw_circle(p + Vector2(cos(i * 1.26), sin(i * 1.26)) * 8.0, 5.0, Color(1, 1, 1))
			draw_circle(p, 5.0, Color(0.75, 0.9, 1.0))
		"zapper":
			draw_polyline(PackedVector2Array([p + Vector2(-4, -13), p + Vector2(4, -3), p + Vector2(-3, 1), p + Vector2(5, 13)]), ol, 4.0)
		"saws":
			for i in 8:
				var a := TAU * float(i) / 8.0 + t * 4.0
				draw_line(p, p + Vector2(cos(a), sin(a)) * 13.0, ol, 3.0)
			draw_circle(p, 6.0, Color(0.85, 0.87, 0.9))
