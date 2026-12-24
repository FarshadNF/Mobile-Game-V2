class_name SquadField
extends Node2D
## Lightweight batched drawing for the many small things: pies in flight,
## coins on the track, and floating "+12" pop-ups. Plain arrays, one draw call
## pass — far cheaper than hundreds of nodes.

const INK := Color(0.106, 0.149, 0.286)

var pies: Array = []        # {p: Vector2, dmg: float}
var coins: Array = []       # {p: Vector2, v: int, magnet: bool}
var pops: Array = []        # {p, text, col, size, life, vy}
var splats: Array = []      # {p, life, col}
var shots: Array = []       # enemy projectiles {p, v, kind, cost, r}
var lanes: Array = []       # lightning / laser columns {x, w, warn, t, kind, cost, struck}
var _t := 0.0


func _ready() -> void:
	z_index = 15
	Glow.add_layer(self, _draw_glow)


## Additive light under bullets and bolts (drawn behind them).
func _draw_glow(l: CanvasItem) -> void:
	var pulse := 0.85 + 0.15 * sin(_t * 14.0)
	for sh in shots:
		if str(sh.get("mode", "")) == "lob":
			continue                      # lobs show their target ring instead
		var r: float = float(sh["r"])
		var c := Color(0.4, 0.7, 1.0, 0.7) if str(sh["kind"]) == "water" else (Color(0.7, 0.85, 1.0, 0.6) if str(sh["kind"]) == "hail" else Color(1.0, 0.32, 0.18, 0.85))
		Glow.halo(l, sh["p"], r * 2.5 * pulse, c)
	for pie in pies:
		if pie.has("k") and str(pie["k"]) == "spare":
			continue
		Glow.halo(l, pie["p"], 20.0, Color(1.0, 0.82, 0.4, 0.38))
	for c in coins:
		Glow.halo(l, c["p"], 26.0 * pulse, Color(1.0, 0.8, 0.3, 0.25))


func add_pie(p: Vector2, dmg: float) -> void:
	pies.append({"p": p, "dmg": dmg})


func add_coin(p: Vector2, v: int = 1) -> void:
	coins.append({"p": p, "v": v, "magnet": false})


func pop(p: Vector2, text: String, col: Color = Color(1, 1, 1), size: int = 40) -> void:
	pops.append({"p": p, "text": text, "col": col, "size": size, "life": 1.0, "vy": -110.0})


func splat(p: Vector2, col: Color = Color(1.0, 0.96, 0.85)) -> void:
	if splats.size() < 18:
		splats.append({"p": p, "life": 1.0, "col": col, "r": randf_range(7, 12)})


func add_shot(p: Vector2, v: Vector2, kind: String, cost: int) -> void:
	var r := 9.0
	match kind:
		"water": r = 17.0
		"hail": r = 11.0
		"seed": r = 7.0
		"crowball": r = 17.0
		"hay": r = 20.0
		"eggbomb": r = 14.0
	var sh := {"p": p, "v": v, "kind": kind, "cost": cost, "r": r}
	EnemyShots.setup(sh)
	shots.append(sh)


## A red sight line: a sniper shot is coming along it (drawn, harmless).
var sights: Array = []    # {a, dir, life, max}


func add_sight(a: Vector2, dir: Vector2, secs: float) -> void:
	sights.append({"a": a, "dir": dir.normalized(), "life": secs, "max": secs})


var zaps: Array = []    # {a, b, life}


func zap(a: Vector2, b: Vector2) -> void:
	zaps.append({"a": a, "b": b, "life": 0.12})


func add_lane(x: float, w: float, warn: float, kind: String, cost: int) -> void:
	lanes.append({"x": x, "w": w, "warn": warn, "t": 0.0, "kind": kind, "cost": cost, "struck": false})


func scroll(dy: float) -> void:
	for c in coins:
		c["p"] = (c["p"] as Vector2) + Vector2(0, dy)
	for s in splats:
		s["p"] = (s["p"] as Vector2) + Vector2(0, dy)


