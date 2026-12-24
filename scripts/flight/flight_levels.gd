class_name FlightLevels
## Builds a level (wave plan) for any global level number, deterministically.
##
## A level is DATA: {"events": [...], "len": px, "boss": kind or "", "phase2": bool,
## "u": hp unit, "new": type introduced here}. Events use the wave-module types
## that flight.gd knows how to spawn. World 1's teaching order (which type is new
## on which level, boss slots, special formats) comes from the curated table
## below (first drafted in gpt_out/world1_levels.json, then densified here).

## When each module type may first appear (global level).
const UNLOCK := {
	"flock": 1, "coins": 1, "swoop": 1, "squad": 2, "swoop_gun": 3, "dive": 3, "loop": 6, "flock_pair": 2, "gunner": 2, "cow": 7, "crow": 3, "sway": 3,
	"wrench": 3, "wall": 6, "chest": 10, "kite": 5, "slippers": 11, "bomber": 9,
	"ufo": 29, "storm": 53,
	# variety archetypes (each asks for a different skill): see foe.gd
	"shield": 13, "ambush": 14, "turret": 15, "snake": 17, "thief": 26, "mine": 28, "splitter": 31,
}
## Which type each World-1 level introduces (shown with a "NEW!" banner).
## Chapters of 4: levels 1-3 teach, level 4 is the LIEUTENANT of that family.
const NEW_AT := {1: "flock", 2: "squad", 3: "crow", 5: "kite", 6: "wall", 7: "cow", 9: "bomber", 10: "chest", 11: "slippers"}
## New archetypes are taught on these GLOBAL levels (any world).
const NEW_AT_GLOBAL := {13: "shield", 14: "ambush", 15: "turret", 17: "snake", 26: "thief", 28: "mine", 31: "splitter"}
## Every non-boss level has a STYLE so neighbouring levels feel different.
## Each style scales the module weights (missing key = 1.0) and the wave size.
const STYLE_CYCLE := ["mixed", "swarm", "heavy", "mixed", "ambush", "gauntlet"]
const STYLES := {
	"mixed": {"size": 1.0},
	"swarm": {"size": 1.25, "flock": 2.0, "swoop": 1.8, "flock_pair": 1.6, "squad": 0.5, "shield": 0.3, "turret": 0.4, "splitter": 0.5, "mine": 0.4},
	"heavy": {"size": 0.85, "squad": 1.6, "shield": 2.6, "turret": 2.6, "splitter": 2.2, "bomber": 1.6, "flock": 0.5, "swoop": 0.6},
	"ambush": {"size": 1.0, "swoop": 2.2, "thief": 2.5, "crow": 1.6, "squad": 1.2, "wall": 0.4},
	"gauntlet": {"size": 0.95, "wall": 2.6, "mine": 3.0, "kite": 2.0, "slippers": 1.8, "cow": 1.4, "turret": 1.4, "squad": 0.7},
}
## Boss slots inside every world (index 1..24) -> role
const BOSS_SLOTS := {4: "lt", 8: "lt", 12: "lt", 16: "lt", 20: "lt", 24: "world"}
## World bosses (level 24 of each world).
const WORLD_BOSS := {1: "mama", 2: "king", 3: "storm", 4: "storm", 5: "king", 6: "mother"}
## Each world's 5 LIEUTENANTS (levels 4, 8, 12, 16, 20): the leader of the
## enemy family taught in that chapter. One not built yet (no art) falls back
## to the King Pigeon so the level still has a fight.
## Worlds 2-6 bring the five back in a new order (stronger, faster) until their
## own lieutenants are painted, so no world repeats one fight five times.
const LIEUTENANTS := {
	1: ["coo", "scarecrow", "hotair", "lid", "gnome"],
	2: ["scarecrow", "lid", "coo", "gnome", "hotair"],
	3: ["hotair", "gnome", "lid", "coo", "scarecrow"],
	4: ["lid", "coo", "gnome", "hotair", "king"],
	5: ["gnome", "hotair", "scarecrow", "lid", "coo"],
	6: ["coo", "lid", "hotair", "scarecrow", "gnome"],
}

