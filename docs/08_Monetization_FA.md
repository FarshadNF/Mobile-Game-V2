# راهنمای درآمدزایی — تبلیغات و خرید درون‌برنامه‌ای

> همه‌ی منطق در `scripts/autoload/monetization.gd` است. بقیه‌ی بازی فقط با همین فایل حرف می‌زند.

## ۰) سیاست (تصمیم ۲۳ آذر)
**فقط تبلیغ جایزه‌دار (rewarded).** interstitial و بنر خاموش‌اند (`INTERSTITIALS_ENABLED = false`).
- تا بازیکن ۳ پرواز تمام نکرده، هیچ تبلیغ «پیشنهادی» به او نشان داده نمی‌شود؛ نه پرتاب موشکی و نه ارتقای رایگان. ریوایو استثناست، چون نجات است، نه پیشنهاد.
- محصول `no_ads` حالا **VIP** است: همه‌ی جایزه‌های تبلیغی را **بدون دیدن تبلیغ** می‌دهد.

## ۱) سه حالت کار

| حالت | کِی فعال است | چه اتفاقی می‌افتد |
|---|---|---|
| **MOCK** | ادیتور یا بیلد debug دسکتاپ، یا هر بیلد با تگ `mockads` (پریست «Android APK (test)») | یک صفحه‌ی «TEST AD» حدود ۱٫۶ ثانیه نمایش داده می‌شود و جایزه داده می‌شود. خرید هم همیشه موفق است. |
| **NONE** | بیلد release بدون آداپتر واقعی | دکمه‌های تبلیغ پنهان می‌شوند. ریوایو با سکه است و فروشگاه نمایش داده نمی‌شود. |
| **REAL** | وقتی آداپتر SDK در `_install_adapters()` نصب شده باشد | تبلیغ و پرداخت واقعی |

## ۲) فروشگاه با feature tag مشخص می‌شود

| پریست خروجی | تگ | تبلیغات | پرداخت |
|---|---|---|---|
| Android AAB (Play Store) | `gplay` | AdMob | Google Play Billing |
| Android APK (Cafe Bazaar) | `bazaar` | عدیوری یا تپسل | Poolakey |
| Android APK (Myket) | `myket` | عدیوری یا تپسل | Myket IAB |
| Android APK (test) | `mockads` | تبلیغ آزمایشی | خرید آزمایشی |

## ۳) جایگاه‌های تبلیغ (placement)

| شناسه | کجا | جایزه |
|---|---|---|
| `results_x` | صفحه‌ی پایان، عقربه‌ی ×۲/×۳/×۵ | سکه‌ی پرواز × عدد عقربه |
| `revive` | صفحه‌ی پایان (فقط ریوایو اول) | ادامه‌ی پرواز با سوخت پر و سپر |
| `head_start` | قبل از پرتاب | پرتاب موشکی: ۴ ثانیه سرعت ×۲٫۶، شکست‌ناپذیر و آهنربا |
| `free_upgrade` | آشیانه، وقتی سکه کافی نیست | یک سطح ارتقای رایگان (هر ۳ دقیقه یک بار) |

## ۴) قانون‌های ضدآزار (در کد اعمال شده‌اند)
- interstitial خاموش است. اگر روزی بخواهید آزمایشش کنید، کدش هست و قانون‌های سختش هم سر جایش است: ۴ پرواز اول هرگز، حداقل ۱۵۰ ثانیه فاصله، و ۹۰ ثانیه مهلت بعد از تبلیغ جایزه‌دار.
- پیشنهادهای تبلیغی فقط از پرواز سوم به بعد نمایش داده می‌شوند (`offers_allowed()`).
- سکه‌ی هر پرواز **دقیقاً یک بار** واریز می‌شود (`_bank`).

## ۵) محصولات (شناسه‌ها باید در کنسول فروشگاه دقیقاً همین باشند)

| شناسه | نوع | محتوا |
|---|---|---|
| `no_ads` | غیرمصرفی | VIP: همه‌ی جایزه‌ها بدون تبلیغ |
| `starter_pack` | غیرمصرفی | VIP + ۵۰۰۰ سکه |
| `coins_small` | مصرفی | ۲۵۰۰ سکه |
| `coins_medium` | مصرفی | ۸۰۰۰ سکه |
| `coins_large` | مصرفی | ۲۵۰۰۰ سکه |

## ۶) نوشتن آداپتر واقعی (فاز ۳)

آداپتر تبلیغ یک `RefCounted` یا `Node` است که این‌ها را دارد:
```gdscript
signal rewarded_done(success: bool)
signal interstitial_done()
func is_rewarded_ready() -> bool
func show_rewarded(placement: String) -> void
func is_interstitial_ready() -> bool
func show_interstitial() -> void
```
آداپتر پرداخت:
```gdscript
signal purchase_done(product_id: String, success: bool)
func purchase(product_id: String) -> void
```
بعد در `_install_adapters()` بسته به `store` نمونه‌سازی می‌شود. وقتی کاربر وارد فروشگاه شد، برای برگرداندن «حذف تبلیغات»
تابع `Monetization.restore(["no_ads"])` را صدا بزنید.

### پلاگین‌های پیشنهادی
- **گوگل‌پلی:** AdMob از Poing Studios (Asset Library؛ Godot 4.2+) و پلاگین رسمی GodotGooglePlayBilling
- **بازار:** Poolakey Plugin (DexterFstone، Godot 4.5) و Adivery Plugin (DexterFstone)
- **مایکت:** Myket Plugin (DexterFstone، Godot 4.5) و Adivery Plugin

> همه‌ی این پلاگین‌ها به **Gradle build** نیاز دارند (`Project > Install Android Build Template`). در پریست‌های اندروید این گزینه از قبل روشن است.
> پرداخت هر فروشگاه را فقط در پریست همان فروشگاه فعال کنید.