func tick(delta: float) -> void:
	_t += delta
	var sk: Array = []
	for sg in sights:
		sg["life"] = float(sg["life"]) - delta
		if float(sg["life"]) > 0.0:
			sk.append(sg)
	sights = sk
	for pp in pops:
		pp["life"] = float(pp["life"]) - delta * 1.1
		pp["p"] = (pp["p"] as Vector2) + Vector2(0, float(pp["vy"]) * delta)
	pops = pops.filter(func(x): return float(x["life"]) > 0.0)
	for s in splats:
		s["life"] = float(s["life"]) - delta * 2.2
	splats = splats.filter(func(x): return float(x["life"]) > 0.0)
	for l in lanes:
		l["t"] = float(l["t"]) + delta
	lanes = lanes.filter(func(x): return float(x["t"]) < float(x["warn"]) + 0.3)
	for z in zaps:
		z["life"] = float(z["life"]) - delta
	zaps = zaps.filter(func(x): return float(x["life"]) > 0.0)
	queue_redraw()


func _draw() -> void:
	var bolt_art := Art.has("pickup_bolt")
	for c in coins:
		var p: Vector2 = c["p"]
		var sq := 0.55 + 0.45 * absf(cos(_t * 4.0 + p.x * 0.05))
		if bolt_art:
			# the same bright brass bolt as the counter at the top
			Art.draw_centered(self, "icon_bolt_m" if Art.has("icon_bolt_m") else "pickup_bolt", p, 30.0 + 5.0 * float(int(c["v"]) - 1), sin(_t * 3.0 + p.x) * 0.4)
			continue
		draw_set_transform(p, 0.0, Vector2(sq, 1.0))
		draw_circle(Vector2.ZERO, 15, INK)
		draw_circle(Vector2.ZERO, 12.5, Color(1.0, 0.76, 0.16))
		draw_circle(Vector2.ZERO, 8.5, Color(1.0, 0.88, 0.35))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for s in splats:
		var a := clampf(float(s["life"]), 0.0, 1.0)
		var p2: Vector2 = s["p"]
		var r: float = float(s["r"]) * (1.6 - a * 0.6)
		draw_circle(p2, r, Color(s["col"], a))
		for k in 4:
			var ang := float(k) * 1.57 + p2.x
			draw_circle(p2 + Vector2(cos(ang), sin(ang)) * r * 1.2, r * 0.35, Color(s["col"], a))
	for l in lanes:
		var lx: float = l["x"]
		var lw: float = l["w"]
		var t: float = l["t"]
		var warn: float = l["warn"]
		var laser := str(l["kind"]) == "laser"
		var pin := str(l["kind"]) == "pin"
		if pin and t >= warn:
			var a2 := 1.0 - (t - warn) / 0.3
			draw_rect(Rect2(lx - lw * 0.42, 0, lw * 0.84, 3000), Color(0.78, 0.55, 0.32, a2))
			draw_rect(Rect2(lx - lw * 0.42, 0, lw * 0.84, 3000), Color(INK, a2), false, 5.0)
			for k in 30:
				draw_line(Vector2(lx - lw * 0.3, k * 100.0 + 20.0), Vector2(lx + lw * 0.3, k * 100.0 + 50.0), Color(0.6, 0.4, 0.2, a2), 4.0)
			continue
		laser = laser or pin
		if t < warn:
			var blink := 0.18 + 0.14 * (1.0 if int(t * 12.0) % 2 == 0 else 0.0)
			var wc := Color(1.0, 0.25, 0.35) if laser else Color(1.0, 0.9, 0.3)
			draw_rect(Rect2(lx - lw * 0.5, 0, lw, 3000), Color(wc, blink))
			draw_line(Vector2(lx - lw * 0.5, 0), Vector2(lx - lw * 0.5, 3000), Color(wc, 0.7), 3.0)
			draw_line(Vector2(lx + lw * 0.5, 0), Vector2(lx + lw * 0.5, 3000), Color(wc, 0.7), 3.0)
		else:
			var a := 1.0 - (t - warn) / 0.3
			if laser:
				draw_rect(Rect2(lx - lw * 0.35, 0, lw * 0.7, 3000), Color(1.0, 0.3, 0.5, 0.75 * a))
				draw_rect(Rect2(lx - lw * 0.12, 0, lw * 0.24, 3000), Color(1, 1, 1, 0.95 * a))
			else:
				var pts := PackedVector2Array()
				var y := 0.0
				var k := 0
				while y < 3000.0:
					pts.append(Vector2(lx + (18.0 if k % 2 == 0 else -18.0) * (0.5 + float((k * 37) % 5) * 0.2), y))
					y += 70.0
					k += 1
				draw_rect(Rect2(lx - lw * 0.5, 0, lw, 3000), Color(1, 1, 0.7, 0.25 * a))
				draw_polyline(pts, Color(1.0, 0.95, 0.4, a), 12.0)
				draw_polyline(pts, Color(1, 1, 1, a), 5.0)
	for sg in sights:
		var k := clampf(float(sg["life"]) / float(sg["max"]), 0.0, 1.0)
		var a: Vector2 = sg["a"]
		var dv: Vector2 = sg["dir"]
		var on := fmod(_t * 10.0, 1.0) < 0.6 or k < 0.35
		for i in 22:
			var p0 := a + dv * (float(i) * 44.0)
			draw_line(p0, p0 + dv * 26.0, Color(1.0, 0.2, 0.15, (0.85 if on else 0.45) * (1.0 - k * 0.4)), 5.0)
	for sh in shots:
		var sp: Vector2 = sh["p"]
		var r: float = sh["r"]
		if _draw_eshot(sh, sp, r):
			continue
		match str(sh["kind"]):
			"water":
				draw_circle(sp, r + 2.5, INK)
				draw_circle(sp, r, Color(0.35, 0.7, 1.0))
				draw_circle(sp + Vector2(-5, -5), r * 0.3, Color(1, 1, 1, 0.8))
				draw_line(sp + Vector2(0, -r), sp + Vector2(3, -r - 7), INK, 3.0)
			"hail":
				draw_circle(sp, r + 2.0, INK)
				draw_circle(sp, r, Color(0.85, 0.95, 1.0))
			"crowball", "hay", "eggbomb":
				# lieutenants' thrown junk: painted sprite (shot_<kind>), spinning
				var spin: float = _t * 6.0 if str(sh["kind"]) != "eggbomb" else (sh["v"] as Vector2).angle() - PI * 0.5
				if Art.has("shot_" + str(sh["kind"])):
					Art.draw_xf(self, "shot_" + str(sh["kind"]), Transform2D(spin, sp), r * 2.6)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				else:
					draw_circle(sp, r + 2.0, INK)
					draw_circle(sp, r, Color(0.9, 0.75, 0.35))
			_:
				# hot seed: dark rim + orange body + white-hot core, readable on any ground
				draw_set_transform(sp, sh["v"].angle() + PI * 0.5, Vector2.ONE)
				draw_colored_polygon(PackedVector2Array([Vector2(0, -r * 1.7), Vector2(r * 1.05, 0), Vector2(0, r * 1.4), Vector2(-r * 1.05, 0)]), INK)
				draw_colored_polygon(PackedVector2Array([Vector2(0, -r * 1.35), Vector2(r * 0.75, 0), Vector2(0, r * 1.05), Vector2(-r * 0.75, 0)]), Color(1.0, 0.45, 0.15))
				draw_circle(Vector2(0, -r * 0.1), r * 0.38, Color(1.0, 0.95, 0.75))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for pie in pies:
		var p3: Vector2 = pie["p"]
		if pie.has("k"):   # v4 hero plane weapons
			var kk := str(pie["k"])
			if kk == "spare":
				draw_circle(p3, 6.0, INK)
				draw_circle(p3, 4.5, Color(0.7, 0.68, 0.64))
				continue
			var vv: Vector2 = pie["v"]
			if Art.has("bullet_" + kk):
				var ang := atan2(vv.x, -vv.y)
				if kk == "rockets":
					var dn0 := vv.normalized()
					for i in 5:
						draw_circle(p3 - dn0 * (18.0 + i * 9.0), 6.0 - i, Color(0.85, 0.85, 0.85, 0.5 - i * 0.09))
				if kk == "saws" or kk == "yoyo" or kk == "tennis":
					ang = _t * (22.0 if kk == "saws" else 9.0)
				var bw: float = {"nails": 11.0, "springs": 22.0, "rockets": 24.0, "saws": 38.0, "foam": 28.0, "zapper": 22.0,
					"hose": 24.0, "glue": 24.0, "pump": 46.0, "pepper": 26.0, "balloon": 30.0, "tennis": 24.0, "yoyo": 30.0, "darts": 13.0, "extinguisher": 40.0}.get(kk, 26.0)
				bw *= 1.0 + clampf(float(pie["dmg"]) * 0.05, 0.0, 0.4)
				Art.draw_xf(self, "bullet_" + kk, Transform2D(ang, p3), bw)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				continue
			if kk == "springs":
				draw_circle(p3, 10.0, Color(0.55, 0.95, 0.55, 0.25))
				for i in 3:
					draw_arc(p3 + vv.normalized() * (float(i) - 1.0) * 5.0, 7.0, 0.0, TAU, 10, INK, 4.0)
					draw_arc(p3 + vv.normalized() * (float(i) - 1.0) * 5.0, 7.0, 0.0, TAU, 10, Color(0.6, 1.0, 0.6), 2.0)
				continue
			if kk == "rockets":
				var dn := vv.normalized()
				for i in 5:
					draw_circle(p3 - dn * (16.0 + i * 9.0), 6.0 - i, Color(0.85, 0.85, 0.85, 0.5 - i * 0.09))
				draw_line(p3 - dn * 14.0, p3 + dn * 10.0, INK, 11.0)
				draw_line(p3 - dn * 12.0, p3 + dn * 8.0, Color(0.95, 0.35, 0.3), 7.0)
				draw_circle(p3 - dn * 15.0, 5.0, Color(1.0, 0.8, 0.3))
				continue
			if kk == "foam":
				draw_circle(p3, 13.0, Color(0.8, 0.92, 1.0, 0.35))
				draw_circle(p3, 9.0, Color(1, 1, 1, 0.9))
				draw_circle(p3 + Vector2(-3, -3), 3.0, Color(0.75, 0.9, 1.0))
				continue
			if kk == "saws":
				draw_circle(p3, 17.0, INK)
				draw_circle(p3, 14.0, Color(0.8, 0.85, 0.92))
				for i in 8:
					var a := TAU * float(i) / 8.0 + _t * 22.0
					draw_line(p3 + Vector2(cos(a), sin(a)) * 10.0, p3 + Vector2(cos(a + 0.3), sin(a + 0.3)) * 18.0, INK, 3.0)
				draw_circle(p3, 4.0, INK)
				continue
			var dir: Vector2 = (pie["v"] as Vector2).normalized()
			var big := clampf(float(pie["dmg"]) * 0.6, 0.0, 3.0)
			draw_line(p3 - dir * (16.0 + big), p3 + dir * 11.0, INK, 9.0 + big)
			draw_line(p3 - dir * (14.0 + big), p3 + dir * 9.0, Color(1.0, 0.82, 0.35), 5.0 + big * 0.6)
			draw_circle(p3 - dir * (15.0 + big), 5.0 + big * 0.4, Color(0.85, 0.87, 0.9))
			continue
		if Art.has("fx_pie"):
			Art.draw_centered(self, "fx_pie", p3, 30.0)
			continue
		draw_circle(p3 + Vector2(0, 4), 12, Color(0, 0, 0, 0.18))
		draw_circle(p3, 12, Color(0.86, 0.62, 0.32))       # crust
		draw_circle(p3, 9, Color(1.0, 0.97, 0.90))         # cream
		draw_circle(p3 + Vector2(1, -1), 3.4, Color(1.0, 0.30, 0.40))   # cherry
	for z in zaps:
		var a0: Vector2 = z["a"]
		var b0: Vector2 = z["b"]
		var pts := PackedVector2Array([a0])
		for i in range(1, 7):
			var q := a0.lerp(b0, float(i) / 7.0)
			pts.append(q + Vector2(randf_range(-14, 14), randf_range(-14, 14)))
		pts.append(b0)
		draw_polyline(pts, Color(0.4, 0.6, 1.0, 0.5), 10.0)
		draw_polyline(pts, Color(0.92, 0.97, 1.0), 3.5)
	var f := UIKit.font()
	if has_meta("warns"):
		for w in get_meta("warns"):
			var wx: float = float(w["x"])
			var blink := int(float(w["life"]) * 10.0) % 2 == 0
			var tri := PackedVector2Array([Vector2(wx, 150), Vector2(wx + 30, 202), Vector2(wx - 30, 202)])
			draw_colored_polygon(tri, Color(1.0, 0.3, 0.35) if blink else Color(1.0, 0.85, 0.3))
			var c := tri.duplicate()
			c.append(tri[0])
			draw_polyline(c, INK, 4.0, true)
			draw_string_outline(f, Vector2(wx - 6, 196), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 6, INK)
			draw_string(f, Vector2(wx - 6, 196), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color.WHITE)
	for pp in pops:
		var a2 := clampf(float(pp["life"]) * 1.6, 0.0, 1.0)
		var size: int = pp["size"]
		var s: String = pp["text"]
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var at: Vector2 = (pp["p"] as Vector2) + Vector2(-w * 0.5, 0)
		draw_string_outline(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(size * 0.3), Color(INK, a2))
		draw_string(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(pp["col"], a2))


