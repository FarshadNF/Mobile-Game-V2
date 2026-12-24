class_name HeroPlane
extends Node2D
## The brothers' junk plane: health bar, progress bar and joke in one.
##
## Four sockets (wings, engine, body, gun) with 20 levels each and a new LOOK
## every 4 levels (5 tiers). A hit knocks the outermost part off (armour plates
## first, then a wing / the engine / the gun). Every missing part changes how
## the plane flies: one wing = drift sideways, no wings = sink, no engine =
## sluggish, no gun = slingshot. A hit on the bare tub = crash.
##
## Art: any PNG named hero_<part>_t<tier>.png in assets/art replaces the code
## drawing of that part (part = body, wing_l, wing_r, engine, gun). A single
## hero_wing_t<N>.png is used for both wings (mirrored).

const OUT := Color(0.169, 0.129, 0.208)          # outline #2B2135
const PARTS := ["wing_l", "wing_r", "engine", "gun"]
const MOUNT := {
	"wing_l": Vector2(-48, 2), "wing_r": Vector2(48, 2), "engine": Vector2(0, -48),
	"gun": Vector2(17, -16), "body": Vector2(0, 4),
}
const ART_W := {"wing_l": 76.0, "wing_r": 76.0, "engine": 64.0, "gun": 22.0, "body": 50.0}
const PLATE_POS := [Vector2(-22, -8), Vector2(22, -8), Vector2(-22, 14), Vector2(22, 14)]

## Art rig (assets/art/hero_rig.json): per tier, where each PNG part sits and
## how wide it is, in plane units. Built by the art pipeline from the parts sheet.
static var _rig: Dictionary = {}
static var _rig_loaded := false

var levels := {"wings": 1, "engine": 1, "body": 1, "gun": 1}
var attached := {"wing_l": true, "wing_r": true, "engine": true, "gun": true}
var plates := 0
var max_plates := 0
var invuln := 0.0
var vel := Vector2.ZERO
var t := 0.0
var crashed := false
var plane_scale := 1.0
var _clank := 0.0
var fx: FxLayer             # world effects layer under the plane (damage smoke); optional
var fx_top: FxLayer         # above the plane (flames licking out of the stubs)
var _emit_t := 0.0
var _roll := 0.0            # smoothed bank, -1..1
var prop_rate := 26.0       # propeller angular speed (rad/s); garage idles slower
var empty_cockpit := false  # menu: parked with nobody aboard (hero_body_empty_tN)


static func rig() -> Dictionary:
	if not _rig_loaded:
		_rig_loaded = true
		var path := "res://assets/art/hero_rig.json"
		if FileAccess.file_exists(path):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if typeof(d) == TYPE_DICTIONARY:
				_rig = d
	return _rig


static func _rig_part(part: String, tr: int) -> Dictionary:
	var t: Variant = rig().get("t%d" % tr, {})
	if typeof(t) == TYPE_DICTIONARY and (t as Dictionary).has(part) and Art.has("hero_%s_t%d" % [part, tr]):
		return t[part]
	return {}


## Where a part sits on the plane (art rig if that part has art, else code layout).
static func mount_for(part: String, tr: int) -> Vector2:
	if part == "gun" and Art.has("hero_gun_t%d" % tr):
		return gun_flank(tr)
	var r := _rig_part(part, tr)
	if not r.is_empty():
		return Vector2(float(r["x"]), float(r["y"]))
	return MOUNT.get(part, Vector2.ZERO)


## Guns sit at the NOSE, one on each side of the engine (this returns the
## left one; the right one is its mirror). The art sheet put them at the tail,
## which made bullets fly out through the brothers.
static func gun_flank(tr: int) -> Vector2:
	var e: Dictionary = {}
	for k in [tr, 1]:
		e = _rig_part("engine", k)
		if not e.is_empty():
			break
	var g := _rig_part("gun", tr)
	var gw: float = float(g.get("w", 30.0)) if not g.is_empty() else 30.0
	var ew: float = float(e.get("w", 70.0)) if not e.is_empty() else 70.0
	var ey: float = float(e.get("y", -84.0)) if not e.is_empty() else -84.0
	return Vector2(-(ew * 0.46 + gw * 0.22), ey + 14.0)


