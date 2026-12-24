extends Node
## Persistent player profile for SKY SQUAD: coins, squad plane tier, upgrades,
## level progress, daily missions, daily gift streak, settings, purchases.
## One small JSON file under user:// (works offline, survives updates).

signal coins_changed(value: int)
signal tier_changed(tier: int)
signal missions_changed()
signal settings_changed()
signal daily_changed()

const SAVE_VERSION := 6
const SAVE_PATH := "user://skysave.json"

# ---------------------------------------------------------------- profile ---
var coins: int = 0
var tier: int = 1
var level: int = 1
var best_level: int = 1
var upgrades: Dictionary = {"squad": 0, "power": 0, "income": 0}
## v4 hero plane: level 1..20 per socket (wings, engine, body, gun)
var parts: Dictionary = {"wings": 1, "engine": 1, "body": 1, "gun": 1}
## medals per level: "12" -> bitmask (1 finish, 2 bolts, 4 intact; Hard tier: <<3)
var medals: Dictionary = {}
## level picked on the rally map (replay); -1 = play the next new level
var play_level := -1
var play_hard := false          # the level about to start is played on HARD
var best_scores: Dictionary = {}

# ------------------------------------------------------------------ stats ---
var total_runs: int = 0
var total_levels: int = 0
var total_coins: int = 0
var total_pigeons: int = 0
var total_bosses: int = 0
var total_cows: int = 0
var total_gates: int = 0
var best_squad: int = 0
var best_mult: int = 0
var win_streak: int = 0
var best_streak: int = 0
var stars_total: int = 0
var gears: int = 0           # second currency: earned only (lieutenants, bosses, missions, chests)
var star_chest: int = 0          # progress toward the next star chest
var seen: Dictionary = {}        # enemy kinds already introduced

# -------------------------------------------------------------- purchases ---
## Survives "reset progress": it was paid for.
var no_ads: bool = false
var starter_bought: bool = false
var gun_levels: Dictionary = {}     # gun name -> level 1..10
var main_gun := "nails"             # the gun every level starts with

# --------------------------------------------------------------- missions ---
var missions: Array = []
var mission_day: String = ""
var daily_claim_day: String = ""
var daily_streak: int = 0

# --------------------------------------------------------------- settings ---
var settings: Dictionary = {"music": true, "sfx": true, "shake": true, "haptics": true}
var lang: String = ""


func _ready() -> void:
	load_game()
	if lang != "":
		Loc.set_lang(lang)
	_refresh_daily()


# ======================================================= hero plane (v4) ====

signal parts_changed()


func part_level(socket: String) -> int:
	return int(parts.get(socket, 1))


func part_tier(socket: String) -> int:
	return FlightCfg.tier_of_level(part_level(socket))


## Looks unlock by beating the bosses of World 1 (levels 6, 12, 18, 24):
## every boss win = the next look for all four sockets.
func tier_cap() -> int:
	return clampi(1 + (best_level - 1) / 6, 1, 5)


## Global level at which the next look unlocks (for the workshop "locked" text).
func next_look_level() -> int:
	return tier_cap() * 6 + 1


func part_level_cap() -> int:
	return mini(tier_cap() * FlightCfg.LEVELS_PER_TIER, FlightCfg.MAX_PART_LEVEL)


func part_upgrade_cost(socket: String) -> int:
	return FlightCfg.part_cost(part_level(socket))


func can_upgrade_part(socket: String) -> bool:
	return part_level(socket) < part_level_cap()


func buy_part(socket: String) -> bool:
	if not can_upgrade_part(socket):
		return false
	if not spend(part_upgrade_cost(socket)):
		return false
	parts[socket] = part_level(socket) + 1
	parts_changed.emit()
	save_game()
	return true


func grant_part(socket: String) -> bool:
	if not can_upgrade_part(socket):
		return false
	parts[socket] = part_level(socket) + 1
	parts_changed.emit()
	save_game()
	return true


