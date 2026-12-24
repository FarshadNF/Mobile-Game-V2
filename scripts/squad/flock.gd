class_name PigeonFlock
extends SquadThing
## A gang of pigeons. The number is how many. Every pie hit shooes some away;
## whatever reaches the squad trades 1 pigeon for 1 plane (squad battle).

var count := 10
var hp_each := 1.0
var _dmg := 0.0
var _slots: Array = []
var sway_amp := 0.0
var base_x := 0.0
var clashing := false
var _pop := 0.0
signal shooed(n: int, at: Vector2)
signal shoot(from: Vector2, vel: Vector2, kind: String, cost: int)

## Gunner gangs spit sunflower seeds at the squad (1 plane per seed).
var gun_interval := 0.0
var target: Node2D
var _gun_t := 1.0


func setup(p_count: int, p_hp: float, p_sway: float = 0.0) -> void:
	kind = "flock"
	count = p_count
	hp_each = p_hp
	sway_amp = p_sway
	z_index = 8
	_layout()


func _ready() -> void:
	base_x = position.x


## Birds fly in symmetric V formations (head down, toward the player): a
## leader in front when the count is odd, then pairs further back on both
## arms; more than 5 pairs start a second V behind the first.
func _layout() -> void:
	_slots.clear()
	_arm.clear()
	var n := mini(count, 30)
	var vee := 0
	while n > 0:
		var y0 := -float(vee) * 130.0
		if n % 2 == 1:
			_slots.append(Vector2(0, y0))
			_arm.append(0)
			n -= 1
		var a := 1
		while n >= 2 and a <= 5:
			var x := float(a) * 46.0 - (23.0 if _slots.size() % 2 == 0 and a == 1 and n % 2 == 0 and vee > 0 else 0.0)
			_slots.append(Vector2(-x, y0 - float(a) * 30.0))
			_slots.append(Vector2(x, y0 - float(a) * 30.0))
			_arm.append(a)
			_arm.append(a)
			n -= 2
			a += 1
		vee += 1
	# centre the formation on the node
	var mid := 0.0
	for sl in _slots:
		mid += (sl as Vector2).y
	mid /= maxf(1.0, float(_slots.size()))
	_rad = 0.0
	for i in _slots.size():
		_slots[i] = (_slots[i] as Vector2) - Vector2(0, mid)
		_rad = maxf(_rad, (_slots[i] as Vector2).length())


var _arm: Array = []           # how far back on its V each bird is (for the wave of wing beats)
var _rad := 40.0


func radius() -> float:
	return _rad + 36.0


func extent() -> Vector2:
	var r := radius()
	return Vector2(r, r * 0.8)


func hit_test(p: Vector2) -> bool:
	return alive and p.distance_to(global_position) < radius()


func hit(dmg: float) -> bool:
	_dmg += dmg
	hit_flash = 1.0
	var gone := int(floor(_dmg / hp_each))
	if gone > 0:
		_dmg -= float(gone) * hp_each
		remove(gone)
	return true


func remove(n: int) -> void:
	var real := mini(n, count)
	if real <= 0:
		return
	count -= real
	_pop = 1.0
	shooed.emit(real, global_position)
	if count <= 0:
		alive = false
		queue_free()
	elif count < 30:
		_layout()


var _volleys := 0


func _process(delta: float) -> void:
	super(delta)
	_pop = maxf(0.0, _pop - delta * 6.0)
	if gun_interval > 0.0 and target != null and alive and position.y > 60.0 \
			and position.y < target.position.y - 160.0:
		_gun_t -= delta
		if _gun_t <= 0.0:
			_gun_t = gun_interval * randf_range(0.8, 1.2)
			_volleys += 1
			if _slots.size() >= 6 and _volleys % 3 == 0:
				# CURTAIN: the whole flock drops seeds at once, slowly, with one
				# clear gap (always on the side away from the flock's edge)
				var gap_x: float = (_slots[randi() % _slots.size()] as Vector2).x
				for sl in _slots:
					var sp := sl as Vector2
					if absf(sp.x - gap_x) < 44.0:
						continue
					shoot.emit(global_position + sp, Vector2(0, 300), "seed", 1)
				_gun_t += gun_interval * 0.8
			else:
				var from := global_position + (_slots[randi() % maxi(_slots.size(), 1)] as Vector2 if not _slots.is_empty() else Vector2.ZERO)
				var dir := (target.global_position + Vector2(randf_range(-40, 40), 0) - from).normalized()
				shoot.emit(from, dir * 520.0, "seed", 1)
	if sway_amp > 0.0 and not clashing:
		position.x = base_x + sin(t * 1.6) * sway_amp