var _gun_side := 1.0


func art_body() -> bool:
	return not _rig_part("body", tier("body")).is_empty()


func setup(p_levels: Dictionary) -> void:
	for k in levels:
		levels[k] = int(p_levels.get(k, 1))
	max_plates = tier("body") - 1
	rebuild()
	z_index = 20


func tier(socket: String) -> int:
	return FlightCfg.tier_of_level(int(levels.get(socket, 1)))


static func socket_of(part: String) -> String:
	if part.begins_with("wing"):
		return "wings"
	return part


func rebuild() -> void:
	for p in PARTS:
		attached[p] = true
	plates = max_plates
	crashed = false


func radius() -> float:
	return FlightCfg.HIT_RADIUS


func intact() -> bool:
	for p in PARTS:
		if not attached[p]:
			return false
	return true


func missing() -> Array:
	var m: Array = []
	for p in PARTS:
		if not attached[p]:
			m.append(p)
	return m


## A hit. Returns "" (ignored: blinking), "plate", a part name, or "crash".
func take_hit() -> String:
	if invuln > 0.0 or crashed:
		return ""
	invuln = FlightCfg.INVULN
	if plates > 0:
		plates -= 1
		return "plate"
	var cand: Array = []
	var weights := {"wing_l": 3.0, "wing_r": 3.0, "engine": 1.4, "gun": 1.4}
	var total := 0.0
	for p in PARTS:
		if attached[p]:
			cand.append(p)
			total += float(weights[p])
	if cand.is_empty():
		crashed = true
		return "crash"
	var r := randf() * total
	for p in cand:
		r -= float(weights[p])
		if r <= 0.0:
			attached[p] = false
			return p
	attached[cand[-1]] = false
	return str(cand[-1])


## Something grabbed a part without the hit rules (e.g. a thief). "" if none left.
func steal_part() -> String:
	for p in ["gun", "wing_l", "wing_r", "engine"]:
		if attached[p]:
			attached[p] = false
			return p
	return ""


func attach(part: String) -> void:
	if part == "plate":
		plates = mini(plates + 1, max_plates)
	elif attached.has(part):
		attached[part] = true
	_clank = 1.0


## Sideways/downward pull from missing parts (px/s).
func drift() -> Vector2:
	var d := Vector2.ZERO
	var l: bool = attached["wing_l"]
	var r: bool = attached["wing_r"]
	if l and not r:
		d.x += FlightCfg.DRIFT_ONE_WING
	elif r and not l:
		d.x -= FlightCfg.DRIFT_ONE_WING
	elif not l and not r:
		d.y += FlightCfg.SINK_NO_WINGS
	return d


func steer_rate() -> float:
	var s := FlightCfg.STEER_RATE + 0.6 * float(levels["engine"])
	return s if attached["engine"] else s * 0.45


func magnet() -> float:
	return 70.0 + 6.0 * float(levels["engine"])


## Where the main gun fires from (plane-local, scaled).
func gun_origin() -> Vector2:
	var m := mount_for("gun", tier("gun"))
	if Art.has("hero_gun_t%d" % tier("gun")):
		_gun_side = -_gun_side          # alternate left / right nose gun
		m.x *= _gun_side
	return m * plane_scale + Vector2(0, -16) * plane_scale


## Wing guns (wings tier 2+), fired every volley: [{off, ang, dmg_mult}]
func side_streams() -> Array:
	var out: Array = []
	var wt := tier("wings")
	if wt < 2:
		return out
	for side: float in [-1.0, 1.0]:
		var part := "wing_l" if side < 0.0 else "wing_r"
		if not attached[part]:
			continue
		var o := mount_for(part, wt) * plane_scale + Vector2(side * 10.0, -14.0)
		out.append({"off": o, "ang": 0.0, "dmg": FlightCfg.SIDE_DMG})
		if wt >= 4:
			out.append({"off": o, "ang": side * 0.10, "dmg": FlightCfg.SIDE_DMG * 0.7})
	return out


