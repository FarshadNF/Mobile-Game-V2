# راهنمای سبک هنری (Art Bible) + پرامپت‌های بسته‌ی آزمایشی

> ⛔ **منسوخ (۲۴ آذر ۱۴۰۵).** جهت بازی عوض شد. از سند ۱۲ (طراحی) و سند ۱۳ (پرامپت‌های جدید) استفاده کنید.

> هدف این ماه: **ویژگی جدید نداریم.** فقط حس و ظاهر بازی. اول یک بسته‌ی آزمایشی کوچک (۱۲ تصویر) می‌سازیم، داخل بازی امتحانش می‌کنیم و اگر یکدست و خوانا بود، بقیه‌ی هواپیماها و محیط‌ها را با همان فرمول می‌سازیم.

---

## ۱. سبک در یک جمله

**کارتونی براق و نرم (حس Clash / Angry Birds) با خط دور ضخیم و سرمه‌ای و شکل‌های ساده (برای خوانایی در اندازه‌ی کوچک).**

| قانون | مقدار |
|---|---|
| خط دور (outline) | ضخیم، یکدست، رنگ سرمه‌ای تیره `#1B2649` (هرگز مشکی خالص) |
| نور | از بالا-چپ؛ یک هایلایت براق سفید روی بالای هر شکل؛ سایه‌ی نرم پایین-راست |
| سایه‌زنی | دو یا سه پله‌ی نرم (cel + gradient ملایم). بافت و جزئیات ریز ممنوع |
| شکل‌ها | گرد، چاق، بامزه؛ نسبت‌های اغراق‌شده؛ سیلوئت باید در ۶۴ پیکسل قابل تشخیص باشد |
| چهره‌ها | چشم‌های درشت کارتونی. هواپیماها هم چشم دارند (هویت بازی) |
| دید داخل بازی | از بالا با کمی زاویه (3/4 top-down)، دماغه‌ی هواپیما **رو به بالا** |
| دید باس‌ها | از روبه‌رو، رو به بیننده (چون از بالای صفحه به طرف بازیکن می‌آیند) |
| پس‌زمینه‌ی تصویر | شفاف (transparent PNG). اگر ChatGPT نتوانست: رنگ صاف یکدست؛ من خودم جدا می‌کنم |
| زمین و پس‌زمینه | کم‌کنتراست و کم‌جزئیات، چون پشت گیم‌پلی است و نباید با دشمن‌ها قاطی شود |

### پالت اصلی (همان رنگ‌های فعلی رابط کاربری)

| نام | کد | کاربرد |
|---|---|---|
| Ink | `#1B2649` | خط دور، متن تیره |
| Sky | `#5EBDF6` | آسمان، آب |
| Orange | `#FF9127` | اکشن، انفجار، پای |
| Gold | `#FFCE3E` | سکه، ستاره، جایزه |
| Green | `#4AD461` | دکمه‌ی اصلی، علف |
| Pink | `#FF638D` | هدیه، طنز |
| Purple | `#8D65FF` | کمیاب، ویژه |
| Coral | `#FF6363` | خطر، دشمن عصبانی |

---

## ۲. روش کار در ChatGPT (مهم‌ترین بخش)

بیشترین مشکل تصاویر هوش مصنوعی **یکدست نبودن** است. برای همین:

