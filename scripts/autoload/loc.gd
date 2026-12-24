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
	"game_title": {"en": "SKY JUNKERS", "fa": "اوراقی‌های آسمان"},
	"game_sub": {"en": "TWO BROTHERS. ONE FLYING BATHTUB.", "fa": "دو برادر، یک وانِ پرنده"},
	"play": {"en": "PLAY", "fa": "بزن بریم!"},
	"level_n": {"en": "LEVEL %s", "fa": "مرحله %s"},
	"hangar": {"en": "HANGAR", "fa": "آشیانه"},
	"missions": {"en": "MISSIONS", "fa": "مأموریت"},
	"settings": {"en": "SETTINGS", "fa": "تنظیمات"},
	"shop": {"en": "SHOP", "fa": "فروشگاه"},
	"daily": {"en": "DAILY GIFT", "fa": "هدیه‌ی روزانه"},
	"daily_got": {"en": "+%s BOLTS!", "fa": "+%s پیچ!"},
	"back": {"en": "BACK", "fa": "برگشت"},
	"close": {"en": "CLOSE", "fa": "بستن"},
	"claim": {"en": "CLAIM", "fa": "بگیر"},
	"done": {"en": "DONE", "fa": "انجام شد"},
	"buy": {"en": "BUY", "fa": "خرید"},
	"max": {"en": "MAX", "fa": "حداکثر"},
	"free_ad": {"en": "FREE", "fa": "رایگان"},
	"not_enough": {"en": "NOT ENOUGH BOLTS", "fa": "پیچ کم داری!"},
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
	"drag_hint": {"en": "DRAG ANYWHERE TO FLY", "fa": "هر جای صفحه انگشتت رو بکش تا پرواز کنی"},
	"pop_clang": {"en": "CLANG!", "fa": "دینگ!"},
	"pop_got_back": {"en": "GOT IT BACK!", "fa": "پس گرفتیم!"},
	"pop_stolen": {"en": "BOLTS STOLEN!", "fa": "پیچ‌ها رو دزدید!"},
	"pop_empty": {"en": "NOTHING TO STEAL!", "fa": "جیبمون خالیه!"},
	"new_shield": {"en": "NEW: LID PIGEON! SHOOT PAST THE LID", "fa": "جدید: کفترِ درقابلمه‌ای! کنارِ در رو بزن"},
	"new_turret": {"en": "NEW: GROUND GUNS! WATCH THE GLOW", "fa": "جدید: تفنگِ زمینی! مراقبِ برق باش"},
	"new_thief": {"en": "NEW: THIEF! IT STEALS BOLTS", "fa": "جدید: دزد! پیچ می‌دزده"},
	"new_mine": {"en": "NEW: SPIKY BALLOON! POP IT NEAR A CROWD", "fa": "جدید: بادکنکِ تیغی! کنارِ دسته بترکونش"},
	"new_splitter": {"en": "NEW: FAT BIRD! IT'S FULL OF CHICKS", "fa": "جدید: پرنده‌ی چاق! پر از جوجه‌ست"},
	"new_ambush": {"en": "AMBUSH! THEY COME FROM BEHIND", "fa": "کمین! از پشت سر میان"},
	"new_snake": {"en": "SNAKE LINE! WEAVE WITH IT", "fa": "صفِ ماری! باهاش موج برو"},
	"nut_1": {"en": "Almost fixed. Probably.", "fa": "تقریباً درست شد. احتمالاً."},
	"nut_2": {"en": "Don't touch the red wire!", "fa": "به سیم قرمز دست نزن!"},
	"nut_3": {"en": "Who used my spanner as a spoon?", "fa": "کی با آچارم سوپ خورده؟"},
	"nut_4": {"en": "This bolt was here a second ago.", "fa": "این پیچ همین الان اینجا بود!"},
	"nut_5": {"en": "Bolt says it flies. I say helmets.", "fa": "بولت می‌گه می‌پره. من می‌گم کلاه‌ایمنی."},
	"nut_6": {"en": "Mom is going to be SO angry.", "fa": "مامان حسابی عصبانی می‌شه."},
	"bounty_line": {"en": "FIRST-WIN BOUNTY +%s", "fa": "جایزه‌ی اولین برد +%s"},
	"triple_bolts": {"en": "TRIPLE BOLTS", "fa": "سه برابر پیچ"},
	"rec_power": {"en": "GUN %s", "fa": "تفنگ %s"},
	"bolt_1": {"en": "Shiny nose, faster plane. Science!", "fa": "دماغه‌ی براق یعنی سرعت بیشتر. علمه!"},
	"bolt_2": {"en": "Today we fly. Probably upward.", "fa": "امروز پرواز می‌کنیم. احتمالاً رو به بالا."},
	"bolt_3": {"en": "Nut, why is there a sock in the engine?", "fa": "نات، چرا تو موتور جوراب هست؟"},
	"bolt_4": {"en": "Pigeons fear me. Mostly.", "fa": "کفترها از من می‌ترسن. تقریباً."},
	"bolt_5": {"en": "Mom said be home for dinner.", "fa": "مامان گفت برای شام خونه باشیم."},
	"bolt_6": {"en": "Ready when you are, captain!", "fa": "هر وقت گفتی، می‌ریم کاپیتان!"},
	"spin": {"en": "SPIN", "fa": "گردونه"},
	"spin_free_now": {"en": "FREE SPIN!", "fa": "چرخش رایگان!"},
	"spin_free": {"en": "SPIN FOR FREE", "fa": "بچرخون، رایگان"},
	"spin_ad": {"en": "SPIN AGAIN (%s LEFT)", "fa": "یک دور دیگه (%s مانده)"},
	"spin_note": {"en": "1 free spin a day. Chances are shown above. Never for real money.", "fa": "روزی یک دور رایگان. شانس هر جایزه بالا نوشته شده. هرگز با پول واقعی نیست."},
	"spin_got_stars": {"en": "+%s STARS!", "fa": "+%s ستاره!"},
	"online_chest": {"en": "CHEST", "fa": "صندوقچه"},
	"ready": {"en": "READY!", "fa": "آماده!"},
	"chest_sub": {"en": "Nut fills this chest with %s bolts every few hours.", "fa": "نات هر چند ساعت این صندوقچه را با %s پیچ پر می‌کند."},
	"chest_wait": {"en": "Ready in %s", "fa": "آماده در %s"},
	"chest_skip": {"en": "OPEN NOW", "fa": "همین الان باز کن"},
	"event_sub": {"en": "Every win pays x%s bolts during the event!", "fa": "در این رویداد هر برد ×%s پیچ می‌دهد!"},
	"shop_thanks": {"en": "THANK YOU!", "fa": "ممنونیم!"},
	"shop_free": {"en": "FREE BOLTS", "fa": "پیچ رایگان"},
	"shop_free_sub": {"en": "Watch a short video: +%s bolts (%s left today)", "fa": "یک ویدیوی کوتاه: +%s پیچ (%s بار دیگر امروز)"},
	"watch": {"en": "WATCH", "fa": "تماشا"},
	"shop_vip": {"en": "VIP PASS", "fa": "کارت ویژه"},
	"shop_vip_sub": {"en": "Every video bonus, instantly, forever. No videos at all.", "fa": "همه‌ی جایزه‌های ویدیویی، فوری و برای همیشه. بدون هیچ ویدیو."},
	"shop_starter": {"en": "STARTER PACK", "fa": "بسته‌ی شروع"},
	"shop_starter_sub": {"en": "VIP pass + %s bolts. Once only.", "fa": "کارت ویژه + %s پیچ. فقط یک بار."},
	"shop_coins_small": {"en": "BAG OF BOLTS", "fa": "کیسه‌ی پیچ"},
	"shop_coins_medium": {"en": "CRATE OF BOLTS", "fa": "جعبه‌ی پیچ"},
	"shop_coins_large": {"en": "BARREL OF BOLTS", "fa": "بشکه‌ی پیچ"},
	"shop_coins_sub": {"en": "%s bolts for upgrades", "fa": "%s پیچ برای ارتقا"},
	"shop_fair": {"en": "Fair play: nothing here is stronger than what you earn by playing.", "fa": "بازی منصفانه: هیچ چیز اینجا قوی‌تر از چیزی نیست که با بازی کردن به دست می‌آوری."},
	"tag_boss": {"en": "BOSS!", "fa": "رئیس!"},
	"tag_new": {"en": "NEW!", "fa": "جدید!"},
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

	"boss_angry": {"en": "IT'S ANGRY NOW!", "fa": "حالا عصبانی شد!"},
	"boss_king": {"en": "KING OF PIGEONS", "fa": "سلطان کفترها"},
	"boss_mama": {"en": "MAMA", "fa": "مامان"},
	"boss_mother": {"en": "UFO MOTHERSHIP", "fa": "ناو مادر"},
	"boss_storm": {"en": "STORM KING", "fa": "شاه طوفان"},
	"boss_scarecrow": {"en": "SCARECROW BARON", "fa": "مترسکِ بادبادکی"},
	"boss_scarecrow_intro": {"en": "CAW-CAW-CRAWL BACK HOME!", "fa": "قارقار! برگردید خونه!"},
	"boss_hotair": {"en": "CAPTAIN HOT-AIR", "fa": "ناخدا هواگرم"},
	"boss_hotair_intro": {"en": "EGGS AWAY, LADS!", "fa": "تخم‌مرغ‌ها، رها!"},
	"boss_coo": {"en": "SERGEANT COO", "fa": "سرجوخه کوکو"},
	"boss_coo_intro": {"en": "LEFT! RIGHT! COO! COO!", "fa": "چپ! راست! کوکو! کوکو!"},
	"boss_king_intro": {"en": "BOW BEFORE THE CROWN!", "fa": "جلوی تاج خم شو!"},
	"boss_mama_intro": {"en": "MY BATHTUB. LAND. NOW.", "fa": "وانم رو پس بده!"},
	"boss_mother_intro": {"en": "CHECKPOINT SCAN: CURIOUS BATHTUB.", "fa": "ایست بازرسی: وان ناشناس!"},
	"boss_storm_intro": {"en": "CLOUDY WITH CERTAIN DEFEAT.", "fa": "برف! همین حالا!"},
	"new_flock": {"en": "PIGEON GANG! SHOOT OR DODGE", "fa": "باند کفترها! بزن یا جاخالی بده"},
	"new_crow": {"en": "NEW: CROW! WATCH THE RED LINE", "fa": "جدید: کلاغ! مراقب خط قرمز"},
	"new_wall": {"en": "NEW: BALLOON WALL! GO AROUND", "fa": "جدید: دیوار بادکنکی! دور بزن"},
	"new_gunner": {"en": "NEW: GUNNER PIGEONS!", "fa": "جدید: کفترهای تیرانداز!"},
	"new_squad": {"en": "SKY PATROL SQUAD! THEY FIGHT BACK", "fa": "جوخه‌ی گشت آسمانی! این‌ها جواب می‌دن"},
	"new_kite": {"en": "NEW: KITE STRING! SHOOT A KITE", "fa": "جدید: نخ بادبادک! بادبادک رو بزن"},
	"new_slippers": {"en": "MOM IS ANGRY!", "fa": "مامان عصبانیه!"},
	"new_bomber": {"en": "NEW: WATER BALLOON BOMBER!", "fa": "جدید: بالن آب‌پاش!"},
	"new_ufo": {"en": "NEW: UFO THIEF! SHOOT IT TO GET YOUR PART BACK", "fa": "جدید: بشقاب دزد! بزنش تا تکه‌ات برگرده"},
	"new_storm": {"en": "NEW: STORM CLOUD! LEAVE THE YELLOW LANE", "fa": "جدید: ابر طوفانی! از نوار زرد برو بیرون"},
	"new_chest": {"en": "TREASURE! BREAK IT OPEN", "fa": "گنج! بشکنش"},
	"new_mystery": {"en": "MYSTERY GATE: FEELING LUCKY?", "fa": "دروازه‌ی شانسی: دل به دریا می‌زنی؟"},
	"new_cow": {"en": "SAVE THE COW!", "fa": "گاوه رو نجات بده!"},
	"streak": {"en": "WIN STREAK %s  ·  +%s%%", "fa": "بُرد پشت سر هم %s  ·  +%s٪"},
	"streak_lost": {"en": "STREAK OF %s LOST!", "fa": "بُردهای پیاپی (%s) پرید!"},

	"world_1": {"en": "FARM DASH", "fa": "دورِ مزرعه"},
	"world_2": {"en": "DUST RUN", "fa": "مسیرِ کویر"},
	"world_3": {"en": "SEA HOP", "fa": "پروازِ دریا"},
	"world_4": {"en": "SNOW SPRINT", "fa": "دورِ برف"},
	"world_5": {"en": "CITY LOOP", "fa": "دورِ شهر"},
	"world_6": {"en": "STAR LAP", "fa": "دورِ ستاره‌ها"},
	"tier_1": {"en": "JUNK", "fa": "اوراقی"},
	"tier_2": {"en": "PATCHED", "fa": "وصله‌کاری"},
	"tier_3": {"en": "WORKSHOP", "fa": "کارگاهی"},
	"tier_4": {"en": "ACE", "fa": "حرفه‌ای"},
	"tier_5": {"en": "LEGEND", "fa": "افسانه‌ای"},
	"sock_wings": {"en": "WINGS", "fa": "بال‌ها"},
	"sock_engine": {"en": "ENGINE", "fa": "موتور"},
	"sock_body": {"en": "BODY", "fa": "بدنه"},
	"sock_gun": {"en": "GUN", "fa": "تفنگ"},
	"sock_wings_d": {"en": "STEADIER FLIGHT", "fa": "پروازِ پایدارتر"},
	"sock_engine_d": {"en": "FASTER FLIGHT", "fa": "پروازِ سریع‌تر"},
	"sock_body_d": {"en": "TOUGHER TUB", "fa": "بدنهٔ مقاوم‌تر"},
	"sock_gun_d": {"en": "STRONGER SHOTS", "fa": "تیرهای قوی‌تر"},
	"workshop": {"en": "GARAGE", "fa": "گاراژ"},
	"next_look_in": {"en": "NEW LOOK IN %s UPGRADES", "fa": "ظاهرِ جدید با %s ارتقای دیگه"},
	"next_look_now": {"en": "NEXT UPGRADE = NEW LOOK!", "fa": "ارتقای بعدی = ظاهرِ جدید!"},
	"tap_part": {"en": "TAP A PART OF THE PLANE", "fa": "روی یک قسمت از هواپیما بزن"},
	"upgrade": {"en": "UPGRADE", "fa": "ارتقا بده"},
	"maxed": {"en": "MAXED OUT", "fa": "تکمیل!"},
	"locked_until_level": {"en": "UNLOCK AT LEVEL %s", "fa": "در مرحلهٔ %s باز می‌شه"},
	"new_look_unlocked": {"en": "NEW LOOK!", "fa": "ظاهرِ تازه باز شد!"},
	"medal_finish": {"en": "FINISH", "fa": "پایانِ مسیر"},
	"medal_bolts": {"en": "BOLTS", "fa": "پیچ‌ها"},
	"medal_intact": {"en": "INTACT", "fa": "بی‌خسارت"},
	"medal_finish_hard": {"en": "HARD FINISH", "fa": "پایانِ سخت"},
	"medal_bolts_hard": {"en": "HARD BOLTS", "fa": "پیچ‌های سخت"},
	"medal_intact_hard": {"en": "HARD INTACT", "fa": "بی‌خسارتِ سخت"},
	"hard_note": {"en": "Tougher foes, faster shots. Bolts x1.5, and gears for every new medal.", "fa": "دشمن‌های سرسخت‌تر، تیرهای سریع‌تر. پیچ ×۱.۵ و چرخ‌دنده برای هر مدال تازه."},
	"hard_locked": {"en": "Finish this level once to open HARD.", "fa": "یک بار این مرحله را تمام کن تا حالت سخت باز شود."},
	"boss_lid": {"en": "CAPTAIN LID", "fa": "ناخدا سرپوش"},
	"boss_lid_intro": {"en": "YOU SHALL NOT PASS THE DISHES!", "fa": "از این در رد نمی‌شید!"},
	"boss_gnome": {"en": "GNOME GENERAL", "fa": "ژنرال کوتوله"},
	"boss_gnome_intro": {"en": "GET OFF MY LAWN! FIRE!", "fa": "از چمنم برید بیرون! آتش!"},
	"hard_mode": {"en": "HARD", "fa": "سخت"},
	"normal_mode": {"en": "NORMAL", "fa": "معمولی"},
	"level_short": {"en": "%s/24", "fa": "%s/۲۴"},
	"checkpoint": {"en": "CHECKPOINT", "fa": "ایستگاهِ بین‌راه"},
	"finish": {"en": "FINISH!", "fa": "رسیدیم!"},
	"world_n": {"en": "WORLD %s", "fa": "دنیای %s"},
	"tab_workshop": {"en": "Garage", "fa": "گاراژ"},
	"tab_map": {"en": "Map", "fa": "نقشه"},
	"tab_home": {"en": "Home", "fa": "خانه"},
	"tab_missions": {"en": "Missions", "fa": "مأموریت"},
	"tab_shop": {"en": "Shop", "fa": "فروشگاه"},
	"shop_vip_short": {"en": "No ads", "fa": "بی‌تبلیغ"},
	"gears_line": {"en": "GEARS +%s", "fa": "چرخ‌دنده +%s"},
	"gear_short": {"en": "gears", "fa": "چرخ‌دنده"},
	"arsenal": {"en": "ARSENAL", "fa": "زرادخانه"},
	"equip": {"en": "EQUIP", "fa": "انتخاب"},
	"equipped": {"en": "IN USE", "fa": "در دست"},
	"gun_lv": {"en": "Lv %s/10", "fa": "سطح %s/۱۰"},
	"gun_max": {"en": "MAX", "fa": "کامل"},
	"gun_locked": {"en": "Unlocks at level %s", "fa": "باز در مرحله‌ی %s"},
	"gun_dmg": {"en": "Damage +%s%%", "fa": "آسیب +%s٪"},
	"need_gears": {"en": "Need more gears: beat lieutenants and bosses", "fa": "چرخ‌دنده کم است: ستوان‌ها و رئیس‌ها را شکست بده"},
	"dt_kinetic": {"en": "IMPACT", "fa": "ضربه"},
	"dt_blast": {"en": "BLAST", "fa": "انفجار"},
	"dt_water": {"en": "WATER", "fa": "آب"},
	"dt_electric": {"en": "SHOCK", "fa": "برق"},
	"dt_sticky": {"en": "STICKY", "fa": "چسب"},
	"dt_air": {"en": "AIR", "fa": "هوا"},
	"dt_heat": {"en": "HEAT", "fa": "حرارت"},
	"dt_cold": {"en": "COLD", "fa": "سرما"},
	"gfx_nails": {"en": "Fast, straight, reliable.", "fa": "سریع، مستقیم، مطمئن."},
	"gfx_springs": {"en": "A wide fan of springs.", "fa": "بادبزنی پهن از فنر."},
	"gfx_rockets": {"en": "Homing bottles. Strong on armour.", "fa": "بطری‌های هدف‌یاب. قوی روی زره."},
	"gfx_saws": {"en": "Blades cut through rows.", "fa": "تیغه‌ها از ردیف‌ها رد می‌شوند."},
	"gfx_foam": {"en": "Foam slows what it hits.", "fa": "کف دشمن را کُند می‌کند."},
	"gfx_zapper": {"en": "Chains between foes. Wet ones fry.", "fa": "بین دشمن‌ها زنجیر می‌شود. خیس‌ها می‌سوزند."},
	"gfx_hose": {"en": "A steady jet: pushes back and soaks.", "fa": "جریان پیوسته: هل می‌دهد و خیس می‌کند."},
	"gfx_glue": {"en": "Glues foes: they crawl for a while.", "fa": "دشمن را می‌چسباند: مدتی می‌خزد."},
	"gfx_pump": {"en": "Short range, huge push. Birds hate it.", "fa": "برد کوتاه، هل شدید. پرنده‌ها متنفرند."},
	"gfx_pepper": {"en": "Sets foes burning.", "fa": "دشمن را آتش می‌زند."},
	"gfx_balloon": {"en": "Splashes everything around the hit.", "fa": "اطراف ضربه را خیس و داغان می‌کند."},
	"gfx_tennis": {"en": "Bounces on to the next foe, twice.", "fa": "دو بار به دشمن بعدی کمانه می‌کند."},
	"gfx_yoyo": {"en": "Goes out and comes back: hits twice.", "fa": "می‌رود و برمی‌گردد: دو بار می‌زند."},
	"gfx_darts": {"en": "Pierces; sometimes a double hit.", "fa": "سوراخ می‌کند؛ گاهی ضربه‌ی دوبرابر."},
	"gfx_extinguisher": {"en": "A cold cone that can stun.", "fa": "مخروط سرد که می‌تواند گیج کند."},
	"pit_stop": {"en": "PIT STOP! Bolts banked", "fa": "ایستگاه بین‌راه! پیچ‌ها ذخیره شد"},
	"part_lost": {"en": "BONK!", "fa": "تق!"},
	"part_caught": {"en": "CLANK!", "fa": "تَلَق!"},
	"wrench_fixed": {"en": "FIXED!", "fa": "درست شد!"},
	"revive_tow": {"en": "COUSIN TOWS YOU BACK", "fa": "پسرعمو هواپیما رو برمی‌گردونه"},
	"double_bolts": {"en": "DOUBLE BOLTS", "fa": "پیچِ دوبرابر"},
	"win_quips": {"en": ["STILL FLYING!", "MOSTLY IN ONE PIECE!", "THAT COUNTS!", "NICE LANDING. ALMOST.", "WINGS OPTIONAL?", "THE TUB SURVIVED!", "MORE BOLTS, PLEASE!", "SOMEHOW, WE DID IT!"], "fa": ["هنوز پرواز می‌کنیم!", "تقریباً سالم رسیدیم!", "همین هم قبوله!", "فرودِ خوبی بود... تقریباً!", "بال لازم داشتیم؟", "وان سالم موند!", "بازم پیچ می‌خوایم!", "یه‌جوری شد دیگه!"]},
	"crash_quips": {"en": ["NEEDS MORE TAPE.", "A SHORT FLIGHT.", "THE GROUND WON.", "WRONG WAY DOWN.", "THAT WAS THE BRAKE?", "TUB TIME!", "ONE MORE BOLT?", "LANDING NEEDS WORK."], "fa": ["چسبِ بیشتری می‌خواد.", "پروازمون کوتاه بود.", "زمین برنده شد.", "از این‌ور نه!", "اون ترمز بود؟", "وقتِ وان شد!", "یه پیچِ دیگه؟", "باید فرود رو تمرین کنیم."]},
	"loading_tips": {"en": ["CATCH FALLING PARTS TO REATTACH THEM.", "LIFT YOUR FINGER TO SLOW TIME.", "THE PLANE FIRES BY ITSELF.", "A WRENCH FIXES ONE LOST PART.", "DODGE THE RED DIVE LINE.", "SHOOT COW BALLOONS FOR A BONUS.", "Bolt says it's fine. Nut found the wrench.", "The bathtub has excellent legroom.", "That wing used to be a door.", "Please return Mom's towels eventually.", "Pigeons take formation very seriously.", "A packed lunch is aerodynamic enough.", "The Baron has another scratch.", "Nut counted the bolts twice.", "The slipper knows its way home.", "Every great plane starts somewhere."], "fa": ["قطعهٔ افتاده رو بگیر تا دوباره وصل بشه.", "انگشتت رو بردار تا زمان کُند بشه.", "هواپیما خودش شلیک می‌کنه.", "آچار یه قطعهٔ افتاده رو تعمیر می‌کنه.", "از خطِ قرمزِ شیرجه جاخالی بده.", "بادکنک‌های گاو رو بزن و جایزه بگیر.", "بالت می‌گه حله؛ نات آچار پیدا کرده.", "جای پا توی وان عالیه.", "این بال قبلاً درِ کمد بود.", "حوله‌های مامان رو آخرش پس بدین.", "کبوترها صف‌کشی رو جدی می‌گیرن.", "ناهار خونگی هم پرواز می‌کنه.", "یک خط دیگه افتاد روی طلای بارون.", "نات پیچ‌ها رو دوبار شمرد.", "دمپایی راه خونه رو بلده.", "هر هواپیمایی یه روز از وان شروع شده."]},
	"new_wrench": {"en": "WRENCH! FIXES ONE LOST PART", "fa": "آچار! یه تکه‌ی افتاده رو درست می‌کنه"},
	"w_nails": {"en": "NAIL GUN", "fa": "میخ‌کوب"},
	"w_springs": {"en": "SPRING SPREADER", "fa": "فنرپاش"},
	"w_rockets": {"en": "BOTTLE ROCKETS", "fa": "موشک بطری"},
	"w_saws": {"en": "SAW BLADES", "fa": "تیغ اره"},
	"power_n": {"en": "POWER %s!", "fa": "قدرت %s!"},
	"drone_get": {"en": "RC BUDDY!", "fa": "رفیق کنترلی!"},
	"bomb_pop": {"en": "POP!", "fa": "پاپ!"},
	"bomb_tip": {"en": "Double-tap the screen: POPCORN BOMB!", "fa": "دو بار روی صفحه بزن: بمب پاپ‌کورن!"},
	"bomb_btn": {"en": "POPCORN", "fa": "پاپ‌کورن"},
	"new_supply": {"en": "SUPPLY CRATE! SHOOT IT OPEN", "fa": "جعبه‌ی تدارکات! بزن بازش کن"},
	"new_swoop": {"en": "PIGEON SQUADRON INCOMING!", "fa": "اسکادران کفترها داره میاد!"},
	"w_foam": {"en": "FOAM BLASTER", "fa": "کف‌پاش"},
	"w_zapper": {"en": "TOASTER ZAPPER", "fa": "توستر برقی"},
	"w_hose": {"en": "GARDEN HOSE", "fa": "شلنگ آب"},
	"w_glue": {"en": "GLUE GUN", "fa": "تفنگ چسب"},
	"w_pump": {"en": "PUMP CANNON", "fa": "توپ تلمبه‌ای"},
	"w_pepper": {"en": "PEPPER SHAKER", "fa": "فلفل‌پاش"},
	"w_balloon": {"en": "BALLOON LOBBER", "fa": "بادکنک‌پران"},
	"w_tennis": {"en": "TENNIS LAUNCHER", "fa": "توپ‌تنیس‌انداز"},
	"w_yoyo": {"en": "YO-YO", "fa": "یویو"},
	"w_darts": {"en": "DART THROWER", "fa": "دارت‌انداز"},
	"w_extinguisher": {"en": "EXTINGUISHER", "fa": "کپسول کف"},
	"combo_x": {"en": "COMBO %s", "fa": "زنجیره %s"},
	"score": {"en": "SCORE", "fa": "امتیاز"},
	"best_score": {"en": "BEST %s", "fa": "بهترین %s"},
	"new_record": {"en": "NEW RECORD!", "fa": "رکورد جدید!"},
	"best_combo": {"en": "BEST COMBO %s", "fa": "بهترین زنجیره %s"},
	"leg_1": {"en": "THE FARM TAKES FLIGHT", "fa": "پرواز از حیاط خانه"},
	"leg_1_sub": {"en": "One bathtub, two brothers, and a very angry Mom.", "fa": "یک وان، دو برادر، یک مادر عصبانی."},
	"leg_2": {"en": "CROWN OVER THE CANYONS", "fa": "تاج روی تنگه"},
	"leg_2_sub": {"en": "His Majesty owns the sky. Allegedly.", "fa": "آسمان مال اعلی‌حضرت است؛ ظاهراً."},
	"leg_3": {"en": "SPLASH AT THE HARBOR", "fa": "آب‌پاشی در بندر"},
	"leg_3_sub": {"en": "The patrol has balloons. The brothers have a plug.", "fa": "گشت بالن دارد؛ ما درپوش وان."},
	"leg_4": {"en": "FORECAST: TROUBLE", "fa": "هواشناسیِ دردسر"},
	"leg_4_sub": {"en": "The weather has taken a personal interest.", "fa": "هوا انگار با ما لج کرده."},
	"leg_5": {"en": "ROOFTOP RUSH", "fa": "لایی میان پشت‌بام‌ها"},
	"leg_5_sub": {"en": "No parking on the clock tower.", "fa": "روی برج ساعت پارک ممنوع!"},
	"leg_6": {"en": "THE LAST CHECKPOINT", "fa": "آخرین ایستگاه"},
	"leg_6_sub": {"en": "First an alien invoice. Then the gold plane.", "fa": "اول صورت‌حساب فضایی؛ بعد هواپیمای طلایی."},
	"leg_n": {"en": "LEVEL %s", "fa": "مرحله‌ی %s"},
	"skip": {"en": "SKIP", "fa": "رد کن"},
	"rally_map": {"en": "MAP", "fa": "نقشه"},
	"map": {"en": "MAP", "fa": "نقشه"},
	"locked": {"en": "LOCKED", "fa": "قفل"},
	"lose_keep": {"en": "you keep only 30%", "fa": "فقط ۳۰٪ پیچ‌ها می‌مونه"},
	"star_chest": {"en": "STAR CHEST", "fa": "صندوق ستاره"},
	"open": {"en": "OPEN", "fa": "باز کن"},

	# ------------------------------------------------------------- results --
	"win_title": {"en": "LEVEL COMPLETE!", "fa": "مرحله رو ترکوندی!"},
	"lose_title": {"en": "CRASHED!", "fa": "سقوط کردیم!"},
	"landed_x": {"en": "LANDED ON x%s", "fa": "فرود روی x%s"},
	"coins_earned": {"en": "BOLTS", "fa": "پیچ"},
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
	"quip_lose_crow": {
		"en": ["The crow called dibs.", "Never trust a bird with a plan."],
		"fa": ["کلاغه اول نشون کرده بود!", "به پرنده‌ای که نقشه داره اعتماد نکن."],
	},
	"quip_lose_kite": {
		"en": ["Tangled. Like grandma's yarn.", "The kite string always wins."],
		"fa": ["گره خوردی، مثل کامواهای مامان‌بزرگ!", "نخ بادبادک همیشه می‌بره."],
	},
	"quip_lose_water": {
		"en": ["Soaked. Planes hate baths.", "Splash! Wrong kind of shower."],
		"fa": ["خیس شدی! هواپیما حموم دوست نداره.", "شَلپ! این دوش اشتباهی بود."],
	},
	"quip_lose_ufo": {
		"en": ["Beamed up. Enjoy space.", "Aliens collect planes now."],
		"fa": ["مکیده شدی! فضا خوش بگذره.", "آدم‌فضایی‌ها هواپیما جمع می‌کنن."],
	},
	"quip_lose_bolt": {
		"en": ["Yellow lane means MOVE.", "Shocking. Literally."],
		"fa": ["نوار زرد یعنی برو کنار!", "برق‌گرفتگی! واقعاً."],
	},
	"quip_lose_seed": {
		"en": ["Death by sunflower seeds.", "Those pigeons had aim."],
		"fa": ["تخمه‌بارون شدی!", "این کفترها نشونه‌گیریشون خوبه."],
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
	"upg_income": {"en": "BOLT MAGNET", "fa": "آهنربای پیچ"},
	"upg_income_d": {"en": "+10% bolts", "fa": "+۱۰٪ پیچ"},
	"lv": {"en": "Lv %s", "fa": "سطح %s"},
	"stat_start": {"en": "START %s", "fa": "شروع %s"},
	"stat_power": {"en": "POWER x%s", "fa": "قدرت x%s"},
	"stat_income": {"en": "BOLTS x%s", "fa": "پیچ x%s"},
	"vip_pack": {"en": "VIP: REWARDS WITHOUT ADS", "fa": "ویژه: جایزه بدون تبلیغ"},
	"starter_pack": {"en": "STARTER PACK + VIP", "fa": "بسته‌ی شروع + ویژه"},
	"coins_small": {"en": "BAG OF BOLTS", "fa": "کیسه‌ی پیچ"},
	"coins_medium": {"en": "CRATE OF BOLTS", "fa": "جعبه‌ی پیچ"},
	"coins_large": {"en": "BARREL OF BOLTS", "fa": "بشکه‌ی پیچ"},

	# ------------------------------------------------------------ missions --
	"m_pigeons": {"en": "Shoo away %s pigeons", "fa": "%s تا کفتر رو فراری بده"},
	"m_bosses": {"en": "Defeat %s bosses", "fa": "%s تا رئیس رو شکست بده"},
	"m_levels": {"en": "Complete %s levels", "fa": "%s مرحله رو تموم کن"},
	"m_catches": {"en": "Catch %s falling parts", "fa": "%s تکه‌ی افتاده رو دوباره بگیر"},
	"m_coins": {"en": "Collect %s bolts", "fa": "%s پیچ جمع کن"},
	"m_combo": {"en": "Reach a %s combo", "fa": "به زنجیره‌ی %s برس"},
	"m_medals": {"en": "Earn %s medals", "fa": "%s مدال بگیر"},
	"m_crates": {"en": "Open %s supply crates", "fa": "%s جعبه‌ی تدارکات باز کن"},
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