var muzzle := 0.0
var muzzle_col := Color(1.0, 0.85, 0.4)


func _process(delta: float) -> void:
	t += delta
	invuln = maxf(0.0, invuln - delta)
	_clank = maxf(0.0, _clank - delta * 4.0)
	muzzle = maxf(0.0, muzzle - delta * 14.0)
	_roll = lerpf(_roll, clampf(vel.x / 700.0, -1.0, 1.0), clampf(delta * 8.0, 0.0, 1.0))
	if fx != null and not crashed:
		_emit_damage(delta)
	queue_redraw()


## How beaten-up the plane is: 0 = pristine, grows with lost plates & parts.
func damage() -> float:
	return float(max_plates - plates) * 0.5 + float(missing().size())


## Sky Force style damage: smoke from every broken socket, fire once it's bad.
func _emit_damage(delta: float) -> void:
	_emit_t -= delta
	if _emit_t > 0.0:
		return
	_emit_t = 0.045
	var miss := missing()
	var burning := miss.size() >= 2 or miss.has("engine")
	for part: String in miss:
		var tr := tier(socket_of(part))
		var at := position + mount_for(part, tr) * plane_scale * (Vector2(0.55, 1.0) if part.begins_with("wing") else Vector2.ONE)
		fx.smoke(at, true)
		if randf() < 0.25 and fx_top != null:
			fx_top.smoke(at + Vector2(0, -6), false)
		if burning and randf() < 0.8:
			(fx_top if fx_top != null else fx).fire(at)
		if randf() < 0.05:
			(fx_top if fx_top != null else fx).sparks_at(at, 3)
	if miss.is_empty() and plates < max_plates and randf() < 0.18 * float(max_plates - plates):
		fx.smoke(position + Vector2(randf_range(-14, 14), 10) * plane_scale, false)


# ============================================================== drawing ====

func _draw() -> void:
	# safe after a hit: the plane flickers half-transparent but never vanishes
	self_modulate.a = 0.45 if invuln > 0.0 and int(t * 14.0) % 2 == 0 else 1.0
	var bank := _roll
	# roll: the whole plane narrows (wings seen at an angle) and leans a touch
	var sx := cos(bank * 0.75)
	var pop := 1.0 + 0.08 * _clank + 0.012 * sin(t * 5.0)
	var sc := plane_scale * pop
	draw_set_transform(Vector2(0, 0), bank * 0.12, Vector2(sx * sc, sc))
	# shadow
	draw_set_transform(Vector2(10, 22), bank * 0.12, Vector2(sx * sc, sc * 0.9))
	draw_colored_polygon(_ellipse(Vector2.ZERO, 62, 18, 18), Color(0.05, 0.03, 0.08, 0.26))
	var xf := Transform2D(bank * 0.12, Vector2(sx * sc, sc), 0.0, Vector2.ZERO)
	for side in ["wing_l", "wing_r"]:
		var wm := mount_for(side, tier("wings"))
		if attached[side]:
			# the dipping wing drops a little and darkens, the rising one lifts
			var dip := bank * (1.0 if side == "wing_r" else -1.0)
			var wxf := xf * Transform2D(0.0, Vector2(0, dip * 4.0))
			draw_part(self, side, tier("wings"), wxf, wm, t, Color(1, 1, 1).darkened(maxf(dip, 0.0) * 0.22))
		else:
			_stub(xf, wm * Vector2(0.5, 1.0))
	draw_part(self, "body", tier("body"), xf, mount_for("body", tier("body")), t)
	_plates(xf)
	if not art_body():
		_heads(xf)
	var gm := mount_for("gun", tier("gun")) + Vector2(0, muzzle * 3.0)    # recoil
	var twin := Art.has("hero_gun_t%d" % tier("gun"))
	var guns: Array = [gm, Vector2(-gm.x, gm.y)] if twin else [gm]
	for gi in guns.size():
		var g: Vector2 = guns[gi]
		if attached["gun"]:
			if twin:
				var gx := xf * Transform2D(0.0, g)
				Art.draw_xf(self, "hero_gun_t%d" % tier("gun"), gx, minf(float(_rig_part("gun", tier("gun")).get("w", 30.0)) * 0.7, 36.0),
					Color.WHITE, 1.0 if gi == 0 else -1.0)
			else:
				draw_part(self, "gun", tier("gun"), xf, g, t)
			if muzzle > 0.0 and (not twin or (gi == 0) == (_gun_side < 0.0)):
				draw_set_transform_matrix(xf * Transform2D(0.0, g + Vector2(0, -22)))
				for k in 6:
					var a := TAU * float(k) / 6.0 + t * 20.0
					draw_line(Vector2.ZERO, Vector2(cos(a), sin(a)) * (10.0 + 6.0 * muzzle), Color(muzzle_col, muzzle), 4.0)
				draw_circle(Vector2.ZERO, 7.0 * muzzle, Color(1, 1, 0.9, muzzle))
		else:
			_stub(xf, g)
	var em := mount_for("engine", tier("engine"))
	if attached["engine"]:
		var shake := Vector2(randf_range(-0.6, 0.6), randf_range(-0.6, 0.6))
		draw_part(self, "engine", tier("engine"), xf, em + shake, t, Color.WHITE, prop_rate)
	else:
		_stub(xf, em + Vector2(0, 22))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _stub(xf: Transform2D, at: Vector2) -> void:
	draw_set_transform_matrix(xf * Transform2D(0.0, at))
	draw_rect(Rect2(-5, -4, 10, 8), Color(0.35, 0.28, 0.22))
	draw_rect(Rect2(-5, -4, 10, 8), OUT, false, 2.0)
	draw_circle(Vector2(-7, -6), 2.2, Color(0.6, 0.6, 0.62))
	draw_circle(Vector2(7, 5), 2.2, Color(0.6, 0.6, 0.62))


