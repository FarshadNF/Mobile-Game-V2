class_name FlightCfg
## Balance for the hero-plane game (design v4). One place to tune everything.

const LEVELS_PER_WORLD := 24
const WORLDS := 6

# --- plane & controls ------------------------------------------------------
const DRAG_GAIN := 1.25            # relative drag: finger delta * gain
const STEER_RATE := 13.0           # lerp rate toward the finger target (engine adds more)
const PLANE_MIN_Y := 0.14          # fraction of the screen height (just under the HUD)
const PLANE_BOTTOM_GAP := 120.0
const HIT_RADIUS := 18.0           # generous shmup hitbox (much smaller than the sprite)
const INVULN := 1.3                # seconds of blinking after a hit
const DRIFT_ONE_WING := 115.0      # px/s sideways pull with one wing missing
const SINK_NO_WINGS := 70.0        # px/s downward pull with no wings
const CATCH_RADIUS := 78.0
const PART_CATCH_DELAY := 0.35     # a part can't be caught again instantly
const SLOWMO_SCALE := 0.45         # time scale while the finger is lifted

# --- weapons ---------------------------------------------------------------
const FIRE_INTERVAL := 0.15
const BULLET_SPEED := 1150.0
const GUN_DMG_GROWTH := 1.12       # per gun level
const SIDE_DMG := 0.55             # side guns (wings tier 2+) relative damage
const SPARE_GUN_DMG := 0.35        # slingshot when the gun is shot off

# --- sockets / workshop ------------------------------------------------------
const SOCKETS := ["wings", "engine", "body", "gun"]
const MAX_PART_LEVEL := 20
const LEVELS_PER_TIER := 4         # 20 levels = 5 looks
const PART_BASE_COST := 45
const PART_COST_GROWTH := 1.27

# --- economy -----------------------------------------------------------------
const BOLT_VALUE := 1
const WIN_BONUS := 20
const WIN_BONUS_GROWTH := 3
const LOSE_KEEP := 0.3
const BOSS_BOLTS := 30
const DOUBLE_MULT := 2
## Bolts inside a level are a bit scarcer (x0.8) so upgrades are worth more;
## lieutenants and world bosses pay a big bounty the FIRST time, and their
## optional ad pays x3 instead of x2.
const LEVEL_BOLT_MULT := 0.88
const BOSS_AD_MULT := 3
static func first_bounty(lv: int, role: String) -> int:
	if role == "world":
		return 150 + 8 * lv
	if role == "lt":
		return 60 + 4 * lv
	return 0


## Recommended gun level for a level (shown on the map at lieutenants/bosses).
static func recommended_gun(lv: int) -> int:
	return int(ceil(expected_gun(lv)))

# --- pacing --------------------------------------------------------------------
const SCROLL := 190.0
const SCROLL_GROWTH := 0.6         # per global level
const SCROLL_MAX := 250.0
## sawtooth inside each 6-level leg (the 6th slot is a boss/set piece)
const SAW := [0.80, 0.92, 1.0, 0.86, 1.06, 1.0]


static func world_of(lv: int) -> int:
	return (maxi(lv, 1) - 1) / LEVELS_PER_WORLD + 1


static func index_in_world(lv: int) -> int:
	return (maxi(lv, 1) - 1) % LEVELS_PER_WORLD + 1


static func tier_of_level(part_level: int) -> int:
	return clampi(1 + (part_level - 1) / LEVELS_PER_TIER, 1, 5)


static func part_cost(part_level: int) -> int:
	## cost to go from part_level to part_level + 1
	return int(round(PART_BASE_COST * pow(PART_COST_GROWTH, float(part_level - 1)) / 5.0)) * 5


static func gun_mult(gun_level: int) -> float:
	return pow(GUN_DMG_GROWTH, float(gun_level - 1))


## What an average player's gun level is at a global level (balance anchor).
## Matches what the sim bot actually buys with ~60% of the bolts (about one
## gun level every two levels in world 1), saturating toward the cap of 20.
static func expected_gun(lv: int) -> float:
	return 1.0 + 19.0 * (1.0 - exp(-float(lv - 1) / 36.0))