## Weight of each module when picking at random (only unlocked ones count).
const WEIGHTS := {
	"flock": 3.5, "swoop": 3.0, "squad": 3.5, "flock_pair": 2.5, "gunner": 3.0, "crow": 2.2, "wall": 1.4, "kite": 1.2,
	"slippers": 1.3, "bomber": 1.0, "cow": 0.7, "ufo": 0.8, "storm": 0.6,
	"shield": 1.6, "turret": 1.7, "thief": 0.9, "mine": 1.1, "splitter": 1.2,
}
const HEAVY := ["squad", "wall", "kite", "bomber", "chest", "ufo", "storm", "turret", "splitter", "shield"]


static func style_of(lv: int) -> String:
	var idx := FlightCfg.index_in_world(lv)
	if lv <= 4:
		return "mixed"            # the first levels teach, no twists yet
	return str(STYLE_CYCLE[(idx - 1 + FlightCfg.world_of(lv)) % STYLE_CYCLE.size()])


static func unlocked(kind: String, lv: int) -> bool:
	return lv >= int(UNLOCK.get(kind, 999))


static func hp_unit(lv: int) -> float:
	var idx := FlightCfg.index_in_world(lv)
	var saw: float = FlightCfg.SAW[(idx - 1) % 6]
	# x1.5: the player's in-level power (cogs, weapons) averages ~1.5x base DPS
	return 1.5 * FlightCfg.gun_mult(int(floor(FlightCfg.expected_gun(lv)))) * saw * (1.0 + 0.03 * float(lv - 1))


