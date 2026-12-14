extends Node
## Single integration point for ads and in-app purchases.
##
## The game ships and plays fine with NO ad SDK installed: every call here is a
## no-op that reports "not available", and the UI falls back to coin payments.
##
## To enable real ads later:
##   1. Install a Godot 4 Android AdMob plugin (e.g. poing-studios/godot-admob).
##   2. Enable it in Project Settings > Plugins.
##   3. Replace the bodies of `show_rewarded()` / `show_interstitial()` below
##      with the plugin calls and emit `rewarded_finished`.
## Nothing else in the codebase needs to change.

signal rewarded_finished(success: bool)
signal interstitial_closed()

const INTERSTITIAL_COOLDOWN := 150.0   # seconds between automatic interstitials

var _last_interstitial := -9999.0
var _runs_since_interstitial := 0


func ads_available() -> bool:
	return false


func can_show_rewarded() -> bool:
	return ads_available()


func show_rewarded(_placement: String = "revive") -> void:
	if not ads_available():
		rewarded_finished.emit(false)
		return
	# --- plugin call goes here ---
	rewarded_finished.emit(false)


func can_show_interstitial() -> bool:
	if not ads_available():
		return false
	return Time.get_ticks_msec() / 1000.0 - _last_interstitial > INTERSTITIAL_COOLDOWN


func show_interstitial() -> void:
	if not can_show_interstitial():
		interstitial_closed.emit()
		return
	# --- plugin call goes here ---
	_last_interstitial = Time.get_ticks_msec() / 1000.0
	interstitial_closed.emit()


## Call after every finished run. Shows an interstitial only occasionally so the
## game never feels like an ad funnel.
func note_run_finished() -> void:
	_runs_since_interstitial += 1
	if _runs_since_interstitial >= 3 and can_show_interstitial():
		_runs_since_interstitial = 0
		show_interstitial()