## Normal medals are bits 0-2, HARD medals bits 3-5.
func medal_mask(lv: int, hard: bool = false) -> int:
	var m := int(medals.get(str(lv), 0))
	return (m >> 3) & 7 if hard else m & 7


## Store medals; returns how many are NEW (for stars / the star chest).
func add_medals(lv: int, mask: int) -> int:
	var old := int(medals.get(str(lv), 0))
	var merged := old | mask
	medals[str(lv)] = merged
	var gained := 0
	for b in 6:
		if (merged & (1 << b)) != 0 and (old & (1 << b)) == 0:
			gained += 1
	return gained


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


func plane_price(t: int) -> int:
	if t < 1 or t > ConfigBalance.TIERS.size():
		return -1
	return int(ConfigBalance.tier_data(t)["price"])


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
	return int(round(ConfigBalance.UPGRADE_BASE_COST * pow(ConfigBalance.UPGRADE_COST_GROWTH, lvl)))


func buy_upgrade(track: String) -> bool:
	var cost := upgrade_cost(track)
	if cost < 0 or not spend(cost):
		return false
	upgrades[track] = upgrade_level(track) + 1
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


# ========================================================= squad stats ======

func start_squad() -> int:
	return ConfigBalance.BASE_START + ConfigBalance.START_PER_LEVEL * upgrade_level("squad")


func power_mult() -> float:
	return (1.0 + ConfigBalance.POWER_PER_LEVEL * float(upgrade_level("power"))) \
		* (1.0 + ConfigBalance.TIER_POWER * float(tier - 1))


func income_mult() -> float:
	return 1.0 + ConfigBalance.INCOME_PER_LEVEL * float(upgrade_level("income"))


func plane_name() -> String:
	return Loc.plane_name(tier)


func streak_mult(streak: int) -> float:
	return 1.0 + minf(ConfigBalance.STREAK_MAX, ConfigBalance.STREAK_STEP * float(maxi(streak - 1, 0)))


func add_gears(n: int) -> void:
	gears = maxi(0, gears + n)
	save_game()


func add_stars(n: int) -> void:
	stars_total += n
	star_chest += n
	best_streak = maxi(best_streak, win_streak)


func star_chest_ready() -> bool:
	return star_chest >= ConfigBalance.STAR_CHEST_SIZE


func star_chest_reward() -> int:
	return 400 + 60 * mini(level, 60)


func open_star_chest() -> int:
	if not star_chest_ready():
		return 0
	star_chest -= ConfigBalance.STAR_CHEST_SIZE
	var r := star_chest_reward()
	add_coins(r)
	gears += 3                    # every star chest also holds a few gears
	save_game()
	return r


# ============================================================= settings =====

func get_setting(key: String) -> bool:
	return bool(settings.get(key, true))


func set_setting(key: String, value: bool) -> void:
	settings[key] = value
	settings_changed.emit()
	save_game()


func set_lang(l: String) -> void:
	lang = l
	Loc.set_lang(l)
	save_game()


# ============================================================== missions =====

## kind -> how progress is counted. "max" = best single run, else summed.
const MISSION_KIND := {
	"pigeons": "sum", "bosses": "sum", "levels": "sum", "catches": "sum",
	"coins": "sum", "combo": "max", "medals": "sum", "cows": "sum", "crates": "sum",
}
const MISSION_POOL := [
	{"id": "pigeons_150", "reward": 250}, {"id": "pigeons_400", "reward": 500},
	{"id": "bosses_2", "reward": 300}, {"id": "bosses_5", "reward": 650},
	{"id": "levels_3", "reward": 300}, {"id": "catches_5", "reward": 300},
	{"id": "coins_800", "reward": 300}, {"id": "coins_2500", "reward": 700},
	{"id": "combo_30", "reward": 350}, {"id": "combo_80", "reward": 800},
	{"id": "medals_6", "reward": 400}, {"id": "cows_3", "reward": 300},
	{"id": "crates_4", "reward": 300},
]


static func mission_kind(id: String) -> String:
	return id.get_slice("_", 0)


static func mission_target(id: String) -> int:
	return int(id.get_slice("_", 1))


