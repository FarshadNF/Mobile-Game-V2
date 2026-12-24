class_name MenuYard
extends Node2D
## Main menu scene: the brothers' back yard (bg_yard_meadow, GPT pack 22).
## The player's own plane is PARKED on the planks with NOBODY aboard (empty
## cockpit) and its engine OFF, while the brothers work on it:
##   Nut   (left)  hammers at the left wing with his spanner: clank + sparks.
##   Bolt  (right) polishes the nose with a rag, and now and then waves.
## Interactions:
##   tap the plane  -> engine starts with a backfire puff; Nut's cap flies,
##                     both look shocked; the engine runs a few seconds.
##   tap a brother  -> a short funny line in a speech bubble.
##   pigeons land on a wing; tap to shoo. Left alone, one pecks Nut's head
##                     and he swats at it.
##   PLAY           -> Bolt jumps into the cockpit, Nut pulls the wheel chocks
##                     and jumps in too, then the plane takes off off the top.
## Layout rule: the plane stays fully visible; the brothers and props stand
## BESIDE it, never on top of it.

signal launched

## The brothers standing beside the plane looked messy on real screens, so
## they are OFF: the plane is shown alone, clean, with Bolt and Nut seated in
## it, ready to go. (Their cut-outs and animation stay here for later.)
const SHOW_CREW := false

const INK := Color(0.106, 0.149, 0.286)
const SPOT := Vector2(512, 800)          # parking spot in bg_yard_meadow (planks)
const SPOT_AIRSTRIP := Vector2(512, 891)  # parking spot in bg_home_airstrip (on the runway)
const CREW_K := 0.62                     # size of the brothers' cut-outs
const NUT_AT := Vector2(-238, 80)        # relative to the parked plane
const BOLT_AT := Vector2(238, -30)
# attachment points on the cut-outs (px of assets/art/nut_*.png, bolt_*.png)
const NUT_SH_L := Vector2(16, 38)        # spanner arm shoulder (body px)
const NUT_SH_R := Vector2(139, 35)
const NUT_NECK := Vector2(88, 15)
const NUT_ARM_ROOT := Vector2(20, 90)
const NUT_OIL_ROOT := Vector2(20, 25)
const NUT_HEAD_CHIN := Vector2(86, 160)
const BOLT_SH_L := Vector2(20, 66)
const BOLT_SH_R := Vector2(165, 66)
const BOLT_NECK := Vector2(73, 24)
const BOLT_HEAD_CHIN := Vector2(73, 178)
const BOLT_RAG_ROOT := Vector2(76, 27)
const BOLT_WAVE_ROOT := Vector2(133, 71)
const BOLT_HIP_ROOT := Vector2(37, 27)

var plane: HeroPlane
var _view := Vector2(720, 1280)
var _base_sc := 1.9
var _t := 0.0
var _crew: Node2D
# state
var _hammer := 0.0
var _spark := 0.0
var _polish := 0.0
var _wave := 0.0
var _wave_t := 6.0
var _shock := 0.0
var _swat := 0.0
var _cap := 0.0
var _engine := 0.0
var _puffs: Array = []        # {p, t}
var _bird: Node2D
var _bird_t := 8.0
var _bubble: Node2D
var _leaving := false
var _bolt_in := -1.0          # boarding progress (-1 = standing)
var _nut_in := -1.0
var _chocks_out := 0.0


static func available() -> bool:
	return (Art.has("bg_home_airstrip") or Art.has("bg_yard_meadow")) and (not SHOW_CREW or (Art.has("nut_body") and Art.has("bolt_body")))


## Where the painted parking spot really lands on screen for a plane wanted
## at `want` (the painting covers the screen, so it can only shift so far).
## Height at the bottom that is hidden under the opaque tab bar: the painting
## may end behind it, which lets the parking spot sit higher on tall screens.
static var bottom_cover := 0.0


static func spot_y(view: Vector2, want: float) -> float:
	var air := Art.has("bg_home_airstrip")
	var tx := Art.tex("bg_home_airstrip" if air else "bg_yard_meadow")
	if tx == null:
		return want
	var spot := SPOT_AIRSTRIP if air else SPOT
	var sc := maxf(view.y / tx.get_size().y, view.x / tx.get_size().x)
	var top := clampf(want - spot.y * sc + 10.0, view.y - bottom_cover - tx.get_size().y * sc, 0.0)
	return top + spot.y * sc - 10.0


