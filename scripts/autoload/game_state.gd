extends Node
## Persistent player profile: coins, plane tier, upgrades, stage progress,
## daily missions, settings and lifetime stats.
##
## Everything is stored in one small JSON file under user:// so it survives app
## updates and works offline. Version field allows future migrations.

signal coins_changed(value: int)
signal tier_changed(tier: int)
signal missions_changed()
signal settings_changed()
signal daily_changed()

const SAVE_VERSION := 4
const SAVE_PATH := "user://skysave.json"

# ---------------------------------------------------------------- profile ---
var coins: int = 0
var tier: int = 1
var stage: int = 1
var best_distance: float = 0.0
var best_stage: int = 1
var upgrades: Dictionary = {"engine": 0, "wings": 0, "tank": 0}

# ------------------------------------------------------------------ stats ---
var total_runs: int = 0
var total_landings: int = 0
var total_coins: int = 0
var best_combo: int = 0

# -------------------------------------------------------------- purchases ---
## Survives "reset progress": it was paid for.
var no_ads: bool = false

# --------------------------------------------------------------- missions ---
## Each entry: {"id": String, "target": int, "progress": int, "claimed": bool}
var missions: Array = []
var mission_day: String = ""
var daily_claim_day: String = ""

# --------------------------------------------------------------- settings ---
var settings: Dictionary = {
	"music": true,
	"sfx": true,
	"shake": true,
	"haptics": true,
}


func _ready() -> void:
	load_game()
	_refresh_daily()


# =========================================================== economy ========

func add_coins(value: int) -> void:
	if value <= 0:
		return
	coins += value
	total_coins += value
	coins_changed.emit(coins)
	save_game()


func spend(value: int) -> bool:
	if value < 0 or coins < value:
		return false
	coins -= value
	coins_changed.emit(coins)
	save_game()
	return true


func plane_price(next_tier: int) -> int:
	if next_tier < 1 or next_tier > ConfigBalance.TIERS.size():
		return -1
	return int(ConfigBalance.tier_data(next_tier)["price"])


## Buys the next tier up. Returns true on success.
func buy_next_tier() -> bool:
	if tier >= ConfigBalance.TIERS.size():
		return false
	var price := plane_price(tier + 1)
	if price <= 0 or not spend(price):
		return false
	tier += 1
	tier_changed.emit(tier)
	save_game()
	return true


func upgrade_level(track: String) -> int:
	return int(upgrades.get(track, 0))


func upgrade_cost(track: String) -> int:
	var lvl := upgrade_level(track)
	if lvl >= ConfigBalance.UPGRADE_MAX:
		return -1
	var tier_mult := 1.0 + 0.30 * float(tier - 1)
	return int(round(ConfigBalance.UPGRADE_BASE_COST * pow(ConfigBalance.UPGRADE_COST_GROWTH, lvl) * tier_mult))


func buy_upgrade(track: String) -> bool:
	var lvl := upgrade_level(track)
	if lvl >= ConfigBalance.UPGRADE_MAX:
		return false
	var cost := upgrade_cost(track)
	if cost < 0 or not spend(cost):
		return false
	upgrades[track] = lvl + 1
	save_game()
	return true


## Rewarded-ad upgrade: same as buy_upgrade but free.
func grant_upgrade(track: String) -> bool:
	var lvl := upgrade_level(track)
	if lvl >= ConfigBalance.UPGRADE_MAX or not upgrades.has(track):
		return false
	upgrades[track] = lvl + 1
	save_game()
	return true


# ========================================================= plane stats ======

func plane_speed() -> float:
	var base: float = ConfigBalance.tier_data(tier)["speed"]
	return base * (1.0 + 0.06 * float(upgrade_level("engine")))


func plane_fuel() -> float:
	var base: float = ConfigBalance.tier_data(tier)["fuel"]
	return base * (1.0 + 0.10 * float(upgrade_level("tank")))