1. **یک گفت‌وگوی جدید** باز کنید و اسمش را بگذارید «Pie Squadron Art».
2. اول **پرامپت قفل سبک** (بخش ۳) را بفرستید. فقط یک بار.
3. بعد **تابلوی سبک** (Style Board) را بسازید. از بین نتیجه‌ها بهترین را انتخاب کنید و دانلود کنید. **این تصویر مرجع همه‌چیز است.**
4. هر تصویر بعدی را **در همان گفت‌وگو** بخواهید. اگر گفت‌وگو طولانی شد یا گفت‌وگوی جدید باز کردید، تابلوی سبک را دوباره ضمیمه کنید و بنویسید: `Use this image as the style reference.`
5. از هر چیز **۲ تا ۳ نسخه** بگیرید و بهترین را نگه دارید. اولی را قبول نکنید.
6. **آزمون ۶۴ پیکسل:** تصویر را روی گوشی خیلی کوچک کنید (اندازه‌ی ناخن). اگر هنوز می‌فهمید چیست، قبول. اگر شلوغ شد، بنویسید: `Simpler, fewer details, bolder outline.`
7. اگر پس‌زمینه شفاف نشد یا شطرنجی تقلبی کشید، بنویسید: `Put it on a plain solid magenta (#FF00FF) background instead.` من جدایش می‌کنم.

### اصلاحیه‌های آماده (وقتی نتیجه خوب نبود)

- خیلی واقع‌گرایانه شد: `Less realistic, more cartoon, chunkier shapes, like a mobile game sticker.`
- خط دور نازک یا مشکی شد: `Thick uniform dark navy (#1B2649) outline around everything.`
- زاویه اشتباه شد: `Top-down view from above, slightly tilted, nose pointing straight up toward the top of the image.`
- متن یا حروف داخل تصویر گذاشت: `No text, no letters, no logo.`
- سبک با قبلی‌ها فرق کرد: تابلوی سبک را ضمیمه کنید و بنویسید `Match this style exactly.`

---

## ۳. پرامپت قفل سبک (فقط یک بار، اول گفت‌وگو)

```
I'm making a cartoon mobile game called "Pie Squadron": a squad of hundreds of cute little planes throws cream pies at grumpy pigeons. For this whole conversation, every image must follow this exact style:
- Glossy, soft 3D-looking cartoon like Clash Royale / Angry Birds, but with simple chunky shapes that stay readable when tiny (64 px).
- Thick, uniform dark navy outline (#1B2649) around every shape. Never pure black.
- Light from the top-left: one glossy white highlight on top, soft shading at the bottom-right. No textures, no fine details, no noise.
- Bright saturated palette: sky blue #5EBDF6, orange #FF9127, gold #FFCE3E, green #4AD461, pink #FF638D, purple #8D65FF, coral #FF6363.
- Cute, funny, exaggerated proportions. Big expressive cartoon eyes on characters AND on planes.
- One single object per image, centered, nothing cropped, transparent background, no text, no shadow on the ground.
Reply "ready" and wait for my requests.
```

---

## ۴. بسته‌ی آزمایشی: ۱۲ تصویر

> اسم فایل‌ها مهم است. بازی با همین اسم پیدایشان می‌کند. هر تصویر را بعد از دانلود دقیقاً با اسم ستون اول ذخیره کنید.

| # | اسم فایل | چیست | کجای بازی دیده می‌شود |
|---|---|---|---|
| 0 | `style_board.png` | تابلوی سبک | داخل بازی نیست؛ مرجع |
| 1 | `plane_01.png` | هواپیمای کاغذی سفید (اولین هواپیما) | اسکادران، منو، آشیانه |
| 2 | `plane_03.png` | هواپیمای ملخی آبی | اسکادران، منو، آشیانه |
| 3 | `enemy_pigeon.png` | کفتر معمولی | دسته‌های دشمن |
| 4 | `boss_mama.png` | باس «مامان» | باس مرحله‌ها |
| 5 | `boss_mama_angry.png` | مامان عصبانی (فاز ۲) | باس بعد از نصف جان |
| 6 | `ui_button.png` | دکمه‌ی خالی سفید | همه‌ی دکمه‌ها (رنگ را بازی می‌دهد) |
| 7 | `ui_panel.png` | پنل خالی سفید | همه‌ی کارت‌ها و پنجره‌ها |
| 8 | `ground_meadow.png` | زمین چمنزار (کاشی تکرارشونده) | زمین مرحله‌ی چمنزار |
| 9 | `prop_tree.png` | درخت از بالا | چمنزار |
| 10 | `prop_house.png` | خانه‌ی کوچک روستایی | چمنزار |
| 11 | `prop_sheep.png` | گوسفند پشمالو از بالا | گله‌های چمنزار |
| 12 | `fx_pie.png` | پای خامه‌ای | تیرهای اسکادران |