func setup(p_plane: HeroPlane) -> void:
	plane = p_plane
	_base_sc = plane.plane_scale
	_view = get_viewport_rect().size
	position = plane.position
	z_index = -1
	plane.empty_cockpit = SHOW_CREW
	plane.prop_rate = 0.0
	_crew = Crew.new()
	_crew.yard = self
	_crew.z_index = 2          # above the plane (relative: -1 + 2)
	add_child(_crew)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	_shock = maxf(0.0, _shock - delta)
	_swat = maxf(0.0, _swat - delta * 2.5)
	_cap = maxf(0.0, _cap - delta)
	_spark = maxf(0.0, _spark - delta)
	for p in _puffs:
		p["t"] = float(p["t"]) + delta
	_puffs = _puffs.filter(func(p: Dictionary) -> bool: return float(p["t"]) < 1.2)
	if _leaving:
		return
	# engine: off when parked; a tap runs it for a few seconds
	if _engine > 0.0:
		_engine -= delta
		plane.prop_rate = 32.0
		plane.position = position + Vector2(sin(_t * 47.0), cos(_t * 53.0)) * 1.6
		if _engine <= 0.0:
			Audio.stop_loop("sfx_engine_loop")
			plane.prop_rate = 0.0
			plane.position = position
			_puff(Vector2(0, 150))
	# Nut hammers (a hit every ~0.9 s) unless shocked or the engine runs
	if SHOW_CREW and _engine <= 0.0 and _shock <= 0.0:
		var was := fmod(_hammer, 1.0)
		_hammer += delta * 1.1
		if fmod(_hammer, 1.0) < was:
			_spark = 0.16
			Audio.play("thwack", randf_range(1.6, 1.9), -18.0)
	# Bolt polishes, and waves now and then
	_polish += delta
	_wave = maxf(0.0, _wave - delta)
	_wave_t -= delta
	if _wave_t <= 0.0:
		_wave = 1.6
		_wave_t = randf_range(7.0, 11.0)
	_bird_t -= delta
	if _bird_t <= 0.0 and _bird == null:
		_land_bird()


# ------------------------------------------------------------ interaction ---

func poke(at: Vector2) -> bool:
	if _leaving:
		return false
	var lp := at - global_position
	if _bird != null and at.distance_to(_bird.global_position) < 70.0:
		_shoo_bird(true)
		return true
	if SHOW_CREW and lp.distance_to(NUT_AT + Vector2(0, -20)) < 85.0:
		_say("nut_%d" % (1 + randi() % 6), NUT_AT)
		return true
	if SHOW_CREW and lp.distance_to(BOLT_AT + Vector2(0, -20)) < 85.0:
		_say("bolt_%d" % (1 + randi() % 6), BOLT_AT)
		return true
	if at.distance_to(plane.position) < 170.0:
		_start_engine()
		return true
	return false


func _start_engine() -> void:
	if _engine > 0.0:
		_engine = 3.5
		return
	_engine = 3.5
	_shock = 2.2
	_cap = 2.2
	_wave = 0.0
	Audio.play("sfx_explosion_small", 1.4, -6.0)
	Audio.start_loop("sfx_engine_loop", -12.0)
	_puff(Vector2(-14, 150))
	_puff(Vector2(16, 165))
	Juice.shake(0.2)
	Juice.haptic(30)
	if _bird != null:
		_shoo_bird(true)


func _puff(p: Vector2) -> void:
	_puffs.append({"p": p, "t": 0.0})


