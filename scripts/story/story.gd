class_name Story
## The script: who talks, when, and what they say (EN + FA).
##
## A beat is an Array of lines: [who, expression, en, fa].
## Beat ids:
##   pre_<level>   before a level starts (blocking dialogue, tap to advance)
##   post_<level>  after a win, before the results (blocking)
##   r_<event>     in-flight "radio" lines (small, auto-hide, never pause play)
##   ending        after the final level
## Portraits: assets/art/por_<who>_<expression>.png (falls back to any
## expression of that character, then to a coloured initial badge).

const CAST := {
	"bolt": {"en": "BOLT", "fa": "بالت", "col": Color(0.78, 0.33, 0.24), "side": "left"},
	"nut": {"en": "NUT", "fa": "نات", "col": Color(0.25, 0.56, 0.53), "side": "left"},
	"mom": {"en": "MOM", "fa": "مامان", "col": Color(0.85, 0.45, 0.55), "side": "right"},
	"baron": {"en": "BARON VON SHINE", "fa": "بارون فون‌شاین", "col": Color(0.93, 0.72, 0.2), "side": "right"},
	"king": {"en": "KING PIGEON", "fa": "شاه‌کفتر", "col": Color(0.55, 0.45, 0.75), "side": "right"},
	"storm": {"en": "STORM KING", "fa": "شاه طوفان", "col": Color(0.45, 0.6, 0.85), "side": "right"},
	"ufo": {"en": "UFO CAPTAIN", "fa": "کاپیتان بشقاب", "col": Color(0.45, 0.85, 0.6), "side": "right"},
	"mirage": {"en": "MIRAGE MARSHAL", "fa": "مارشالِ سراب", "col": Color(0.9, 0.62, 0.35), "side": "right"},
	"admiral": {"en": "BALLOON ADMIRAL", "fa": "دریاسالارِ بادکنکی", "col": Color(0.35, 0.55, 0.85), "side": "right"},
	"mechanic": {"en": "MIRO", "fa": "میرو", "col": Color(0.62, 0.5, 0.35), "side": "right"},
}
const EXPR_FALLBACK := {
	"bolt": ["proud", "flat", "scared"], "nut": ["flat", "happy", "scared"],
	"mom": ["angry", "soft", "furious"], "king": ["proud", "angry", "defeated"], "baron": ["smug", "angry", "shocked"],
	"ufo": ["calm", "surprised"], "storm": ["flat", "panicked"],
	"mirage": ["smug", "stung"], "admiral": ["proud", "soaked"], "mechanic": ["curious", "proud"],
}