func _plates(xf: Transform2D) -> void:
	for i in plates:
		var p: Vector2 = PLATE_POS[i % PLATE_POS.size()]
		draw_set_transform_matrix(xf * Transform2D(0.0, p))
		_plate_shape(self)


static func _plate_shape(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(-5, -8, 10, 16), Color(0.55, 0.57, 0.6))
	ci.draw_rect(Rect2(-5, -8, 10, 16), OUT, false, 2.0)
	ci.draw_circle(Vector2(0, -5), 1.4, Color(0.85, 0.85, 0.88))
	ci.draw_circle(Vector2(0, 5), 1.4, Color(0.85, 0.85, 0.88))


func _heads(xf: Transform2D) -> void:
	# Nut (behind): flat cap + a wrench poking out
	draw_set_transform_matrix(xf * Transform2D(0.0, Vector2(0, 16)))
	draw_line(Vector2(6, 2), Vector2(16, 12), Color(0.6, 0.62, 0.66), 4.0)
	draw_circle(Vector2(17, 13), 3.5, Color(0.6, 0.62, 0.66))
	draw_circle(Vector2.ZERO, 8.5, OUT)
	draw_circle(Vector2.ZERO, 7.0, Color(0.30, 0.55, 0.52))
	draw_rect(Rect2(-6, -10, 12, 4), Color(0.22, 0.42, 0.40))
	# Bolt (front): leather cap, goggles, flapping scarf
	draw_set_transform_matrix(xf * Transform2D(0.0, Vector2(0, -8)))
	var wave := sin(t * 14.0) * 4.0
	var scarf := PackedVector2Array([Vector2(-3, 4), Vector2(3, 4), Vector2(8 + wave, 22), Vector2(3 + wave, 30), Vector2(1 + wave * 0.5, 22)])
	draw_colored_polygon(scarf, Color(0.78, 0.33, 0.24))
	draw_line(Vector2(4 + wave * 0.6, 14), Vector2(6 + wave, 20), Color(0.95, 0.9, 0.8), 2.5)
	draw_circle(Vector2.ZERO, 9.0, OUT)
	draw_circle(Vector2.ZERO, 7.5, Color(0.45, 0.29, 0.18))
	draw_line(Vector2(-7, -2), Vector2(7, -2), Color(0.25, 0.18, 0.12), 2.5)
	draw_circle(Vector2(-3.5, -3), 2.6, Color(0.75, 0.85, 0.9))
	draw_circle(Vector2(3.5, -3), 2.6, Color(0.75, 0.85, 0.9))