func mission_text(m: Dictionary) -> String:
	var id: String = str(m["id"])
	return Loc.f("m_" + mission_kind(id), [mission_target(id)])


func _today() -> String:
	return TimeSync.today()          # server clock when known (no clock cheating)


func _refresh_daily() -> void:
	var today := _today()
	if mission_day == today and missions.size() == 3:
		return
	mission_day = today
	var seed_value := 0
	for c in today:
		seed_value = (seed_value * 31 + c.unicode_at(0)) % 100000
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var pool: Array = MISSION_POOL.duplicate()
	var picked: Array = []
	var used_kinds := {}
	while picked.size() < 3 and not pool.is_empty():
		var idx := rng.randi_range(0, pool.size() - 1)
		var m: Dictionary = pool[idx]
		pool.remove_at(idx)
		var k := mission_kind(str(m["id"]))
		if used_kinds.has(k):
			continue
		used_kinds[k] = true
		picked.append({"id": m["id"], "target": mission_target(str(m["id"])),
			"reward": int(m["reward"]), "progress": 0, "claimed": false})
	missions = picked
	missions_changed.emit()
	save_game()


func report_stat(stat: String, amount: int) -> void:
	match stat:
		"pigeons": total_pigeons += amount
		"bosses": total_bosses += amount
		"cows": total_cows += amount
		"gates": total_gates += amount
		"levels": total_levels += amount
		"squad": best_squad = maxi(best_squad, amount)
		"mult": best_mult = maxi(best_mult, amount)
	var dirty := false
	for m in missions:
		if bool(m["claimed"]) or mission_kind(str(m["id"])) != stat:
			continue
		var prev := int(m["progress"])
		var next := maxi(prev, amount) if MISSION_KIND.get(stat, "sum") == "max" else prev + amount
		m["progress"] = mini(next, int(m["target"]))
		dirty = dirty or int(m["progress"]) != prev
	if dirty:
		missions_changed.emit()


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


func daily_reward_amount() -> int:
	## 7-day streak: day 7 is the big one, then it loops.
	var day := (daily_streak % 7) + 1
	return [100, 150, 200, 250, 300, 400, 1000][day - 1] + mini(level, 50) * 10


func claim_daily() -> int:
	if not daily_available():
		return 0
	var yesterday := Time.get_date_string_from_unix_time(int(TimeSync.now()) - 86400)
	if daily_claim_day != yesterday:
		daily_streak = 0
	var reward := daily_reward_amount()
	daily_claim_day = _today()
	daily_streak += 1
	add_coins(reward)
	daily_changed.emit()
	save_game()
	return reward


# ================================================================= save =====

