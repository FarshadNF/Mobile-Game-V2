extends Node
## Localization: Persian (fa) + English (en).
##
##   Loc.t("play")                  -> "بزن بریم" / "PLAY"
##   Loc.f("level_n", [3])          -> "مرحله ۳" / "LEVEL 3"
##   Loc.num(12500)                 -> "۱۲.۵K" / "12.5K"
##   Loc.pick("quip_pigeon")        -> random line from a list entry
##
## Strings live in code (not CSV) so they are greppable, testable and ship with
## zero import steps. Persian digits are used automatically in fa.

signal language_changed(lang: String)

const LANGS := ["fa", "en"]

var lang := "en"

const S := {
	# ------------------------------------------------------------ general --
	"game_title": {"en": "SKY SQUAD", "fa": "اسکادران آسمان"},
	"game_sub": {"en": "the silliest air force ever", "fa": "خل‌ترین نیروی هوایی دنیا"},
	"play": {"en": "PLAY", "fa": "بزن بریم!"},
	"level_n": {"en": "LEVEL %s", "fa": "مرحله %s"},
	"hangar": {"en": "HANGAR", "fa": "آشیانه"},
	"missions": {"en": "MISSIONS", "fa": "مأموریت"},
	"settings": {"en": "SETTINGS", "fa": "تنظیمات"},
	"shop": {"en": "SHOP", "fa": "فروشگاه"},
	"daily": {"en": "DAILY GIFT", "fa": "هدیه‌ی روزانه"},
	"daily_got": {"en": "+%s COINS!", "fa": "%s سکه گرفتی!"},
	"back": {"en": "BACK", "fa": "برگشت"},
	"close": {"en": "CLOSE", "fa": "بستن"},
	"claim": {"en": "CLAIM", "fa": "بگیر"},
	"done": {"en": "DONE", "fa": "انجام شد"},
	"buy": {"en": "BUY", "fa": "خرید"},
	"max": {"en": "MAX", "fa": "حداکثر"},
	"free_ad": {"en": "FREE", "fa": "رایگان"},
	"not_enough": {"en": "NOT ENOUGH COINS", "fa": "سکه کم داری!"},
	"ad_unavailable": {"en": "NO AD RIGHT NOW", "fa": "فعلاً تبلیغی نیست"},
	"thanks": {"en": "THANK YOU!", "fa": "دمت گرم!"},
	"music": {"en": "MUSIC", "fa": "موسیقی"},
	"sfx": {"en": "SOUND", "fa": "صدا"},
	"shake": {"en": "SCREEN SHAKE", "fa": "لرزش صفحه"},
	"haptics": {"en": "VIBRATION", "fa": "ویبره"},
	"language": {"en": "LANGUAGE", "fa": "زبان"},
	"lang_name": {"en": "ENGLISH", "fa": "فارسی"},
	"on": {"en": "ON", "fa": "روشن"},
	"off": {"en": "OFF", "fa": "خاموش"},
	"reset": {"en": "RESET PROGRESS", "fa": "شروع از صفر"},
	"reset_sure": {"en": "TAP AGAIN TO RESET", "fa": "مطمئنی؟ دوباره بزن"},
	"version": {"en": "v%s", "fa": "نسخه %s"},

	# ------------------------------------------------------------ gameplay --
	"drag_hint": {"en": "DRAG TO STEER YOUR SQUAD", "fa": "انگشتت رو بکش تا اسکادران حرکت کنه"},
	"boss_incoming": {"en": "BOSS INCOMING!", "fa": "رئیس داره میاد!"},
	"boss_down": {"en": "BOSS DOWN!", "fa": "رئیس افتاد!"},
	"runway": {"en": "LANDING TIME!", "fa": "وقت فرود!"},
	"slipper_warn": {"en": "MOM IS ANGRY!", "fa": "مامان عصبانیه!"},
	"omelette": {"en": "OMELETTE!", "fa": "نیمرو شد!"},
	"moo": {"en": "MOO!", "fa": "ماااا!"},
	"thwack": {"en": "THWACK!", "fa": "تَق!"},
	"paused": {"en": "PAUSED", "fa": "مکث"},
	"resume": {"en": "RESUME", "fa": "ادامه"},
	"restart": {"en": "RESTART", "fa": "از اول"},
	"quit": {"en": "MENU", "fa": "منو"},

	# ------------------------------------------------------------- results --
	"win_title": {"en": "LEVEL COMPLETE!", "fa": "مرحله رو ترکوندی!"},
	"lose_title": {"en": "SQUAD LOST!", "fa": "اسکادران پَر!"},
	"landed_x": {"en": "LANDED ON x%s", "fa": "فرود روی x%s"},
	"coins_earned": {"en": "COINS", "fa": "سکه"},
	"collect": {"en": "COLLECT", "fa": "گرفتن"},
	"claim_x": {"en": "CLAIM x%s", "fa": "x%s بگیر"},
	"next_level": {"en": "NEXT LEVEL", "fa": "مرحله بعد"},
	"retry": {"en": "TRY AGAIN", "fa": "دوباره"},
	"revive": {"en": "+%s PLANES & CONTINUE", "fa": "%s هواپیما بگیر و ادامه بده"},
	"optional_ad": {"en": "optional ad", "fa": "تبلیغ اختیاری"},
	"vip_free": {"en": "VIP", "fa": "ویژه"},

	# --------------------------------------------------------------- quips --
	"quip_win": {
		"en": ["Mom would be proud. Probably.", "Not a single pigeon was harmed. Much.",
			"Air traffic control is filing a complaint.", "Textbook landing. Which textbook? Unclear."],
		"fa": ["مامان افتخار می‌کنه. احتمالاً.", "هیچ کفتری آسیب ندید. زیاد.",
			"برج مراقبت شکایت کرده!", "فرود کتابی! کدوم کتاب؟ معلوم نیست."],
	},
	"quip_lose_pigeon": {
		"en": ["The pigeons unionized.", "Outnumbered by birds. Again.", "Coo coo. You lost."],
		"fa": ["کفترها سندیکا زدن!", "باز هم از پرنده‌ها کم آوردی.", "بقو بقو... باختی."],
	},
	"quip_lose_slipper": {
		"en": ["Mom's slipper never misses.", "You dodged homework. Not the slipper."],
		"fa": ["دمپایی مامان خطا نمی‌ره!", "از مشق در رفتی، از دمپایی نه!"],
	},
	"quip_lose_boss": {
		"en": ["The King of Pigeons laughs at you.", "Egg on your face. Literally."],
		"fa": ["سلطان کفترها بهت می‌خنده.", "تخم‌مرغ خوردی تو صورتت. واقعاً."],
	},
	"quip_lose_gate": {
		"en": ["Math is hard. Gates are harder.", "You chose... poorly."],
		"fa": ["ریاضی سخته، دروازه سخت‌تر!", "انتخابت... افتضاح بود."],
	},
	"quip_lose_wall": {
		"en": ["The balloon wall wins.", "Should have popped it first."],
		"fa": ["دیوار بادکنکی برد!", "باید اول می‌ترکوندیش."],
	},

	# -------------------------------------------------------------- hangar --
	"your_plane": {"en": "YOUR SQUAD PLANE", "fa": "هواپیمای اسکادران"},
	"next_plane": {"en": "NEXT EVOLUTION", "fa": "تکامل بعدی"},
	"evolve": {"en": "EVOLVE", "fa": "تکامل"},
	"evolved": {"en": "EVOLVED!", "fa": "تکامل پیدا کرد!"},
	"fleet_done": {"en": "ALL PLANES COLLECTED!", "fa": "همه‌ی هواپیماها رو داری!"},
	"upgrades": {"en": "UPGRADES", "fa": "ارتقاها"},
	"upg_squad": {"en": "START SQUAD", "fa": "تعداد شروع"},
	"upg_squad_d": {"en": "+2 planes at takeoff", "fa": "+۲ هواپیما موقع پرواز"},
	"upg_power": {"en": "PIE POWER", "fa": "قدرت پای"},
	"upg_power_d": {"en": "+12% damage", "fa": "+۱۲٪ ضربه"},
	"upg_income": {"en": "COIN MAGNET", "fa": "آهنربای سکه"},
	"upg_income_d": {"en": "+10% coins", "fa": "+۱۰٪ سکه"},
	"lv": {"en": "Lv %s", "fa": "سطح %s"},
	"stat_start": {"en": "START %s", "fa": "شروع %s"},
	"stat_power": {"en": "POWER x%s", "fa": "قدرت x%s"},
	"stat_income": {"en": "COINS x%s", "fa": "سکه x%s"},
	"vip_pack": {"en": "VIP: REWARDS WITHOUT ADS", "fa": "ویژه: جایزه بدون تبلیغ"},
	"starter_pack": {"en": "STARTER PACK + VIP", "fa": "بسته‌ی شروع + ویژه"},
	"coins_small": {"en": "BAG OF COINS", "fa": "کیسه‌ی سکه"},
	"coins_medium": {"en": "CHEST OF COINS", "fa": "صندوق سکه"},
	"coins_large": {"en": "VAULT OF COINS", "fa": "گاوصندوق سکه"},

	# ------------------------------------------------------------ missions --
	"m_pigeons": {"en": "Shoo away %s pigeons", "fa": "%s تا کفتر رو فراری بده"},
	"m_bosses": {"en": "Defeat %s bosses", "fa": "%s تا رئیس رو شکست بده"},
	"m_levels": {"en": "Complete %s levels", "fa": "%s مرحله رو تموم کن"},
	"m_gates": {"en": "Fly through %s good gates", "fa": "از %s دروازه‌ی خوب رد شو"},
	"m_coins": {"en": "Collect %s coins", "fa": "%s سکه جمع کن"},
	"m_squad": {"en": "Grow a squad of %s", "fa": "اسکادران %s تایی بساز"},
	"m_mult": {"en": "Land on x%s or better", "fa": "روی x%s یا بیشتر فرود بیا"},
	"m_cows": {"en": "Rescue %s flying cows", "fa": "%s تا گاو پرنده رو نجات بده"},
	"missions_reset": {"en": "New missions every day", "fa": "هر روز مأموریت تازه"},
}

