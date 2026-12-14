# راهنمای ساخت و انتشار اندروید — Sky Harbor

این سند دقیقاً همان کاری است که باید انجام بدهی تا از این پروژه یک فایل **AAB** قابل آپلود در Google Play در بیاید.

---

## ۰) وضعیت فعلی پروژه

| مورد | وضعیت |
|---|---|
| کد بازی و صحنه‌ها | ✅ کامل و تست‌شده |
| `export_presets.cfg` | ✅ آماده (۳ پریست: AAB، APK تست، Windows) |
| آیکون ۵۱۲ + آیکون adaptive + feature graphic | ✅ تولید شده در `assets/icon/` |
| اسکرین‌شات‌های استور (1080×1920) | ✅ در `build/store/` |
| Export Templates موتور | ❌ روی این سیستم نصب نیست |
| JDK 17 | ❌ نصب نیست |
| Android SDK | ❌ نصب نیست |
| Keystore امضا | ❌ ساخته نشده |

یعنی **فقط پیش‌نیازهای ابزار** مانده؛ کد و تنظیمات آماده است.

---

## ۱) نصب Export Templates

دو راه:

**راه اول (ادیتور):**
`Editor → Manage Export Templates… → Download and Install`

**راه دوم (دستی):**
1. از [godotengine.org/download](https://godotengine.org/download) فایل `Godot_v4.7-stable_export_templates.tpz` را بگیر.
2. آن را در مسیر زیر باز کن (فایل `.tpz` در واقع یک zip است):
   - ویندوز: `%APPDATA%\Godot\export_templates\4.7.stable\`
   - لینوکس: `~/.local/share/godot/export_templates/4.7.stable/`
   - مک: `~/Library/Application Support/Godot/export_templates/4.7.stable/`
3. باید فایل‌هایی مثل `android_debug.apk`, `android_release.apk`, `windows_release_x86_64.exe` داخل آن پوشه باشند.

---

## ۲) نصب JDK 17

Godot 4.7 با **JDK 17** کار می‌کند (نه ۲۱).

1. از [adoptium.net](https://adoptium.net/temurin/releases/?version=17) نسخه‌ی `Temurin 17 (LTS)` را برای ویندوز دانلود و نصب کن.
2. مسیر نصب را یادداشت کن، معمولاً:
   `C:\Program Files\Eclipse Adoptium\jdk-17.0.x-hotspot\`

---

## ۳) نصب Android SDK

سبک‌ترین راه، **Command-line Tools** است (نه Android Studio کامل):

1. از [developer.android.com/studio#command-line-tools-only](https://developer.android.com/studio#command-line-tools-only) فایل `commandlinetools-win-*.zip` را بگیر.
2. در مسیری مثل `C:\Android\sdk\cmdline-tools\latest\` باز کن (ساختار پوشه مهم است).
3. در همان مسیر `cmdline-tools\latest\bin` این دستورها را بزن:

```bat
sdkmanager --licenses
sdkmanager "platform-tools" "platforms;android-35" "build-tools;35.0.0" "ndk;27.2.12479018"
```

> `ndk` فقط اگر بخواهی با Gradle build بگیری لازم است؛ برای خروجی پیش‌فرض Godot کافی است
> `platform-tools` + `build-tools` + `platforms;android-35` نصب باشد.

4. در Godot: `Editor → Editor Settings → Export → Android`
   - **Android Sdk Path** → `C:\Android\sdk`
   - **Java Sdk Path** → مسیر JDK 17
   - **Debug Keystore** → خالی بگذار (خودش می‌سازد) یا `C:\Users\<user>\.android\debug.keystore`

بعد از این کار در `Project → Install Android Build Template…` هم یک‌بار بزن (برای خروجی AAB لازم است).

---

## ۴) ساخت Keystore (فقط یک‌بار در عمر بازی!)

⚠️ **این فایل و رمزش را گم نکن.** اگر گم شود، دیگر نمی‌توانی همان بازی را در Play آپدیت کنی و باید اپ جدید بسازی.

```bat
keytool -genkey -v ^
  -keystore release.keystore ^
  -alias skyharbor ^
  -keyalg RSA -keysize 2048 -validity 10000 ^
  -storepass YOUR_STORE_PASSWORD ^
  -keypass YOUR_KEY_PASSWORD ^
  -dname "CN=Sky Harbor, OU=Games, O=Sky Harbor Studio, L=Tehran, C=IR"
```

فایل `release.keystore` را در ریشه‌ی پروژه بگذار (در `.gitignore` هست، کامیت نشود).

سپس در Godot: `Project → Export → Android AAB (Play Store) → Keystore`
- **Release Keystore** → `release.keystore`
- **Release User** → `skyharbor`
- **Release Password** → رمز key

> اگر نمی‌خواهی رمز را در ادیتور ذخیره کنی، می‌توانی از متغیرهای محیطی استفاده کنی:
> `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER`,
> `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`

---

## ۵) گرفتن خروجی

### الف) APK برای تست روی گوشی (سریع)

```bash
GODOT="C:/temp_godot/Godot_v4.7-stable_win64_console.exe" ./tools/build_android.sh apk
```

خروجی: `build/android/SkyHarbor-1.0.0.apk`
با کابل USB روی گوشی بریز و نصب کن، یا با `adb install -r build/android/SkyHarbor-1.0.0.apk`.

### ب) AAB برای Google Play

```bash
GODOT="C:/temp_godot/Godot_v4.7-stable_win64_console.exe" ./tools/build_android.sh aab
```

خروجی: `build/android/SkyHarbor-1.0.0.aab`

> در ویندوز اگر `./tools/build_android.sh` اجرا نشد، همان دستور Godot را مستقیم بزن:
> ```bat
> "C:\temp_godot\Godot_v4.7-stable_win64_console.exe" --headless --path . ^
>   --export-release "Android AAB (Play Store)" build/android/SkyHarbor-1.0.0.aab
> ```

### ج) نسخه ویندوز (برای تست سریع بدون گوشی)

```bash
./tools/build_android.sh windows
```

---

## ۶) قبل از هر آپدیت، این دو عدد را بالا ببر

در `export_presets.cfg` (هر دو پریست اندروید):

```
version/code=2          ← هر آپلود در Play باید بزرگ‌تر از قبلی باشد
version/name="1.0.1"    ← نسخه‌ای که به کاربر نشان داده می‌شود
```

---

## ۷) چک‌لیست آپلود در Google Play

1. **حساب توسعه‌دهنده**: یک‌بار ۲۵ دلار، در [play.google.com/console](https://play.google.com/console).
2. **ایجاد اپ** → نام `Sky Harbor`، زبان پیش‌فرض English (US)، بازی، Free.
3. **Store listing**:
   - آیکون: `assets/icon/icon_512.png`
   - Feature graphic: `assets/icon/feature_1024x500.png`
   - اسکرین‌شات گوشی: از `build/store/` (۱_menu، ۲_gameplay، ۳_hangar، ۴_results) — حداقل ۲ عدد، حداکثر ۸
   - توضیح کوتاه (۸۰ کاراکتر) و توضیح کامل (۴۰۰۰ کاراکتر)
4. **فرم‌ها (الزامی)**:
   - Privacy policy: چون بازی داده‌ی شخصی جمع نمی‌کند، یک صفحه‌ی ساده کافی است (مثلاً روی GitHub Pages). بدون آن Play اجازه‌ی انتشار نمی‌دهد.
   - Data safety: «No data collected» (فقط وقتی تبلیغات اضافه کنی باید به‌روزرسانی شود)
   - Content rating: پرسشنامه را پر کن → معمولاً Everyone / 3+
   - Ads: فعلاً **No ads** (چون Monetization خاموش است)
   - Target audience: 13+ یا Everyone
5. **Testing → Internal testing**: اول AAB را در internal بگذار، روی گوشی خودت تست کن، بعد به Production بفرست.
6. **Production → Create new release** → AAB را آپلود کن.

---

## ۸) بعد از انتشار: درآمد

بازی الان هیچ تبلیغ و IAP ندارد. نقطه‌ی اتصال آماده است: `scripts/autoload/monetization.gd`

برای فعال‌کردن AdMob:

1. افزونه‌ی [poing-studios/godot-admob](https://github.com/poing-studios/godot-admob-android) را نصب کن.
2. در `Project → Plugins` فعالش کن.
3. در `monetization.gd` فقط سه تابع را پر کن:
   - `ads_available()` → `true`
   - `show_rewarded()` → تبلیغ rewarded نشان بده و بعد `rewarded_finished.emit(true)` (برای دکمه‌ی REVIVE)
   - `show_interstitial()` → تبلیغ interstitial بین دست‌ها (هر ۳ دست یک‌بار صدا زده می‌شود)
4. `AndroidManifest` خودش با App ID افزونه تنظیم می‌شود.

هیچ جای دیگری از کد لازم نیست تغییر کند — UI از قبل fallback دارد (اگر تبلیغ نبود، ریوایو با سکه انجام می‌شود).

---

## ۹) مشکلات رایج

| خطا | علت | راه‌حل |
|---|---|---|
| `No export template found` | تمپلیت نصب نیست | مرحله ۱ |
| `Could not find keystore` | مسیر keystore غلط است | مرحله ۴ |
| `Failed to export project` + `SDK` | مسیر Android SDK تنظیم نشده | مرحله ۳ |
| `Java version` | JDK 21 نصب است | JDK 17 نصب کن |
| بازی روی گوشی باز نمی‌شود | معماری اشتباه | `arm64-v8a` باید true باشد (پیش‌فرض همین است) |
| صفحه‌ی سیاه بعد از اسپلش | رندرر | پروژه روی `gl_compatibility` است؛ Vulkan لازم نیست |