### 0) تابلوی سبک
```
Create a style board / character sheet for the game on a light neutral background: a white paper airplane with big cute eyes, a chubby blue propeller plane with eyes, a grumpy chubby grey pigeon, a cream pie with a cherry, a round green tree seen from above, and a row of color swatches of the palette. All in the exact style described, consistent with each other, evenly spaced, no text.
```

### 1) plane_01 — هواپیمای کاغذی (اولین چیزی که هر بازیکن می‌بیند؛ مهم‌ترین تصویر)
```
A cute white paper airplane character, folded paper with soft light-blue (#C7D6F2) shading on the folds, two big friendly cartoon eyes near the nose, small happy smile. Top-down view from above, slightly tilted (3/4), nose pointing straight up toward the top of the image, wings spread symmetrically. Same style as the style board. Transparent background, centered, no text.
```

### 2) plane_03 — هواپیمای ملخی آبی
```
A chubby little propeller plane character, sky blue body (#66C7FF) with darker blue (#3385D9) wing tips and tail, a spinning propeller blur at the nose, a round glass cockpit used as two big cartoon eyes, confident grin. Top-down view from above, slightly tilted (3/4), nose pointing straight up toward the top of the image, wings spread symmetrically. Same style as the style board. Transparent background, centered, no text.
```

### 3) enemy_pigeon — کفتر
```
A chubby grumpy cartoon pigeon flying, grey-lavender body, iridescent green-purple neck, orange feet tucked, wings spread wide, angry eyebrows over big eyes, seen from above at a slight angle with its head pointing DOWN toward the bottom of the image (it flies toward the player). Funny, not scary. Same style as the style board. Transparent background, centered, no text.
```

### 4) boss_mama — باس «مامان»
> برای بازار ایران: روسری گل‌دار با بیگودی‌هایی که از زیرش پیداست. هم بامزه و آشناست هم با قوانین محتوای بازار و مایکت مشکلی ندارد.
```
A giant funny cartoon mom boss character floating on a small cloud, front view facing the viewer, wearing a colorful floral headscarf loosely tied with pink hair curlers peeking out from under it, a floral house dress and apron, one hand on her hip and the other raising a plastic slipper ready to throw, raised eyebrow, "you are in trouble" expression. Loving and funny, not scary. Chunky proportions, big head. Same style as the style board. Transparent background, centered, no text.
```

### 5) boss_mama_angry — مامان عصبانی
```
The same mom boss character, exactly the same design and outfit, now furious: red face, steam puffing from her ears, eyes on fire, a slipper in EACH hand raised to throw, curlers bouncing loose. Front view facing the viewer, floating on a dark stormy little cloud. Same style. Transparent background, centered, no text.
```

### 6) ui_button — دکمه‌ی خالی
> سفید و خاکستری باشد، نه رنگی. بازی خودش سبز و نارنجی و صورتی‌اش می‌کند.
```
A single empty mobile game button, wide rounded rectangle (2:1), pure white and very light grey ONLY (no colors), glossy candy look: a soft white highlight band on the top half, a thicker darker-grey 3D lip at the bottom, thick dark navy (#1B2649) outline. Flat front view, perfectly straight, no text, no icon. Transparent background.
```

### 7) ui_panel — پنل خالی
```
A single empty mobile game panel/card, rounded rectangle (square-ish), pure white and very light grey ONLY (no colors), subtle soft inner shading at the bottom edge, thick dark navy (#1B2649) outline, rounded corners. Flat front view, perfectly straight, empty inside, no text, no icon. Transparent background.
```

