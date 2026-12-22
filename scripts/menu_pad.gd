class_name MenuPad
extends Node2D
## The main menu's launch pad: the plane is PARKED here (engine idling), not
## wandering around the screen. A wooden pad with chalk marks and wheel chocks,
## a windsock that flutters, and now and then a pigeon that lands on a wing
## (tap it to shoo it off). Tapping the plane revs the engine. PLAY runs
## take_off(): the engine roars, the plane shakes and climbs off the top of
## the screen, and the ground starts to roll, straight into the level.
##
## YARD MODE (GPT pack 22 art present: bg_yard_meadow + nut_*): instead of
## the pad, the brothers' back yard is painted around the parked plane, and
## Nut stands by the left wing hammering at it (sparks, clanks). Tap the plane:
## the engine starts with a backfire and Nut's cap flies off. Tap Nut: a line.
## A pigeon that nobody shoos pecks Nut's head and he swats at it. PLAY: Nut
## salutes and the plane takes off. Bolt joins when his parts arrive.

const PAD := Vector2(400, 440)
const WOOD := Color(0.62, 0.42, 0.24)
const WOOD_DK := Color(0.42, 0.27, 0.14)
const CHALK := Color(1, 0.97, 0.9, 0.75)
const INK := Color(0.106, 0.149, 0.286)

var kind := "meadow"
var plane: HeroPlane
var sky: SquadSky
var _t := 0.0
var _rev := 0.0
var _bird: Node2D
var _bird_t := 7.0
var _leaving := false
var _base_sc := 1.0
# yard mode
var yard := false
var _crew: Node2D
var _view := Vector2(720, 1280)
var _ysc := 0.8
var _hammer := 0.0
var _shock := 0.0
var _swat := 0.0
var _engine := 0.0
var _cap_off := 0.0
var _salute := false
var _bubble: Label
const NUT_AT := Vector2(-215, 60)
const NUT_K := 0.62
const YARD_SPOT := Vector2(512, 800)     # centre of the plank parking spot in bg_yard_meadow


func setup(p_plane: HeroPlane, p_sky: SquadSky, p_kind: String) -> void:
	plane = p_plane
	sky = p_sky
	kind = p_kind
	_base_sc = plane.plane_scale
	_view = get_viewport_rect().size if is_inside_tree() else _view
	yard = Art.has("bg_yard_meadow") and Art.has("nut_body")
	if yard:
		_ysc = clampf(_view.y / 1536.0, 0.75, 0.92)
		_crew = Crew.new()
		_crew.pad = self
		_crew.z_index = 2
		add_child(_crew)
		if sky != null:
			sky.visible = false
	position = plane.position
	z_index = -1


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _leaving:
		return
	# idle engine: slow prop, a tiny shudder; a rev decays back to idle
	_rev = maxf(0.0, _rev - delta * 1.4)
	var idle := 7.0
	var shud := 0.6 + 2.4 * _rev
	if yard:
		_tick_yard(delta)
		idle = 30.0 if _engine > 0.0 else 0.0     # parked: engine OFF until tapped
		shud = (1.6 if _engine > 0.0 else 0.0) + 2.4 * _rev
	plane.prop_rate = idle + 38.0 * _rev
	plane.position = position + Vector2(sin(_t * 47.0), cos(_t * 53.0)) * shud
	_bird_t -= delta
	if _bird_t <= 0.0 and _bird == null:
		_land_bird()


## Tap anywhere on the plane: rev the engine (a puff of smoke, a little hop).
func poke(at: Vector2) -> bool:
	if _leaving:
		return false
	if _bird != null and at.distance_to(_bird.global_position) < 70.0:
		_shoo_bird(true)
		return true
	if yard and _crew != null and at.distance_to(global_position + NUT_AT) < 80.0:
		_say()
		return true
	if at.distance_to(plane.position) > 170.0:
		return false
	if yard:
		_start_engine()
		return true
	_rev = 1.0
	Audio.play("sfx_power_up", randf_range(0.9, 1.15), -4.0)
	Juice.burst(plane.position + Vector2(0, 120), Color(0.85, 0.85, 0.82, 0.8), 10, 160.0)
	Juice.haptic(20)
	var tw := create_tween()
	tw.tween_property(plane, "plane_scale", _base_sc * 1.06, 0.08)
	tw.tween_property(plane, "plane_scale", _base_sc, 0.22).set_trans(Tween.TRANS_BACK)
	if _bird != null:
		_shoo_bird(false)
	return true


