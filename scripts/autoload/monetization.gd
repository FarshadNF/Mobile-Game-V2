extends Node
## Single integration point for ads and in-app purchases, for every store.
##
## The rest of the game only ever talks to this autoload:
##
##     var ok: bool = await Monetization.rewarded("results_x")
##     Monetization.purchase("no_ads")
##
## Which store we are built for is decided by an export *feature tag*
## (Project > Export > preset > Features > Custom):
##     gplay   -> Google Play   (AdMob + Google Play Billing)
##     bazaar  -> Cafe Bazaar   (Adivery/Tapsell + Poolakey)
##     myket   -> Myket         (Adivery/Tapsell + Myket IAB)
##
## Until a real SDK adapter is installed (see docs/08_Monetization_FA.md) the
## game runs in one of two modes:
##   * MOCK    - editor / desktop debug builds, or any build with the `mockads`
##               tag: a fake "TEST AD" overlay plays so every flow can be tested.
##   * NONE    - release builds without an adapter: ads report unavailable and
##               the UI falls back to coin payments / hides ad buttons.
##
## POLICY (decided 2026-12-14): REWARDED ADS ONLY. No interstitials, no banners.
## Every ad is something the player chooses in exchange for a reward.
## VIP purchase = every rewarded bonus without watching anything.
##
## Anti-annoyance rules live here, not in the UI, so no screen can break them.

signal rewarded_finished(success: bool)
signal interstitial_closed()
signal purchase_finished(product_id: String, success: bool)
signal no_ads_changed(enabled: bool)

enum Store { NONE, GPLAY, BAZAAR, MYKET }

# ------------------------------------------------------------- ad rules -----
const INTERSTITIALS_ENABLED := false  # rewarded-only policy; kept as code for later A/B
const FIRST_AD_OFFER_RUN := 3         # no ad *offer* before the 3rd finished run (except revive)
const FIRST_FREE_RUNS := 4            # never an interstitial in the first N runs (lifetime)
const INTERSTITIAL_EVERY := 3         # at most one interstitial per N finished runs
const INTERSTITIAL_COOLDOWN := 150.0  # seconds between interstitials
const AFTER_REWARDED_GRACE := 90.0    # no interstitial this soon after a rewarded ad
const FREE_UPGRADE_COOLDOWN := 180.0  # seconds between "free upgrade" ads
const MOCK_AD_SECONDS := 1.6

# ------------------------------------------------------------- products -----
## id -> what the purchase grants. Store-side product ids must match these.
const PRODUCTS := {
	"no_ads":       {"no_ads": true,  "coins": 0,     "label": "VIP: REWARDS WITHOUT ADS"},
	"starter_pack": {"no_ads": true,  "coins": 5000,  "label": "STARTER PACK"},
	"coins_small":  {"no_ads": false, "coins": 2500,  "label": "BAG OF COINS"},
	"coins_medium": {"no_ads": false, "coins": 8000,  "label": "CHEST OF COINS"},
	"coins_large":  {"no_ads": false, "coins": 25000, "label": "VAULT OF COINS"},
}

var store: int = Store.NONE
var mock := false

## Real SDK adapters (null until installed). Each must provide:
##   ads:  is_rewarded_ready() -> bool, show_rewarded(placement) and emit
##         `rewarded_done(success: bool)`; is_interstitial_ready() -> bool,
##         show_interstitial() and emit `interstitial_done()`.
##   iap:  purchase(product_id) and emit `purchase_done(product_id, success)`.
var ads_adapter: Object = null
var iap_adapter: Object = null

var _busy := false
var _placement := ""
var _runs_since_interstitial := 0
var _last_interstitial := -9999.0
var _last_rewarded := -9999.0
var _last_free_upgrade := -9999.0
var _session_rewarded := 0
var _mock_layer: CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("gplay"):
		store = Store.GPLAY
	elif OS.has_feature("bazaar"):
		store = Store.BAZAAR
	elif OS.has_feature("myket"):
		store = Store.MYKET
	# Fake ads only where nobody can mistake them for the shipped game.
	# The "mockads" tag (set on the "Android APK (test)" preset) shows fake ads
	# on a phone too, so the whole flow can be played before any SDK exists.
	mock = (OS.is_debug_build() and OS.get_name() != "Android") or OS.has_feature("mockads")
	_install_adapters()


func _install_adapters() -> void:
	## Phase 3: instantiate the store's adapter here, e.g.
	##   if store == Store.BAZAAR: ads_adapter = preload(".../adivery_adapter.gd").new()
	## Adapters must connect their own SDK callbacks and re-emit the signals above.
	if ads_adapter != null:
		ads_adapter.connect("rewarded_done", _on_adapter_rewarded)
		ads_adapter.connect("interstitial_done", _on_adapter_interstitial)
	if iap_adapter != null:
		iap_adapter.connect("purchase_done", _on_adapter_purchase)


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


func store_name() -> String:
	return ["none", "gplay", "bazaar", "myket"][store]


# ============================================================ rewarded ======

func ads_available() -> bool:
	return can_show_rewarded()


func can_show_rewarded() -> bool:
	if _busy:
		return false
	if has_no_ads():
		return true          # VIP: the reward is granted instantly, no ad

	if ads_adapter != null:
		return bool(ads_adapter.call("is_rewarded_ready"))
	return mock


## Fire-and-forget form. Always emits `rewarded_finished` exactly once, and
## never synchronously, so `await Monetization.rewarded_finished` is safe.
func show_rewarded(placement: String = "revive") -> void:
	if not can_show_rewarded():
		_emit_rewarded.call_deferred(false)
		return
	if has_no_ads():
		_emit_rewarded.call_deferred(true)
		return
	_busy = true
	_placement = placement
	if ads_adapter != null:
		ads_adapter.call("show_rewarded", placement)
	else:
		_play_mock_ad("REWARDED  ·  " + placement.to_upper(), true)