func _say(key: String, at: Vector2) -> void:
	if _bubble != null:
		_bubble.queue_free()
	var b := Node2D.new()
	b.position = at + Vector2(30, -190)
	b.z_index = 23
	add_child(b)
	_bubble = b
	var bg := Sprite2D.new()
	if Art.has("prop_bubble"):
		bg.texture = Art.tex("prop_bubble")
		bg.scale = Vector2(1.55, 1.05)
		b.add_child(bg)
	var ln := UIKit.label(Loc.t(key), 22, INK, 0)
	ln.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ln.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ln.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ln.size = Vector2(250, 120)
	ln.position = Vector2(-125, -66)
	b.add_child(ln)
	if b.position.x + 160.0 > _view.x * 0.5:      # keep it on screen
		b.position.x = _view.x * 0.5 - 160.0
	if b.position.x - 160.0 < -_view.x * 0.5:
		b.position.x = -_view.x * 0.5 + 160.0
	Audio.play("ui_dialog_blip", 1.1, -6.0)
	b.scale = Vector2(0.6, 0.6)
	var tw := b.create_tween()
	tw.tween_property(b, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(2.4)
	tw.tween_property(b, "modulate:a", 0.0, 0.3)
	tw.tween_callback(b.queue_free)


func _land_bird() -> void:
	if not Art.has("enemy_pigeon"):
		return
	var b := Sprite2D.new()
	_bird = b
	b.texture = Art.tex("enemy_pigeon")
	b.scale = Vector2.ONE * (64.0 / b.texture.get_size().y)
	b.z_index = 22               # above the plane (HeroPlane is z 20; the yard is -1)
	var side := -1.0 if randf() < 0.5 else 1.0
	var perch := Vector2(side * 112.0, -6.0)
	b.rotation = PI                # the art faces down; perched it faces up, like the plane
	b.position = Vector2(side * 460.0, 700.0)
	add_child(b)
	var tw := b.create_tween()
	tw.tween_property(b, "position", perch, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: Audio.play("coo", 1.6, -10.0))
	for i in 4:
		tw.tween_property(b, "rotation", PI + 0.2 * side, 0.12)
		tw.tween_property(b, "rotation", PI, 0.18)
		tw.tween_interval(0.7)
	tw.tween_callback(func() -> void:
		if SHOW_CREW and side < 0.0 and _bird == b:
			_peck_nut()
		else:
			_shoo_bird(false))


func _peck_nut() -> void:
	var b := _bird
	if b == null:
		return
	var head := NUT_AT + Vector2(0, -95)
	var tw := b.create_tween()
	tw.tween_property(b, "position", head + Vector2(0, -26), 0.5).set_trans(Tween.TRANS_SINE)
	for i in 3:
		tw.tween_property(b, "position:y", head.y - 6.0, 0.08)
		tw.tween_property(b, "position:y", head.y - 26.0, 0.12)
		tw.tween_callback(func() -> void: Audio.play("thwack", 2.2, -14.0))
	tw.tween_callback(func() -> void:
		_shock = 0.8
		_swat = 1.0
		_shoo_bird(true))


func _shoo_bird(tapped: bool) -> void:
	if _bird == null:
		return
	var b := _bird
	_bird = null
	_bird_t = randf_range(9.0, 15.0)
	if tapped:
		Audio.play("sfx_pigeon_pop", 1.3)
		Juice.burst(b.global_position, Color(0.92, 0.92, 0.95), 10, 200.0)
	var tw := b.create_tween()
	tw.tween_property(b, "position", b.position + Vector2(signf(b.position.x + 0.01) * 360.0, -1000.0), 0.9 if tapped else 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(b.queue_free)


## PLAY: both brothers board, the chocks come out, then the take-off.
func take_off(done: Callable) -> void:
	_leaving = true
	_engine = 0.0
	if _bubble != null:
		_bubble.queue_free()
	if _bird != null:
		_shoo_bird(false)
	if not SHOW_CREW:
		_climb(done)
		return
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: _bolt_in = v, 0.0, 1.0, 0.45)
	tw.tween_callback(func() -> void: Audio.play("boing", 1.2, -8.0))
	tw.tween_method(func(v: float) -> void: _chocks_out = v, 0.0, 1.0, 0.3)
	tw.tween_method(func(v: float) -> void: _nut_in = v, 0.0, 1.0, 0.45)
	tw.tween_callback(func() -> void:
		plane.empty_cockpit = false
		Audio.play("boing", 0.9, -8.0))
	tw.tween_interval(0.15)
	tw.tween_callback(func() -> void: _climb(done))


func _climb(done: Callable) -> void:
	Audio.play("sfx_baron_flyby", 1.1)
	Juice.haptic(50)
	var start := plane.position
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		plane.prop_rate = 10.0 + 40.0 * v
		plane.position = start + Vector2(sin(_t * 61.0), cos(_t * 67.0)) * 4.0 * v, 0.0, 1.0, 0.45)
	tw.tween_callback(func() -> void:
		_puff(Vector2(-20, 160))
		_puff(Vector2(20, 170))
		Juice.shake(0.25))
	tw.set_parallel(true)
	tw.tween_property(plane, "position:y", -260.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(plane, "plane_scale", _base_sc * 1.25, 0.9)
	tw.set_parallel(false)
	tw.tween_callback(done)


# ------------------------------------------------------------------- draw ---

func _draw() -> void:
	# The painting always COVERS the whole screen at one scale, never mirrored
	# (a flipped copy turned the chicken coop upside down). The parking spot
	# sits as close to the plane as the cover allows.
	# the runway painting (plane faces open sky) wins over the old yard
	var air := Art.has("bg_home_airstrip")
	var tx := Art.tex("bg_home_airstrip" if air else "bg_yard_meadow")
	var spot := SPOT_AIRSTRIP if air else SPOT
	var sc := maxf(_view.y / tx.get_size().y, _view.x / tx.get_size().x)
	var sz := tx.get_size() * sc
	var g_tl := global_position - spot * sc + Vector2(0, 10)
	g_tl.x = clampf(g_tl.x, _view.x - sz.x, 0.0)
	g_tl.y = clampf(g_tl.y, _view.y - bottom_cover - sz.y, 0.0)
	draw_texture_rect(tx, Rect2(g_tl - global_position, sz), false)
	# a soft ground shadow so the plane (wooden wing included) lifts off the floor
	var k := plane.plane_scale / 2.15 if plane != null else 1.0
	Glow.shadow(self, Vector2(16, 28) * k, 430.0 * k, 360.0 * k, 0.34)


func _sprite(ci: CanvasItem, key: String, at: Vector2, w: float, rot: float = 0.0, alpha: float = 1.0, root: Vector2 = Vector2(-1, -1)) -> void:
	var t := Art.tex(key)
	if t == null:
		return
	var k := w / t.get_size().x
	var r := t.get_size() * 0.5 if root.x < 0.0 else root
	ci.draw_set_transform(at, rot, Vector2(k, k))
	ci.draw_texture(t, -r, Color(1, 1, 1, alpha))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Props and brothers (drawn by the Crew child, above the plane).
func draw_crew(ci: CanvasItem) -> void:
	if not SHOW_CREW:
		for p in _puffs:
			var k0: float = float(p["t"]) / 1.2
			_sprite(ci, "prop_puff", p["p"] + Vector2(0, 40.0 * k0), 70.0 + 70.0 * k0, 0.0, 1.0 - k0)
		return
	# wheel chocks either side of the tail wheel; slide out at take-off
	var co := _chocks_out * 60.0
	_sprite(ci, "prop_chock_a", Vector2(-44.0 - co, 168), 40.0, 0.0, 1.0 - _chocks_out)
	_sprite(ci, "prop_chock_b", Vector2(44.0 + co, 168), 40.0, PI, 1.0 - _chocks_out)
	# the toolbox at Nut's feet, the mug on its crate by Bolt
	_sprite(ci, "prop_toolbox", NUT_AT + Vector2(-50, 100), 88.0)
	_sprite(ci, "prop_mug", BOLT_AT + Vector2(62, 120), 52.0)
	_draw_nut(ci)
	_draw_bolt(ci)
	if _spark > 0.0:
		_sprite(ci, "prop_sparks", NUT_AT + Vector2(80, -50), 70.0 * (1.0 + (0.16 - _spark) * 3.0), _t * 3.0)
	for p in _puffs:
		var k: float = float(p["t"]) / 1.2
		_sprite(ci, "prop_puff", p["p"] + Vector2(0, 40.0 * k), 70.0 + 70.0 * k, 0.0, 1.0 - k)


func _board(at: Vector2, k: float) -> Transform2D:
	# hop in an arc toward the cockpit, shrinking as they sink in
	if k < 0.0:
		return Transform2D(0.0, at)
	var p := at.lerp(Vector2(0, -20), k) + Vector2(0, -90.0 * sin(k * PI))
	var s := 1.0 - 0.7 * k
	return Transform2D(0.0, Vector2(s, s), 0.0, p)


func _draw_nut(ci: CanvasItem) -> void:
	if _nut_in >= 1.0:
		return
	var body := Art.tex("nut_body")
	# mirrored, so the spanner arm reaches toward the wing on his right
	var base := _board(NUT_AT, _nut_in) * Transform2D(0.0, Vector2(-CREW_K, CREW_K), 0.0, Vector2.ZERO)
	var bo := Vector2(-body.get_size().x * 0.5, -body.get_size().y * 0.3)
	ci.draw_set_transform_matrix(base)
	ci.draw_texture(Art.tex("nut_arm_oil"), bo + NUT_SH_R - NUT_OIL_ROOT)
	ci.draw_texture(body, bo)
	var ph := fmod(_hammer, 1.0)
	var deg := 120.0 - 50.0 * (ph / 0.2 if ph < 0.2 else 1.0 - (ph - 0.2) / 0.8)
	if _swat > 0.0:
		deg = 150.0 - 110.0 * sin(_swat * PI)
	elif _shock > 0.0 or _leaving:
		deg = 150.0
	ci.draw_set_transform_matrix(base * Transform2D(-deg_to_rad(deg), bo + NUT_SH_L))
	ci.draw_texture(Art.tex("nut_arm_wrench"), -NUT_ARM_ROOT)
	ci.draw_set_transform_matrix(base)
	var hd := Art.tex("nut_head_shock" if _shock > 0.0 else "nut_head")
	ci.draw_texture(hd, bo + NUT_NECK + Vector2(0, sin(_t * 2.0) * 2.0) - NUT_HEAD_CHIN)
	if _cap > 0.0 and Art.has("nut_cap"):
		var k := 1.0 - _cap / 2.2
		var cap := Art.tex("nut_cap")
		var cp := bo + NUT_NECK + Vector2(-40.0 * k, -150.0 - 260.0 * sin(k * PI))
		ci.draw_set_transform_matrix(base * Transform2D(k * 9.0, cp))
		ci.draw_texture(cap, -cap.get_size() * 0.5)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_bolt(ci: CanvasItem) -> void:
	if _bolt_in >= 1.0:
		return
	var body := Art.tex("bolt_body")
	var base := _board(BOLT_AT, _bolt_in) * Transform2D(0.0, Vector2(CREW_K, CREW_K), 0.0, Vector2.ZERO)
	var bo := Vector2(-body.get_size().x * 0.5, -body.get_size().y * 0.3)
	ci.draw_set_transform_matrix(base * Transform2D(-0.15 + 0.1 * sin(_t * 1.3), bo + BOLT_SH_R))
	ci.draw_texture(Art.tex("bolt_arm_hip"), -BOLT_HIP_ROOT)
	ci.draw_set_transform_matrix(base)
	ci.draw_texture(body, bo)
	if _wave > 0.0 and _shock <= 0.0:
		var wv := sin(_t * 12.0) * 0.25
		ci.draw_set_transform_matrix(base * Transform2D(wv, bo + BOLT_SH_L))
		ci.draw_texture(Art.tex("bolt_arm_wave"), -BOLT_WAVE_ROOT)
	else:
		# polishing the nose: small circles with the rag
		var a := 0.35 + 0.18 * sin(_polish * 7.0)
		ci.draw_set_transform_matrix(base * Transform2D(a, bo + BOLT_SH_L + Vector2(cos(_polish * 7.0), sin(_polish * 7.0)) * 4.0))
		ci.draw_texture(Art.tex("bolt_arm_rag"), -BOLT_RAG_ROOT)
	ci.draw_set_transform_matrix(base)
	var hd := Art.tex("bolt_head_shock" if _shock > 0.0 else "bolt_head")
	ci.draw_texture(hd, bo + BOLT_NECK + Vector2(0, sin(_t * 2.0 + 1.0) * 2.0) - BOLT_HEAD_CHIN)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


class Crew extends Node2D:
	var yard: MenuYard

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		if yard != null:
			yard.draw_crew(self)
