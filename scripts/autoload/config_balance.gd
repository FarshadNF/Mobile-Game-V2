extends Node
## Central tuning table. Every balance number the game uses lives here so it can
## be tweaked without touching gameplay code.
##
## Coordinate system: 1 unit = 1 pixel in a 720-wide viewport.
## The plane flies to the RIGHT (+x). Up is -y.

# ---------------------------------------------------------------- physics ---
const GRAVITY := 1250.0
const LIFT_ACCEL := -2500.0            # added to gravity while holding (net -1250)
const MAX_FALL := 980.0
const MAX_CLIMB := -520.0              # NEGATIVE on purpose: up is -y
const CHARGE_TIME := 1.05
const LAUNCH_VY_MIN := 430.0           # upward speed at 0% charge
const LAUNCH_VY_MAX := 900.0           # upward speed at 100% charge
const PLANE_RADIUS := 21.0
const BANK_MAX := 0.42

# ------------------------------------------------------------------ world ---
const STAGE_LEN := 5400.0
const STAGE_LEN_GROWTH := 470.0
const STAGE_LEN_MAX := 9600.0
const RUNWAY_LEN := 880.0
const GROUND_H := 150.0
const SKY_TOP := 96.0
const LANDING_VY_MAX := 640.0
const SPAWN_LEAD := 1000.0
const DESPAWN_BEHIND := 340.0

# ------------------------------------------------------------------- fuel ---
const FUEL_HOLD_DRAIN := 1.05
const FUEL_IDLE_DRAIN := 0.20
const FUEL_PICKUP := 8.0
const FUEL_WARN := 0.22

# ---------------------------------------------------------------- economy ---
const PX_PER_METER := 10.0
const DIST_COIN_RATE := 0.12   # coins per metre flown
const COIN_SCORE := 1
const LANDING_BONUS := 110
const LANDING_BONUS_PER_STAGE := 35
const NEAR_MISS_BONUS := 4
const COMBO_WINDOW := 2.3
const COMBO_STEP := 8
const COMBO_MAX := 5

# ------------------------------------------------------------------ power ---
const SHIELD_TIME := 9.0
const MAGNET_TIME := 9.0
const X2_TIME := 10.0
const MAGNET_RADIUS := 210.0

# ------------------------------------------------------- rewarded boosts ----
const BOOST_TIME := 4.0            # rocket start (rewarded ad) duration
const BOOST_SPEED_MULT := 2.6
const RESULT_MULTS := [2, 3, 5, 3, 2]   # needle segments on the results card
const NEEDLE_SPEED := 1.35         # full sweeps per second (left->right->left = 2)

# ------------------------------------------------------------------ tiers ---
## 10 plane tiers. price = cost to buy this tier (tier 1 is free/default).
const TIERS := [
	{"name": "PAPER PLANE",  "speed": 250.0, "fuel": 26.0, "lift": 1.00, "price": 0,
		"color": Color(0.94, 0.96, 1.00), "accent": Color(0.72, 0.80, 0.92), "jet": false},
	{"name": "LIGHT PLANE",  "speed": 272.0, "fuel": 29.0, "lift": 1.03, "price": 250,
		"color": Color(0.55, 0.82, 1.00), "accent": Color(0.30, 0.58, 0.85), "jet": false},
	{"name": "BIPLANE",      "speed": 296.0, "fuel": 32.0, "lift": 1.06, "price": 650,
		"color": Color(1.00, 0.72, 0.32), "accent": Color(0.80, 0.45, 0.15), "jet": false},
	{"name": "PROP COURIER", "speed": 322.0, "fuel": 36.0, "lift": 1.09, "price": 1600,
		"color": Color(0.98, 0.45, 0.42), "accent": Color(0.72, 0.22, 0.22), "jet": false},
	{"name": "PRIVATE JET",  "speed": 350.0, "fuel": 40.0, "lift": 1.12, "price": 3600,
		"color": Color(0.55, 0.90, 0.60), "accent": Color(0.24, 0.60, 0.35), "jet": true},
	{"name": "REGIONAL JET", "speed": 382.0, "fuel": 44.0, "lift": 1.15, "price": 7500,
		"color": Color(0.78, 0.62, 1.00), "accent": Color(0.46, 0.30, 0.72), "jet": true},
	{"name": "NARROW BODY",  "speed": 416.0, "fuel": 49.0, "lift": 1.18, "price": 15000,
		"color": Color(1.00, 0.86, 0.40), "accent": Color(0.76, 0.58, 0.12), "jet": true},
	{"name": "WIDE BODY",    "speed": 452.0, "fuel": 54.0, "lift": 1.21, "price": 30000,
		"color": Color(0.42, 0.88, 0.86), "accent": Color(0.14, 0.55, 0.55), "jet": true},
	{"name": "JUMBO",        "speed": 490.0, "fuel": 60.0, "lift": 1.24, "price": 60000,
		"color": Color(0.96, 0.55, 0.80), "accent": Color(0.66, 0.28, 0.52), "jet": true},
	{"name": "GIANT AIRBUS", "speed": 530.0, "fuel": 68.0, "lift": 1.28, "price": 120000,
		"color": Color(1.00, 0.66, 0.16), "accent": Color(0.72, 0.40, 0.04), "jet": true},
]