## Draw one part with its centre at `mount` (plane space), through transform xf.
## Also used by LoosePart (with xf = identity, mount = 0).
static func draw_part(ci: CanvasItem, part: String, tr: int, xf: Transform2D, mount: Vector2, time: float,
		tint: Color = Color.WHITE, spin: float = 8.0) -> void:
	var key := "hero_%s_t%d" % [part, tr]
	if part == "body" and ci is HeroPlane and (ci as HeroPlane).empty_cockpit and Art.has("hero_body_empty_t%d" % tr):
		key = "hero_body_empty_t%d" % tr
	var mirror := false
	if not Art.has(key) and part.begins_with("wing"):
		key = "hero_wing_t%d" % tr
		mirror = part == "wing_r"
	if Art.has(key):
		var rp := _rig_part(part, tr)
		var aw: float = float(rp["w"]) if not rp.is_empty() else float(ART_W.get(part, 60.0))
		Art.draw_xf(ci, key, xf * Transform2D(0.0, mount), aw, tint, -1.0 if mirror else 1.0)
		ci.draw_set_transform_matrix(xf * Transform2D(0.0, mount))
		if part == "engine" and Art.has("hero_prop_t%d" % tr):
			_spin_prop(ci, tr, xf * Transform2D(0.0, mount), aw, time * spin)
		elif part == "engine":
			var tx := Art.tex(key)
			var ah := aw * tx.get_size().y / maxf(tx.get_size().x, 1.0)
			ci.draw_colored_polygon(_ellipse(Vector2(0, -ah * 0.36), aw * 0.52, 5.0, 16), Color(1, 1, 1, 0.22 + 0.1 * sin(time * 40.0)))
		return
	ci.draw_set_transform_matrix(xf * Transform2D(0.0, mount))
	match part:
		"wing_l": _wing(ci, tr, -1.0)
		"wing_r": _wing(ci, tr, 1.0)
		"engine": _engine(ci, tr, time)
		"gun": _gun(ci, tr)
		"body": _body(ci, tr)
		"plate": _plate_shape(ci)


## The propeller, seen from above: its blade turns in a plane facing forward,
## so from the top it swings through as a bar that grows and shrinks
## (|cos|), with two fading ghosts for motion blur and a faint disc.
static func _spin_prop(ci: CanvasItem, tr: int, xf: Transform2D, aw: float, ang: float) -> void:
	var etx := Art.tex("hero_engine_t%d" % tr)
	var ptx := Art.tex("hero_prop_t%d" % tr)
	var scale := aw / maxf(etx.get_size().x, 1.0)
	var oy := (ptx.get_size().y * 0.5 - etx.get_size().y * 0.5) * scale
	var pxf := xf * Transform2D(0.0, Vector2(0, oy))
	ci.draw_set_transform_matrix(pxf)
	ci.draw_colored_polygon(_ellipse(Vector2.ZERO, aw * 0.5, 4.0, 18), Color(1, 1, 1, 0.16))
	for g in 3:
		var a := ang - float(g) * 0.32
		var c := cos(a)
		Art.draw_xf(ci, "hero_prop_t%d" % tr, pxf, aw, Color(1, 1, 1, [1.0, 0.4, 0.18][g]), c if absf(c) > 0.08 else 0.08)
	ci.draw_set_transform_matrix(xf)


static func _poly(ci: CanvasItem, pts: PackedVector2Array, fill: Color, w: float = 2.5) -> void:
	ci.draw_colored_polygon(pts, fill)
	var c := pts.duplicate()
	c.append(pts[0])
	ci.draw_polyline(c, OUT, w, true)


static func _ellipse(c: Vector2, rx: float, ry: float, n: int = 20) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		p.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return p


static func _mx(pts: Array, side: float) -> PackedVector2Array:
	## wing shapes are authored for the LEFT wing (tip at -x); mirror for right
	var out := PackedVector2Array()
	for p: Vector2 in pts:
		out.append(Vector2(p.x * -side, p.y))
	return out