## PLAY: full throttle, shake, climb off the top. `done` is called when the
## plane has left the screen.
func take_off(done: Callable) -> void:
	_leaving = true
	_salute = true
	if _bubble != null:
		_bubble.queue_free()
	if _bird != null:
		_shoo_bird(false)
	Audio.play("sfx_baron_flyby", 1.1)
	Juice.haptic(50)
	var start := plane.position
	var base_sc := _base_sc
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		plane.prop_rate = 7.0 + 40.0 * v
		plane.position = start + Vector2(sin(_t * 61.0), cos(_t * 67.0)) * 4.0 * v, 0.0, 1.0, 0.45)
	tw.tween_callback(func() -> void:
		Juice.burst(start + Vector2(0, 150), Color(0.9, 0.85, 0.75, 0.9), 22, 260.0)
		Juice.shake(0.25))
	tw.set_parallel(true)
	tw.tween_property(plane, "position:y", -260.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(plane, "plane_scale", base_sc * 1.25, 0.9)
	tw.tween_method(func(v: float) -> void: sky.scroll(v), 0.0, 22.0, 0.9)
	tw.set_parallel(false)
	tw.tween_callback(done)


func _land_bird() -> void:
	if not Art.has("enemy_pigeon"):
		return
	_bird = Sprite2D.new()
	var b: Sprite2D = _bird
	b.texture = Art.tex("enemy_pigeon_f1" if Art.has("enemy_pigeon_f1") else "enemy_pigeon")
	var h := b.texture.get_size().y
	b.scale = Vector2.ONE * (70.0 / h)
	var side := -1.0 if randf() < 0.5 else 1.0
	var perch := plane.position - position + Vector2(side * 120.0, 10.0)
	b.position = Vector2(side * 520.0, -700.0)
	add_child(b)
	var tw := b.create_tween()
	tw.tween_property(b, "position", perch, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void:
		Audio.play("sfx_king_coo", 1.6, -8.0)
		if Art.has("enemy_pigeon"):
			b.texture = Art.tex("enemy_pigeon"))
	# peck at the wing a few times, then leave by itself
	for i in 4:
		tw.tween_property(b, "rotation", 0.25 * side, 0.12)
		tw.tween_property(b, "rotation", 0.0, 0.18)
		tw.tween_interval(0.7)
	tw.tween_callback(func() -> void:
		if yard and side < 0.0 and _bird == b:
			_peck_nut()
		else:
			_shoo_bird(false))


func _shoo_bird(tapped: bool) -> void:
	if _bird == null:
		return
	var b := _bird
	_bird = null
	_bird_t = randf_range(9.0, 15.0)
	if tapped:
		Audio.play("sfx_pigeon_pop", 1.3)
		Juice.burst(b.global_position, Color(0.92, 0.92, 0.95), 12, 220.0)
	var away := Vector2(signf(b.position.x + 0.01) * 600.0, -900.0)
	var tw := b.create_tween()
	tw.tween_property(b, "position", b.position + away, 0.9 if tapped else 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(b.queue_free)


# ------------------------------------------------------------- yard mode ---

func _tick_yard(delta: float) -> void:
	_shock = maxf(0.0, _shock - delta)
	_swat = maxf(0.0, _swat - delta * 2.5)
	_cap_off = maxf(0.0, _cap_off - delta)
	if _engine > 0.0:
		_engine -= delta
		if _engine <= 0.0:
			Audio.stop_loop("sfx_engine_loop")
			Juice.burst(plane.position + Vector2(0, 110), Color(0.3, 0.3, 0.32, 0.7), 6, 90.0)
	# hammering: a hit every ~0.9 s while calm (not during engine or shock)
	if _engine <= 0.0 and _shock <= 0.0 and not _leaving:
		var was := fmod(_hammer, 1.0)
		_hammer += delta * 1.1
		if fmod(_hammer, 1.0) < was:
			Audio.play("thwack", randf_range(1.6, 1.9), -18.0)
			Juice.burst(global_position + NUT_AT + Vector2(95, -20), Color(1.0, 0.9, 0.45), 6, 170.0)


func _start_engine() -> void:
	if _engine > 0.0:
		_engine = 3.5
		_rev = 1.0
		return
	_engine = 3.5
	_rev = 1.0
	_shock = 2.2
	_cap_off = 2.2
	Audio.play("sfx_explosion_small", 1.4, -6.0)
	Audio.start_loop("sfx_engine_loop", -12.0)
	Juice.burst(plane.position + Vector2(0, 130), Color(0.15, 0.15, 0.17, 0.9), 16, 220.0)
	Juice.shake(0.2)
	Juice.haptic(30)
	if _bird != null:
		_shoo_bird(true)


func _say() -> void:
	if _bubble != null:
		_bubble.queue_free()
	var ln := UIKit.label(Loc.t("nut_%d" % (1 + randi() % 6)), 26, Color(0.106, 0.149, 0.286), 0)
	ln.add_theme_color_override("font_outline_color", Color.WHITE)
	ln.add_theme_constant_override("outline_size", 10)
	ln.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ln.size = Vector2(300, 40)
	ln.position = NUT_AT + Vector2(-60, -150)
	ln.z_index = 5
	add_child(ln)
	_bubble = ln
	Audio.play("ui_dialog_blip", 1.1, -6.0)
	var tw := ln.create_tween()
	tw.tween_property(ln, "position:y", ln.position.y - 18.0, 0.25).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(2.2)
	tw.tween_property(ln, "modulate:a", 0.0, 0.3)
	tw.tween_callback(ln.queue_free)


func _peck_nut() -> void:
	var b := _bird
	if b == null:
		return
	var tw := b.create_tween()
	tw.tween_property(b, "position", NUT_AT + Vector2(10, -70), 0.5).set_trans(Tween.TRANS_SINE)
	for i in 3:
		tw.tween_property(b, "position:y", NUT_AT.y - 52.0, 0.08)
		tw.tween_property(b, "position:y", NUT_AT.y - 70.0, 0.12)
		tw.tween_callback(func() -> void: Audio.play("thwack", 2.2, -14.0))
	tw.tween_callback(func() -> void:
		_shock = 0.8
		_swat = 1.0
		Audio.play("sfx_crow_caw", 1.6, -8.0)
		_shoo_bird(true))


func _draw_yard() -> void:
	var tx := Art.tex("bg_yard_meadow")
	var sz := tx.get_size() * _ysc
	var tl := -YARD_SPOT * _ysc + Vector2(0, 20)
	var top := -global_position.y
	var bot := _view.y - global_position.y
	draw_texture_rect(tx, Rect2(tl, sz), false)
	if tl.y > top:          # mirrored copy above (only on very tall screens)
		draw_texture_rect(tx, Rect2(Vector2(tl.x, tl.y), Vector2(sz.x, -sz.y)), false)
	if tl.y + sz.y < bot:
		draw_texture_rect(tx, Rect2(Vector2(tl.x, tl.y + 2.0 * sz.y), Vector2(sz.x, -sz.y)), false)


## Nut, drawn above the plane. Mirrored so his spanner arm reaches the wing.
func draw_nut(ci: CanvasItem) -> void:
	var base := Transform2D(0.0, Vector2(-NUT_K, NUT_K), 0.0, NUT_AT)
	ci.draw_set_transform_matrix(base)
	var sh := Art.tex("nut_body")
	if _salute and Art.has("nut_salute"):
		var st := Art.tex("nut_salute")
		ci.draw_texture(st, Vector2(-st.get_size().x * 0.5, -st.get_size().y * 0.55))
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var bo := Vector2(-sh.get_size().x * 0.5, -sh.get_size().y * 0.3)
	# oil-can arm (behind) and body
	var oil := Art.tex("nut_arm_oil")
	ci.draw_texture(oil, bo + Vector2(139, 35) - Vector2(20, 25))
	ci.draw_texture(sh, bo)
	# spanner arm swings: a quick hit, a slow lift; swat = a fast wild swing
	var ph := fmod(_hammer, 1.0)
	var deg := 120.0 - 50.0 * (ph / 0.2 if ph < 0.2 else 1.0 - (ph - 0.2) / 0.8)
	if _swat > 0.0:
		deg = 150.0 - 110.0 * sin(_swat * PI)
	var arm := Art.tex("nut_arm_wrench")
	ci.draw_set_transform_matrix(base * Transform2D(-deg_to_rad(deg), bo + Vector2(16, 38)))
	ci.draw_texture(arm, -Vector2(20, 90))
	ci.draw_set_transform_matrix(base)
	var hk := "nut_head_shock" if _shock > 0.0 else "nut_head"
	var hd := Art.tex(hk)
	var bob := sin(t_bob() * 2.0) * 2.0
	ci.draw_texture(hd, bo + Vector2(88, 15 + bob) - Vector2(86, 160))
	if _cap_off > 0.0 and Art.has("nut_cap"):
		var k := 1.0 - _cap_off / 2.2
		var cap := Art.tex("nut_cap")
		var cp := bo + Vector2(88, -60) + Vector2(-40.0 * k, -260.0 * sin(k * PI))
		ci.draw_set_transform_matrix(base * Transform2D(k * 9.0, cp))
		ci.draw_texture(cap, -cap.get_size() * 0.5)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func t_bob() -> float:
	return _t


class Crew extends Node2D:
	var pad: MenuPad

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		if pad != null:
			pad.draw_nut(self)


func _draw() -> void:
	if yard:
		_draw_yard()
		return
	var key := "pad_" + kind
	if Art.has(key):
		var tx := Art.tex(key)
		var sc := 640.0 / tx.get_size().x
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(sc, sc))
		draw_texture(tx, -tx.get_size() * 0.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		_draw_pad()
	_draw_sock(Vector2(PAD.x * 0.5 + 40.0, -PAD.y * 0.5 + 10.0))


func _draw_pad() -> void:
	var r := Rect2(-PAD * 0.5, PAD)
	draw_rect(Rect2(r.position + Vector2(10, 14), r.size), Color(0, 0, 0, 0.22))
	draw_rect(r, WOOD)
	# planks
	var n := 9
	for i in n:
		var y := r.position.y + r.size.y * float(i) / float(n)
		var shade := 0.94 + 0.08 * fmod(float(i) * 0.618, 1.0)
		draw_rect(Rect2(r.position.x, y, r.size.x, r.size.y / float(n)), Color(WOOD.r * shade, WOOD.g * shade, WOOD.b * shade))
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), WOOD_DK, 2.0)
		var jx := r.position.x + r.size.x * fmod(0.3 + float(i) * 0.37, 1.0)
		draw_line(Vector2(jx, y), Vector2(jx, y + r.size.y / float(n)), WOOD_DK, 2.0)
	draw_rect(r, INK, false, 5.0)
	for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		var p: Vector2 = c + (Vector2.ZERO - c).normalized() * 22.0
		draw_circle(p, 7.0, Color(0.55, 0.55, 0.58))
		draw_circle(p, 7.0, INK, false, 2.0)
	# chalk: a dashed take-off arrow up the middle and corner brackets
	for i in 6:
		var y0 := r.end.y - 40.0 - float(i) * 62.0
		draw_line(Vector2(0, y0), Vector2(0, y0 - 34.0), CHALK, 5.0)
	draw_polyline(PackedVector2Array([Vector2(-26, r.position.y + 64), Vector2(0, r.position.y + 34), Vector2(26, r.position.y + 64)]), CHALK, 5.0)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var o := Vector2(sx * (PAD.x * 0.5 - 40.0), sy * (PAD.y * 0.5 - 40.0))
			draw_line(o, o + Vector2(-sx * 34.0, 0), CHALK, 4.0)
			draw_line(o, o + Vector2(0, -sy * 34.0), CHALK, 4.0)
	# wheel chocks (yellow wedges) either side of the tail
	for sx in [-1.0, 1.0]:
		var ch := Rect2(Vector2(sx * 70.0 - 16.0, 150.0), Vector2(32, 22))
		draw_rect(ch, Color(0.98, 0.78, 0.2))
		draw_rect(ch, INK, false, 3.0)


