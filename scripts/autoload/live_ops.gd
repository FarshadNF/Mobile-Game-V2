extends Node
## Online rewards and calendar events, all fair and all optional.
##
## Data: res://data/liveops.json (shipped with the game). If REMOTE_URL is set,
## a newer copy is fetched at start, so events, rewards and odds can change
## without an app update. Time comes from TimeSync (server clock), so changing
## the phone's clock does not replay rewards.
##
## Systems:
##   spin wheel   - FREE spins per day + spins for watching a rewarded ad.
##                  Never for real money. Odds are shown in the game.
##   online chest - fills every few hours while you play; open it when ready,
##                  or once a day skip the wait with a rewarded ad.
##   free bolts   - in the shop: a few rewarded ads per day for bolts.
##   events       - calendar events by region (Iran / global): a bolt bonus on
##                  every win and a banner in the menu.

signal changed()

## Optional: a raw JSON URL (e.g. a public GitHub file) with the same format
## as data/liveops.json. Empty = only the shipped file is used.
const REMOTE_URL := ""
const LOCAL := "res://data/liveops.json"
const SAVE := "user://liveops.cfg"

var data: Dictionary = {}
var _st := {}          # saved state
var _http: HTTPRequest


func _ready() -> void:
	data = _load_json(LOCAL)
	var cf := ConfigFile.new()
	if cf.load(SAVE) == OK:
		_st = cf.get_value("s", "state", {})
	if REMOTE_URL != "":
		_http = HTTPRequest.new()
		_http.timeout = 8.0
		_http.request_completed.connect(_on_remote)
		add_child(_http)
		_http.request(REMOTE_URL)


func _load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var v: Variant = JSON.parse_string(f.get_as_text())
	return v if v is Dictionary else {}


func _on_remote(result: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		return
	var v: Variant = JSON.parse_string(body.get_string_from_utf8())
	if v is Dictionary and int((v as Dictionary).get("version", 0)) >= int(data.get("version", 0)):
		data = v
		changed.emit()


func _save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("s", "state", _st)
	cf.save(SAVE)


## Per-day counters reset when the (server) day changes.
func _day_count(key: String) -> int:
	var today := TimeSync.today()
	if str(_st.get(key + "_day", "")) != today:
		return 0
	return int(_st.get(key + "_n", 0))


func _day_add(key: String) -> void:
	var today := TimeSync.today()
	if str(_st.get(key + "_day", "")) != today:
		_st[key + "_n"] = 0
	_st[key + "_day"] = today
	_st[key + "_n"] = int(_st.get(key + "_n", 0)) + 1
	_save()
	changed.emit()


# ------------------------------------------------------------- spin wheel ---

func spin_segments() -> Array:
	return (data.get("spin", {}) as Dictionary).get("segments", [])


func spin_odds(i: int) -> float:
	var total := 0.0
	for s in spin_segments():
		total += float(s["weight"])
	return float(spin_segments()[i]["weight"]) / maxf(total, 1.0)


func free_spins_left() -> int:
	return maxi(0, int((data.get("spin", {}) as Dictionary).get("free_per_day", 1)) - _day_count("spin_free"))


func ad_spins_left() -> int:
	return maxi(0, int((data.get("spin", {}) as Dictionary).get("ad_per_day", 2)) - _day_count("spin_ad"))


## Picks the result (weighted). The wheel animation lands on the returned index.
func roll_spin(paid_with_ad: bool) -> int:
	_day_add("spin_ad" if paid_with_ad else "spin_free")
	var segs := spin_segments()
	var total := 0.0
	for s in segs:
		total += float(s["weight"])
	var r := randf() * total
	for i in segs.size():
		r -= float(segs[i]["weight"])
		if r <= 0.0:
			return i
	return segs.size() - 1


func grant_segment(i: int) -> String:
	var s: Dictionary = spin_segments()[i]
	var n := int(s["amount"])
	match str(s["kind"]):
		"stars":
			GameState.add_stars(n)
			GameState.save_game()
			return Loc.f("spin_got_stars", [n])
		_:
			n = int(round(float(n) * event_mult()))
			GameState.add_coins(n)
			GameState.save_game()
			return Loc.f("daily_got", [n])


# ----------------------------------------------------------- online chest ---

func _chest_cfg() -> Dictionary:
	return data.get("online_chest", {"every_hours": 4, "base": 120, "per_level": 6, "ad_skip_per_day": 1})


func chest_seconds_left() -> int:
	if not _st.has("chest_at"):
		_st["chest_at"] = TimeSync.now() + 600.0          # the first one fills in 10 minutes
		_save()
	return maxi(0, int(float(_st["chest_at"]) - TimeSync.now()))


func chest_ready() -> bool:
	return chest_seconds_left() <= 0


func chest_amount() -> int:
	var c := _chest_cfg()
	return int(round((float(c["base"]) + float(c["per_level"]) * float(mini(GameState.level, 150))) * event_mult()))


func can_skip_chest_with_ad() -> bool:
	return not chest_ready() and _day_count("chest_skip") < int(_chest_cfg().get("ad_skip_per_day", 1))


func claim_chest(skipped_with_ad: bool = false) -> int:
	if not chest_ready() and not skipped_with_ad:
		return 0
	if skipped_with_ad:
		_day_add("chest_skip")
	var n := chest_amount()
	GameState.add_coins(n)
	GameState.save_game()
	_st["chest_at"] = TimeSync.now() + float(_chest_cfg()["every_hours"]) * 3600.0
	_save()
	changed.emit()
	return n


# ------------------------------------------------------- shop: free bolts ---

func free_bolts_left() -> int:
	var c: Dictionary = data.get("shop_free_bolts", {"ad_per_day": 3})
	return maxi(0, int(c["ad_per_day"]) - _day_count("free_bolts"))


func free_bolts_amount() -> int:
	var c: Dictionary = data.get("shop_free_bolts", {"base": 150, "per_level": 8})
	return int(round((float(c["base"]) + float(c["per_level"]) * float(mini(GameState.level, 150))) * event_mult()))


func claim_free_bolts() -> int:
	if free_bolts_left() <= 0:
		return 0
	_day_add("free_bolts")
	var n := free_bolts_amount()
	GameState.add_coins(n)
	GameState.save_game()
	return n


# ----------------------------------------------------------------- events ---

func region() -> String:
	return "fa" if Monetization.store == Monetization.Store.MYKET or Monetization.store == Monetization.Store.BAZAAR or Loc.lang == "fa" else "en"


func active_events() -> Array:
	var out := []
	var md := TimeSync.today().substr(5)          # "MM-DD"
	for e in data.get("events", []):
		var ev: Dictionary = e
		var reg := str(ev.get("region", "all"))
		if reg != "all" and reg != region():
			continue
		var a := str(ev["start"])
		var b := str(ev["end"])
		var inside := (md >= a and md <= b) if a <= b else (md >= a or md <= b)   # wraps the new year
		if inside:
			out.append(ev)
	return out


func event_mult() -> float:
	var m := 1.0
	for e in active_events():
		m = maxf(m, float(e.get("bolts_mult", 1.0)))
	return m


func event_title() -> String:
	var ev := active_events()
	if ev.is_empty():
		return ""
	return str(ev[0].get(Loc.lang, ev[0].get("en", "")))
