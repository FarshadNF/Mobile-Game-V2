class_name SquadThing
extends Node2D
## Base for everything that scrolls toward the squad: gates, pigeon flocks,
## balloon walls, cows, slippers, eggs, the boss.
## Coordinates are screen pixels; the game moves `position.y` every frame.

const INK := Color(0.106, 0.149, 0.286)

## Hero mode (single plane): enemies hide their "-N planes" costs.
static var hero_mode := false
## World of the level being played: birds wear that world's skin when the art
## exists (enemy_pigeon_w2 = desert vulture ...). Set by flight.gd.
static var world_skin := 1


## Art key of the common bird (or the slingshot gunner) for the current world.
static func bird_key(gunner: bool) -> String:
	var base := "enemy_gunner_pigeon" if gunner and Art.has("enemy_gunner_pigeon") else "enemy_pigeon"
	if world_skin > 1:
		for k: String in ["%s_w%d" % [base, world_skin], "enemy_pigeon_w%d" % world_skin]:
			if Art.has(k) or Art.has(k + "_f1"):
				return k
	return base

var kind := ""
var alive := true
var shootable := true
var extra_fall := 0.0        # added to the world scroll speed (slippers, eggs)
var hit_flash := 0.0
var t := 0.0


func _process(delta: float) -> void:
	t += delta
	if hit_flash > 0.0:
		hit_flash = maxf(0.0, hit_flash - delta * 6.0)
	queue_redraw()


## Does a pie at global point `p` hit me?
func hit_test(_p: Vector2) -> bool:
	return false


## A pie landed. Return true if the pie is consumed (stops).
func hit(_dmg: float) -> bool:
	return true


## Half extents used for squad contact tests.
func extent() -> Vector2:
	return Vector2(30, 30)


func kill() -> void:
	alive = false
	queue_free()


# ---------------------------------------------------------------- drawing ---

## Draw a painted sprite if it exists. Returns true if it did (skip code drawing).
func art(key: String, width: float, at: Vector2 = Vector2.ZERO, rot: float = 0.0, sx: float = 1.0) -> bool:
	if not Art.has(key):
		return false
	# hit: a bright white pop and a tiny squash
	var hf := hit_flash * (0.4 if self is SquadBoss else 1.0)
	var tint := Color(1.0 + 1.8 * hf, 1.0 + 1.8 * hf, 1.0 + 1.8 * hf)
	Art.draw_xf(self, key, Transform2D(rot, at), width * (1.0 + 0.10 * hf), tint, sx * (1.0 - 0.06 * hf))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true


func text(s: String, at: Vector2, size: int, col: Color = Color(1, 1, 1), outline: int = -1) -> void:
	var f := UIKit.font()
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var o := outline if outline >= 0 else maxi(4, int(size * 0.3))
	var p := at + Vector2(-w * 0.5, size * 0.36)
	draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, o, INK)
	draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func ell(cx: float, cy: float, rx: float, ry: float, n: int = 16) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		p.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	return p


func poly(pts: PackedVector2Array, fill: Color, w: float = 3.0) -> void:
	draw_colored_polygon(pts, fill)
	var c := pts.duplicate()
	c.append(pts[0])
	draw_polyline(c, INK, w, true)


func round_rect(r: Rect2, fill: Color, radius: float, border: Color = INK, bw: float = 4.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_corner_radius_all(int(radius))
	sb.border_color = border
	sb.set_border_width_all(int(bw))
	sb.anti_aliasing = true
	draw_style_box(sb, r)


## Wing-beat frame 1-2-3-2-1… (ping-pong, never a jump from 3 back to 1).
static func flap_frame(phase: float) -> int:
	return [1, 2, 3, 2][int(phase) % 4]