func to_dict() -> Dictionary:
	return {
		"version": SAVE_VERSION, "coins": coins, "tier": tier, "level": level,
		"best_level": best_level, "upgrades": upgrades,
		"total_runs": total_runs, "total_levels": total_levels, "total_coins": total_coins,
		"total_pigeons": total_pigeons, "total_bosses": total_bosses, "total_cows": total_cows,
		"total_gates": total_gates, "best_squad": best_squad, "best_mult": best_mult,
		"missions": missions, "mission_day": mission_day, "daily_claim_day": daily_claim_day,
		"daily_streak": daily_streak, "settings": settings, "lang": lang, "no_ads": no_ads, "starter_bought": starter_bought, "gun_levels": gun_levels, "main_gun": main_gun,
		"win_streak": win_streak, "best_streak": best_streak, "stars_total": stars_total, "gears": gears,
		"star_chest": star_chest, "seen": seen, "parts": parts, "medals": medals, "best_scores": best_scores,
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
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Save file corrupt — starting fresh")
		return
	var d: Dictionary = parsed
	var ver := int(d.get("version", 1))
	coins = maxi(0, int(d.get("coins", 0)))
	no_ads = bool(d.get("no_ads", false))
	starter_bought = bool(d.get("starter_bought", false))
	gun_levels = d.get("gun_levels", {}) if d.get("gun_levels", {}) is Dictionary else {}
	main_gun = str(d.get("main_gun", "nails"))
	lang = str(d.get("lang", ""))
	var saved_s: Variant = d.get("settings", {})
	if typeof(saved_s) == TYPE_DICTIONARY:
		for k in saved_s:
			if settings.has(str(k)):
				settings[str(k)] = bool(saved_s[k])
	if ver < 6:
		return   # pre-v4 saves: keep coins/purchases/settings, restart the rest
	tier = clampi(int(d.get("tier", 1)), 1, ConfigBalance.TIERS.size())
	level = maxi(1, int(d.get("level", 1)))
	best_level = maxi(level, int(d.get("best_level", level)))
	for k in ["total_runs", "total_levels", "total_coins", "total_pigeons", "total_bosses",
			"total_cows", "total_gates", "best_squad", "best_mult", "daily_streak",
			"win_streak", "best_streak", "stars_total", "star_chest", "gears"]:
		set(k, maxi(0, int(d.get(k, 0))))
	var sn: Variant = d.get("seen", {})
	if typeof(sn) == TYPE_DICTIONARY:
		seen = sn
	mission_day = str(d.get("mission_day", ""))
	daily_claim_day = str(d.get("daily_claim_day", ""))
	var saved_up: Variant = d.get("upgrades", {})
	if typeof(saved_up) == TYPE_DICTIONARY:
		for k in saved_up:
			if upgrades.has(str(k)):
				upgrades[str(k)] = clampi(int(saved_up[k]), 0, ConfigBalance.UPGRADE_MAX)
	var sp: Variant = d.get("parts", {})
	if typeof(sp) == TYPE_DICTIONARY:
		for k in sp:
			if parts.has(str(k)):
				parts[str(k)] = clampi(int(sp[k]), 1, FlightCfg.MAX_PART_LEVEL)
	var sb: Variant = d.get("best_scores", {})
	if typeof(sb) == TYPE_DICTIONARY:
		for k in sb:
			best_scores[str(k)] = int(sb[k])
	var sm: Variant = d.get("medals", {})
	if typeof(sm) == TYPE_DICTIONARY:
		for k in sm:
			medals[str(k)] = int(sm[k])
	var saved_m: Variant = d.get("missions", [])
	if typeof(saved_m) == TYPE_ARRAY:
		saved_m = (saved_m as Array).filter(func(m): return typeof(m) == TYPE_DICTIONARY and MISSION_KIND.has(mission_kind(str(m.get("id", "")))))
	if typeof(saved_m) == TYPE_ARRAY and saved_m.size() == 3:
		missions = saved_m


func reset_progress() -> void:
	coins = 0
	tier = 1
	level = 1
	best_level = 1
	upgrades = {"squad": 0, "power": 0, "income": 0}
	parts = {"wings": 1, "engine": 1, "body": 1, "gun": 1}
	gun_levels = {}
	main_gun = "nails"
	medals = {}
	best_scores = {}
	for k in ["total_runs", "total_levels", "total_coins", "total_pigeons", "total_bosses",
			"total_cows", "total_gates", "best_squad", "best_mult", "daily_streak",
			"win_streak", "best_streak", "stars_total", "star_chest", "gears"]:
		set(k, 0)
	seen = {}
	missions = []
	mission_day = ""
	daily_claim_day = ""
	coins_changed.emit(coins)
	tier_changed.emit(tier)
	save_game()
	_refresh_daily()


## Raise a gun one level if the player can pay. Returns true on success.
func upgrade_gun(w: String) -> bool:
	if FlightCfg.gun_level(w) >= FlightCfg.GUN_LV_MAX:
		return false
	var c := FlightCfg.gun_cost(w)
	if coins < int(c[0]) or gears < int(c[1]):
		return false
	coins -= int(c[0])
	gears -= int(c[1])
	gun_levels[w] = FlightCfg.gun_level(w) + 1
	save_game()
	return true


func gun_unlocked(w: String) -> bool:
	return best_level >= int(FlightCfg.GUN_UNLOCK.get(w, 999))

