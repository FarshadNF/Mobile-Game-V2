class_name PartsGauge
extends Control
## HUD corner: a small copy of YOUR plane, drawn from its real part art, in a
## brass porthole. Parts you still have are in full colour; a lost part shows
## as a dark ghost with a blinking red outline, so you see at a glance what is
## missing. Armour plates are the little rivets around the rim.

var plane: HeroPlane
var t := 0.0
var _flash := 0.0
var _last_missing := 0

const INK := Color(0.17, 0.13, 0.21)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	t += delta
	if plane != null and is_instance_valid(plane):
		var m := plane.missing().size()
		if m != _last_missing:
			_flash = 1.0                         # pulse when something changes
			_last_missing = m
	_flash = maxf(0.0, _flash - delta * 2.0)
	queue_redraw()


func _draw() -> void:
	if plane == null or not is_instance_valid(plane):
		return
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5 - 4.0
	var miss := plane.missing().size()
	var danger := miss >= 3
	# porthole: brass rim, dark glass, warning glow when badly broken
	if danger:
		draw_circle(c, r + 6.0, Color(1.0, 0.25, 0.2, 0.25 + 0.25 * absf(sin(t * 5.0))))
	draw_circle(c, r + 2.0, INK)
	draw_circle(c, r, Color(0.86, 0.66, 0.3))
	draw_circle(c, r - 6.0, INK)
	draw_circle(c, r - 8.0, Color(0.16, 0.2, 0.3, 0.92).lerp(Color(0.5, 0.2, 0.2, 0.92), _flash * 0.6))
	# the plane itself, nose up, scaled to fit
	var sc := (r - 10.0) / 70.0
	var xf := Transform2D(0.0, Vector2(sc, sc), 0.0, c + Vector2(0, 6))
	var ghost := Color(0.05, 0.04, 0.08, 0.55)
	for side in ["wing_l", "wing_r"]:
		var ok: bool = plane.attached[side]
		HeroPlane.draw_part(self, side, plane.tier("wings"), xf, HeroPlane.mount_for(side, plane.tier("wings")), 0.0, Color.WHITE if ok else ghost)
	HeroPlane.draw_part(self, "body", plane.tier("body"), xf, HeroPlane.mount_for("body", plane.tier("body")), 0.0)
	var em := HeroPlane.mount_for("engine", plane.tier("engine"))
	HeroPlane.draw_part(self, "engine", plane.tier("engine"), xf, em, t, Color.WHITE if plane.attached["engine"] else ghost, 0.0)
	var gm := HeroPlane.mount_for("gun", plane.tier("gun"))
	HeroPlane.draw_part(self, "gun", plane.tier("gun"), xf, gm, 0.0, Color.WHITE if plane.attached["gun"] else ghost)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# blinking red ring on each missing part
	var blink := 0.45 + 0.55 * absf(sin(t * 6.0))
	for part in plane.missing():
		var m: Vector2 = HeroPlane.mount_for(part, plane.tier(HeroPlane.socket_of(part)))
		draw_arc(xf * m, 13.0, 0.0, TAU, 20, Color(1.0, 0.3, 0.25, blink), 3.0, true)
	# armour plates: rivets on the rim (bright = still there)
	for i in plane.max_plates:
		var a := PI * 0.5 + (float(i) - float(plane.max_plates - 1) * 0.5) * 0.32
		var p := c + Vector2(cos(a), sin(a)) * (r - 3.0)
		draw_circle(p, 6.5, INK)
		draw_circle(p, 5.0, Color(0.85, 0.87, 0.9) if i < plane.plates else Color(0.3, 0.27, 0.33))
