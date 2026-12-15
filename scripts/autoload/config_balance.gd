extends Node
## Central tuning table for SKY SQUAD. Every balance number lives here.
## Screen space: 720 x 1280 portrait, world scrolls DOWN past the squad.

# ------------------------------------------------------------------ flight --
## Pace (v3.1): calmer. Readable threats beat frantic ones; tension comes from
## choices, not from speed.
const SCROLL_SPEED := 235.0           # px/s the world moves toward the squad (+2.5/level, max 275)
const SCROLL_SPEED_MAX := 275.0
const SQUAD_Y_FROM_BOTTOM := 330.0    # squad centre height above the screen bottom
const STEER_GAIN := 1.15              # finger dx -> squad dx
const STEER_LERP := 18.0              # how snappily the squad follows
const SQUAD_MARGIN := 70.0

# ------------------------------------------------------------------- squad --
const MAX_VISUAL := 60                # planes actually drawn; the number shows the rest
const PLANE_SPACING := 30.0
const BASE_START := 5                 # planes at takeoff before upgrades
const START_PER_LEVEL := 2            # + per START SQUAD upgrade level

# ------------------------------------------------------------------ combat --
const FIRE_INTERVAL := 0.17
const PIES_PER_VOLLEY := 4       # fewer, bigger pies = less visual noise
const PIE_SPEED := 1000.0
const DPS_PER_PLANE := 1.6            # damage/s each plane contributes
const POWER_PER_LEVEL := 0.12
const TIER_POWER := 0.10              # +10% damage per plane tier
const GATE_HIT_STEP := 1              # each pie volley on a "+" gate adds this

# ----------------------------------------------------------------- economy --
## Level payout = (coins picked up + bonuses) x runway multiplier x income.
const COIN_VALUE := 1
const PIGEON_COINS := 0.05            # per pigeon shooed
const COW_COINS := 6
const BOSS_COINS := 10
const BOSS_COINS_GROWTH := 3
const LEVEL_BONUS := 8
const LEVEL_BONUS_GROWTH := 4
const INCOME_PER_LEVEL := 0.10
const LOSE_KEEP := 0.3                # losing keeps only 30% of the coins picked up
const STREAK_STEP := 0.10             # +10% payout per consecutive win...
const STREAK_MAX := 0.5               # ...up to +50%
const STAR_CHEST_SIZE := 15           # stars needed to open the star chest

# ----------------------------------------------------------------- runway ---
## Each strip costs planes to "land" on; the last one you can pay is your x.
## Costs are generated per level from the expected squad (see game.gd).
const RUNWAY_MULTS := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
const RUNWAY_STRIP_H := 120.0

# ------------------------------------------------------------- rewarded ----
const RESULT_MULTS := [2, 3, 5, 3, 2]
const NEEDLE_SPEED := 1.35
const REVIVE_MIN_PLANES := 10

# --------------------------------------------------------------- upgrades ---
const UPGRADE_MAX := 30
const UPGRADE_TRACKS := [
	{"key": "squad", "name": "upg_squad", "desc": "upg_squad_d", "icon": "plane"},
	{"key": "power", "name": "upg_power", "desc": "upg_power_d", "icon": "star"},
	{"key": "income", "name": "upg_income", "desc": "upg_income_d", "icon": "coin"},
]
const UPGRADE_BASE_COST := 50.0
const UPGRADE_COST_GROWTH := 1.38

