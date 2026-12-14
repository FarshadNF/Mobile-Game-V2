# Sky Squad — اسکادران آسمان

بازی موبایل عمودی: **اسکادرانت را با دروازه‌های ×۲ و +N بزرگ کن، با پای خامه‌ای کبوترهای شرور را فراری بده،
سلطان کفترها را شکست بده و روی باند ×۱۰ فرود بیا.** فارسی و انگلیسی.

- موتور: **Godot 4.7** (رندرر `gl_compatibility`)، با رزولوشن طراحی 720×1280
- بدون هیچ افزونه‌ی خارجی: گرافیک با کد کشیده می‌شود و صداها با `tools/gen_sfx.py` ساخته می‌شوند
- فونت‌ها: Lilita One و Vazirmatn (هر دو OFL، در `assets/fonts`)

## اجرا
`Godot 4.7 → Import → project.godot → F5` — صحنه‌ی اصلی: `scenes/menu.tscn`

> در ادیتور و بیلد تست، جای تبلیغ‌ها صفحه‌ی «TEST AD» نمایش داده می‌شود. تبلیغ واقعی هنوز وصل نشده است (`docs/08_Monetization_FA.md`).

## تست‌ها
```bash
# تست سیستم‌ها (۶۶ بررسی) → tests/systems.txt
godot --headless --fixed-fps 60 --path . res://tests/systems_test.tscn
# شبیه‌سازی بالانس: ربات بازی می‌کند → tests/sim.txt
#   -- <تا مرحله> <دقت انتخاب 0..1> [مرحله‌ی شروع]
godot --headless --fixed-fps 60 --path . res://tests/sim_test.tscn -- 6 0.7
# اسکرین‌شات (fa یا en): all | menu | hangar | game | themes | cast → tests/shots/
godot --path . --fixed-fps 60 res://tests/shot.tscn -- fa all
```

## ساختار
```
scenes/            menu.tscn · hangar.tscn · game.tscn
scripts/
  menu.gd          منو، مأموریت‌ها، هدیه‌ی روزانه‌ی ۷روزه، تنظیمات (زبان)
  hangar.gd        تکامل هواپیما (۲۰ مدل) + ۳ ارتقا + فروشگاه
  squad/
    game.gd        ★ حلقه‌ی مرحله، ساخت مرحله (مدل E)، باس، باند، نتیجه
    squad.gd       اسکادران: آرایش گل‌آفتابگردانی، عدد، سقوط هواپیماها
    craft.gd       ۲۰ مدل هواپیما از نمای بالا (با چشم!)
    gate.gd · flock.gd · hazards.gd · runway.gd
    enemies.gd     کلاغ، بادبادک، بالن آب‌پاش، بشقاب دزد، ابر طوفانی، صندوق گنج
    boss.gd        ۴ باس دوفازی: سلطان کفترها، مامان، ناو مادر، شاه طوفان
    field.gd       پای‌ها، سکه‌ها و عددهای شناور (رسم یکجا)
    sky.gd         زمین اسکرول‌شونده (۶ تم) + ابرها
    results_panel.gd
  ui/ ui_kit.gd    سیستم UI آبنباتی · ui_icon.gd آیکون‌ها · plane_view.gd
  autoload/
    loc.gd             ★ همه‌ی متن‌ها (فارسی + انگلیسی)
    config_balance.gd  ★ همه‌ی اعداد بالانس
    game_state.gd      ذخیره، اقتصاد، مأموریت‌ها
    monetization.gd    فقط تبلیغ جایزه‌دار + IAP (بازار/مایکت/گوگل‌پلی)
    audio.gd · juice.gd
tools/gen_sfx.py   ساخت همه‌ی صداها و موسیقی‌ها
docs/              07 استراتژی · 08 درآمد · 09 طراحی نسخه‌ی ۲ · ★ 10 تحقیق و نسخه‌ی ۳ · archive/
```