func _draw_sock(at: Vector2) -> void:
	draw_circle(at + Vector2(6, 8), 10.0, Color(0, 0, 0, 0.2))
	draw_circle(at, 9.0, Color(0.6, 0.6, 0.62))
	draw_circle(at, 9.0, INK, false, 2.5)
	# the sock streams with the wind and flutters
	var ang := -2.3 + 0.18 * sin(_t * 2.1) + 0.06 * sin(_t * 9.0)
	var dir := Vector2.from_angle(ang)
	var nrm := dir.orthogonal()
	var segs := 4
	for i in segs:
		var a := 10.0 + float(i) * 22.0
		var b := a + 22.0
		var wa := 16.0 - float(i) * 3.0
		var wb := wa - 3.0
		var wob := sin(_t * 12.0 - float(i)) * 3.0 * float(i)
		var pts := PackedVector2Array([at + dir * a + nrm * (wa + wob * 0.2), at + dir * b + nrm * (wb + wob),
			at + dir * b - nrm * (wb - wob), at + dir * a - nrm * (wa - wob * 0.2)])
		draw_colored_polygon(pts, Color(0.95, 0.45, 0.15) if i % 2 == 0 else Color(0.98, 0.96, 0.9))
		draw_polyline(pts + PackedVector2Array([pts[0]]), INK, 2.0)
