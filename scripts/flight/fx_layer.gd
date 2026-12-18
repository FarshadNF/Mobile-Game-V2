class_name FxLayer
extends Node2D
## World-space effects in one batched node:
##  - frame animations from the painted FX sheets (fx_<name>_1..4.png),
##  - soft puffs: smoke, fire, steam (damage trails, crashes),
##  - sparks: short bright streaks.
## Everything moves with its own velocity; nothing is a scene node.

const MAX_PUFFS := 260
const MAX_SPARKS := 120

var anims: Array = []    # {key, p, t, dur, size, rot, v}
var puffs: Array = []    # {p, v, t, life, r0, r1, c0, c1, add}
var sparks: Array = []   # {p, v, t, life, col}
var _frames := {}        # key -> frame count (0 = no art)


func _ready() -> void:
	z_index = 18


func _frame_count(key: String) -> int:
	if _frames.has(key):
		return int(_frames[key])
	var n := 0
	for i in range(1, 9):
		if Art.has("%s_%d" % [key, i]):
			n = i
		else:
			break
	_frames[key] = n
	return n


## Play a painted frame animation (falls back to a puff ring if no art).
func anim(key: String, p: Vector2, size: float, dur: float = 0.42, v: Vector2 = Vector2.ZERO) -> void:
	if _frame_count(key) == 0:
		for i in 6:
			var a := TAU * float(i) / 6.0
			puff(p, Vector2(cos(a), sin(a)) * size * 1.4, 0.4, size * 0.12, size * 0.3, Color(1, 0.9, 0.6, 0.9), Color(0.5, 0.45, 0.4, 0.0))
		return
	anims.append({"key": key, "p": p, "t": 0.0, "dur": dur, "size": size, "rot": randf_range(-0.5, 0.5), "v": v})


func puff(p: Vector2, v: Vector2, life: float, r0: float, r1: float, c0: Color, c1: Color, add: bool = false) -> void:
	if puffs.size() >= MAX_PUFFS:
		puffs.pop_front()
	puffs.append({"p": p, "v": v, "t": 0.0, "life": life, "r0": r0, "r1": r1, "c0": c0, "c1": c1, "add": add})


## Dark damage smoke, drifting down (the world scrolls under the plane).
func smoke(p: Vector2, heavy: bool = false) -> void:
	var g := randf_range(0.16, 0.28) if heavy else randf_range(0.5, 0.62)
	puff(p + Vector2(randf_range(-5, 5), 0), Vector2(randf_range(-26, 26), randf_range(170, 230)),
		randf_range(1.1, 1.5) if heavy else 0.8, 12.0 if heavy else 7.0, 56.0 if heavy else 26.0,
		Color(g, g * 0.95, g * 0.95, 0.92 if heavy else 0.55), Color(g + 0.15, g + 0.15, g + 0.15, 0.0))


## A flame lick: bright yellow core turning orange then smoke.
func fire(p: Vector2) -> void:
	puff(p + Vector2(randf_range(-6, 6), randf_range(-3, 3)), Vector2(randf_range(-30, 30), randf_range(140, 210)),
		randf_range(0.28, 0.45), 24.0, 8.0, Color(1.0, 0.95, 0.55, 1.0), Color(0.95, 0.25, 0.08, 0.0), true)
	puff(p, Vector2(randf_range(-10, 10), randf_range(60, 100)), 0.14, 14.0, 9.0, Color(1, 1, 0.85, 1.0), Color(1.0, 0.7, 0.2, 0.0), true)
	if randf() < 0.5:
		smoke(p + Vector2(0, 10), true)


func sparks_at(p: Vector2, n: int, col: Color = Color(1.0, 0.85, 0.4), speed: float = 420.0) -> void:
	for i in n:
		if sparks.size() >= MAX_SPARKS:
			sparks.pop_front()
		var a := randf() * TAU
		sparks.append({"p": p, "v": Vector2(cos(a), sin(a)) * randf_range(speed * 0.4, speed), "t": 0.0,
			"life": randf_range(0.18, 0.38), "col": col})


## A proper explosion: painted fireball + sparks + lingering smoke.
func boom(p: Vector2, size: float = 120.0) -> void:
	anim("fx_explosion", p, size, 0.5)
	if size >= 150.0:
		Audio.play_gap("sfx_explosion_big", 0.12, randf_range(0.9, 1.1), -2.0)
	else:
		Audio.play_gap("sfx_explosion_small", 0.07, randf_range(0.9, 1.15), -6.0)
	sparks_at(p, int(6 + size / 20.0), Color(1.0, 0.8, 0.35), size * 3.2)
	for i in 3:
		puff(p + Vector2(randf_range(-size, size), randf_range(-size, size)) * 0.2, Vector2(randf_range(-40, 40), randf_range(120, 200)),
			randf_range(0.7, 1.1), size * 0.12, size * 0.35, Color(0.35, 0.32, 0.32, 0.55), Color(0.35, 0.33, 0.33, 0.0))


func tick(delta: float) -> void:
	for a in anims:
		a["t"] = float(a["t"]) + delta
		a["p"] = (a["p"] as Vector2) + (a["v"] as Vector2) * delta
	anims = anims.filter(func(a): return float(a["t"]) < float(a["dur"]))
	for pf in puffs:
		pf["t"] = float(pf["t"]) + delta
		pf["p"] = (pf["p"] as Vector2) + (pf["v"] as Vector2) * delta
		pf["v"] = (pf["v"] as Vector2) * (1.0 - delta * 0.8)
	puffs = puffs.filter(func(pf): return float(pf["t"]) < float(pf["life"]))
	for s in sparks:
		s["t"] = float(s["t"]) + delta
		s["p"] = (s["p"] as Vector2) + (s["v"] as Vector2) * delta
		s["v"] = (s["v"] as Vector2) * (1.0 - delta * 3.0) + Vector2(0, 300.0 * delta)
	sparks = sparks.filter(func(s): return float(s["t"]) < float(s["life"]))
	queue_redraw()


func _draw() -> void:
	var dot := Juice.dot_texture()
	# smoke first (normal blend), then flames on top
	for pass_add in [false, true]:
		for pf in puffs:
			if bool(pf["add"]) != pass_add:
				continue
			var k := float(pf["t"]) / float(pf["life"])
			var r := lerpf(float(pf["r0"]), float(pf["r1"]), sqrt(k))
			var c: Color = (pf["c0"] as Color).lerp(pf["c1"], k)
			draw_texture_rect(dot, Rect2((pf["p"] as Vector2) - Vector2(r, r), Vector2(r, r) * 2.0), false, c)
	for s in sparks:
		var k2 := float(s["t"]) / float(s["life"])
		var p: Vector2 = s["p"]
		var v: Vector2 = s["v"]
		draw_line(p, p - v * 0.035, Color(s["col"], 1.0 - k2), 3.0)
	for a in anims:
		var n := _frame_count(str(a["key"]))
		var f := clampi(int(float(a["t"]) / float(a["dur"]) * float(n)), 0, n - 1)
		Art.draw_centered(self, "%s_%d" % [a["key"], f + 1], a["p"], float(a["size"]), float(a["rot"]))