static func _wing(ci: CanvasItem, tr: int, side: float) -> void:
	var s := -side    # +1 for left as authored
	match tr:
		1:
			if side < 0.0:   # left: an old wooden door, knob and all
				_poly(ci, _mx([Vector2(-32, -13), Vector2(30, -13), Vector2(30, 13), Vector2(-32, 13)], side), Color(0.55, 0.36, 0.21))
				ci.draw_rect(Rect2(-26, -8, 22, 16), Color(0.47, 0.30, 0.17))
				ci.draw_rect(Rect2(0, -8, 22, 16), Color(0.47, 0.30, 0.17))
				ci.draw_circle(Vector2(25, 0), 3.0, Color(0.89, 0.65, 0.18))
				ci.draw_line(Vector2(-14, -13), Vector2(-10, 13), Color(0.95, 0.95, 0.9), 3.0)   # tape
			else:            # right: an ironing board
				_poly(ci, PackedVector2Array([Vector2(-30, -11), Vector2(20, -11), Vector2(36, 0), Vector2(20, 11), Vector2(-30, 11)]), Color(0.80, 0.78, 0.72))
				for k in 4:
					ci.draw_line(Vector2(-22 + k * 12, -9), Vector2(-26 + k * 12, 9), Color(0.42, 0.62, 0.78, 0.7), 2.0)
				ci.draw_circle(Vector2(-24, 0), 2.5, Color(0.5, 0.5, 0.52))
		2:
			_poly(ci, _mx([Vector2(-34, -12), Vector2(30, -14), Vector2(30, 14), Vector2(-34, 12)], side), Color(0.63, 0.44, 0.25))
			for k in 3:
				ci.draw_line(Vector2(-28 * s, -6 + k * 6), Vector2(24 * s, -7 + k * 6), Color(0.45, 0.30, 0.16, 0.7), 1.5)
			ci.draw_rect(Rect2(-6 - 5 * s, -12, 10, 24), Color(0.92, 0.92, 0.88, 0.9))
			_barrel(ci, Vector2(-8 * s, -14), 1)
		3:
			_poly(ci, _mx([Vector2(-36, -10), Vector2(30, -15), Vector2(30, 15), Vector2(-36, 12)], side), Color(0.91, 0.86, 0.72))
			ci.draw_colored_polygon(_mx([Vector2(-36, -10), Vector2(-24, -11), Vector2(-24, 12), Vector2(-36, 12)], side), Color(0.78, 0.33, 0.24))
			for k in 5:
				ci.draw_circle(Vector2((26 - k * 2) * s, -12 + k * 6), 1.6, Color(0.42, 0.36, 0.3))
			_barrel(ci, Vector2(-8 * s, -14), 1)
		_:
			var tip := -40.0 if tr == 4 else -44.0
			var fill := Color(0.25, 0.56, 0.53) if tr == 4 else Color(0.94, 0.89, 0.77)
			_poly(ci, _mx([Vector2(tip, -8), Vector2(30, -15), Vector2(30, 15), Vector2(tip, 11)], side), fill)
			ci.draw_line(Vector2(-14 * s, -12), Vector2(-14 * s, 13), Color(OUT, 0.35), 1.5)
			if tr == 5:
				ci.draw_polyline(_mx([Vector2(tip, -8), Vector2(30, -15)], side), Color(0.93, 0.72, 0.2), 3.0)
			_barrel(ci, Vector2(-6 * s, -15), 2 if tr == 4 else 3)


static func _barrel(ci: CanvasItem, at: Vector2, kind: int) -> void:
	var col := Color(0.22, 0.2, 0.24) if kind < 3 else Color(0.85, 0.65, 0.2)
	var n := 1 if kind == 1 else 2
	for i in n:
		var o := at + Vector2((float(i) - 0.5 * float(n - 1)) * 6.0, 0)
		ci.draw_rect(Rect2(o.x - 2, o.y - 10, 4, 12), col)
		ci.draw_rect(Rect2(o.x - 2, o.y - 10, 4, 12), OUT, false, 1.5)