### 8) ground_meadow — زمین چمنزار
> ChatGPT معمولاً کاشی واقعاً بی‌درز نمی‌سازد. اشکالی ندارد، درز را من درست می‌کنم.
```
A seamless tileable top-down ground texture for a cartoon mobile game: soft green meadow grass seen straight from above, gentle light and dark green patches, a few tiny flowers and small grass tufts, very LOW contrast and low detail so game characters stay readable on top of it. No paths, no objects, no shadows, no outlines. Square, fills the whole image edge to edge.
```

### 9) prop_tree — درخت
```
A round cartoon tree seen from directly above: a fluffy bright green canopy made of 3 to 4 puffy bumps, a glossy highlight on the top-left, thick dark navy outline. Same style as the style board. Transparent background, centered, no text.
```

### 10) prop_house — خانه‌ی روستایی
```
A tiny cute farm cottage seen from above at a slight angle (3/4 top-down), coral-red roof (#FF6363), cream walls, a small chimney and a tiny door, chunky and toy-like. Same style as the style board. Transparent background, centered, no text.
```

### 11) prop_sheep — گوسفند
```
A tiny fluffy cartoon sheep seen from above, white woolly round body like a cloud, small dark grey head and ears, simple and cute, readable at very small size. Same style as the style board. Transparent background, centered, no text.
```

### 12) fx_pie — پای خامه‌ای
```
A cream pie seen from above at a slight angle: golden crust, big white whipped cream swirl, one red cherry on top, a tiny cream splash. Simple, chunky, readable at very small size. Same style as the style board. Transparent background, centered, no text.
```

---

## ۵. بعد از ساختن تصاویر

**کار شما کم است:**

1. همه‌ی تصاویر را با اسم درست در این پوشه بگذارید: `assets/art_inbox/` (اندازه و حاشیه مهم نیست).
2. روی کامپیوتر: `git pull` بعد `git add .` و `git commit -m "art pilot"` و `git push`.
3. به من بگویید.

**کار من:**

- حاشیه‌ی اضافه را می‌برم و اندازه‌ها را برای موبایل درست می‌کنم: هواپیما و دشمن ۲۵۶، باس ۵۱۲، پای ۱۲۸، زمین ۵۱۲.
- اگر پس‌زمینه شفاف نبود، جدایش می‌کنم. کاشی زمین را هم بی‌درز می‌کنم.
- حاشیه‌های ۹-تکه‌ی دکمه و پنل را تنظیم می‌کنم.
- در `assets/art/` می‌گذارم، داخل بازی عکس می‌گیرم و قبل و بعد را کنار هم نشانتان می‌دهم.
- هر تصویری که در اندازه‌ی کوچک خوانا نبود را با یک اصلاحیه‌ی مشخص برمی‌گردانم.

> سیستم بازی طوری است که هر تصویری که نباشد، همان نقاشی فعلی کد نمایش داده می‌شود. پس بازی هیچ‌وقت خراب نمی‌شود و می‌شود تکه‌تکه جلو رفت.

---

## ۶. بعد از بسته‌ی آزمایشی (فعلاً نه)

- ۱۸ هواپیمای باقی‌مانده با همین فرمول: `plane_02` تا `plane_20`. فهرست مدل‌ها و رنگ‌ها در `config_balance.gd` (TIERS) است.
- ۵ محیط دیگر: کویر، دریا، برف، شهر، فضا. برای هرکدام زمین و ۳ شیء.
- باس‌های دیگر: سلطان کفترها، ناو مادر، شاه طوفان.
- پرتره‌ی روبه‌روی شخصیت‌ها برای منو و آشیانه: هر هواپیما یک خلبان یا چهره‌ی بزرگ.
- **لوگو و آیکن فقط بعد از انتخاب اسم نهایی.** «Sky Squad» قبلاً گرفته شده. پیشنهادها: Pie Squadron، اسکادران پای‌خامه‌ای، جنگ کفترها.