# -------------------------------------------------------------- upgrades ----
const UPGRADE_MAX := 12
const UPGRADE_TRACKS := [
	{"key": "engine", "name": "ENGINE",    "desc": "+6% SPEED",  "per": 0.06, "icon": "E"},
	{"key": "wings",  "name": "WINGS",     "desc": "+7% LIFT",   "per": 0.07, "icon": "W"},
	{"key": "tank",   "name": "FUEL TANK", "desc": "+10% FUEL",  "per": 0.10, "icon": "F"},
]
## Upgrade levels at which the plane visibly changes (see plane.gd _draw).
const LOOKS := {
	"engine": {4: "3 BLADES", 6: "AFTERBURNER", 8: "4 BLADES", 10: "GOLD TWIN ENGINE"},
	"wings":  {5: "TOP WING", 10: "GOLD WINGS"},
	"tank":   {3: "DROP TANK", 7: "TWIN TANKS", 11: "GOLD TANKS"},
}
const UPGRADE_BASE_COST := 60.0
const UPGRADE_COST_GROWTH := 1.40

# ---------------------------------------------------------------- themes ----
const THEMES := [
	{
		"name": "MEADOW", "night": false,
		"sky_top": Color(0.30, 0.62, 0.92), "sky_bottom": Color(0.78, 0.93, 1.00),
		"hill_far": Color(0.55, 0.78, 0.62), "hill_near": Color(0.33, 0.62, 0.40),
		"ground": Color(0.30, 0.58, 0.33), "ground_dark": Color(0.20, 0.42, 0.24),
		"kinds": ["bird", "balloon", "cow"],
	},
	{
		"name": "DESERT", "night": false,
		"sky_top": Color(0.96, 0.72, 0.42), "sky_bottom": Color(1.00, 0.93, 0.76),
		"hill_far": Color(0.85, 0.66, 0.42), "hill_near": Color(0.74, 0.53, 0.30),
		"ground": Color(0.80, 0.60, 0.35), "ground_dark": Color(0.60, 0.42, 0.22),
		"kinds": ["bird", "drone", "balloon", "slipper"],
	},
	{
		"name": "OCEAN", "night": false,
		"sky_top": Color(0.24, 0.58, 0.86), "sky_bottom": Color(0.70, 0.90, 1.00),
		"hill_far": Color(0.20, 0.52, 0.72), "hill_near": Color(0.13, 0.40, 0.60),
		"ground": Color(0.10, 0.35, 0.58), "ground_dark": Color(0.06, 0.24, 0.42),
		"kinds": ["bird", "ufo", "drone"],
	},
	{
		"name": "MOUNTAINS", "night": false,
		"sky_top": Color(0.40, 0.50, 0.70), "sky_bottom": Color(0.82, 0.88, 0.96),
		"hill_far": Color(0.38, 0.44, 0.58), "hill_near": Color(0.24, 0.29, 0.40),
		"ground": Color(0.30, 0.34, 0.43), "ground_dark": Color(0.19, 0.22, 0.30),
		"kinds": ["bird", "storm", "drone", "cow"],
	},
	{
		"name": "NIGHT CITY", "night": true,
		"sky_top": Color(0.04, 0.06, 0.14), "sky_bottom": Color(0.14, 0.20, 0.36),
		"hill_far": Color(0.10, 0.14, 0.26), "hill_near": Color(0.05, 0.08, 0.16),
		"ground": Color(0.08, 0.11, 0.19), "ground_dark": Color(0.04, 0.06, 0.11),
		"kinds": ["ufo", "drone", "bird", "slipper"],
	},
	{
		"name": "STRATOSPHERE", "night": true,
		"sky_top": Color(0.02, 0.02, 0.07), "sky_bottom": Color(0.10, 0.12, 0.26),
		"hill_far": Color(0.11, 0.13, 0.28), "hill_near": Color(0.06, 0.07, 0.17),
		"ground": Color(0.14, 0.16, 0.27), "ground_dark": Color(0.07, 0.08, 0.15),
		"kinds": ["meteor", "ufo", "drone"],
	},
]

# -------------------------------------------------------------- obstacle ----
const OBSTACLES := {
	"bird":    {"r": 24.0, "speed": -55.0,  "label": "BIRD"},
	"balloon": {"r": 30.0, "speed": -20.0,  "label": "BALLOON"},
	"drone":   {"r": 26.0, "speed": -185.0, "label": "DRONE"},
	"ufo":     {"r": 34.0, "speed": -95.0,  "label": "UFO"},
	"storm":   {"r": 58.0, "speed": -30.0,  "label": "STORM"},
	"meteor":  {"r": 30.0, "speed": -150.0, "label": "METEOR"},
	"slipper": {"r": 22.0, "speed": -330.0, "label": "SLIPPER"},
	"cow":     {"r": 34.0, "speed": -40.0,  "label": "COW"},
}


func theme_for(stage: int) -> Dictionary:
	return THEMES[(maxi(stage, 1) - 1) % THEMES.size()]


func stage_length(stage: int) -> float:
	return minf(STAGE_LEN + float(stage - 1) * STAGE_LEN_GROWTH, STAGE_LEN_MAX)


func tier_data(tier: int) -> Dictionary:
	return TIERS[clampi(tier, 1, TIERS.size()) - 1]
