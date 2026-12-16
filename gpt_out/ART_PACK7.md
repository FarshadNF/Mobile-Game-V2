# گزارش تکمیل دارایی‌های فایل ۰۷

منبع: `prompts/gpt/07-art-remaining.md` و قوانین `prompts/gpt/04-art-worlds-fx.md`.
مسیر تصویرها: `assets/art_inbox/`.

## وضعیت فعلی

- ۱۸ دارایی سلاح و غنیمت (`bullet_*`, `pickup_weapon_*`, `pickup_power`, `pickup_drone`, `pickup_bomb`, `supply_crate`, `drone_rc`, `ui_bomb`) ساخته و PNGهایشان بازخوانی شد. `bullet_zapper.png` پس از خطای خودکار تولید، با توصیف سادهٔ جرقهٔ آبی ساخته شد.
- بیابان: `env_desert_06.png` (جمجمه و استخوان)، `env_desert_09.png` (خار غلتان)، و چهار `env_desert_big_01..04.png` ساخته شد. هر ۱۲ شیء کوچک و چهار نشانهٔ بزرگ اکنون موجود است.
- مزرعه: `env_meadow_big_01.png` (انبار قرمز) نیز ساخته شد؛ این فایل برخلاف توضیح «مزرعه کامل است» در فایل ۰۷، روی دیسک نبود.
- دریا: `ground_sea.png`، دوازده `env_sea_01..12.png` و چهار `env_sea_big_01..04.png` کامل شد. زمین دریا از نظر دیداری کم‌کنتراست است، اما درز تکرار باید در بازی آزمایش شود.
- برف: `ground_snow.png`، دوازده `env_snow_01..12.png` و چهار `env_snow_big_01..04.png` کامل شد.
- شهر: در حال تولید است.

## ناسازگاری نام‌ها

در فایل ۰۴، `env_desert_11.png` تابلوی چوبی و `env_desert_12.png` گل بیابانی است و هر دو از قبل موجودند. فایل ۰۷ آن دو نام را برای جمجمه و خار غلتان تکرار کرده و هم‌زمان بازسازی فایل موجود را منع می‌کند. فایل‌های موجود دست‌نخورده ماندند و دو مورد واقعاً جاافتاده با نام‌های اصلی فایل ۰۴ (`06` و `09`) اضافه شدند.

## بازبینی پیش از استفاده در بازی

گوشهٔ PNGهای بررسی‌شده شفاف است. زاویهٔ دقیق نمای بالا، خوانایی پرتابه‌ها در اندازهٔ واقعی، هم‌ترازی اجزای جهان‌ها، تکرار بدون درز کاشی‌های زمین و برش فریم‌های افکت باید در پیش‌نمایش موتور بازی سنجیده شود. این بسته تصویرهای منبع است و فایل‌های صحنه یا کد بازی در این کار تغییر نمی‌کند.

## Completion check — 16 Dec 2026

The sea and snow groups each contain all 17 named PNGs. The desert group also contains `env_desert_11.png` and `env_desert_12.png`; the earlier warning about those two being absent is out of date.

Still missing from `assets/art_inbox/`: `env_city_09.png` (traffic cones), `env_city_big_02.png` (stadium); `ground_space.png`, `env_space_01.png` through `env_space_12.png`, `env_space_big_01.png` through `env_space_big_04.png`; `cloud_01.png` through `cloud_04.png`; `fx_explosion.png`, `fx_feathers.png`, `fx_popcorn.png`, `fx_hit.png`. This is 27 files total. No replacement previews are counted as delivered game assets.

Artwork generation in this session hit a 24-hour tool usage limit. An alternative generator returned only a 200 x 200 pixel preview without a usable full-size local image, so no new game image was added. Ground tiling, transparent prop edges, and animation-sheet frame layouts still need visual and in-engine checks once their actual files exist. The last fully finished world group remains snow.

## Hoosha production brief

Style: use the approved project PNGs as references. Direct overhead game camera; premium 2D cartoon; medium deep brown-navy outline; two or three cel-shaded tones lit from upper left; muted cream, rust, mustard and teal; worn rivets, paint and homebuilt details; bold mobile-readable silhouettes. No text, numbers, logos or faces on machines. Each prop and landmark is a single isolated subject with transparent padding. Only the ground tile is opaque: a square edge-to-edge muted blue-purple star and nebula pattern, low contrast, no objects, genuinely seamless. Each cloud is semi-transparent white with a soft shadow. Each FX file has exactly four evenly sized, separate frames in one horizontal row, left to right in time.

| File | Subject |
|---|---|
| `env_city_09.png` | Compact group of three orange traffic cones. |
| `env_city_big_02.png` | Oval stadium, roof and pitch visible. |
| `ground_space.png` | Seamless blue-purple star and nebula tile. |
| `env_space_01.png` | Small irregular asteroid. |
| `env_space_02.png` | Small satellite with two solar panels. |
| `env_space_03.png` | Rusty old refrigerator floating as junk. |
| `env_space_04.png` | Compact star cluster. |
| `env_space_05.png` | Comet with short glowing tail. |
| `env_space_06.png` | Tiny striped planet. |
| `env_space_07.png` | Space buoy with amber beacon. |
| `env_space_08.png` | Bent broken solar panel. |
| `env_space_09.png` | Floating chipped teacup. |
| `env_space_10.png` | Simple alien plant, no face. |
| `env_space_11.png` | Angular moon rock. |
| `env_space_12.png` | Oversized riveted bolt as debris. |
| `env_space_big_01.png` | Isolated ringed planet. |
| `env_space_big_02.png` | Worn modular space station. |
| `env_space_big_03.png` | Moon base with domes and landing platform. |
| `env_space_big_04.png` | Coherent floating junkyard silhouette. |
| `cloud_01.png` | Broad fluffy cloud. |
| `cloud_02.png` | Small round cloud. |
| `cloud_03.png` | Long split cloud. |
| `cloud_04.png` | Irregular wispy cloud cluster. |
| `fx_explosion.png` | Four progressing puff-explosion frames. |
| `fx_feathers.png` | Four progressing bursts of gray pigeon feathers. |
| `fx_popcorn.png` | Four progressing popcorn bursts. |
| `fx_hit.png` | Four progressing impact sparks. |

Proposed Hoosha model: Nano Banana 3, 2K PNG, 7 credits per image, 189 credits for 27 distinct images. Check the full-size file, alpha or seamless edges, and four-frame layout before marking an asset delivered.


## Hoosha pilot status

- `env_city_09.png` was generated with Nano Banana 3 at 2K; 7 credits charged. Downloaded PNG: 2048 x 2048 RGBA, 7,545,744 bytes, transparent corners, copied into `assets/art_inbox/` with matching SHA-256. Visual preview shows the requested overhead group of three orange traffic cones, with a few isolated speck pixels near the outer edge that may need cleanup before release.
- Generation ID: `4ffb8aa7-2af3-4e27-b674-cdd44efe0ac0`.
- Remaining: 26 PNGs (one city landmark, 17 space images, four clouds, four FX sheets). These have not been ordered through Hoosha yet.
## Hoosha stadium status

- `env_city_big_02.png`: Nano Banana 3, 2K transparent PNG, generation `69eaac0f-3791-4585-869f-f495db1aed9c` succeeded; 7 credits charged. Download still pending and no local asset has been validated. Media output filename is `f95fb51790116a9bb5002986b9b1c4f9.png`.
- Remaining not yet ordered: 25 PNGs (17 space images, four clouds, four FX sheets).