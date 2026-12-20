class_name FlightSupply
extends SquadThing
## A supply crate on a patched parachute. Shoot it open: it drops a weapon,
## a power cog, a helper drone or a popcorn bomb. Drifts down with the world.

signal opened(at: Vector2, loot: String)

var loot := "weapon:springs"
var hp := 3.0
var _sway := 0.0


func setup(p_loot: String, p_hp: float) -> void:
	Glow.add_layer(self, func(l: CanvasItem) -> void:
		Glow.halo(l, Vector2(0, 8), 112.0 + 10.0 * sin(t * 4.0), Color(PickupLayer.color_of(loot).lerp(Color(1, 0.85, 0.4), 0.5), 0.6)))
	loot = p_loot
	hp = p_hp
	kind = "supply"
	z_index = 9
	_sway = randf() * TAU


func _process(delta: float) -> void:
	super(delta)
	position.x += sin(t * 1.3 + _sway) * 24.0 * delta


func hit_test(p: Vector2) -> bool:
	return alive and absf(p.x - position.x) < 44.0 and absf(p.y - position.y) < 60.0


func hit(dmg: float) -> bool:
	if not alive:
		return false
	hp -= dmg
	hit_flash = 1.0
	if hp <= 0.0:
		alive = false
		opened.emit(position, loot)
		queue_free()
	return true


func extent() -> Vector2:
	return Vector2(-999, -999)    # harmless to touch


func _draw() -> void:
	Glow.shadow(self, Vector2(22, 70), 120.0, 40.0, 0.3)
	var sw := sin(t * 1.3 + _sway) * 0.12
	if Art.has("supply_crate"):
		Art.draw_xf(self, "supply_crate", Transform2D(sw, Vector2(0, -10)), 120.0, Color(1, 0.75, 0.75) if hit_flash > 0.5 else Color.WHITE)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var lc0 := PickupLayer.color_of(loot)
		draw_circle(Vector2(0, 26), 12.0, INK)
		draw_circle(Vector2(0, 26), 9.0, lc0)
		return
	draw_set_transform(Vector2.ZERO, sw, Vector2.ONE)
	# parachute
	var chute := PackedVector2Array()
	for i in 13:
		var a := PI + PI * float(i) / 12.0
		chute.append(Vector2(cos(a) * 48.0, -40.0 + sin(a) * 30.0))
	poly(chute, Color(0.95, 0.9, 0.78), 3.0)
	for i in 3:
		draw_line(Vector2(-40 + i * 40, -40), Vector2(-40 + i * 40, -66 + absf(i - 1) * 8.0), Color(0.78, 0.33, 0.24), 6.0)
	for x: float in [-40.0, 0.0, 40.0]:
		draw_line(Vector2(x, -40), Vector2(x * 0.4, -2), Color(0.3, 0.25, 0.2), 2.0)
	# crate
	var c := Color(0.62, 0.42, 0.24).lerp(Color.WHITE, hit_flash * 0.5)
	poly(PackedVector2Array([Vector2(-26, -4), Vector2(26, -4), Vector2(26, 40), Vector2(-26, 40)]), c, 3.0)
	draw_line(Vector2(-26, -4), Vector2(26, 40), Color(0.42, 0.28, 0.15), 3.0)
	draw_line(Vector2(26, -4), Vector2(-26, 40), Color(0.42, 0.28, 0.15), 3.0)
	var lc := PickupLayer.color_of(loot)
	draw_circle(Vector2(0, 18), 13.0, INK)
	draw_circle(Vector2(0, 18), 10.0, lc)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