# ------------------------------------------------------------ plane names ---
const PLANE_NAMES := [
	{"en": "PAPER PLANE", "fa": "هواپیمای کاغذی"},
	{"en": "CARDBOARD GLIDER", "fa": "گلایدر کارتنی"},
	{"en": "TOY PROPELLER", "fa": "ملخی اسباب‌بازی"},
	{"en": "CROP DUSTER", "fa": "سم‌پاش مزرعه"},
	{"en": "FLYING BATHTUB", "fa": "وان حموم پرنده"},
	{"en": "BIPLANE", "fa": "دوباله"},
	{"en": "PIZZA EXPRESS", "fa": "پیک پیتزا"},
	{"en": "RUBBER DUCK", "fa": "اردک لاستیکی"},
	{"en": "FLYING CARPET", "fa": "قالیچه‌ی پرنده"},
	{"en": "PRIVATE JET", "fa": "جت شخصی"},
	{"en": "FIGHTER JET", "fa": "جنگنده"},
	{"en": "GRANDPA'S CAR", "fa": "ماشین بابابزرگ"},
	{"en": "YALDA WATERMELON", "fa": "هندوانه‌ی یلدا"},
	{"en": "AIRLINER", "fa": "مسافربری"},
	{"en": "JUMBO", "fa": "جامبو"},
	{"en": "BORROWED UFO", "fa": "بشقاب قرضی"},
	{"en": "GOLDEN CARPET", "fa": "قالیچه‌ی طلایی"},
	{"en": "PIE ROCKET", "fa": "موشک پای‌پرتاب"},
	{"en": "STAR SHUTTLE", "fa": "شاتل ستاره"},
	{"en": "GOLDEN JUMBO", "fa": "جامبوی طلایی"},
]