# --- in-level weapons (picked up from supply crates during a level) --------
## Each weapon has POWER 1..5 inside a run (power cogs). The gun socket level
## multiplies all damage permanently. DPS at power p = base * POWER_DPS[p-1].
const BASE_DPS := 6.7
const POWER_DPS := [1.0, 1.4, 1.8, 2.2, 2.6]
const MAX_POWER := 5
const WEAPONS := {
	# interval: seconds between volleys; speed: px/s; dtype: damage type;
	# dmg_k: raw damage factor (guns with strong side effects hit softer)
	"nails":   {"interval": 0.11, "speed": 1250.0, "color": Color(1.0, 0.82, 0.35), "dtype": "kinetic", "dmg_k": 1.0},
	"springs": {"interval": 0.24, "speed": 980.0, "color": Color(0.55, 0.95, 0.55), "dtype": "kinetic", "dmg_k": 1.0},
	"rockets": {"interval": 0.38, "speed": 720.0, "color": Color(1.0, 0.45, 0.35), "dtype": "blast", "dmg_k": 1.0},
	"saws":    {"interval": 0.42, "speed": 640.0, "color": Color(0.6, 0.85, 1.0), "dtype": "kinetic", "dmg_k": 1.0},
	"foam":    {"interval": 0.16, "speed": 720.0, "color": Color(0.85, 0.95, 1.0), "dtype": "water", "dmg_k": 1.0},
	"zapper":  {"interval": 0.30, "speed": 0.0, "color": Color(0.55, 0.75, 1.0), "dtype": "electric", "dmg_k": 1.0},
	"hose":    {"interval": 0.07, "speed": 1100.0, "color": Color(0.45, 0.75, 1.0), "dtype": "water", "dmg_k": 0.85},
	"glue":    {"interval": 0.30, "speed": 760.0, "color": Color(1.0, 0.85, 0.45), "dtype": "sticky", "dmg_k": 0.8},
	"pump":    {"interval": 0.34, "speed": 900.0, "color": Color(0.95, 0.95, 1.0), "dtype": "air", "dmg_k": 1.2},
	"pepper":  {"interval": 0.20, "speed": 900.0, "color": Color(1.0, 0.4, 0.2), "dtype": "heat", "dmg_k": 0.75},
	"balloon": {"interval": 0.45, "speed": 620.0, "color": Color(1.0, 0.45, 0.7), "dtype": "water", "dmg_k": 0.95},
	"tennis":  {"interval": 0.26, "speed": 1000.0, "color": Color(0.9, 0.95, 0.3), "dtype": "kinetic", "dmg_k": 0.9},
	"yoyo":    {"interval": 0.40, "speed": 950.0, "color": Color(0.95, 0.35, 0.3), "dtype": "kinetic", "dmg_k": 0.75},
	"darts":   {"interval": 0.18, "speed": 1500.0, "color": Color(0.95, 0.75, 0.3), "dtype": "kinetic", "dmg_k": 1.0},
	"extinguisher": {"interval": 0.10, "speed": 700.0, "color": Color(0.92, 0.95, 1.0), "dtype": "cold", "dmg_k": 0.9},
}
const WEAPON_ORDER := ["nails", "springs", "rockets", "saws", "foam", "zapper",
	"hose", "glue", "pump", "pepper", "balloon", "tennis", "yoyo", "darts", "extinguisher"]
## The level where each gun first drops from supply crates.
const GUN_UNLOCK := {"nails": 1, "springs": 1, "rockets": 3, "saws": 5, "foam": 8, "zapper": 11,
	"hose": 15, "glue": 19, "pump": 23, "pepper": 27, "balloon": 31, "tennis": 36, "yoyo": 41, "darts": 47, "extinguisher": 53}