func plane_lift() -> float:
	var base: float = ConfigBalance.tier_data(tier)["lift"]
	return base * (1.0 + 0.07 * float(upgrade_level("wings")))


func plane_color() -> Color:
	return ConfigBalance.tier_data(tier)["color"]


func plane_accent() -> Color:
	return ConfigBalance.tier_data(tier)["accent"]


func plane_name() -> String:
	return ConfigBalance.tier_data(tier)["name"]


func plane_is_jet() -> bool:
	return bool(ConfigBalance.tier_data(tier)["jet"])


func tier_speed(t: int) -> float:
	return float(ConfigBalance.tier_data(t)["speed"])


func tier_fuel(t: int) -> float:
	return float(ConfigBalance.tier_data(t)["fuel"])


# ============================================================= settings =====

func get_setting(key: String) -> bool:
	return bool(settings.get(key, true))


func set_setting(key: String, value: bool) -> void:
	settings[key] = value
	settings_changed.emit()
	save_game()


# ============================================================== missions =====

const MISSION_POOL := [
	{"id": "coins_120", "target": 120, "reward": 180, "text": "Collect 120 coins"},
	{"id": "coins_250", "target": 250, "reward": 320, "text": "Collect 250 coins"},
	{"id": "dist_800", "target": 800, "reward": 200, "text": "Fly 800 m in one run"},
	{"id": "dist_1500", "target": 1500, "reward": 300, "text": "Fly 1500 m in one run"},
	{"id": "land_2", "target": 2, "reward": 220, "text": "Land safely 2 times"},
	{"id": "land_4", "target": 4, "reward": 340, "text": "Land safely 4 times"},
	{"id": "combo_4", "target": 4, "reward": 260, "text": "Reach a x4 combo"},
	{"id": "near_12", "target": 12, "reward": 240, "text": "12 near misses"},
	{"id": "runs_5", "target": 5, "reward": 150, "text": "Complete 5 flights"},
	{"id": "shield_1", "target": 1, "reward": 160, "text": "Pick up a shield"},
]


func _today() -> String:
	return Time.get_date_string_from_system()


func _refresh_daily() -> void:
	var today := _today()
	if mission_day == today and missions.size() == 3:
		return
	mission_day = today
	# deterministic pick per day so the set is stable across launches
	var seed_value := 0
	for c in today:
		seed_value = (seed_value * 31 + c.unicode_at(0)) % 100000
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var pool: Array = MISSION_POOL.duplicate()
	var picked: Array = []
	for i in 3:
		var idx := rng.randi_range(0, pool.size() - 1)
		var m: Dictionary = pool[idx]
		pool.remove_at(idx)
		picked.append({
			"id": m["id"], "target": int(m["target"]),
			"reward": int(m["reward"]), "text": m["text"],
			"progress": 0, "claimed": false,
		})
	missions = picked
	missions_changed.emit()
	save_game()


func report_stat(stat: String, amount: int) -> void:
	## stat: "coins" | "distance" | "landing" | "combo" | "near" | "run" | "shield"
	if missions.is_empty():
		return
	var dirty := false
	for m in missions:
		if bool(m["claimed"]):
			continue
		var mid: String = str(m["id"])
		var applies := false
		match stat:
			"coins":
				applies = mid.begins_with("coins_")
			"distance":
				applies = mid.begins_with("dist_")
			"landing":
				applies = mid.begins_with("land_")
			"combo":
				applies = mid.begins_with("combo_")
			"near":
				applies = mid.begins_with("near_")
			"run":
				applies = mid.begins_with("runs_")
			"shield":
				applies = mid.begins_with("shield_")
		if not applies:
			continue
		var target := int(m["target"])
		var prev := int(m["progress"])
		var next := prev + amount
		# distance / combo are "best in one run" style -> take max instead of sum
		if stat == "distance" or stat == "combo":
			next = maxi(prev, amount)
		m["progress"] = mini(next, target)
		if next != prev:
			dirty = true
	if dirty:
		missions_changed.emit()
		save_game()


