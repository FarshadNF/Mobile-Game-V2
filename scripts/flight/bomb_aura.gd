class_name BombAura
extends Node2D
## Popcorn kernels orbit the plane while a bomb is ready (one per bomb). It
## says "you can pop now" without covering the screen. Also draws the shock
## ring when a bomb goes off.

var plane: HeroPlane
var bombs := 0
var t := 0.0
var _ring := -1.0          # 0..1 while the blast ring expands
var _ring_at := Vector2.ZERO


func _ready() -> void:
	z_index = 21


func blast(at: Vector2) -> void:
	_ring = 0.0
	_ring_at = at


func _process(delta: float) -> void:
	t += delta
	if _ring >= 0.0:
		_ring += delta / 0.55
		if _ring >= 1.0:
			_ring = -1.0
	queue_redraw()


func _draw() -> void:
	if _ring >= 0.0:
		var e := 1.0 - pow(1.0 - _ring, 3.0)
		var rr := 40.0 + 1100.0 * e
		Glow.halo(self, _ring_at, rr * 0.6, Color(1.0, 0.95, 0.75, 0.5 * (1.0 - _ring)))
		draw_arc(_ring_at, rr, 0.0, TAU, 96, Color(1.0, 0.98, 0.85, 0.9 * (1.0 - _ring)), 26.0 * (1.0 - _ring) + 4.0, true)
		draw_arc(_ring_at, rr * 0.82, 0.0, TAU, 96, Color(1.0, 0.75, 0.3, 0.6 * (1.0 - _ring)), 10.0, true)
	if plane == null or not is_instance_valid(plane) or bombs <= 0 or plane.crashed:
		return
	var c := plane.position
	var pulse := 0.5 + 0.5 * sin(t * 4.0)
	draw_arc(c, 96.0, 0.0, TAU, 64, Color(1.0, 0.92, 0.6, 0.18 + 0.14 * pulse), 3.0, true)
	for i in bombs:
		var a := t * 1.8 + TAU * float(i) / float(bombs)
		var p := c + Vector2(cos(a), sin(a) * 0.82) * 96.0
		Glow.halo(self, p, 30.0, Color(1.0, 0.85, 0.4, 0.55))
		_kernel(p, a)


## A popped kernel: white puffs on a little golden core.
func _kernel(p: Vector2, a: float) -> void:
	var ink := Color(0.17, 0.13, 0.21)
	for k in 4:
		var o := Vector2(cos(a * 2.0 + k * 1.7), sin(a * 2.0 + k * 1.7)) * 6.0
		draw_circle(p + o, 9.5, ink)
	for k in 4:
		var o := Vector2(cos(a * 2.0 + k * 1.7), sin(a * 2.0 + k * 1.7)) * 6.0
		draw_circle(p + o, 7.5, Color(1.0, 0.98, 0.9))
	draw_circle(p + Vector2(1, 2), 4.0, Color(1.0, 0.78, 0.3))
