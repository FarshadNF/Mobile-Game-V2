class_name FlightCfg
## Balance for the hero-plane game (design v4). One place to tune everything.

const LEVELS_PER_WORLD := 24
const WORLDS := 6

# --- plane & controls ------------------------------------------------------
const DRAG_GAIN := 1.25            # relative drag: finger delta * gain
const STEER_RATE := 13.0           # lerp rate toward the finger target (engine adds more)
const PLANE_MIN_Y := 0.42          # fraction of the screen height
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
static func expected_gun(lv: int) -> float:
	return 1.0 + float(lv - 1) / 6.0