# ------------------------------------------------------------------ tiers ---
## 20 squad planes. eye = where the cartoon eyes sit on the model.
const TIERS := [
	{"model": "paper",    "price": 0,      "color": Color(0.97, 0.98, 1.00), "accent": Color(0.78, 0.84, 0.95), "eye": Vector2(0, -10)},
	{"model": "paper",    "price": 250,    "color": Color(0.86, 0.66, 0.42), "accent": Color(0.70, 0.50, 0.30), "eye": Vector2(0, -10)},
	{"model": "prop",     "price": 600,    "color": Color(0.40, 0.78, 1.00), "accent": Color(0.20, 0.52, 0.85), "eye": Vector2(0, -18)},
	{"model": "prop",     "price": 1300,   "color": Color(0.55, 0.86, 0.38), "accent": Color(0.95, 0.80, 0.25), "eye": Vector2(0, -18)},
	{"model": "bathtub",  "price": 2600,   "color": Color(0.98, 0.98, 1.00), "accent": Color(1.00, 0.55, 0.65), "eye": Vector2(0, -12)},
	{"model": "biplane",  "price": 4500,   "color": Color(1.00, 0.70, 0.28), "accent": Color(0.85, 0.35, 0.25), "eye": Vector2(0, -20)},
	{"model": "biplane",  "price": 7500,   "color": Color(1.00, 0.35, 0.30), "accent": Color(1.00, 0.85, 0.30), "eye": Vector2(0, -20)},
	{"model": "duck",     "price": 12000,  "color": Color(1.00, 0.86, 0.22), "accent": Color(1.00, 0.70, 0.15), "eye": Vector2(0, -20)},
	{"model": "carpet",   "price": 18000,  "color": Color(0.78, 0.15, 0.22), "accent": Color(0.15, 0.30, 0.62), "eye": Vector2(0, -24)},
	{"model": "jet",      "price": 26000,  "color": Color(0.92, 0.94, 0.98), "accent": Color(0.30, 0.55, 0.95), "eye": Vector2(0, -28)},
	{"model": "jet",      "price": 37000,  "color": Color(0.62, 0.68, 0.76), "accent": Color(0.30, 0.38, 0.48), "eye": Vector2(0, -28)},
	{"model": "car",      "price": 52000,  "color": Color(0.40, 0.78, 0.85), "accent": Color(0.95, 0.95, 0.98), "eye": Vector2(0, -22)},
	{"model": "melon",    "price": 72000,  "color": Color(0.20, 0.62, 0.28), "accent": Color(0.10, 0.40, 0.18), "eye": Vector2(0, -6)},
	{"model": "airliner", "price": 100000, "color": Color(0.96, 0.97, 1.00), "accent": Color(0.25, 0.70, 0.55), "eye": Vector2(0, -32), "engines": 2},
	{"model": "airliner", "price": 140000, "color": Color(0.96, 0.97, 1.00), "accent": Color(0.55, 0.35, 0.85), "eye": Vector2(0, -32), "engines": 4},
	{"model": "ufo",      "price": 190000, "color": Color(0.70, 0.75, 0.85), "accent": Color(0.45, 0.95, 0.75), "eye": Vector2(0, -2)},
	{"model": "carpet",   "price": 260000, "color": Color(1.00, 0.78, 0.22), "accent": Color(0.75, 0.15, 0.20), "eye": Vector2(0, -24)},
	{"model": "rocket",   "price": 350000, "color": Color(1.00, 0.45, 0.55), "accent": Color(1.00, 0.85, 0.30), "eye": Vector2(0, -26)},
	{"model": "rocket",   "price": 470000, "color": Color(0.95, 0.96, 1.00), "accent": Color(0.25, 0.40, 0.80), "eye": Vector2(0, -26)},
	{"model": "airliner", "price": 650000, "color": Color(1.00, 0.80, 0.25), "accent": Color(0.85, 0.55, 0.10), "eye": Vector2(0, -32), "engines": 4},
]

# ----------------------------------------------------------------- themes ---
## Top-down terrain palettes, cycled by level.
const THEMES := [
	{"ground": Color(0.42, 0.74, 0.36), "ground2": Color(0.36, 0.66, 0.30), "detail": Color(0.28, 0.55, 0.25),
		"road": Color(0.80, 0.70, 0.50), "water": Color(0.30, 0.66, 0.92), "kind": "meadow"},
	{"ground": Color(0.93, 0.78, 0.50), "ground2": Color(0.88, 0.70, 0.42), "detail": Color(0.75, 0.55, 0.30),
		"road": Color(0.70, 0.52, 0.32), "water": Color(0.30, 0.75, 0.85), "kind": "desert"},
	{"ground": Color(0.25, 0.62, 0.90), "ground2": Color(0.22, 0.56, 0.84), "detail": Color(0.95, 0.88, 0.62),
		"road": Color(0.95, 0.88, 0.62), "water": Color(0.20, 0.50, 0.80), "kind": "sea"},
	{"ground": Color(0.92, 0.95, 1.00), "ground2": Color(0.84, 0.89, 0.97), "detail": Color(0.55, 0.62, 0.75),
		"road": Color(0.60, 0.66, 0.78), "water": Color(0.55, 0.78, 0.95), "kind": "snow"},
	{"ground": Color(0.13, 0.15, 0.27), "ground2": Color(0.10, 0.12, 0.22), "detail": Color(1.00, 0.85, 0.40),
		"road": Color(0.22, 0.24, 0.36), "water": Color(0.10, 0.18, 0.35), "kind": "city"},
	{"ground": Color(0.06, 0.06, 0.16), "ground2": Color(0.10, 0.08, 0.22), "detail": Color(1, 1, 1),
		"road": Color(0.30, 0.20, 0.45), "water": Color(0.20, 0.10, 0.35), "kind": "space"},
]


func tier_data(tier: int) -> Dictionary:
	return TIERS[clampi(tier, 1, TIERS.size()) - 1]


func theme_for(level: int) -> Dictionary:
	return THEMES[(maxi(level, 1) - 1) % THEMES.size()]