func _draw() -> void:
	var flap := sin(t * 16.0)
	# the whole V bobs as one, so the shape stays clean and symmetric
	var bob := Vector2(0, sin(t * 2.4) * 4.0)
	for i in _slots.size():
		var p: Vector2 = (_slots[i] as Vector2) + bob
		Glow.shadow(self, p + Vector2(14, 34), 66.0, 26.0, 0.34)
		var pkey := SquadThing.bird_key(gun_interval > 0.0)
		if Art.has(pkey + "_f1"):
			# wing beats ripple from the leader back along both arms, mirrored
			var arm: int = _arm[i] if i < _arm.size() else 0
			Art.draw_centered(self, "%s_f%d" % [pkey, SquadThing.flap_frame(t * 10.0 - float(arm) * 0.7)], p, 84.0, 0.0,
				Color(1.0 + 0.7 * hit_flash, 1.0 + 0.7 * hit_flash, 1.0 + 0.7 * hit_flash))
			continue
		if Art.has(pkey):
			var f := flap * (1.0 if i % 2 == 0 else -1.0)
			Art.draw_centered(self, pkey, p, 78.0, 0.0,
				Color(1.0 + 0.7 * hit_flash, 1.0 + 0.7 * hit_flash, 1.0 + 0.7 * hit_flash), 0.86 + 0.14 * f)
			continue
		draw_set_transform(p, 0.0, Vector2(1.5, 1.5))
		_pigeon(Vector2.ZERO, flap * (1.0 if i % 2 == 0 else -1.0))
	if hero_mode:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var sc := 1.0 + 0.25 * _pop
	draw_set_transform(Vector2(0, -radius() - 20), 0.0, Vector2(sc, sc))
	# red badge so the enemy count reads instantly
	var s := Loc.num(count)
	var f := UIKit.font()
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x
	round_rect(Rect2(-w * 0.5 - 22, -32, w + 44, 62), Color(0.85, 0.2, 0.28, 0.92), 30, Color(1, 1, 1, 0.9), 3)
	text(s, Vector2(0, 0), 50, Color(1, 1, 1))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _pigeon(p: Vector2, flap: float) -> void:
	# top-down pigeon flying DOWN toward the squad (head at +y)
	var body := Color(0.70, 0.74, 0.84).lerp(Color(1, 1, 1), hit_flash * 0.6)
	var wing := Color(0.55, 0.60, 0.72)
	var span := 20.0 + flap * 5.0
	poly(PackedVector2Array([p + Vector2(-4, -2), p + Vector2(-span, -6 + flap * 3.0), p + Vector2(-span + 6, 4), p + Vector2(-4, 6)]), wing, 2.0)
	poly(PackedVector2Array([p + Vector2(4, -2), p + Vector2(span, -6 + flap * 3.0), p + Vector2(span - 6, 4), p + Vector2(4, 6)]), wing, 2.0)
	poly(ell(p.x, p.y, 7, 11, 12), body, 2.0)
	draw_circle(p + Vector2(0, 10), 6.0, Color(0.45, 0.62, 0.55))   # green neck sheen
	draw_circle(p + Vector2(0, 13), 5.0, body)
	draw_circle(p + Vector2(-2.5, 14), 1.6, INK)
	draw_circle(p + Vector2(2.5, 14), 1.6, INK)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-2, 17), p + Vector2(2, 17), p + Vector2(0, 21)]), Color(1.0, 0.62, 0.2))
	if gun_interval > 0.0:   # gunner gang: red bandana
		draw_line(p + Vector2(-6, 9), p + Vector2(6, 9), Color(0.9, 0.15, 0.2), 3.0)
		draw_line(p + Vector2(-6, 9), p + Vector2(-10, 5), Color(0.9, 0.15, 0.2), 2.0)
	# angry eyebrows
	draw_line(p + Vector2(-4.5, 11.5), p + Vector2(-1, 12.8), INK, 1.4)
	draw_line(p + Vector2(4.5, 11.5), p + Vector2(1, 12.8), INK, 1.4)