static func make(lv: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = lv * 7919 + 101
	var w := FlightCfg.world_of(lv)
	var idx := FlightCfg.index_in_world(lv)
	var u := hp_unit(lv)
	var saw: float = FlightCfg.SAW[(idx - 1) % 6]
	var role: String = BOSS_SLOTS.get(idx, "")
	var boss := ""
	if role == "lt":
		var lts: Array = LIEUTENANTS.get(w, [])
		var want := str(lts[idx / 4 - 1]) if lts.size() >= idx / 4 else ""
		boss = want if SquadBoss.ready(want) else "king"
	elif role != "":
		boss = str(WORLD_BOSS.get(w, "king"))
	# level length: ~55 s on level 1 growing to ~100 s; boss levels are shorter
	# (sim: 82 s at level 1 to ~110 s; longer levels are less fun, not more)
	var secs := 78.0 + 30.0 * float(idx - 1) / 23.0 + 2.0 * float(w - 1)
	if boss != "":
		secs *= 0.6
	var scroll := scroll_for(lv)
	var length := secs * scroll
	var new_type: String = NEW_AT.get(idx, "") if w == 1 else ""
	if NEW_AT_GLOBAL.has(lv):
		new_type = str(NEW_AT_GLOBAL[lv])
	var style := style_of(lv) if boss == "" else "mixed"
	var sty: Dictionary = STYLES[style]
	var events: Array = []
	var at := 520.0
	var k := 0
	var since_breather := 0
	var used_chest := false
	var wrench_at := -1.0
	# supply crates: a new weapon to try ~25% in, more loot ~60% in
	var supplies := [0.22, 0.6] if lv > 1 else [0.3]
	var weapons: Array = FlightCfg.WEAPON_ORDER.duplicate()
	# guns unlock by level (FlightCfg.GUN_UNLOCK); a new gun is offered first for a few levels
	var avail: Array = []
	for gw in FlightCfg.WEAPON_ORDER:
		if lv >= int(FlightCfg.GUN_UNLOCK[gw]):
			avail.append(gw)
	var newest: String = avail[-1]
	var fresh := lv - int(FlightCfg.GUN_UNLOCK[newest]) < 5
	var first_loot := "weapon:" + (newest if fresh or (lv < 12 and rng.randf() < 0.5) else str(avail[1 + rng.randi() % (avail.size() - 1)]))
	var loot_list := [first_loot, ["power", "drone", "bomb", "weapon:" + str(avail[rng.randi() % avail.size()])][rng.randi() % 4]]
	if unlocked("wrench", lv) and rng.randf() < 0.6:
		wrench_at = length * rng.randf_range(0.55, 0.8)
	# intensity grows through the level: calm start, busy end
	while at < length:
		var prog := at / length
		var ev: Dictionary
		if new_type != "" and k == 1:
			ev = _module(new_type, lv, u, saw, prog, rng)   # teach it ALONE
			ev["teach"] = true
			ev["teach_key"] = new_type
		elif since_breather >= 3 + rng.randi() % 2:
			ev = {"type": "coins", "pattern": "zigzag" if rng.randf() < 0.5 else "line"}
			since_breather = 0
		elif not used_chest and unlocked("chest", lv) and prog > 0.4 and rng.randf() < 0.18:
			ev = {"type": "chest", "hp": 9.0 * u, "guard": 4 + idx / 4, "ghp": 1.5 * u, "reward": 18 + 2 * lv}
			used_chest = true
		else:
			ev = _module(_pick(lv, rng, sty), lv, u, saw, prog, rng, float(sty.get("size", 1.0)))
			since_breather += 1
		ev["at"] = at
		events.append(ev)
		for si in supplies.size():
			var frac: float = supplies[si]
			if frac >= 0.0 and at >= length * frac:
				events.append({"type": "supply", "at": at + 160.0, "loot": loot_list[mini(si, loot_list.size() - 1)], "hp": 3.0 * u})
				supplies[si] = -1.0
		if wrench_at > 0.0 and at >= wrench_at:
			events.append({"type": "wrench", "at": at + 220.0})
			wrench_at = -1.0
		var gap := 470.0 - 90.0 * prog
		if HEAVY.has(str(ev["type"])) or bool(ev.get("teach", false)):
			gap += 260.0
		elif str(ev["type"]) == "coins":
			gap -= 80.0
		at += gap * rng.randf_range(0.9, 1.15)
		k += 1
	return {
		"level": lv, "world": w, "index": idx, "events": events, "len": at + 300.0,
		"boss": boss, "role": role, "phase2": true, "u": u,
		"new": new_type, "scroll": scroll, "style": style,
	}


static func scroll_for(lv: int) -> float:
	return minf(FlightCfg.SCROLL + FlightCfg.SCROLL_GROWTH * float(lv - 1), FlightCfg.SCROLL_MAX)


static func _pick(lv: int, rng: RandomNumberGenerator, sty: Dictionary = {}) -> String:
	var total := 0.0
	for key in WEIGHTS:
		if unlocked(key, lv):
			total += float(WEIGHTS[key]) * float(sty.get(key, 1.0))
	var r := rng.randf() * total
	for key in WEIGHTS:
		if not unlocked(key, lv):
			continue
		r -= float(WEIGHTS[key]) * float(sty.get(key, 1.0))
		if r <= 0.0:
			return key
	return "flock"


static func _module(kind: String, lv: int, u: float, saw: float, prog: float, rng: RandomNumberGenerator, size: float = 1.0) -> Dictionary:
	var idx := FlightCfg.index_in_world(lv)
	var grow := (1.0 + 0.35 * prog + 0.06 * float(idx) + 0.1 * float(FlightCfg.world_of(lv) - 1)) * size        # bigger waves later in level & world
	match kind:
		"flock":
			var sway := unlocked("sway", lv) and rng.randf() < 0.4
			return {"type": "flock", "count": clampi(int(round((3.0 + 3.0 * saw) * grow)), 3, 16), "hp": 1.5 * u, "sway": sway}
		"swoop":
			var paths := ["sweep_l", "sweep_r"]
			if unlocked("dive", lv):
				paths.append("dive")
			if unlocked("loop", lv):
				paths.append_array(["loop_l", "loop_r"])
			if unlocked("ambush", lv):
				paths.append_array(["ambush_l", "ambush_r"])
			if unlocked("snake", lv):
				paths.append("snake")
			return {"type": "swoop", "path": paths[rng.randi() % paths.size()], "n": clampi(int(round(4.0 * grow)), 4, 9),
				"hp": 1.3 * u, "gun": maxf(1.0, 2.0 - 0.04 * float(lv)) if unlocked("swoop_gun", lv) and rng.randf() < 0.35 + 0.02 * float(lv) else 0.0,
				"speed": 1.0 + 0.004 * float(lv)}
		"squad":
			var w := FlightCfg.world_of(lv)
			var shapes := ["line", "v", "arc"]
			if lv >= 8:
				shapes.append("rows")
			var lead := "aim"
			if lv >= 4:
				lead = "spread3"
			if w >= 3 and rng.randf() < 0.5:
				lead = "ring"
			return {"type": "squad", "n": clampi(int(round(3.5 * grow)), 4, 8), "hp": 1.4 * u,
				"shape": shapes[rng.randi() % shapes.size()], "y": rng.randf_range(230.0, 340.0),
				"hold": clampf(8.0 + 0.1 * float(lv), 8.0, 12.0), "gun": clampf(2.2 - 0.04 * float(lv), 1.0, 2.2),
				"dive_gap": clampf(2.6 - 0.02 * float(lv), 1.4, 2.6), "lead_pattern": lead}
		"flock_pair":
			return {"type": "flock_pair", "count": clampi(int(round(3.0 * grow)), 3, 8), "hp": 1.5 * u}
		"gunner":
			return {"type": "gunner", "count": clampi(int(round(3.0 * grow)), 3, 10), "hp": 1.6 * u,
				"gun": clampf(1.9 - 0.04 * float(lv), 0.9, 1.9)}
		"crow":
			return {"type": "crow", "n": clampi(1 + int(prog * 2.0 * saw) + lv / 12, 1, 4), "hp": 4.0 * u}
		"wall":
			return {"type": "wall", "hp": 5.0 * u}
		"kite":
			return {"type": "kite", "hp": 4.0 * u}
		"slippers":
			return {"type": "slippers", "n": clampi(2 + int(prog * 3.0), 2, 6), "hp": 2.0 * u}
		"bomber":
			return {"type": "bomber", "hp": 12.0 * u}
		"cow":
			return {"type": "cow", "hp": 4.0 * u}
		"ufo":
			return {"type": "ufo", "hp": 14.0 * u}
		"storm":
			return {"type": "storm", "hp": 16.0 * u}
		"ambush", "snake":
			var pth := kind if kind == "snake" else ("ambush_l" if rng.randf() < 0.5 else "ambush_r")
			return {"type": "swoop", "path": pth, "n": clampi(int(round(4.0 * grow)), 4, 8), "hp": 1.2 * u, "gun": 0.0,
				"speed": 1.6 if kind == "ambush" else 1.0}
		"shield":
			return {"type": "shield", "n": 1 if prog < 0.5 or lv < 20 else 2, "hp": 2.2 * u, "lid": 5.0 * u,
				"gun": clampf(2.4 - 0.025 * float(lv), 1.2, 2.4)}
		"turret":
			return {"type": "turret", "n": clampi(1 + int(prog * 2.0) + lv / 40, 1, 3), "hp": 3.2 * u,
				"gun": clampf(2.6 - 0.02 * float(lv), 1.4, 2.6)}
		"thief":
			return {"type": "thief", "n": 1, "hp": 2.4 * u}
		"mine":
			return {"type": "mine", "n": clampi(int(round(3.0 * grow)), 3, 7), "hp": 0.9 * u}
		"splitter":
			return {"type": "splitter", "n": 1, "hp": 6.0 * u, "chick": 0.7 * u, "gun": clampf(2.8 - 0.02 * float(lv), 1.6, 2.8)}
	return {"type": "flock", "count": 4, "hp": 1.5 * u, "sway": false}


## Boss HP: seconds of PERFECT damage output (a real fight lasts ~2x: dodging, moving).
static func boss_hp(lv: int, role: String) -> float:
	var dps := FlightCfg.gun_mult(int(floor(FlightCfg.expected_gun(lv)))) / FlightCfg.FIRE_INTERVAL
	var secs := {"lt": 26.0, "world": 50.0}.get(role, 28.0) as float
	return dps * secs * (1.0 + 0.01 * float(lv - 1))