const THEME_NAMES := [
	{"en": "MEADOW", "fa": "چمنزار"},
	{"en": "DESERT", "fa": "کویر"},
	{"en": "SEASIDE", "fa": "ساحل"},
	{"en": "SNOWY PEAKS", "fa": "کوهستان برفی"},
	{"en": "NIGHT CITY", "fa": "شهر شب"},
	{"en": "OUTER SPACE", "fa": "فضا"},
]

const FA_DIGITS := ["۰", "۱", "۲", "۳", "۴", "۵", "۶", "۷", "۸", "۹"]


func _ready() -> void:
	lang = _default_lang()


func _default_lang() -> String:
	# Iranian store builds start in Persian; otherwise follow the phone.
	if OS.has_feature("bazaar") or OS.has_feature("myket"):
		return "fa"
	var loc := OS.get_locale_language()
	return "fa" if loc == "fa" else "en"


func set_lang(l: String) -> void:
	if not LANGS.has(l) or l == lang:
		return
	lang = l
	language_changed.emit(lang)


func is_rtl() -> bool:
	return lang == "fa"


func t(key: String) -> String:
	var e: Variant = S.get(key)
	if e == null:
		return key
	var v: Variant = e.get(lang, e.get("en", key))
	if v is Array:
		return str(v[0])
	return digits(str(v))


## Format with arguments; numbers passed in are localized.
func f(key: String, args: Array) -> String:
	var e: Variant = S.get(key)
	var pattern := key if e == null else str(e.get(lang, e.get("en", key)))
	var out: Array = []
	for a in args:
		out.append(num(a) if (a is int or a is float) else str(a))
	return digits(pattern % out)


## Random entry from a list-valued string.
func pick(key: String) -> String:
	var e: Variant = S.get(key)
	if e == null:
		return key
	var v: Variant = e.get(lang, e.get("en"))
	if v is Array:
		return str(v[randi() % v.size()])
	return str(v)


func plane_name(tier: int) -> String:
	var e: Dictionary = PLANE_NAMES[clampi(tier, 1, PLANE_NAMES.size()) - 1]
	return str(e.get(lang, e["en"]))


func theme_name(i: int) -> String:
	var e: Dictionary = THEME_NAMES[posmod(i, THEME_NAMES.size())]
	return str(e.get(lang, e["en"]))


## 950 -> "950", 12500 -> "12.5K", 3400000 -> "3.4M" (Persian digits in fa).
func num(v: Variant) -> String:
	var n := float(v)
	var s := ""
	var a := absf(n)
	if a >= 1_000_000_000.0:
		s = _short(n / 1_000_000_000.0) + "B"
	elif a >= 1_000_000.0:
		s = _short(n / 1_000_000.0) + "M"
	elif a >= 10_000.0:
		s = _short(n / 1_000.0) + "K"
	else:
		s = str(int(round(n)))
	return digits(s)


func _short(x: float) -> String:
	if absf(x) >= 100.0:
		return str(int(x))
	var s := "%.1f" % x
	return s.trim_suffix(".0")


func digits(s: String) -> String:
	if lang != "fa":
		return s
	var out := ""
	for ch in s:
		var c := ch.unicode_at(0)
		if c >= 48 and c <= 57:
			out += FA_DIGITS[c - 48]
		else:
			out += ch
	return out