static func _prop(ci: CanvasItem, tr: int, time: float) -> void:
	var rx := 20.0 + 3.0 * float(tr)
	ci.draw_colored_polygon(_ellipse(Vector2(0, -10), rx, 5.0, 16), Color(1, 1, 1, 0.30))
	var blades := 2 if tr < 4 else 3
	for i in blades:
		var a := time * 38.0 + TAU * float(i) / float(blades)
		var x := cos(a) * rx
		ci.draw_line(Vector2(0, -10), Vector2(x, -10 + sin(a) * 3.0), Color(0.3, 0.25, 0.22, 0.55), 3.0)


static func _engine(ci: CanvasItem, tr: int, time: float) -> void:
	match tr:
		1:   # a desk fan
			ci.draw_circle(Vector2.ZERO, 16.0, OUT)
			ci.draw_circle(Vector2.ZERO, 14.0, Color(0.62, 0.65, 0.68))
			for i in 6:
				var a := TAU * float(i) / 6.0
				ci.draw_line(Vector2.ZERO, Vector2(cos(a), sin(a)) * 14.0, Color(0.4, 0.42, 0.45), 1.5)
			for i in 3:
				var a2 := time * 30.0 + TAU * float(i) / 3.0
				_poly(ci, PackedVector2Array([Vector2.ZERO, Vector2(cos(a2 - 0.35), sin(a2 - 0.35)) * 12.0, Vector2(cos(a2 + 0.35), sin(a2 + 0.35)) * 12.0]), Color(0.42, 0.62, 0.78, 0.8), 1.0)
			ci.draw_circle(Vector2.ZERO, 3.5, Color(0.9, 0.9, 0.9))
		2:   # a lawnmower motor
			_poly(ci, PackedVector2Array([Vector2(-12, -6), Vector2(12, -6), Vector2(12, 12), Vector2(-12, 12)]), Color(0.56, 0.23, 0.18))
			ci.draw_rect(Rect2(-8, -2, 16, 4), Color(0.3, 0.3, 0.3))
			ci.draw_line(Vector2(12, 8), Vector2(18, 14), Color(0.3, 0.3, 0.3), 3.0)
			_prop(ci, tr, time)
		3:   # little radial engine
			ci.draw_circle(Vector2.ZERO, 17.0, OUT)
			ci.draw_circle(Vector2.ZERO, 15.0, Color(0.36, 0.36, 0.38))
			for i in 5:
				var a3 := TAU * float(i) / 5.0
				ci.draw_circle(Vector2(cos(a3), sin(a3)) * 12.0, 4.0, Color(0.55, 0.55, 0.58))
			_prop(ci, tr, time)
		_:
			var ring := Color(0.25, 0.56, 0.53) if tr == 4 else Color(0.85, 0.86, 0.9)
			ci.draw_circle(Vector2.ZERO, 19.0, OUT)
			ci.draw_circle(Vector2.ZERO, 17.0, ring)
			ci.draw_circle(Vector2.ZERO, 10.0, Color(0.2, 0.2, 0.22))
			if tr == 5:
				ci.draw_circle(Vector2(0, -2), 5.0, Color(0.93, 0.72, 0.2))
			_prop(ci, tr, time)


static func _gun(ci: CanvasItem, tr: int) -> void:
	match tr:
		1:   # a nail gun, taped on
			_poly(ci, PackedVector2Array([Vector2(-6, -6), Vector2(6, -6), Vector2(6, 10), Vector2(-6, 10)]), Color(0.89, 0.65, 0.18))
			ci.draw_rect(Rect2(-2, -16, 4, 10), Color(0.22, 0.2, 0.24))
			ci.draw_line(Vector2(-7, 2), Vector2(7, 4), Color(0.95, 0.95, 0.9), 3.0)
		2:
			_poly(ci, PackedVector2Array([Vector2(-6, -6), Vector2(6, -6), Vector2(6, 10), Vector2(-6, 10)]), Color(0.5, 0.52, 0.55))
			ci.draw_rect(Rect2(-2, -19, 4, 13), Color(0.22, 0.2, 0.24))
		_:
			var body := Color(0.5, 0.52, 0.55) if tr < 5 else Color(0.85, 0.65, 0.2)
			_poly(ci, PackedVector2Array([Vector2(-9, -6), Vector2(9, -6), Vector2(9, 10), Vector2(-9, 10)]), body)
			for x: float in [-4.0, 4.0]:
				ci.draw_rect(Rect2(x - 2, -20, 4, 14), Color(0.22, 0.2, 0.24))
			if tr == 4:
				ci.draw_circle(Vector2(0, 6), 5.0, Color(0.36, 0.36, 0.38))


