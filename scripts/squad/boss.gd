class_name SquadBoss
extends SquadThing
## THE KING OF PIGEONS. Hovers at the top, sways, and drops eggs on the squad.
## Huge HP bar; the squad's combined pie power takes it down.

signal drop_egg(at: Vector2)
signal defeated()

var hp := 500.0
var max_hp := 500.0
var egg_interval := 1.6
var eggs_per_drop := 2
var target_y := 250.0
var _egg_t := 1.2
var _enter := 0.0
var _hurt := 0.0
var view_w := 720.0


func setup(p_hp: float, level: int, p_view_w: float) -> void:
	kind = "boss"
	hp = p_hp
	max_hp = p_hp
	view_w = p_view_w
	egg_interval = maxf(0.8, 2.0 - 0.06 * float(level))
	eggs_per_drop = mini(1 + level / 3, 5)
	z_index = 12


func extent() -> Vector2:
	return Vector2(120, 80)


func hit_test(p: Vector2) -> bool:
	if not alive:
		return false
	var lp := p - global_position
	return absf(lp.x) < 130.0 and absf(lp.y) < 90.0


func hit(dmg: float) -> bool:
	if not alive:
		return false
	hp -= dmg
	hit_flash = 1.0
	_hurt = 0.4
	if hp <= 0.0:
		hp = 0.0
		alive = false
		defeated.emit()
	return true


func _process(delta: float) -> void:
	super(delta)
	_hurt = maxf(0.0, _hurt - delta)
	if not alive:
		rotation += delta * 4.0
		scale = scale.move_toward(Vector2.ZERO, delta * 1.2)
		position.y += delta * 120.0
		if scale.x <= 0.05:
			queue_free()
		return
	_enter = minf(1.0, _enter + delta * 0.6)
	position.y = lerpf(-200.0, target_y, ease(_enter, 0.4))
	position.x = view_w * 0.5 + sin(t * 0.9) * (view_w * 0.30)
	if _enter >= 1.0:
		_egg_t -= delta
		if _egg_t <= 0.0:
			_egg_t = egg_interval
			for i in eggs_per_drop:
				drop_egg.emit(global_position + Vector2(randf_range(-110.0, 110.0), 70.0))


func _draw() -> void:
	var flap := sin(t * 7.0)
	var body := Color(0.66, 0.70, 0.82).lerp(Color(1, 1, 1), hit_flash * 0.6)
	var wing := Color(0.50, 0.55, 0.70).lerp(Color(1, 1, 1), hit_flash * 0.4)
	# wings
	for s: float in [-1.0, 1.0]:
		var span := 150.0 + flap * 20.0
		var w := PackedVector2Array([Vector2(30 * s, -30), Vector2(span * s, -60 + flap * 25.0),
			Vector2((span - 20) * s, -10 + flap * 10.0), Vector2((span - 50) * s, 20), Vector2(30 * s, 30)])
		poly(w, wing, 4.0)
		for k in 3:
			var fx := (span - 30.0 - k * 25.0) * s
			draw_line(Vector2(fx, -40 + flap * 20.0 + k * 10.0), Vector2(fx - 10 * s, 0), Color(INK, 0.4), 3.0)
	# tail
	poly(PackedVector2Array([Vector2(-26, -60), Vector2(26, -60), Vector2(36, -100), Vector2(-36, -100)]), wing, 4.0)
	# body
	poly(ell(0, 0, 58, 72, 22), body, 4.0)
	draw_circle(Vector2(0, 36), 40.0, Color(0.42, 0.65, 0.58))
	# head (looking down at you)
	poly(ell(0, 58, 42, 38, 20), body, 4.0)
	# crown
	var crown := PackedVector2Array([Vector2(-28, 30), Vector2(-28, 6), Vector2(-14, 20), Vector2(0, 0),
		Vector2(14, 20), Vector2(28, 6), Vector2(28, 30)])
	poly(crown, Color(1.0, 0.82, 0.2), 3.0)
	draw_circle(Vector2(0, 18), 5.0, Color(1.0, 0.3, 0.4))
	# angry eyes
	for s: float in [-1.0, 1.0]:
		var e := Vector2(16 * s, 60)
		draw_circle(e, 11.0, INK)
		draw_circle(e, 9.0, Color(1.0, 0.95, 0.75))
		draw_circle(e + Vector2(0, 2), 4.5 if _hurt <= 0.0 else 2.5, INK)
		draw_line(e + Vector2(-12 * s, -14), e + Vector2(6 * s, -8), INK, 5.0, true)
	# beak
	poly(PackedVector2Array([Vector2(-12, 78), Vector2(12, 78), Vector2(0, 104)]), Color(1.0, 0.62, 0.18), 3.0)