## What each gun does to what it hits (strength at gun level 1).
##  push: knock-back px · wet: s (wet things take x1.6 from electric)
##  slow: speed factor + slow_t s · burn: share of the hit dealt again over burn_t s
##  splash: radius px, splash_k share to neighbours · bounce: hops to the next foe
##  return: s before the yoyo comes back · crit: chance of x2 · stun: s, stun_p chance
##  range: projectile life in s (short-range guns)
const GUN_FX := {
	"foam": {"slow": 0.75, "slow_t": 1.2},
	"zapper": {},
	"hose": {"push": 22.0, "wet": 3.0},
	"glue": {"slow": 0.45, "slow_t": 2.5},
	"pump": {"push": 120.0, "range": 0.38},
	"pepper": {"burn": 0.6, "burn_t": 2.0},
	"balloon": {"splash": 95.0, "splash_k": 0.6, "wet": 3.0},
	"tennis": {"bounce": 2},
	"yoyo": {"return": 0.42, "pierce": 3},
	"darts": {"crit": 0.2, "pierce": 1},
	"extinguisher": {"stun": 0.6, "stun_p": 0.18, "range": 0.45},
}
## Damage types against enemy families (missing = x1).
const DMG_VS := {
	"kinetic": {"armored": 0.75},
	"blast": {"armored": 1.25},
	"heat": {"armored": 1.25, "bird": 1.1},
	"water": {"bird": 1.1, "armored": 0.9},
	"air": {"bird": 1.25, "armored": 0.6},
	"electric": {"armored": 1.35},
	"cold": {"armored": 1.1},
}
const FAMILY := {"shield": "armored", "turret": "armored", "mine": "armored", "wall": "armored", "bomber": "armored",
	"chest": "armored", "ufo": "armored", "pigeon": "bird", "flyer": "bird", "crow": "bird", "chick": "bird",
	"flock": "bird", "thief": "bird", "splitter": "bird", "kite": "bird"}
const WET_SHOCK := 1.6
## Each gun is levelled on its own (1..10): +10% damage and +8% effect per level.
const GUN_LV_MAX := 10


## Cost of taking gun `w` from its level to the next: bolts always, gears
## (the earned-only currency) from level 5 on. Returns [bolts, gears].
static func gun_cost(w: String) -> Array:
	var lv := gun_level(w)
	var base := 120.0 + 25.0 * float(WEAPON_ORDER.find(w))
	var bolts := int(round(base * pow(1.55, float(lv - 1)) / 10.0)) * 10
	var gears: int = [0, 0, 0, 4, 8, 14, 22, 34, 50, 0][clampi(lv - 1, 0, 9)]
	return [bolts, gears]


## Gears for beating a lieutenant / world boss the first time.
static func first_gears(lv: int, role: String) -> int:
	var w := world_of(lv)
	if role == "world":
		return 15 + 5 * w
	if role == "lt":
		return 4 + 2 * w
	return 0


## HARD: every finished level can be replayed tougher for 3 new medals. No
## toll and no lock beyond finishing it once. Same enemies, more health and
## faster shots; it pays more bolts, and each new hard medal pays gears.
const BOLT_MEDAL := 0.65       # share of a level's bolts for the BOLTS medal
const HARD_HP := 1.6
const HARD_SHOT := 1.22
const HARD_PAY := 1.5
const HARD_GEARS := 2


static func gun_level(w: String) -> int:
	return clampi(int(GameState.gun_levels.get(w, 1)), 1, GUN_LV_MAX)


static func gun_lv_dmg(w: String) -> float:
	return 1.0 + 0.1 * float(gun_level(w) - 1)


static func gun_lv_fx(w: String) -> float:
	return 1.0 + 0.08 * float(gun_level(w) - 1)


static func vs(dtype: String, kind: String) -> float:
	var fam: String = FAMILY.get(kind, "")
	return float((DMG_VS.get(dtype, {}) as Dictionary).get(fam, 1.0))

# --- score & combo ------------------------------------------------------------
const COMBO_WINDOW := 2.0         # seconds to keep a combo alive
const COMBO_STEP := 0.1           # +10% points per chained kill
const COMBO_MAX_MULT := 5.0
const PTS := {"shield": 50, "thief": 80, "splitter": 60, "chick": 10, "turret": 70, "mine": 20, "pigeon": 10, "flyer": 15, "crow": 40, "kite": 60, "bomber": 120, "wall": 20,
	"slipper": 25, "egg": 15, "chest": 100, "supply": 30, "ufo": 150, "storm": 150, "boss": 2000}

# --- helper drones & the popcorn bomb ---------------------------------------
const DRONE_MAX := 2
const DRONE_INTERVAL := 0.32
const DRONE_DMG := 0.35          # x base bullet damage
const BOMB_START := 1
const BOMB_MAX := 3
const BOMB_DMG_U := 22.0         # damage to every enemy on screen, in hp units
const BOMB_BOSS_FRAC := 0.05     # fraction of a boss's max hp