## The enemies' arsenal (EnemyShots.KINDS): painted "eshot_<kind>" when it
## exists, else a drawn shape. All warm colours with a dark rim, so they never
## look like the player's shots. Returns false for kinds drawn elsewhere.
func _draw_eshot(sh: Dictionary, sp: Vector2, r: float) -> bool:
	var k := str(sh["kind"])
	if not EnemyShots.KINDS.has(k) or k == "seed":
		return false
	var v: Vector2 = sh["v"]
	var ang := v.angle() + PI * 0.5
	if str(sh.get("mode", "")) == "lob":
		# target ring on the ground, a shadow under the arc, the shot up in the air
		var p1: Vector2 = sh["p1"]
		var u := clampf(float(sh["age"]) / float(sh["T"]), 0.0, 1.0)
		var rr := float(sh["blast"])
		var pulse := 0.5 + 0.5 * sin(_t * 12.0)
		if Art.has("ewarn_target"):
			Art.draw_centered(self, "ewarn_target", p1, rr * 2.0, 0.0, Color(1, 1, 1, 0.28 + 0.3 * u))
		else:
			draw_arc(p1, rr, 0.0, TAU, 40, Color(1.0, 0.25, 0.2, 0.5 + 0.4 * u), 5.0, true)
			draw_arc(p1, rr * (0.35 + 0.5 * pulse * u), 0.0, TAU, 28, Color(1, 1, 1, 0.6), 3.0, true)
			draw_line(p1 - Vector2(14, 0), p1 + Vector2(14, 0), Color(1.0, 0.25, 0.2, 0.8), 3.0)
			draw_line(p1 - Vector2(0, 14), p1 + Vector2(0, 14), Color(1.0, 0.25, 0.2, 0.8), 3.0)
		var hgt := float(sh.get("h", 0.0))
		draw_set_transform(sp, 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, r * (1.0 - 0.3 * hgt), Color(0, 0, 0, 0.25))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		sp = sp + Vector2(0, -90.0 * hgt)
		r *= 1.0 + 0.7 * hgt
		ang = _t * 5.0
	if Art.has("eshot_" + k):
		Art.draw_xf(self, "eshot_" + k, Transform2D(ang if k != "spike" else _t * 4.0, sp), r * 2.6)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return true
	match k:
		"cherry", "spike":
			draw_circle(sp, r + 2.5, INK)
			draw_circle(sp, r, Color(0.86, 0.12, 0.18) if k == "cherry" else Color(1.0, 0.55, 0.15))
			if k == "spike":
				for i in 6:
					var a := _t * 4.0 + TAU * float(i) / 6.0
					draw_line(sp + Vector2.from_angle(a) * r, sp + Vector2.from_angle(a) * (r + 6.0), INK, 4.0)
			draw_circle(sp + Vector2(-r * 0.35, -r * 0.35), r * 0.3, Color(1, 1, 1, 0.8))
		"feather":
			draw_set_transform(sp, ang, Vector2.ONE)
			var pts := PackedVector2Array([Vector2(0, -r * 2.0), Vector2(r * 0.8, -r * 0.2), Vector2(0, r * 1.6), Vector2(-r * 0.8, -r * 0.2)])
			draw_colored_polygon(pts, Color(0.85, 0.2, 0.2))
			draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), INK, 2.5, true)
			draw_line(Vector2(0, -r * 1.8), Vector2(0, r * 1.5), Color(1, 0.85, 0.75), 2.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"ribbon":
			draw_set_transform(sp, _t * 3.0, Vector2.ONE)
			for sx: float in [-1.0, 1.0]:
				var tri := PackedVector2Array([Vector2.ZERO, Vector2(sx * r * 1.4, -r * 0.9), Vector2(sx * r * 1.4, r * 0.9)])
				draw_colored_polygon(tri, Color(1.0, 0.45, 0.65))
				draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), INK, 2.5, true)
			draw_circle(Vector2.ZERO, r * 0.4, INK)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"nut":
			var hexp := PackedVector2Array()
			for i in 6:
				hexp.append(sp + Vector2.from_angle(TAU * float(i) / 6.0 + _t * 6.0) * (r + 2.0))
			draw_colored_polygon(hexp, INK)
			for i in 6:
				hexp[i] = sp + (hexp[i] - sp) * 0.78
			draw_colored_polygon(hexp, Color(1.0, 0.55, 0.15))
			draw_circle(sp, r * 0.35, Color(1.0, 0.92, 0.5))
		"sock":
			draw_set_transform(sp, ang + sin(_t * 10.0) * 0.3, Vector2.ONE)
			draw_rect(Rect2(-r * 0.6, -r * 1.3, r * 1.2, r * 2.1), INK)
			for i in 4:
				draw_rect(Rect2(-r * 0.45, -r * 1.15 + float(i) * r * 0.5, r * 0.9, r * 0.25), Color(0.95, 0.35, 0.3) if i % 2 == 0 else Color(1, 0.95, 0.85))
			draw_circle(Vector2(r * 0.3, r * 0.9), r * 0.55, INK)
			draw_circle(Vector2(r * 0.3, r * 0.9), r * 0.4, Color(1, 0.95, 0.85))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"boomerang":
			draw_set_transform(sp, _t * 14.0, Vector2.ONE)
			draw_line(Vector2(-r * 1.3, r * 0.6), Vector2(0, -r * 0.4), INK, 10.0)
			draw_line(Vector2(0, -r * 0.4), Vector2(r * 1.3, r * 0.6), INK, 10.0)
			draw_line(Vector2(-r * 1.2, r * 0.55), Vector2(0, -r * 0.35), Color(0.85, 0.3, 0.2), 6.0)
			draw_line(Vector2(0, -r * 0.35), Vector2(r * 1.2, r * 0.55), Color(0.85, 0.3, 0.2), 6.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"egg":
			draw_set_transform(sp, ang, Vector2(0.85, 1.0))
			draw_circle(Vector2.ZERO, r + 2.5, INK)
			draw_circle(Vector2.ZERO, r, Color(1, 0.97, 0.9))
			draw_line(Vector2(-r * 0.4, -r * 0.1), Vector2(r * 0.1, r * 0.25), Color(0.85, 0.2, 0.2), 2.5)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"waterbomb":
			draw_circle(sp, r + 2.5, INK)
			draw_circle(sp, r, Color(0.92, 0.25, 0.25))
			draw_circle(sp + Vector2(-r * 0.35, -r * 0.35), r * 0.3, Color(1, 1, 1, 0.75))
			draw_line(sp + Vector2(0, r), sp + Vector2(0, r + 7.0), INK, 3.0)
	return true

