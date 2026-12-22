extends Node
## Thin wrapper over the GameAnalytics plugin (addons/GameAnalytics).
## Measures what the launch plan needs: day-1/day-7 return, where players quit
## (level start / win / fail), ads watched, purchases.
##
## Keys: put your own game key and secret key from gameanalytics.com in
## res://data/keys.cfg (see keys.example.cfg). Without keys, or where the
## plugin is not loaded (editor, desktop), every call does nothing.

const KEYS := "res://data/keys.cfg"

var _ga: Object = null
var active := false


func _ready() -> void:
	if not Engine.has_singleton("GameAnalytics"):
		return
	var cf := ConfigFile.new()
	if cf.load(KEYS) != OK:
		return
	var gk := str(cf.get_value("gameanalytics", "game_key", ""))
	var sk := str(cf.get_value("gameanalytics", "secret_key", ""))
	if gk == "" or sk == "":
		return
	_ga = Engine.get_singleton("GameAnalytics")
	_call(["configureBuild", "configure_build"], [str(ProjectSettings.get_setting("application/config/version", "1.0"))])
	_call(["initialize", "init"], [gk, sk])
	active = true


func _call(names: Array, args: Array) -> void:
	if _ga == null:
		return
	for n: String in names:
		if _ga.has_method(n):
			_ga.callv(n, args)
			return


func level_start(lv: int) -> void:
	_progress("Start", lv)


func level_win(lv: int, score: int) -> void:
	_progress("Complete", lv, score)


func level_fail(lv: int, score: int) -> void:
	_progress("Fail", lv, score)


func _progress(status: String, lv: int, score: int = 0) -> void:
	var w := "world_%d" % FlightCfg.world_of(lv)
	var l := "level_%02d" % FlightCfg.index_in_world(lv)
	_call(["addProgressionEvent", "add_progression_event"], [status, w, l, "", score])


func ad_watched(placement: String) -> void:
	_call(["addDesignEvent", "add_design_event"], ["ad:rewarded:" + placement, 1.0])


func design(event_id: String, value: float = 1.0) -> void:
	_call(["addDesignEvent", "add_design_event"], [event_id, value])


func purchase(product_id: String) -> void:
	_call(["addDesignEvent", "add_design_event"], ["iap:" + product_id, 1.0])