func missions_done_count() -> int:
	var n := 0
	for m in missions:
		if int(m["progress"]) >= int(m["target"]):
			n += 1
	return n


func claimable_count() -> int:
	var n := 0
	for m in missions:
		if int(m["progress"]) >= int(m["target"]) and not bool(m["claimed"]):
			n += 1
	return n


func claim_mission(index: int) -> int:
	if index < 0 or index >= missions.size():
		return 0
	var m: Dictionary = missions[index]
	if bool(m["claimed"]) or int(m["progress"]) < int(m["target"]):
		return 0
	m["claimed"] = true
	var reward := int(m["reward"])
	add_coins(reward)
	missions_changed.emit()
	save_game()
	return reward


# ================================================================ daily =====

func daily_available() -> bool:
	return daily_claim_day != _today()


func claim_daily() -> int:
	if not daily_available():
		return 0
	daily_claim_day = _today()
	# streak-less simple reward: 120 base + stage bonus
	var reward := 120 + mini(stage, 20) * 15
	add_coins(reward)
	daily_changed.emit()
	save_game()
	return reward


# ================================================================= save =====

func to_dict() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"coins": coins,
		"tier": tier,
		"stage": stage,
		"best_distance": best_distance,
		"best_stage": best_stage,
		"upgrades": upgrades,
		"total_runs": total_runs,
		"total_landings": total_landings,
		"total_coins": total_coins,
		"best_combo": best_combo,
		"missions": missions,
		"mission_day": mission_day,
		"daily_claim_day": daily_claim_day,
		"settings": settings,
		"no_ads": no_ads,
	}


func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("Could not write save file")
		return
	f.store_string(JSON.stringify(to_dict(), "\t"))
	f.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var raw := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Save file corrupt — starting fresh")
		return
	var d: Dictionary = parsed
	coins = maxi(0, int(d.get("coins", 0)))
	tier = clampi(int(d.get("tier", 1)), 1, ConfigBalance.TIERS.size())
	stage = maxi(1, int(d.get("stage", 1)))
	best_distance = maxf(0.0, float(d.get("best_distance", 0.0)))
	best_stage = maxi(1, int(d.get("best_stage", stage)))
	total_runs = maxi(0, int(d.get("total_runs", 0)))
	total_landings = maxi(0, int(d.get("total_landings", 0)))
	total_coins = maxi(0, int(d.get("total_coins", 0)))
	best_combo = maxi(0, int(d.get("best_combo", 0)))
	mission_day = str(d.get("mission_day", ""))
	daily_claim_day = str(d.get("daily_claim_day", ""))
	no_ads = bool(d.get("no_ads", false))

	var saved_up: Variant = d.get("upgrades", {})
	if typeof(saved_up) == TYPE_DICTIONARY:
		for k in saved_up:
			var key := str(k)
			if upgrades.has(key):
				upgrades[key] = clampi(int(saved_up[k]), 0, ConfigBalance.UPGRADE_MAX)

	var saved_m: Variant = d.get("missions", [])
	if typeof(saved_m) == TYPE_ARRAY and saved_m.size() == 3:
		missions = saved_m

	var saved_s: Variant = d.get("settings", {})
	if typeof(saved_s) == TYPE_DICTIONARY:
		for k in saved_s:
			var key := str(k)
			if settings.has(key):
				settings[key] = bool(saved_s[k])


func reset_progress() -> void:
	coins = 0
	tier = 1
	stage = 1
	best_distance = 0.0
	best_stage = 1
	upgrades = {"engine": 0, "wings": 0, "tank": 0}
	total_runs = 0
	total_landings = 0
	total_coins = 0
	best_combo = 0
	missions = []
	mission_day = ""
	daily_claim_day = ""
	coins_changed.emit(coins)
	tier_changed.emit(tier)
	save_game()
	_refresh_daily()