## Awaitable form:  `if await Monetization.rewarded("revive"): ...`
func rewarded(placement: String) -> bool:
	show_rewarded(placement)
	var ok: bool = await rewarded_finished
	return ok


func _on_adapter_rewarded(success: bool) -> void:
	_emit_rewarded(success)


func _emit_rewarded(success: bool) -> void:
	_busy = false
	if success:
		_last_rewarded = _now()
		_session_rewarded += 1
		Analytics.ad_watched(_placement)
	rewarded_finished.emit(success)


# ======================================================== interstitial ======

## True once the player has played enough to be offered optional ads
## (rocket start, free upgrade). Revive is always allowed: it's a rescue.
func offers_allowed() -> bool:
	return GameState.total_runs >= FIRST_AD_OFFER_RUN


func can_show_interstitial() -> bool:
	if not INTERSTITIALS_ENABLED:
		return false
	if _busy or has_no_ads():
		return false
	var ready := mock if ads_adapter == null else bool(ads_adapter.call("is_interstitial_ready"))
	if not ready:
		return false
	var now := _now()
	if now - _last_interstitial < INTERSTITIAL_COOLDOWN:
		return false
	if now - _last_rewarded < AFTER_REWARDED_GRACE:
		return false
	return true


func show_interstitial() -> void:
	if not can_show_interstitial():
		interstitial_closed.emit.call_deferred()
		return
	_busy = true
	_last_interstitial = _now()
	if ads_adapter != null:
		ads_adapter.call("show_interstitial")
	else:
		_play_mock_ad("INTERSTITIAL", false)


func _on_adapter_interstitial() -> void:
	_busy = false
	interstitial_closed.emit()


## Call when the player LEAVES the results screen (never on the crash itself).
## Returns after any interstitial has closed, so callers can `await` it before
## changing scene. Most calls return immediately with no ad.
func after_run() -> void:
	_runs_since_interstitial += 1
	if GameState.total_runs <= FIRST_FREE_RUNS:
		return
	if _runs_since_interstitial < INTERSTITIAL_EVERY:
		return
	if not can_show_interstitial():
		return
	_runs_since_interstitial = 0
	show_interstitial()
	await interstitial_closed


## Kept for older callers.
func note_run_finished() -> void:
	after_run()


# ======================================================= free upgrade =======

func free_upgrade_ready() -> bool:
	return offers_allowed() and can_show_rewarded() and _now() - _last_free_upgrade >= FREE_UPGRADE_COOLDOWN


func mark_free_upgrade() -> void:
	_last_free_upgrade = _now()


func free_upgrade_wait() -> int:
	return int(ceil(maxf(0.0, FREE_UPGRADE_COOLDOWN - (_now() - _last_free_upgrade))))


# ================================================================ IAP =======

func has_no_ads() -> bool:
	return GameState.no_ads


## Price label for a product: the store's localized price once the adapter
## knows it, otherwise a plain "BUY".
func price_of(product_id: String) -> String:
	if iap_adapter != null and iap_adapter.has_method("price_of"):
		var p := str(iap_adapter.call("price_of", product_id))
		if p != "":
			return p
	return Loc.t("buy")


func iap_available() -> bool:
	return iap_adapter != null or mock


func purchase(product_id: String) -> void:
	if not PRODUCTS.has(product_id) or not iap_available():
		purchase_finished.emit.call_deferred(product_id, false)
		return
	if iap_adapter != null:
		iap_adapter.call("purchase", product_id)
	else:
		# mock store: always succeeds, so the grant path can be tested
		_on_adapter_purchase.call_deferred(product_id, true)


func _on_adapter_purchase(product_id: String, success: bool) -> void:
	if success:
		_grant(product_id)
	purchase_finished.emit(product_id, success)


func _grant(product_id: String) -> void:
	var p: Dictionary = PRODUCTS.get(product_id, {})
	if p.is_empty():
		return
	Analytics.purchase(product_id)
	if product_id == "starter_pack":
		GameState.starter_bought = true
		GameState.save_game()
	if bool(p["no_ads"]) and not GameState.no_ads:
		GameState.no_ads = true
		GameState.save_game()
		no_ads_changed.emit(true)
	if int(p["coins"]) > 0:
		GameState.add_coins(int(p["coins"]))


## Restores non-consumables (no_ads) — call from adapters after store login.
func restore(owned_ids: Array) -> void:
	for id in owned_ids:
		var p: Dictionary = PRODUCTS.get(str(id), {})
		if not p.is_empty() and bool(p["no_ads"]) and not GameState.no_ads:
			GameState.no_ads = true
			GameState.save_game()
			no_ads_changed.emit(true)


# ============================================================ mock ad =======

func _play_mock_ad(caption: String, rewarded_ad: bool) -> void:
	_mock_layer = CanvasLayer.new()
	_mock_layer.layer = 200
	_mock_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(_mock_layer)

	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	_mock_layer.add_child(root)
	UIKit.fill_parent(root)

	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.08, 0.96)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	UIKit.fill_parent(bg)

	var lbl := UIKit.label("TEST AD\n" + caption, 40, UIKit.GOLD)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(lbl)
	UIKit.fill_parent(lbl)

	var timer := get_tree().create_timer(MOCK_AD_SECONDS, true, false, true)
	await timer.timeout
	if is_instance_valid(_mock_layer):
		_mock_layer.queue_free()
	_mock_layer = null
	if rewarded_ad:
		_emit_rewarded(true)
	else:
		_on_adapter_interstitial()
