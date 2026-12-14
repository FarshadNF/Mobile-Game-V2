class_name SquadGate
extends SquadThing
## A math gate: +N, -N, xN, /N. Gates come in rows; flying through one applies
## its operation to the squad and disables its siblings.
## Shooting a +/- gate raises its value (a "-8" can be shot up into a "+3").

var op := "+"            # "+", "-", "x", "/", "?" (mystery: revealed on pass)
var hidden_op := ""
var hidden_value := 0
var value := 5
var width := 300.0
var height := 120.0
var row_id := 0
var used := false
var _acc := 0.0
var _pulse := 0.0
var step_dmg := 10.0       # damage needed for +1 (set by the level plan)
var cap := 99              # shooting can't push a "+" gate past this


func setup(p_op: String, p_value: int, p_width: float, p_row: int, p_step_dmg: float = 10.0) -> void:
	kind = "gate"
	op = p_op
	value = p_value
	step_dmg = maxf(1.0, p_step_dmg)
	cap = (p_value + maxi(3, p_value / 2)) if op == "+" else 3
	width = p_width
	row_id = p_row
	shootable = op == "+" or op == "-"
	z_index = 5
	if op == "?":
		# a gamble: usually great, sometimes awful
		var r := randf()
		if r < 0.30:
			hidden_op = "x"
			hidden_value = 3
		elif r < 0.60:
			hidden_op = "+"
			hidden_value = maxi(10, p_value * 2)
		elif r < 0.82:
			hidden_op = "-"
			hidden_value = maxi(5, p_value)
		else:
			hidden_op = "/"
			hidden_value = 2


func reveal() -> void:
	if op == "?":
		op = hidden_op
		value = hidden_value


func good() -> bool:
	return op == "+" or op == "x"


func mystery() -> bool:
	return op == "?"


func apply(n: int) -> int:
	match op:
		"+": return n + value
		"-": return maxi(0, n - value)
		"x": return n * value
		"/": return int(floor(float(n) / float(maxi(value, 1))))
	return n


func label() -> String:
	if op == "?":
		return "?"
	var sym: String = {"+": "+", "-": "-", "x": "×", "/": "÷"}[op]
	return sym + Loc.num(value)


func hit_test(p: Vector2) -> bool:
	if used or not shootable:
		return false
	var lp := p - global_position
	return absf(lp.x) < width * 0.5 and absf(lp.y) < height * 0.5


func hit(dmg: float) -> bool:
	if op == "+" and value >= cap:
		return true
	_acc += dmg
	if _acc >= step_dmg:
		_acc -= step_dmg
		_pulse = 1.0
		if op == "+":
			value = mini(value + 1, cap)
		elif op == "-":
			value -= 1
			if value <= 0:
				op = "+"
				value = 1
				Audio.play("gate_good", 1.3, -6.0)
	return true


func extent() -> Vector2:
	return Vector2(width * 0.5, height * 0.5)


func _process(delta: float) -> void:
	super(delta)
	_pulse = maxf(0.0, _pulse - delta * 5.0)


func _draw() -> void:
	var col := Color(0.25, 0.62, 1.0) if good() else Color(1.0, 0.30, 0.36)
	if op == "?":
		col = Color.from_hsv(fmod(t * 0.4, 1.0), 0.55, 1.0)
	var a := 0.30 if used else 0.62
	var r := Rect2(-width * 0.5 + 6, -height * 0.5, width - 12, height)
	var sc := 1.0 + 0.06 * _pulse
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sc, sc))
	round_rect(r, Color(col.r, col.g, col.b, a), 22, Color(1, 1, 1, 0.9 if not used else 0.3), 5)
	# shimmering stripes
	for i in 3:
		var x := fmod(t * 90.0 + float(i) * width / 3.0, width - 40.0) - width * 0.5 + 20.0
		draw_line(Vector2(x, -height * 0.5 + 8), Vector2(x + 26, height * 0.5 - 8), Color(1, 1, 1, 0.12 * (1.0 - float(used))), 10.0)
	# posts
	for s: float in [-1.0, 1.0]:
		var px := s * (width * 0.5 - 6)
		draw_rect(Rect2(px - 7, -height * 0.5 - 10, 14, height + 20), INK)
		draw_rect(Rect2(px - 4, -height * 0.5 - 7, 8, height + 14), col.lightened(0.3))
	text(label(), Vector2(0, 0), 64, Color(1, 1, 1, 1.0 if not used else 0.5))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