const BEATS := {
	# ------------------------------------------------------------ WORLD 1: the farm
	"pre_1": [
		["nut", "flat", "Bolt. This is Mom's bathtub.", "بالت. این وانِ مامانه."],
		["bolt", "proud", "Was. Now it's an aircraft.", "بود. الان هواپیماست."],
		["nut", "scared", "Our left wing is the closet door!", "بال چپمون درِ کمده!"],
		["bolt", "proud", "Grandpa's notebook says doors fly great.", "دفترچه‌ی بابابزرگ می‌گه در عالی پرواز می‌کنه."],
		["nut", "flat", "It says 'probably'.", "نوشته «احتمالاً»."],
		["bolt", "proud", "Hold on, brother. Rally, here we come!", "محکم بشین داداش. رالی، ما اومدیم!"],
	],
	"post_1": [
		["bolt", "proud", "First checkpoint! Did you see that landing?", "اولین ایستگاه! فرودم رو دیدی؟"],
		["nut", "flat", "We didn't land. We bounced. Twice.", "فرود نیومدیم. دو بار بالا پایین پریدیم."],
	],
	"pre_2": [
		["nut", "scared", "Pigeons. In uniform. In formation.", "کفتر. با لباس فرم. تو آرایش جنگی."],
		["bolt", "flat", "The Baron's Sky Patrol. They hate amateurs.", "گشت آسمانیِ بارون. از آماتورها متنفرن."],
		["nut", "scared", "We ARE amateurs!", "خب ما آماتوریم دیگه!"],
		["bolt", "proud", "Then let's be very loud amateurs.", "پس آماتورهای پرسروصدایی می‌شیم."],
		["nut", "flat", "Watch for the red glow. That's when they shoot.", "حواست به نورِ قرمز باشه. یعنی الان شلیک می‌کنن."],
	],
	"pre_3": [
		["nut", "happy", "I built rockets! Out of soda bottles!", "موشک ساختم! با بطری نوشابه!"],
		["bolt", "flat", "Point them away from me this time.", "این دفعه سمت من نشونه نگیر."],
		["nut", "flat", "Crows ahead. Red line first, then they dive.", "جلوتر کلاغ‌ها هستن. اول خط قرمز، بعد شیرجه."],
	],
	"pre_4": [
		["bolt", "proud", "A balloon wall! Pop it or slip through.", "دیوار بادکنکی! یا بترکونش یا از لاش رد شو."],
		["nut", "flat", "The gap is free. Balloons cost bullets.", "رد شدن از لاش مجانیه. ترکوندن، فشنگ می‌خواد."],
	],
	"pre_5": [
		["nut", "scared", "Kite strings. They slice wings like cheese.", "نخِ بادبادک. بال رو مثل پنیر می‌بُره."],
		["bolt", "proud", "Then we shoot the kite first.", "پس اول خودِ بادبادک رو می‌زنیم."],
	],
	"pre_6": [
		["king", "flat", "COO! Who let a BATHTUB into my sky?", "بُق‌بُقو! کی گذاشته یه وان بیاد تو آسمونِ من؟"],
		["bolt", "proud", "We have a ticket. Sort of.", "بلیت داریم. یه جورایی."],
		["king", "flat", "Formation! Teach them some manners!", "آرایش! یه کم ادبشون کنین!"],
	],
	"post_6": [
		["king", "defeated", "My crown... MY CROWN!", "تاجم... تاااجم!"],
		["nut", "happy", "He'll be back. Kings always come back.", "برمی‌گرده. شاه‌ها همیشه برمی‌گردن."],
		["bolt", "proud", "Let him. Garage, Nut. We've got a new look to bolt on.", "بذار بیاد. بریم گاراژ نات؛ یه ظاهر جدید داریم که باید ببندیم."],
	],
	"pre_7": [
		["nut", "scared", "Bolt... why are slippers falling from the sky?", "بالت... چرا از آسمون دمپایی می‌باره؟"],
		["bolt", "scared", "Oh no. She found out.", "وای نه. فهمید."],
		["mom", "angry", "WHERE. IS. MY. BATHTUB?!", "وانِ. من. کجاست؟!"],
	],
	"pre_8": [
		["bolt", "flat", "Balloon bombers. Don't fly under them.", "بمب‌افکن‌های بادکنکی. زیرشون نرو."],
		["nut", "happy", "Pop one and it drops goodies!", "یکی رو بترکونی، جایزه می‌ریزه!"],
	],
	"pre_9": [
		["nut", "happy", "A cow on balloons! Free her, she pays in bolts!", "یه گاو با بادکنک! آزادش کنی پیچ جایزه می‌ده!"],
		["bolt", "flat", "That's... not how cows work.", "گاوها... این‌جوری کار نمی‌کنن."],
	],
	"pre_10": [
		["bolt", "proud", "A Patrol treasure chest. Clear the guards, crack it open.", "صندوقِ گنجِ گشت آسمانی. نگهبان‌ها رو بزن، بازش کن."],
	],
	"pre_11": [
		["nut", "happy", "Mom's old toaster. Now it shoots lightning.", "توسترِ قدیمیِ مامان. حالا رعد و برق شلیک می‌کنه."],
		["bolt", "scared", "She's going to ground us. Forever.", "تا آخر عمر تنبیه‌مون می‌کنه."],
	],
	"pre_12": [
		["mom", "furious", "You two! Land that tub RIGHT NOW!", "شما دوتا! همین الان اون وان رو بیارین پایین!"],
		["bolt", "scared", "Hi, Mom! We're... testing it!", "سلام مامان! داریم... تستش می‌کنیم!"],
		["mom", "furious", "Then I'll test my slipper!", "پس منم دمپاییم رو تست می‌کنم!"],
	],
	"post_12": [
		["mom", "angry", "This isn't over! I know where you sleep!", "هنوز تموم نشده! می‌دونم شب کجا می‌خوابین!"],
		["nut", "scared", "She knows where we sleep.", "می‌دونه کجا می‌خوابیم."],
	],
	"pre_14": [
		["nut", "flat", "Grandpa wrote: 'A plane is junk that refuses to give up.'", "بابابزرگ نوشته: «هواپیما یعنی آشغالی که تسلیم نمی‌شه.»"],
		["bolt", "proud", "Then we're the best plane in the world.", "پس ما بهترین هواپیمای دنیاییم."],
	],
	"pre_16": [
		["bolt", "flat", "The Patrol is getting serious.", "گشت آسمانی داره جدی می‌شه."],
		["nut", "happy", "So are my upgrades. Visit the garage!", "ارتقاهای منم جدی شدن. یه سر به گاراژ بزن!"],
	],
	"pre_18": [
		["king", "angry", "YOU again! I polished my crown for this!", "باز شما؟! برای این روز تاجم رو برق انداختم!"],
		["nut", "flat", "It's crooked.", "کجه."],
		["king", "angry", "...ATTACK!", "...حمله!"],
	],
	"post_18": [
		["king", "defeated", "Retreat! Retreat with dignity!", "عقب‌نشینی! با وقار عقب‌نشینی کنین!"],
	],
	"pre_20": [
		["baron", "smug", "Well, well. A flying bathtub. In MY rally.", "به‌به. یه وانِ پرنده. تو رالیِ من."],
		["bolt", "proud", "We're here to win, Baron.", "اومدیم که ببریم، بارون."],
		["baron", "smug", "Win? You're here to be a funny story at my dinner.", "ببرین؟ شما قراره یه داستانِ خنده‌دار سرِ شامم باشین."],
		["nut", "flat", "He's polishing his wing while he talks.", "وسطِ حرف زدن داره بالش رو برق می‌ندازه."],
	],
	"pre_22": [
		["nut", "scared", "Radar says... a washing machine. Flying.", "رادار می‌گه... یه ماشین لباسشویی. در حال پرواز."],
		["bolt", "flat", "Washing machines can't fly.", "ماشین لباسشویی که پرواز نمی‌کنه."],
		["nut", "flat", "Neither can bathtubs.", "وان هم نمی‌کنه."],
	],
	"pre_24": [
		["mom", "furious", "Last warning! Bring. It. Home.", "آخرین اخطار! بیارش. خونه."],
		["bolt", "proud", "Mom, just watch us fly. Please.", "مامان، فقط یه بار پروازمون رو ببین. خواهش."],
		["mom", "furious", "Spin cycle, boys!", "دورِ تند، پسرا!"],
	],
	"post_24": [
		["mom", "soft", "...Wait. Is that your grandpa's notebook?", "...صبر کن. این دفترچه‌ی بابابزرگتونه؟"],
		["nut", "flat", "He wanted to fly this rally. They threw him out.", "می‌خواست تو همین رالی پرواز کنه. بیرونش کردن."],
		["mom", "soft", "He'd be so proud. And so annoyed about my tub.", "خیلی بهتون افتخار می‌کرد. و خیلی هم سرِ وانم حرص می‌خورد."],
		["bolt", "scared", "So... we can go?", "یعنی... می‌تونیم بریم؟"],
		["mom", "soft", "Go. Eat your lunch. And call me at every checkpoint!", "برین. ناهارتون رو بخورین. و از هر ایستگاه به من زنگ بزنین!"],
		["mom", "soft", "Oh, and take my copper pots. That tub deserves to shine.", "راستی قابلمه‌های مسیم رو هم ببرین. اون وان لیاقتِ برق زدن داره."],
	],
	# ------------------------------------------------------------ WORLD 2: the desert
	"pre_25": [
		["mom", "soft", "Desert?! Did you pack sunscreen?", "کویر؟! کرم ضدآفتاب برداشتین؟"],
		["nut", "flat", "We packed a toaster.", "یه توستر برداشتیم."],
		["bolt", "proud", "Leg two: the canyons. King Pigeon's home turf.", "مرحله‌ی دوم رالی: دره‌ها. قلمروی شاه‌کفتر."],
	],
	"pre_44": [
		["baron", "smug", "Still flying? How... persistent.", "هنوز دارین پرواز می‌کنین؟ چه... سمج."],
		["bolt", "proud", "It's in the notebook. Page one.", "تو دفترچه نوشته. صفحه‌ی اول."],
	],
	"pre_48": [
		["king", "flat", "This canyon is MY royal court!", "این دره، دربارِ سلطنتیِ منه!"],
		["bolt", "proud", "Nice court. Shame about the crown.", "دربار قشنگیه. حیف که تاجت کجه."],
	],
	"post_48": [
		["king", "defeated", "I... bow. Coo.", "من... تعظیم می‌کنم. بُق‌بُقو."],
		["mom", "soft", "Boys! I saw you on TV! Wear your scarves!", "پسرا! تو تلویزیون دیدمتون! شال‌گردن‌هاتون رو ببندین!"],
	],
	# ------------------------------------------------------------ WORLD 3: the sea
	"pre_49": [
		["mom", "soft", "The sea! Remember: the tub floats. You don't.", "دریا! یادتون باشه: وان رو آب می‌مونه. شما نه."],
		["nut", "scared", "Why would she say that?!", "آخه چرا اینو می‌گه؟!"],
	],
	"pre_72": [
		["baron", "smug", "My weather machine will wash you right out.", "ماشینِ آب‌وهوای من حسابی می‌شوردتون."],
		["nut", "flat", "We've been washed before. By a professional.", "ما قبلاً شسته شدیم. توسطِ یه حرفه‌ای."],
	],
	"post_72": [
		["baron", "angry", "Fix my machine! FIX IT!", "ماشینم رو درست کنین! درستش کنین!"],
	],
	# ------------------------------------------------------------ WORLD 4: snow
	"pre_73": [
		["mom", "soft", "Snow?! Is the tub heated? It's not heated.", "برف؟! وان بخاری داره؟ نداره."],
		["bolt", "proud", "We have the toaster.", "توستر داریم."],
	],
	"pre_96": [
		["storm", "flat", "*BZZT* BLIZZARD PROTOCOL ENGAGED.", "*بززت* پروتکلِ کولاک فعال شد."],
		["nut", "happy", "It has a tiny umbrella. That's adorable.", "یه چترِ کوچولو داره. چه بامزه."],
	],
	# ------------------------------------------------------------ WORLD 5: the city
	"pre_97": [
		["bolt", "proud", "The city! Everybody's watching now.", "شهر! حالا همه دارن نگامون می‌کنن."],
		["baron", "angry", "Why is everybody cheering for a BATHTUB?!", "چرا همه برای یه وان دست می‌زنن؟!"],
	],
	"pre_120": [
		["king", "flat", "One last time! For the crown!", "برای آخرین بار! به خاطرِ تاج!"],
		["bolt", "proud", "You can keep the crown. We want the finish line.", "تاج مالِ خودت. ما خطِ پایان رو می‌خوایم."],
	],
	# ------------------------------------------------------------ WORLD 6: space
	"pre_121": [
		["nut", "scared", "Bolt. We're above the clouds. WAY above.", "بالت. ما بالای ابرهاییم. خیلی بالا."],
		["bolt", "proud", "Grandpa's last page: 'Keep going up.'", "صفحه‌ی آخرِ بابابزرگ: «همین‌طور برو بالا.»"],
	],
	"pre_144": [
		["ufo", "calm", "Contract says: no bathtubs past this point.", "طبقِ قرارداد: از این‌جا به بعد وان ممنوعه."],
		["baron", "angry", "Stop them! I'm paying you triple!", "جلوشون رو بگیر! سه برابر پول می‌دم!"],
		["bolt", "proud", "Nut. Everything we've got.", "نات. هر چی داریم."],
		["nut", "happy", "Everything we've got is a bathtub and a toaster.", "هر چی داریم یه وانه و یه توستر."],
	],
	"ending": [
		["baron", "shocked", "Impossible! Beaten by a BATHTUB?!", "غیرممکنه! از یه وان شکست خوردم؟!"],
		["bolt", "proud", "A bathtub, a door, and a toaster.", "یه وان، یه در، و یه توستر."],
		["nut", "happy", "And Grandpa's notebook.", "و دفترچه‌ی بابابزرگ."],
		["mom", "soft", "Boys! Dinner's ready! ...And bring my tub.", "پسرا! شام حاضره! ...وانم رو هم بیارین."],
	],
	# ------------------------------------------------------- radio (in flight, never pauses)
	"r_drag": [["nut", "flat", "Drag anywhere to fly. The gun fires itself!", "هرجای صفحه رو بکش تا پرواز کنی. تفنگ خودش شلیک می‌کنه!"]],
	"r_slow": [["nut", "happy", "Lift your finger: time slows down. Great for panicking.", "انگشتت رو برداری زمان کُند می‌شه. برای وحشت کردن عالیه."]],
	"r_lost": [["nut", "scared", "A part fell off! Fly under it to catch it!", "یه تیکه افتاد! برو زیرش و بگیرش!"]],
	"r_caught": [["nut", "happy", "Got it! Screwing it back on... mostly.", "گرفتمش! دارم می‌بندمش... تقریباً."]],
	"r_crate": [["nut", "happy", "A crate! Shoot it open, there's a new gun inside.", "جعبه! بزن بازش کن، توش تفنگِ جدیده."]],
	"r_cog": [["nut", "happy", "A cog! Every cog makes the gun stronger.", "چرخ‌دنده! هر کدوم تفنگ رو قوی‌تر می‌کنه."]],
	"r_bomb": [["bolt", "proud", "Popcorn bomb! Tap the button when it gets crazy.", "بمبِ پاپ‌کورن! وقتی شلوغ شد دکمه رو بزن."]],
	"r_wrench": [["nut", "happy", "A wrench! Grab it and I'll fix a part.", "آچار! بگیرش تا یه قطعه رو تعمیر کنم."]],
	"r_bare": [["nut", "scared", "Only the bare tub left! One more hit and we swim!", "فقط وان مونده! یه ضربه‌ی دیگه بخوریم باید شنا کنیم!"]],
	"r_thief": [["nut", "scared", "HEY! That bird took our bolts! Get it before it gets away!", "هی! اون پرنده پیچ‌هامون رو برد! قبل از فرار بزنش!"]],
	"r_shield": [["bolt", "flat", "It's hiding behind a pot lid. Shoot around the edges!", "پشت درِ قابلمه قایم شده. لبه‌هاش رو بزن!"]],
	"r_turret": [["nut", "scared", "Guns on the ground! They wind up before they shoot.", "تفنگ روی زمین! قبل از شلیک، آماده می‌شن."]],
	"r_mine": [["bolt", "proud", "Spiky balloons. Pop one next to a crowd and watch.", "بادکنک تیغ‌دار. کنارِ یه دسته بترکونش، تماشا داره."]],
	"r_splitter": [["nut", "flat", "That's a big one... wait, is it full of chicks?", "این یکی گنده‌ست... صبر کن، پر از جوجه‌ست؟"]],
	"r_ambush": [["nut", "scared", "Behind us! Watch the arrows at the bottom!", "از پشت سر! به فلش‌های پایین نگاه کن!"]],
	"r_squad": [["bolt", "flat", "They dive one by one. Move when they break formation!", "یکی‌یکی شیرجه می‌زنن. وقتی از صف جدا شدن، جابه‌جا شو!"]],
	"r_garage": [["nut", "happy", "Tap a part of the plane to upgrade it.", "روی هر قسمتِ هواپیما بزن تا ارتقاش بدی."]],
}


static func has_beat(id: String) -> bool:
	return StoryBeats.DATA.has(id) or BEATS.has(id)


## Step-3 script (StoryBeats) wins; the older BEATS fill the gaps (pre_1, ending...)
static func lines(id: String) -> Array:
	return StoryBeats.DATA.get(id, BEATS.get(id, []))


static func speaker(who: String) -> String:
	var c: Dictionary = CAST.get(who, {})
	return str(c.get(Loc.lang, c.get("en", who.to_upper())))


static func text_of(line: Array) -> String:
	return str(line[3]) if Loc.lang == "fa" else str(line[2])


static func portrait(who: String, expr: String) -> Texture2D:
	var key := "por_%s_%s" % [who, expr]
	if Art.has(key):
		return Art.tex(key)
	for e: String in EXPR_FALLBACK.get(who, []):
		if Art.has("por_%s_%s" % [who, e]):
			return Art.tex("por_%s_%s" % [who, e])
	return null
