class_name EnemyShots
## The enemies' arsenal, the counterpart of FlightCfg.WEAPONS. Every enemy
## projectile kind has a shape the player learns, a behaviour and a fair
## warning for the dangerous ones. Enemies still call
## shoot.emit(from, vel, kind, cost); Field.add_shot reads this table.
##
## Behaviours (mode):
##  straight  flies on (vel)
##  accel     starts slow, speeds up to `max` (sniper bursts: easy to read, hard to ignore)
##  wave      flies on and swings sideways (`amp` px, `freq` per s)
##  homing    turns toward the plane (`turn` rad/s) for `life` s, then flies straight
##  boomerang flies out, slows, comes back past where it was thrown
##  lob       an arc to a ground spot: `vel` is (landing point - from). A target ring
##            marks the spot; it hurts only where it lands, in `blast` px
const KINDS := {
	"seed":      {"r": 7.0, "mode": "straight"},
	"cherry":    {"r": 8.0, "mode": "straight"},
	"feather":   {"r": 8.0, "mode": "straight"},
	"ribbon":    {"r": 9.0, "mode": "wave", "amp": 46.0, "freq": 5.0},
	"nut":       {"r": 8.0, "mode": "accel", "acc": 2.2, "max": 880.0},
	"spike":     {"r": 9.0, "mode": "straight"},
	"sock":      {"r": 12.0, "mode": "homing", "turn": 1.9, "life": 2.4},
	"boomerang": {"r": 12.0, "mode": "boomerang", "back": 0.95},
	"lid":       {"r": 38.0, "mode": "boomerang", "back": 1.3},
	"rocketgnome": {"r": 17.0, "mode": "homing", "turn": 1.35, "life": 2.6},
	"egg":       {"r": 13.0, "mode": "lob", "t": 1.15, "blast": 62.0},
	"waterbomb": {"r": 15.0, "mode": "lob", "t": 1.3, "blast": 78.0},
}

## Which enemy uses what (also the list the world bibles pick from).
##  pigeon        seed, aimed
##  gunner pigeon cherry pair (fast)
##  crow          feather fan of 3 when it pulls out of a dive
##  kite          ribbon waves, two at a time
##  bomber        water bombs lobbed where the plane is heading (3 target rings)
##  shield (lid)  spike ring of 8 when the lid flips open
##  turret        sight line 0.7 s, then a 3-nut accelerating burst
##  splitter      egg lobs at the plane
##  flock         a curtain: the whole row drops seeds at once, one gap to slip through
##  thief         sock, homing (it wants your bolts)


static func setup(sh: Dictionary) -> void:
	var d: Dictionary = KINDS.get(str(sh["kind"]), {})
	sh["mode"] = str(d.get("mode", "straight"))
	sh["age"] = 0.0
	if d.has("r"):
		sh["r"] = float(d["r"])
	match str(sh["mode"]):
		"lob":
			sh["p0"] = sh["p"]
			sh["p1"] = (sh["p"] as Vector2) + (sh["v"] as Vector2)
			sh["T"] = float(d["t"])
			sh["blast"] = float(d["blast"])
		"wave":
			sh["base"] = sh["p"]
			sh["amp"] = float(d["amp"]) * (1.0 if randf() < 0.5 else -1.0)
			sh["freq"] = float(d["freq"])
		"accel":
			sh["acc"] = float(d["acc"])
			sh["max"] = float(d["max"])
		"homing":
			sh["turn"] = float(d["turn"])
			sh["life"] = float(d["life"])
		"boomerang":
			sh["v0"] = sh["v"]
			sh["back"] = float(d["back"])


## Move one shot. Returns false when a lob lands (the caller resolves the blast).
static func step(sh: Dictionary, delta: float, plane_at: Vector2, scroll: float) -> bool:
	sh["age"] = float(sh["age"]) + delta
	var age := float(sh["age"])
	var v: Vector2 = sh["v"]
	match str(sh["mode"]):
		"lob":
			# the landing spot is on the ground, so it scrolls with the world
			sh["p1"] = (sh["p1"] as Vector2) + Vector2(0, scroll)
			sh["p0"] = (sh["p0"] as Vector2) + Vector2(0, scroll)
			var u := clampf(age / float(sh["T"]), 0.0, 1.0)
			sh["p"] = (sh["p0"] as Vector2).lerp(sh["p1"], u)
			sh["h"] = sin(u * PI)             # height of the arc (for drawing)
			return u < 1.0
		"wave":
			sh["base"] = (sh["base"] as Vector2) + v * delta
			var side := v.orthogonal().normalized()
			sh["p"] = (sh["base"] as Vector2) + side * float(sh["amp"]) * sin(age * float(sh["freq"]))
		"accel":
			var sp := minf(v.length() * (1.0 + float(sh["acc"]) * delta), float(sh["max"]))
			v = v.normalized() * sp
			sh["v"] = v
			sh["p"] = (sh["p"] as Vector2) + v * delta
		"homing":
			if age < float(sh["life"]):
				var want := (plane_at - (sh["p"] as Vector2)).angle()
				var a := rotate_toward(v.angle(), want, float(sh["turn"]) * delta)
				v = Vector2.from_angle(a) * v.length()
				sh["v"] = v
			sh["p"] = (sh["p"] as Vector2) + v * delta
		"boomerang":
			var v0: Vector2 = sh["v0"]
			# out, slow down, then come back the same way
			v = v0 * cos(clampf(age / float(sh["back"]), 0.0, 2.0) * PI * 0.5 * 1.15)
			sh["v"] = v
			sh["p"] = (sh["p"] as Vector2) + v * delta
		_:
			sh["p"] = (sh["p"] as Vector2) + v * delta
	return true


## Does this shot hurt the plane where it is now? (Lobs only when they land.)
static func airborne_hit(sh: Dictionary) -> bool:
	return str(sh.get("mode", "straight")) != "lob"