static func _body(ci: CanvasItem, tr: int) -> void:
	# tail plank / fins
	if tr <= 3:
		_poly(ci, PackedVector2Array([Vector2(-15, 36), Vector2(15, 36), Vector2(13, 46), Vector2(-13, 46)]), Color(0.55, 0.36, 0.21))
	else:
		_poly(ci, PackedVector2Array([Vector2(-22, 34), Vector2(22, 34), Vector2(16, 48), Vector2(-16, 48)]), Color(0.25, 0.56, 0.53) if tr == 4 else Color(0.94, 0.89, 0.77))
	match tr:
		1, 2:   # the bathtub
			_poly(ci, _ellipse(Vector2.ZERO, 22, 41, 24), Color(0.96, 0.95, 0.91))
			ci.draw_colored_polygon(_ellipse(Vector2(0, 1), 16, 34, 20), Color(0.82, 0.86, 0.88))
			ci.draw_circle(Vector2(-15, 18), 2.5, Color(0.25, 0.22, 0.25))     # chips
			ci.draw_circle(Vector2(16, -22), 2.0, Color(0.25, 0.22, 0.25))
			ci.draw_circle(Vector2(0, 30), 2.5, Color(0.6, 0.6, 0.62))         # drain
			if tr == 2:
				ci.draw_line(Vector2(-20, -10), Vector2(-12, 4), Color(0.95, 0.95, 0.88), 4.0)
				ci.draw_line(Vector2(20, 6), Vector2(12, 20), Color(0.95, 0.95, 0.88), 4.0)
				_poly(ci, PackedVector2Array([Vector2(-12, -40), Vector2(12, -40), Vector2(14, -30), Vector2(-14, -30)]), Color(0.55, 0.57, 0.6), 2.0)
		3:      # painted & riveted tub with shark mouth
			_poly(ci, _ellipse(Vector2.ZERO, 23, 42, 24), Color(0.89, 0.65, 0.18))
			ci.draw_colored_polygon(_ellipse(Vector2(0, 1), 16, 34, 20), Color(0.56, 0.42, 0.25))
			ci.draw_line(Vector2(-21, -12), Vector2(-21, 20), Color(0.78, 0.33, 0.24), 4.0)
			ci.draw_line(Vector2(21, -12), Vector2(21, 20), Color(0.78, 0.33, 0.24), 4.0)
			for x: float in [-1.0, 1.0]:
				var m := PackedVector2Array([Vector2(8 * x, -38), Vector2(20 * x, -28), Vector2(12 * x, -24)])
				ci.draw_colored_polygon(m, Color(0.6, 0.12, 0.12))
				ci.draw_line(Vector2(9 * x, -36), Vector2(18 * x, -28), Color.WHITE, 2.0)
		_:      # streamlined racing fuselage
			var fill := Color(0.73, 0.76, 0.79) if tr == 4 else Color(0.94, 0.89, 0.77)
			_poly(ci, PackedVector2Array([Vector2(0, -46), Vector2(18, -30), Vector2(22, 10), Vector2(14, 40), Vector2(-14, 40), Vector2(-22, 10), Vector2(-18, -30)]), fill)
			ci.draw_colored_polygon(_ellipse(Vector2(0, 2), 14, 26, 18), Color(0.3, 0.26, 0.24))
			var stripe := Color(0.25, 0.56, 0.53) if tr == 4 else Color(0.93, 0.72, 0.2)
			ci.draw_line(Vector2(-19, -20), Vector2(-17, 30), stripe, 4.0)
			ci.draw_line(Vector2(19, -20), Vector2(17, 30), stripe, 4.0)
